"""Generate unnormalized BN254 Groth16 keys alongside the shared PLONK fixtures."""
import json
import tempfile
from pathlib import Path

from application_circuits import KEYS, verify_pair
from verify_zk import (DEMO_OUT, CeremonyCircuit, ensure_native_cli, ensure_oracles,
                       run_ceremony, run_cli)


def main():
    cli, cache = ensure_native_cli(), ensure_oracles()
    KEYS.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEMO_OUT) as scratch:
        base = Path(scratch)
        cases = []
        for name, size in [("poseidon_merkle", 989), ("eddsa_poseidon", 7602)]:
            out = base / name
            witness = out / "input.wtns"
            run_cli(cli, "prove", name, "--local-setup", "--out-dir", str(out),
                    "--out-witness", str(witness))
            summary = json.loads((out / "summary.json").read_text(encoding="utf-8"))
            assert summary["num_constraints"] == size
            cases.append(CeremonyCircuit(name + "_original", size, summary["num_wires"],
                                         summary["public_inputs"], out / "circuit.r1cs", witness))
        run_ceremony(cache, base, cases, "bn128", 13)
        rows = [verify_pair(cli, cache, case, "bn128", "groth16", base / "prepared.ptau")
                for case in cases]
        (KEYS / "original.json").write_text(json.dumps(rows, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
