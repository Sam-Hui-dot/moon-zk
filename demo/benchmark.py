import argparse
import json
import hashlib
import math
import platform
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

from bls_arithmetic_oracle import G1, R, encode_point, group_add
from verify_bls import trusted_setup
from verify_zk import (CIRCUITS, DEMO_OUT, ROOT, SNARKJS_VERSION, ensure_native_cli,
                       ensure_oracles, evm_oracle, PLONK_CIRCUITS, prepare_plonk_ptau,
                       prepare_zkey_ceremony, run_cli)


def median_ms(samples: list[float], expected: int) -> float:
    if len(samples) != expected or any(not math.isfinite(x) or x <= 0 for x in samples):
        raise ValueError(f"Invalid timing samples: {samples}")
    return statistics.median(samples)


def comparison(before: float, after: float) -> str:
    return f"{before:.3f} → {after:.3f} ({before / after:.2f}x)"


def compare_runs(baseline: dict, current: dict) -> None:
    for key, value in current["environment"].items():
        if baseline["environment"][key] != value:
            raise ValueError(f"Baseline and current run have different {key}")
    samples = current["environment"]["samples"]
    by_name = {row["circuit"]: row for row in baseline["circuits"]}
    rows = current["circuits"]
    if set(by_name) != {row["circuit"] for row in rows}:
        raise ValueError("Baseline and current run cover different circuits")
    for row in rows:
        prior = by_name[row["circuit"]]
        if any(prior[key] != row[key] for key in ("constraints", "wires")):
            raise ValueError(f"Baseline circuit dimensions differ for {row['circuit']}")

    def compare_metric(before: dict, after: dict, metric: str) -> str:
        return comparison(median_ms(before[metric], samples), median_ms(after[metric], samples))

    print("\n| Circuit | Constraints | Wires | Setup ms | Prove ms | Verify ms |")
    print("| --- | ---: | ---: | ---: | ---: | ---: |")
    for row in rows:
        name = row["circuit"]
        timings = [compare_metric(by_name[name], row, f"{op}_ms")
                   for op in ("setup", "prove", "verify")]
        print(f"| {name} | {row['constraints']} | {row['wires']} | " + " | ".join(timings) + " |")

    print("\n| Circuit | Proofs | Sequential Verify ms | Batch Verify ms |")
    print("| --- | ---: | ---: | ---: |")
    for row in rows:
        name = row["circuit"]
        for size in ("4", "8", "16"):
            prior = by_name[name]["batches"][size]
            batch = row["batches"][size]
            sequential = compare_metric(prior, batch, "sequential_ms")
            combined = compare_metric(prior, batch, "batch_ms")
            print(f"| {name} | {size} | {sequential} | {combined} |")


def benchmark_zkeys(cli: Path, samples: int) -> list[dict]:
    cache = ensure_oracles()
    snarkjs = cache / "node_modules" / "snarkjs" / "build" / "cli.cjs"
    print("\n=== Direct zkey proving, CLI wall-clock milliseconds ===")
    rows = []
    with tempfile.TemporaryDirectory(prefix="bench-zkey-", dir=DEMO_OUT) as temp:
        cases = prepare_zkey_ceremony(cli, cache, Path(temp) / "ceremony")
        for case in cases:
            timings = {"moon_ms": [], "snarkjs_ms": []}
            for i in range(samples + 1):
                native_out = case.zkey.parent / f"moon-{i}"
                reference_out = case.zkey.parent / f"snarkjs-{i}"
                reference_out.mkdir()
                commands = [
                    ("moon_ms", [str(cli), "prove-zkey", str(case.zkey), "--witness",
                                 str(case.witness), "--out-dir", str(native_out)]),
                    ("snarkjs_ms", ["node", str(snarkjs), "groth16", "prove", str(case.zkey),
                                    str(case.witness), str(reference_out / "proof.json"),
                                    str(reference_out / "public.json")]),
                ]
                if i % 2:
                    commands.reverse()
                for name, command in commands:
                    started = time.perf_counter()
                    result = subprocess.run(command, cwd=ROOT, capture_output=True,
                                            encoding="utf-8", timeout=120)
                    elapsed = (time.perf_counter() - started) * 1000
                    if result.returncode:
                        raise RuntimeError(f"{name} failed on {case.name}: {result.stdout}{result.stderr}")
                    if i:
                        timings[name].append(elapsed)
                for folder in (native_out, reference_out):
                    assert json.loads((folder / "public.json").read_text(encoding="utf-8")) == case.public
            rows.append({"circuit": case.name, "constraints": case.constraints, **timings})

    print(f"\n| Circuit | Constraints | moon-zk prove-zkey ms | snarkjs@{SNARKJS_VERSION} groth16 prove ms |")
    print("| --- | ---: | ---: | ---: |")
    for row in rows:
        print(f"| {row['circuit']} | {row['constraints']} | {median_ms(row['moon_ms'], samples):.3f} | "
              f"{median_ms(row['snarkjs_ms'], samples):.3f} |")
    return rows



