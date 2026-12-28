"""Exercise both Node CLI backends with real files, fresh entropy and exclusive output."""
import json
import subprocess
import tempfile
from pathlib import Path

from verify_zk import DEMO_OUT, ROOT


def main():
    fixtures = ROOT / "demo/fixtures/studio"
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEMO_OUT) as tmp:
        for target in ("js", "wasm-gc"):
            build = ROOT / "_build" / target / "debug/build/cmd/main"
            command = ["node", build / "main.js"] if target == "js" else [
                "node", ROOT / "demo/run_wasm_gc.cjs", build / "main.wasm"]
            out = Path(tmp) / target
            prove = [*command, "prove-zkey", fixtures / "bn128-groth16.zkey", "--witness",
                     fixtures / "bn128.wtns", "--out-dir", out, "--check-roundtrip"]
            subprocess.run(prove, check=True, timeout=90)
            proof = out / "proof.json"
            public = out / "public.json"
            before = proof.read_bytes()
            verify = [*command, "verify", out / "verification_key.json", public, proof]
            subprocess.run(verify, check=True, timeout=90)
            if not subprocess.run(prove, capture_output=True, timeout=90).returncode or proof.read_bytes() != before:
                raise AssertionError(f"{target} overwrote a proof")
            paths = out / "batch.json"
            paths.write_text(json.dumps([str(fixtures / "bn128.wtns")] * 2))
            batch = [*command, "prove-zkey", fixtures / "bn128-groth16.zkey",
                     "--batch", paths, "--out-dir", out / "batch"]
            summary = json.loads(subprocess.check_output(batch, timeout=90))
            assert [r["verified"] for r in summary["results"]] == [True, True]
            assert (out / "batch/1/proof.json").read_bytes() != (out / "batch/2/proof.json").read_bytes()
            inputs = json.loads(public.read_text())
            inputs[0] = str(int(inputs[0]) ^ 1)
            public.write_text(json.dumps(inputs))
            if subprocess.run(verify, timeout=90).returncode != 1:
                raise AssertionError(f"{target} failed to reject changed input")


if __name__ == "__main__":
    main()
