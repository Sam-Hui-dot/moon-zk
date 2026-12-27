"""Rotate fresh processes over eight keys, two eight-proof batches and a dense blob."""

import argparse
import hashlib
import json
import math
import platform
import statistics
import subprocess
from pathlib import Path

from application_circuits import CASES, KEYS, verify_applications
from verify_bls import trusted_setup
from verify_zk import BLS_FR, DEMO_OUT, ROOT, SNARKJS_VERSION, ensure_native_cli, ensure_oracles


def fixtures(cli, cache, originals=False):
    manifest = KEYS / "manifest.json"
    if not manifest.exists():
        verify_applications(cli, cache)
    rows = json.loads(manifest.read_text(encoding="utf-8"))
    expected = [(curve, name, protocol) for curve, names in CASES.items()
                for name in names for protocol in ("groth16", "plonk")]
    if [(row["curve"], row["name"], row["protocol"]) for row in rows] != expected:
        raise ValueError("Application set changed. Regenerate with demo/verify_zk.py.")
    if not any("batch_sha256" in row for row in rows):
        rows = verify_applications(cli, cache)
    if originals:
        extra = json.loads((KEYS / "original.json").read_text(encoding="utf-8"))
        if [(r["name"], r["constraints"], r["protocol"], r["curve"]) for r in extra] != [
                ("poseidon_merkle_original", 989, "groth16", "bn128"),
                ("eddsa_poseidon_original", 7602, "groth16", "bn128")]:
            raise ValueError("Regenerate original circuits with demo/prepare_original.py")
        rows.extend(extra)
    for row in rows:
        for field in ("key", "witness"):
            path = KEYS / row[field]
            if path.parent != KEYS or hashlib.sha256(path.read_bytes()).hexdigest() != row[field + "_sha256"]:
                raise ValueError("Fixture mismatch. Regenerate with demo/verify_zk.py.")
    for curve in CASES:
        path = KEYS / f"{curve}-batch.json"
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if not any(row["curve"] == curve and row.get("batch_sha256") == digest for row in rows):
            raise ValueError("Batch mismatch. Regenerate with demo/verify_zk.py.")
        batch = json.loads(path.read_text(encoding="utf-8"))
        domains = [r["domain"] for r in rows if r["curve"] == curve and r["protocol"] == "plonk"]
        if ([1 << vk["power"] for vk, _, _ in batch] != [d for d in domains for _ in range(4)]
                or len({json.dumps(proof, sort_keys=True) for _, _, proof in batch}) != 8
                or any(vk["curve"] != curve or vk["X_2"] != batch[0][0]["X_2"] for vk, _, _ in batch)):
            raise ValueError("Expected four distinct proofs per application with one shared verifier point.")
    return rows


