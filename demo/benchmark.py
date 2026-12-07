import argparse
import json
import math
import platform
import statistics
import subprocess

from verify_zk import CIRCUITS, DEMO_OUT, ROOT, ensure_native_cli, run_cli


def median_ms(samples: list[float], expected: int) -> float:
    if len(samples) != expected or any(not math.isfinite(x) or x <= 0 for x in samples):
        raise ValueError(f"Invalid timing samples: {samples}")
    return statistics.median(samples)


def main() -> None:
    parser = argparse.ArgumentParser(description="Benchmark native release Groth16 operations.")
    parser.add_argument("--iters", type=int, default=3, help="samples per measurement (default: 3)")
    args = parser.parse_args()
    if args.iters < 1:
        parser.error("--iters must be positive")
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
    raw_path = DEMO_OUT / "benchmark.json"
    raw_path.write_text(json.dumps({"environment": environment, "circuits": rows}, indent=2) + "\n",
                        encoding="utf-8")
    print(f"\nRaw samples written to {raw_path}")


if __name__ == "__main__":
    main()
