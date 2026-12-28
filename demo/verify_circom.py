"""Compile original Apache-2.0 applications with the official Circom release."""
import hashlib
import json
import platform
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path

from application_circuits import poseidon_parameters, verify_pair
from verify_zk import (BLS_FR, DEMO_OUT, FR_MODULUS, ROOT, CeremonyCircuit,
                       ensure_native_cli, ensure_oracles, run_ceremony, run_cli)

VERSION = "2.2.3"
ASSETS = {
    "Windows": ("circom-windows-amd64.exe", "e43f132ee6f0aa79b705beceb59c2a7e6a54d7bdeab917ca34e9fc1951d185e1"),
    "Linux": ("circom-linux-amd64", "85342c7ff332d948df7c0c50ecf201e6129349aef550ce873f3c811b79fe53a3"),
}
SUITES = {"bn128": (FR_MODULUS, 13, ("member", "balance")), "bls12381": (BLS_FR, 11, ("spend",))}
OUT = DEMO_OUT / "z19"
SOURCE = ROOT / "demo/circom"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def compiler():
    OUT.mkdir(exist_ok=True, parents=True)
    name, digest = ASSETS[platform.system()]
    exe = OUT / name
    if not exe.exists():
        subprocess.run(["curl.exe" if platform.system() == "Windows" else "curl", "-fsSL", "--retry", "3",
                        "-o", exe, f"https://github.com/iden3/circom/releases/download/v{VERSION}/{name}"],
                       check=True, timeout=240)
    if sha(exe) != digest:
        raise ValueError(f"Circom SHA-256 mismatch for {exe}")
    if platform.system() == "Linux":
        exe.chmod(0o755)
    if subprocess.check_output([exe, "--version"], text=True).strip() != "circom compiler " + VERSION:
        raise ValueError("Unexpected Circom version")
    return exe


def inputs(name, prime, rc, mds):
    # Compute the statement independently of witness wire assignments.
    def hash2(tag, a, b):
        x = [tag, a, b]
        for r in range(65):
            y = [pow(v + rc[3*r+j], 5 if j == 0 or r < 4 or r >= 61 else 1, prime)
                 for j, v in enumerate(x)]
            x = [sum(a*b for a, b in zip(row, y)) % prime for row in mds]
        return x[0]

    if name == "balance":
        return dict(amount=2500, salt=17, minimum=2000), [hash2(3, 2500, 17), 2000]
    data = dict(secret=1234567, salt=789, scope=42)
    root = hash2(1, data["secret"], data["salt"])
    if name == "member":
        data.update(siblings=list(range(11, 89, 11)), right=[0, 1] * 4)
        for s, bit in zip(data["siblings"], data["right"]):
            root = hash2(0, s, root) if bit else hash2(0, root, s)
    return data, [root, hash2(2, data["secret"], data["scope"]), data["scope"]]


def compile_case(exe, folder, curve, name):
    prime = SUITES[curve][0]
    rc, mds = poseidon_parameters(prime)
    data, public = inputs(name, prime, rc, mds)
    folder.mkdir()
    for source in (name, "poseidon"):
        shutil.copyfile(SOURCE / f"{source}.circom", folder / f"{source}.circom")
    (folder / "parameters.circom").write_text(
        "pragma circom 2.2.3;\nfunction roundConstants() { return " + json.dumps(rc) + "; }\n")
    subprocess.run([exe, f"{name}.circom", "--prime", curve, "--O1", "--r1cs", "--wasm"],
                   cwd=folder, check=True, timeout=120)
    r1cs = folder / f"{name}.r1cs"
    witness = folder / "input.wtns"
    js = folder / f"{name}_js"
    (folder / "input.json").write_text(json.dumps(data))
    subprocess.run(["node", js / "generate_witness.js", js / f"{name}.wasm", folder / "input.json", witness],
                   check=True, timeout=120)
    if name in ("member", "balance"):
        if name == "member":
            data["right"][4] = 2
        else:
            data["minimum"] = data["amount"] + 1
        bad = folder / "invalid.wtns"
        (folder / "invalid.json").write_text(json.dumps(data))
        result = subprocess.run(["node", js / "generate_witness.js", js / f"{name}.wasm",
                                 folder / "invalid.json", bad], capture_output=True, timeout=120)
        assert result.returncode and b"Assert Failed" in result.stderr and not bad.exists(), result.stderr
    binary = r1cs.read_bytes()
    assert binary[:4] == b"r1cs"
    pos = 12
    for _ in range(struct.unpack_from("<I", binary, 8)[0]):
        section, size = struct.unpack_from("<IQ", binary, pos)
        pos += 12
        if section == 1:
            assert size == 64 and int.from_bytes(binary[pos+4:pos+36], "little") == prime
            wires, outputs, n_public, _, _, count = struct.unpack_from("<IIIIQI", binary, pos + 36)
            assert outputs + n_public == len(public) and (name != "member" or count >= 1000)
            return CeremonyCircuit(name, count, wires, list(map(str, public)), r1cs, witness)
        pos += size
    raise ValueError("Missing R1CS header")


def check_native_r1cs(cli, curve, case):
    # Exercise the library's own R1CS reader independently of snarkjs setup.
    directory = case.r1cs.parent
    out = directory / "direct"
    if curve == "bn128":
        setup = directory / "local"
        run_cli(cli, "setup-r1cs", case.r1cs, "--out-dir", setup)
        run_cli(cli, "prove-r1cs", case.r1cs, "--proving-key", setup / "proving_key.json",
                "--witness", case.witness, "--out-dir", out)
    else:
        run_cli(cli, "bls-groth16-prove", case.r1cs, "--witness", case.witness, "--out-dir", out,
                "--check-roundtrip")
    assert json.loads((out / "public.json").read_text()) == case.public
    print("  [PASS] native R1CS and witness", case.name, flush=True)


def main():
    if not __debug__:
        raise RuntimeError("Run the oracle with Python assertions enabled")
    exe, cli, cache = compiler(), ensure_native_cli(), ensure_oracles()
    rows = []
    with tempfile.TemporaryDirectory(dir=OUT) as temp:
        for curve, (_, power, names) in SUITES.items():
            folder = Path(temp) / curve
            folder.mkdir()
            cases = [compile_case(exe, folder / name, curve, name) for name in names]
            for case in cases:
                check_native_r1cs(cli, curve, case)
            run_ceremony(cache, folder, cases, curve, power)
            for case in cases:
                for protocol in ("groth16", "plonk"):
                    row = verify_pair(cli, cache, case, curve, protocol, folder / "prepared.ptau", keys=OUT)
                    row.update(public=case.public, native_r1cs=True, r1cs_sha256=sha(case.r1cs), reverse=True,
                               snarkjs_rejected=1 + len(case.public), native_rejected=1 + len(case.public),
                               witness_calculator_sha256=sha(case.r1cs.parent / f"{case.name}_js/witness_calculator.js"))
                    rows.append(row)
    result = dict(version=VERSION, asset=exe.name, sha256=sha(exe), cases=rows,
                  invalid_witness_rejected=["non-boolean direction", "insufficient balance"])
    (OUT / "circom.json").write_text(json.dumps(result, indent=2) + "\n")
    print("PASS Circom", VERSION, len(rows), "proof systems/circuits")


if __name__ == "__main__":
    main()