def measure(cli, target, mode, key, witness):
    if target == "native":
        command = [cli, "bench-application", mode, key, witness]
    else:
        runtime = ("snarkjs" if target == "snarkjs" else
                   ROOT / "_build" / target / "release/build/cmd/wasmbench/wasmbench.wasm")
        command = ["node", "--no-warnings", ROOT / "demo/benchmark_runner.cjs",
                   runtime, mode, key, witness]
    output = subprocess.check_output(command, cwd=ROOT, timeout=1800, encoding="utf-8")
    sample = json.loads(output)
    numeric = {"load", "prove", "verify"}
    if mode.endswith("-batch"):
        numeric = {"individual"} if target == "snarkjs" else {"individual", "batch"}
    elif mode == "blob":
        numeric.update(("commit", "compute", "auth", "recover"))
    if target != "snarkjs" and len(sample["sha256"]) != 64:
        raise ValueError("Missing proof digest")
    if not all(math.isfinite(sample[k]) and sample[k] > 0 for k in numeric):
        raise ValueError(f"Invalid sample {sample}")
    return sample


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--iters", type=int, default=3)
    parser.add_argument("--baseline-cli", type=Path, help="Also time an earlier native bench-application binary")
    parser.add_argument("--originals", action="store_true", help="Also time unnormalized Groth16 inputs from prepare_original.py")
    args = parser.parse_args()
    if args.iters < 3:
        parser.error("Use at least three samples")
    if args.originals:
        if subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT):
            parser.error("--originals requires a clean checkout for the recorded comparison")
        source = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    cli = ensure_native_cli()
    cache = ensure_oracles()
    subprocess.run(["moon", "build", "--target", "wasm,wasm-gc", "--release", "--deny-warn",
                    "cmd/wasmbench"], cwd=ROOT, check=True)
    cases = fixtures(cli, cache, args.originals)
    blob = KEYS / "blob.bin"
    blob.write_bytes(b"".join((int.from_bytes(hashlib.sha256(i.to_bytes(4, "big")).digest(), "big")
                               % BLS_FR).to_bytes(32, "big") for i in range(4096)))
    cases.append({"name": "blob", "protocol": "KZG"})
    batches = [dict(name=curve + "-batch", curve=curve, protocol="plonk", proofs=8)
               for curve in CASES]
    report = dict(machine=platform.platform(), processor=platform.processor(),
                  node=subprocess.check_output(["node", "-v"], text=True).strip(),
                  moon=subprocess.check_output(["moon", "version"], text=True).strip(),
                  moonc=subprocess.check_output(["moonc", "-v"], text=True).splitlines()[0],
                  snarkjs=SNARKJS_VERSION, iterations=args.iters, cases=cases, batches=batches)
    if args.originals:
        report["source_commit"] = source
    if args.baseline_cli:
        report["baseline_sha256"] = hashlib.sha256(args.baseline_cli.read_bytes()).hexdigest()
    report["native_sha256"] = hashlib.sha256(cli.read_bytes()).hexdigest()
    for row in batches + cases:
        native = {"native": cli}
        batch = row.get("proofs") == 8
        if args.baseline_cli:
            native["before"] = args.baseline_cli.resolve()
        targets = [*native, "wasm", "wasm-gc"]
        if batch:
            mode, key = row["name"], KEYS / (row["name"] + ".json")
            targets.append("snarkjs")
        elif row["name"] == "blob":
            mode, key, witness = "blob", trusted_setup(), blob
        else:
            mode = row["curve"] + "-" + row["protocol"]
            key, witness = KEYS / row["key"], KEYS / row["witness"]
            targets.append("snarkjs")
        samples = row["samples"] = {t: [] for t in targets}
        for i in range(args.iters):
            if batch:
                witness = "batch-first" if i % 2 else "single-first"
            offset = i % len(targets)
            for target in targets[offset:] + targets[:offset]:
                actual = "native" if target == "before" else target
                sample = measure(native.get(target, cli), actual, mode, key, witness)
                if target != "snarkjs":
                    digest = sample.pop("sha256")
                    if row.setdefault("sha256", digest) != digest:
                        raise ValueError("Inconsistent proof digest")
                if not batch and mode != "blob":
                    sample["total"] = sum(sample[k] for k in ("load", "prove", "verify"))
                samples[target].append(sample)
                print(row["name"], mode, i + 1, target, sample, flush=True)
        row["median_ms"] = {
            target: {k: statistics.median(x[k] for x in values) for k in values[0]}
            for target, values in samples.items()
        }
        if batch:
            row["speedup"] = {t: v["individual"] / v["batch"] for t, v in row["median_ms"].items()
                              if "batch" in v}
        elif "before" in samples:
            row["speedup"] = {k: row["median_ms"]["before"][k] / v
                              for k, v in row["median_ms"]["native"].items()}
        print("PASS", row["name"], mode, row["median_ms"], flush=True)
    if args.originals and (subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT) or
                           subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip() != source):
        raise ValueError("Checkout changed while timing")
    (DEMO_OUT / "benchmark-circuits.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
