"""Check the local checkout using only Python's standard library and MoonBit."""

from concurrent.futures import ThreadPoolExecutor
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def run(label, command, *, test=False):
    started = time.perf_counter()
    result = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            env=dict(os.environ, PYTHONUTF8="1"), encoding="utf-8", errors="replace")
    if result.returncode or (test and not re.search(r"Total tests: 1, passed: 1, failed: 0", result.stdout)):
        print(result.stdout, flush=True)
        raise SystemExit(f"FAIL {label}")
    print(f"PASS {label} ({time.perf_counter() - started:.2f}s)", flush=True)
    return result.stdout


def main():
    started = time.perf_counter()
    # The consumer builds in its own temporary workspace, independently of
    # the root Wasm checks. Neither task writes the other one's build tree.
    print("Starting PeerDAS consumer (first run downloads the pinned setup)...", flush=True)
    with ThreadPoolExecutor(max_workers=1) as pool:
        consumer = pool.submit(run, "PeerDAS consumer",
                               [sys.executable, ROOT / "demo/verify_peerdas_demo.py"])
        run("core build", ["moon", "build", "--target", "wasm", "--deny-warn", "."])
        for label, source, pattern in [
            ("BN254 rejects tau = +/-1", "plonk_zkey_test.mbt", "*BN254 rejects tau*"),
            ("BLS12-381 pairing", "bls_wbtest.mbt", "*pairing is nondegenerate*"),
        ]:
            run(label, ["moon", "test", "--target", "wasm", "--deny-warn", source,
                        "--filter", pattern], test=True)
        output = consumer.result()
    passed = [line for line in output.splitlines() if line.startswith("PASS ")]
    for prefix in ["PASS 65/128", "PASS 1.", "PASS 2.", "PASS 3.", "PASS 4."]:
        if not any(line.startswith(prefix) for line in passed):
            raise SystemExit(f"FAIL missing PeerDAS result {prefix}")
    print("\n".join(passed))
    print(f"PASS core build, both curves and authenticated recovery (65 -> 128) in "
          f"{time.perf_counter() - started:.2f}s")


if __name__ == "__main__":
    main()
