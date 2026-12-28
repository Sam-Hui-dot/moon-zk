"""Five cold launches per target on the exact same profiled application keys."""
import argparse
import hashlib
import json
import platform
import statistics
import subprocess
import time
from pathlib import Path

from benchmark_circuits import measure
from verify_zk import DEMO_OUT, SNARKJS_VERSION, ensure_native_cli, ensure_oracles

OUT = DEMO_OUT / "z19"
KEYS = OUT / "fixtures"
BASE = "34bd66ae9c8bfc792d47ba86d4613f0a49cdd44d"
NAMES = ("eddsa_poseidon_original", "poseidon_merkle_d8", "bls_poseidon_merkle_d8")
TARGETS = ("before", "native", "snarkjs")
SCOPE = ("Five alternating fresh processes on identical files. Milliseconds. Total = in-memory load + prove "
         "+ verify. Wall includes startup, file I/O, self-check and exit. snarkjs load exports only the VK, "
         "prove includes further decoding. Profiling uses separate instrumented binaries.")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline-cli", type=Path, required=True)
    args = parser.parse_args()
    native = ensure_native_cli()
    ensure_oracles()
    baseline = args.baseline_cli.resolve()
    report = dict(baseline_commit=BASE, baseline_sha256=sha(baseline), native_sha256=sha(native),
                  machine=platform.platform(), processor=platform.processor(), iterations=5, scope=SCOPE, cases=[])
    for tool, flag in (("node", "-v"), ("moon", "version"), ("moonc", "-v")):
        report[tool] = subprocess.check_output([tool, flag], text=True).splitlines()[0]
    report["snarkjs"] = SNARKJS_VERSION
    profiles = {k: read(OUT / f"profile-{k}.json") for k in ("base", "z19")}
    for row in read(KEYS / "original.json") + read(KEYS / "manifest.json"):
        if row["name"] not in NAMES:
            continue
        for field in ("key", "witness"):
            path = KEYS / row[field]
            if path.parent != KEYS or sha(path) != row[field + "_sha256"]:
                raise ValueError("Fixture changed")
        mode = row["curve"] + "-" + row["protocol"]
        case = {k: row[k] for k in ("name", "curve", "protocol", "constraints", "domain",
                                    "key_sha256", "witness_sha256")}
        samples = case["samples"] = {t: [] for t in TARGETS}
        for i in range(5):
            order = ("before", "native") if i % 2 == 0 else ("native", "before")
            for target in (*order, "snarkjs"):
                t0 = time.perf_counter_ns()
                sample = measure(baseline if target == "before" else native,
                                 "snarkjs" if target == "snarkjs" else "native", mode,
                                 KEYS / row["key"], KEYS / row["witness"])
                wall = (time.perf_counter_ns() - t0) / 1e6
                if target != "snarkjs":
                    digest = sample.pop("sha256")
                    if case.setdefault("sha256", digest) != digest:
                        raise ValueError("Fixed proof changed")
                sample["total"] = sum(sample[k] for k in ("load", "prove", "verify"))
                sample["wall"] = wall
                samples[target].append(sample)
                print(row["key"], i+1, target, sample, flush=True)
        case["median_ms"] = {
            t: {k: statistics.median(s[k] for s in group) for k in group[0]} for t, group in samples.items()
        }
        for prof in profiles.values():
            if prof[row["key"]]["sha256"] != case["sha256"]:
                raise ValueError("Profile and benchmark used different proving material")
        report["cases"].append(case)
        print("PASS", row["key"], case["median_ms"], flush=True)
    if sha(native) != report["native_sha256"] or sha(baseline) != report["baseline_sha256"]:
        raise ValueError("Binary changed while measuring")
    (OUT / "benchmark.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