def benchmark_dual(cli: Path, samples: int) -> dict:
    cache = ensure_oracles()
    with tempfile.TemporaryDirectory(prefix="bench-dual-", dir=DEMO_OUT) as tmp:
        scratch = Path(tmp)
        ptau = prepare_plonk_ptau(cache, scratch / "universal")
        srs = scratch / "universal.mzks"
        run_cli(cli, "kzg-import", str(ptau), "--degree", "32773", "--out", str(srs))
        kzg = json.loads(run_cli(cli, "bench-kzg", str(srs), "--degree", "2048", "--iters", str(samples)))
        commit, opening, verify = (median_ms(list(column), samples) for column in zip(*kzg["samples_ms"]))
        print(f"\nKZG degree {kzg['degree']}  commit {commit:.3f} ms  open {opening:.3f} ms  verify {verify:.3f} ms")
        rows = []
        print("\n| Circuit | PLONK domain | Protocol | Setup ms | Prove ms | Verify ms | ABI proof B | CREATE gas | Verify gas |")
        print("| --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: |")
        for circuit, _ in PLONK_CIRCUITS:
            row = json.loads(run_cli(cli, "bench-dual", circuit, "--srs", str(srs),
                                     "--iters", str(samples), timeout=480))
            assert row["circuit"] == circuit
            groth, plonk = (scratch / f"{circuit}-{kind}" for kind in ("groth16", "plonk"))
            run_cli(cli, "prove", circuit, "--local-setup", "--out-dir", str(groth))
            run_cli(cli, "plonk-prove", circuit, "--srs", str(srs), "--out-dir", str(plonk))
            assert (groth / "public.json").read_bytes() == (plonk / "public.json").read_bytes()
            results = evm_oracle(cache, groth, plonk, verbose=False)
            gas = {}
            for protocol, out in (("groth16", groth), ("plonk", plonk)):
                gas[protocol] = {key: results[out][key] for key in ("createGas", "verifyGas", "runtimeBytes")}
                setup, prove, verification = (median_ms(list(column), samples) for column in zip(*row[protocol]))
                print(f"| {circuit} | {row['domain']} | {protocol} | {setup:.3f} | {prove:.3f} | "
                      f"{verification:.3f} | {row[protocol + '_bytes']} | "
                      f"{gas[protocol]['createGas']} | {gas[protocol]['verifyGas']} |")
            row["evm"] = gas
            rows.append(row)
    return {"kzg": kzg, "circuits": rows}


def benchmark_bls(cli: Path, samples: int) -> dict:
    def scalar(namespace, index):
        digest = hashlib.sha256(namespace + index.to_bytes(4, "big")).digest()
        return (int.from_bytes(digest, "big") % R).to_bytes(32, "big")

    with tempfile.TemporaryDirectory(prefix="bench-bls-", dir=DEMO_OUT) as temp:
        scratch = Path(temp)
        blob = scratch / "blob.bin"
        msm = scratch / "msm.bin"
        blob.write_bytes(b"".join(scalar(b"moon-zk deneb benchmark", i) for i in range(4096)))
        point = G1
        records = []
        for i in range(128):
            records.append(bytes.fromhex(encode_point(point, 1)) + scalar(b"moon-zk msm benchmark", i))
            point = group_add(point, G1, 1)
        msm.write_bytes(b"".join(records))
        rows = json.loads(run_cli(cli, "bench-bls", str(trusted_setup()), str(blob),
                                  str(msm), str(samples), timeout=120))
    metrics = {
        "pairing": "BLS12-381 pairing",
        "g1_msm": "EIP-2537 G1 MSM (128 records)",
        "blob_commit": "Deneb blob commitment (4096 values)",
        "blob_prove": "Deneb compute_blob_kzg_proof",
        "blob_verify": "Deneb verify_blob_kzg_proof",
        "bls_sign": "Beacon BLS sign",
        "bls_verify": "Beacon BLS verify",
        "bls_fast_aggregate_verify": "Beacon BLS fast aggregate verify (128 signers)",
        "cell_compute": "Fulu compute_cells_and_kzg_proofs (128 cells)",
        "cell_recover_64": "Fulu recover_cells_and_kzg_proofs (64 of 128 cells)",
        "cell_verify_64": "Fulu verify_cell_kzg_proof_batch (64 cells)",
    }
    print("\n| BLS operation | Median ms |")
    print("| --- | ---: |")
    for key, label in metrics.items():
        print(f"| {label} | {median_ms([row[key] for row in rows], samples):.3f} |")
    return {"msm_records": 128, "blob_field_elements": 4096, "aggregate_signers": 128,
            "fulu_recovery_cells": 64, "fulu_batch_cells": 64, "samples_ms": rows}


