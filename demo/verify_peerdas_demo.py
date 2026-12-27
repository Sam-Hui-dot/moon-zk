"""Run the independent PeerDAS consumer against this checkout and the pinned Fulu setup."""

import argparse
import os
import json
import hashlib
import re
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

from verify_bls import trusted_setup
from verify_zk import DEMO_OUT, ROOT


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=("native", "wasm"), default="native")
    target = parser.parse_args().target
    sample = ROOT / "LICENSE"
    setup = trusted_setup()
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="peerdas-", dir=DEMO_OUT) as tmp:
        workspace = Path(tmp)
        consumer = workspace / "consumer"
        source = ROOT / "demo" / "peerdas_recovery_demo"
        consumer.mkdir()
        for path in [source / "moon.mod", source / "moon.pkg", *source.glob("*.mbt")]:
            shutil.copyfile(path, consumer / path.name)
        (workspace / "moon.work").write_text(
            'members = ["../../..", "consumer"]\n', encoding="utf-8"
        )
        # CI disables workspace discovery for ordinary root builds.
        env = dict(os.environ, MOON_WORK="")

        def moon(*args):
            return subprocess.run(["moon", *args], cwd=consumer, env=env, check=True,
                                  stdout=subprocess.PIPE, encoding="utf-8").stdout

        for name, mode, path in [
            ("ceremony", "--text", setup),
            ("sample_a", "--binary", sample),
            ("sample_b", "--binary", ROOT / "demo/fixtures/snarkjs_external/proof.json"),
        ]:
            moon("tool", "embed", mode, "--name", name, "-i", path, "-o", f"{name}.mbt")

        print(f"PeerDAS recovery demo ({target} release)", flush=True)
        start = time.perf_counter()
        log = moon("run", "--target", target, "--release", "--deny-warn", ".")
        print(log, end="")
        checks = ["65/128 authenticated under A -> 128 identical cells and proofs",
                  "only 63 cells -> InvalidInput", "duplicate index in 65 cells -> InvalidInput",
                  "one byte changed -> false before recovery", "A only -> false before recovery"]
        digest = hashlib.sha256(sample.read_bytes()).hexdigest()
        if any(check not in log for check in checks) or f"Recovered {sample.stat().st_size} bytes SHA-256 {digest}" not in log:
            raise ValueError("Missing PeerDAS check or payload digest mismatch")
        timing = re.search(r"Positive path ([0-9.]+) ms .*recovery ([0-9.]+) ms", log)
        result = dict(target=target, received=65, recovered=128, sha256=digest, size=sample.stat().st_size,
                      rejected=["63 cells", "duplicate index", "changed byte", "foreign commitment"],
                      positive_ms=float(timing[1]), recovery_ms=float(timing[2]))
        (DEMO_OUT / f"peerdas-{target}.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
        print(f"Build and run {time.perf_counter() - start:.2f} s")


if __name__ == "__main__":
    main()
