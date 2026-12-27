"""Regenerate public Studio examples. No setup secrets or private user inputs."""
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

from verify_bls import trusted_setup
from verify_zk import (BLS_FR, DEMO_OUT, FR_MODULUS, ROOT, CeremonyCircuit,
                       ensure_native_cli, ensure_oracles, mul_fixture, run_ceremony)


def main():
    cli, cache = ensure_native_cli(), ensure_oracles()
    fixtures = ROOT / "demo/fixtures/studio"
    fixtures.mkdir(exist_ok=True)
    DEMO_OUT.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEMO_OUT) as scratch:
        base = Path(scratch)
        setup = trusted_setup()
        raw = setup.read_text(encoding="ascii").split()
        assert raw[:2] == ["4096", "65"] and len(raw) == 2 + 8192 + 65
        blob = "".join(f"{i:064x}" for i in range(1, 4097))
        payload = base / "blob.json"
        payload.write_text(json.dumps([["blob_to_kzg_commitment", blob],
                                       ["compute_cells_and_kzg_proofs", blob]]), encoding="utf-8")
        rows = subprocess.check_output([cli, "bls-vectors", payload, "--setup", setup], text=True)
        commitment, (_, proofs) = [json.loads(line)["result"] for line in rows.splitlines()]
        data = dict(g1=raw[4163:4227], tau64=raw[4162], commitment=commitment, proofs=proofs)
        (fixtures / "cells.json").write_text(json.dumps(data, indent=2) + "\n", encoding="ascii")
        for curve, prime in (("bn128", FR_MODULUS), ("bls12381", BLS_FR)):
            directory = base / curve
            directory.mkdir()
            fixture = mul_fixture(1)
            r1cs, witness = fixture.write(directory / fixture.name, prime)
            case = CeremonyCircuit(fixture.name, 1, 4, fixture.public, r1cs, witness)
            run_ceremony(cache, directory, [case], curve, 5)
            subprocess.run(["node", ROOT / "demo/verify_plonk.cjs", cache, "prove",
                            directory / "prepared.ptau", r1cs, witness, directory], check=True)
            shutil.copyfile(case.zkey, fixtures / f"{curve}-groth16.zkey")
            shutil.copyfile(directory / "snarkjs-plonk.zkey", fixtures / f"{curve}-plonk.zkey")
            shutil.copyfile(witness, fixtures / f"{curve}.wtns")


if __name__ == "__main__":
    main()