def main() -> None:
    parser = argparse.ArgumentParser(description="Benchmark native release Groth16, PLONK and KZG operations.")
    parser.add_argument("--iters", type=int, default=3, help="samples per measurement (default: 3)")
    parser.add_argument("--baseline", type=Path, help="compare medians to an earlier benchmark.json")
    args = parser.parse_args()
    if args.iters < 1:
        parser.error("--iters must be positive")
    baseline = json.loads(args.baseline.read_text(encoding="utf-8")) if args.baseline else None
    cli = ensure_native_cli()
    compiler = subprocess.check_output(["moon", "version"], cwd=ROOT, text=True).strip()
    environment = {
        "moon": compiler,
        "platform": platform.platform(),
        "processor": platform.processor(),
        "python": platform.python_version(),
        "target": "native release",
        "samples": args.iters,
    }
    print(json.dumps(environment))
    rows = []
    for name in [*(circuit for circuit, _ in CIRCUITS), "poseidon_merkle_d10"]:
        row = json.loads(run_cli(cli, "bench", "--circuit", name, "--iters", str(args.iters), timeout=1805))
        if row["circuit"] != name:
            raise ValueError(f"Unexpected benchmark circuit: {row['circuit']}")
        if name == "poseidon_merkle_d10" and not 2000 <= row["constraints"] <= 4000:
            raise ValueError("Expected the depth-10 circuit to have 2,000–4,000 constraints")
        rows.append(row)
        print(f"  [PASS] {name}, {row['constraints']} constraints")

    current = {"environment": environment, "circuits": rows}
    if baseline is not None:
        compare_runs(baseline, current)
    else:
        print("\n| Circuit | Constraints | Wires | Setup ms | Prove ms | Verify ms |")
        print("| --- | ---: | ---: | ---: | ---: | ---: |")
        for row in rows:
            setup, prove, verify = (median_ms(row[f"{op}_ms"], args.iters)
                                    for op in ("setup", "prove", "verify"))
            print(f"| {row['circuit']} | {row['constraints']} | {row['wires']} | "
                  f"{setup:.3f} | {prove:.3f} | {verify:.3f} |")

        print("\n| Circuit | Proofs | Sequential ms | Batch ms | Speedup |")
        print("| --- | ---: | ---: | ---: | ---: |")
        for row in rows:
            for size in ("4", "8", "16"):
                batch = row["batches"][size]
                sequential = median_ms(batch["sequential_ms"], args.iters)
                combined = median_ms(batch["batch_ms"], args.iters)
                print(f"| {row['circuit']} | {size} | {sequential:.3f} | {combined:.3f} | "
                      f"{sequential / combined:.2f}x |")

    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    current["zkey_proving"] = {
        "node": subprocess.check_output(["node", "--version"], text=True).strip(),
        "snarkjs": SNARKJS_VERSION,
        "circuits": benchmark_zkeys(cli, args.iters),
    }
    current["dual_proofs"] = benchmark_dual(cli, args.iters)
    current["bls12_381"] = benchmark_bls(cli, args.iters)
    raw_path = DEMO_OUT / "benchmark.json"
    raw_path.write_text(json.dumps(current, indent=2) + "\n",
                        encoding="utf-8")
    print(f"\nRaw samples written to {raw_path}")


if __name__ == "__main__":
    main()
