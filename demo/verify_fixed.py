"""Collect six fixed-blinding regressions independently of the application key ceremony."""
import argparse
import json
import tempfile
from pathlib import Path

from benchmark_z19 import sha
from verify_zk import (BLS_FR, DEMO_OUT, FR_MODULUS, ensure_native_cli, ensure_oracles,
                       run_ceremony, verify_plonk_zkeys)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline-cli", type=Path, required=True)
    baseline = parser.parse_args().baseline_cli.resolve()
    cli, cache = ensure_native_cli(), ensure_oracles()
    out = DEMO_OUT / "z20"
    out.mkdir(parents=True, exist_ok=True)
    report = dict(native_sha256=sha(cli), baseline_sha256=sha(baseline), cases=[])
    with tempfile.TemporaryDirectory(dir=out) as temp:
        for curve, prime in (("bls12381", BLS_FR), ("bn128", FR_MODULUS)):
            folder = Path(temp) / curve
            folder.mkdir()
            run_ceremony(cache, folder, [], curve, 8)
            rows = verify_plonk_zkeys(cli, cache, folder / "cases", folder / "prepared.ptau", prime, baseline)
            report["cases"].extend({k: r[k] for k in ("name", "curve", "reverse", "fixed_sha256")} for r in rows)
    assert report["native_sha256"] == sha(cli) and report["baseline_sha256"] == sha(baseline)
    (out / "fixed.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
