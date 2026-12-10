import argparse
import json
import math
import platform
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

from verify_zk import (CIRCUITS, DEMO_OUT, ROOT, SNARKJS_VERSION, ensure_native_cli,
                       ensure_oracles, prepare_zkey_ceremony, run_cli)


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


def main() -> None:
    parser = argparse.ArgumentParser(description="Benchmark native release Groth16 operations.")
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
    raw_path = DEMO_OUT / "benchmark.json"
    raw_path.write_text(json.dumps(current, indent=2) + "\n",
                        encoding="utf-8")
    print(f"\nRaw samples written to {raw_path}")


if __name__ == "__main__":
    main()
