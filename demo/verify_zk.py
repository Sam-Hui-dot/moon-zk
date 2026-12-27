import argparse
import hashlib
import json
import re
import platform
import shutil
import struct
import subprocess
import tempfile
import time
from dataclasses import dataclass, replace
from pathlib import Path
from statistics import median

ROOT = Path(__file__).resolve().parent.parent
DEMO_OUT = ROOT / "demo" / "out"
EXTERNAL_OUT = DEMO_OUT / "snarkjs_external"
SNARKJS_CACHE = ROOT / "demo" / ".snarkjs-cache"
SNARKJS_VERSION = "0.7.4"
ORACLE_PACKAGES = {
    "snarkjs": SNARKJS_VERSION, "solc": "0.8.30", "@ethereumjs/vm": "8.1.1", "ethers": "6.15.0",
}
FP_MODULUS = 21888242871839275222246405745257275088696311157297823662689037894645226208583
BLS_FR = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001
FR_MODULUS = 21888242871839275222246405745257275088548364400416034343698204186575808495617
# The demo registry pins this depth-4 Poseidon root before the prover runs.
# Its sample path is leaf 1234567, siblings [11, 22, 33, 44], and directions [1, 0, 1, 0].
APPROVED_ROOT = "5158528250984222547200392901730576393069962824377276537068022388424392857890"
PUBLIC_ARTIFACTS = {
    "verification_key.json", "proof.json", "public.json", "summary.json",
    "r1cs.svg", "pairing.svg", "Groth16Verifier.sol", "calldata.txt", "circuit.r1cs",
}

CIRCUITS = [
    ("cubic", ["--x", "3"]),
    ("factor", ["--a", "17", "--b", "23"]),
    ("mimc7", ["--preimage", "12345", "--key", "67890"]),
    ("merkle_mimc", ["--leaf", "111"]),
    ("range8", ["--val", "173", "--salt", "9999"]),
    ("poseidon_merkle", ["--leaf", "1234567"]),
    ("poseidon_commit", ["--val", "2500"]),
]


def native_bin() -> Path:
    base = ROOT / "_build" / "native" / "release" / "build" / "cmd" / "main"
    exe = base / "main.exe"
    return exe if exe.exists() or not (base / "main").exists() else base / "main"


def ensure_native_cli() -> Path:
    subprocess.run(
        ["moon", "build", "--target", "native", "--release", "--deny-warn", "cmd/main"],
        cwd=ROOT,
        check=True,
    )
    bin_path = native_bin()
    if not bin_path.exists():
        raise FileNotFoundError(f"Native CLI binary not found: {bin_path}")
    return bin_path


def ensure_oracles() -> Path:
    def installed(name: str, version: str) -> bool:
        pkg = SNARKJS_CACHE / "node_modules" / name / "package.json"
        return pkg.exists() and json.loads(pkg.read_text(encoding="utf-8"))["version"] == version

    if not all(installed(name, version) for name, version in ORACLE_PACKAGES.items()):
        SNARKJS_CACHE.mkdir(parents=True, exist_ok=True)
        npm_cmd = "npm.cmd" if platform.system() == "Windows" else "npm"
        subprocess.run(
            [npm_cmd, "install", "--no-save", "--no-audit", "--no-fund",
             *(f"{name}@{version}" for name, version in ORACLE_PACKAGES.items())],
            cwd=SNARKJS_CACHE,
            check=True,
        )
    assert all(installed(name, version) for name, version in ORACLE_PACKAGES.items())
    return SNARKJS_CACHE


def verify_eip197_vectors(cli: Path) -> list[dict]:
    print("=== Ethereum EIP-197 Pairing Vectors ===")
    # Official BN254 G1 = (1, 2), -G1 = (1, p-2), G2 generator
    g1_hex = (
        "0000000000000000000000000000000000000000000000000000000000000001"
        "0000000000000000000000000000000000000000000000000000000000000002"
    )
    neg_g1_hex = (
        "0000000000000000000000000000000000000000000000000000000000000001"
        "30644e72e131a029b85045b68181585d97816a916871ca8d3c208c16d87cfd45"
    )
    # EIP-197 G2 wire order: x_im || x_re || y_im || y_re
    g2_hex = (
        "198e9393920d483a7260bfb731fb5d25f1aa493335a9e71297e485b7aef312c2"
        "1800deef121f1e76426a00665e5c4479674322d4f75edadd46debd5cd992f6ed"
        "090689d0585ff075ec9e99ad690c3395bc4b313370b38ef355acdadcd122975b"
        "12c85ea5db8c6deb4aab71808dcb408fe3d1e7690c43d37b4ce6cc0166fa7daa"
    )
    # On twist curve y^2 = x^3 + 3/(9+u) but NOT in prime-order subgroup G2
    # x = (1, 0), y = (18278151005453108793778860132295291098363647455926340152056652516292830556603, 5912654199736721486680175016176231956195085055698687135131307249486702594212)
    bad_subgroup_g2 = (
        f"{0:064x}"
        f"{1:064x}"
        f"{5912654199736721486680175016176231956195085055698687135131307249486702594212:064x}"
        f"{18278151005453108793778860132295291098363647455926340152056652516292830556603:064x}"
    )
    off_curve_g1 = (
        "0000000000000000000000000000000000000000000000000000000000000001"
        "0000000000000000000000000000000000000000000000000000000000000003"
    )
    non_canonical_g1 = (
        "30644e72e131a029b85045b68181585d97816a916871ca8d3c208c16d87cfd47"
        "0000000000000000000000000000000000000000000000000000000000000002"
    )

    vectors = [
        ("empty_input", "empty", 0, "VALID"),
        ("valid_pair_cancels", g1_hex + g2_hex + neg_g1_hex + g2_hex, 0, "VALID"),
        ("invalid_non_identity", g1_hex + g2_hex, 1, "INVALID"),
        ("reject_off_curve_g1", off_curve_g1 + g2_hex, 2, "InvalidCurvePoint"),
        ("reject_non_canonical_fp", non_canonical_g1 + g2_hex, 2, "InvalidFieldElement"),
        ("reject_non_subgroup_g2", g1_hex + bad_subgroup_g2, 2, "InvalidSubgroup"),
        ("reject_bad_length", "deadbeef", 2, "InvalidInput"),
    ]
    results = []
    for name, payload, expected_rc, expected_substr in vectors:
        proc = subprocess.run(
            [str(cli), "eip197", payload],
            capture_output=True,
            text=True,
        )
        out = (proc.stdout + proc.stderr).strip()
        if proc.returncode != expected_rc or expected_substr not in out:
            raise AssertionError(
                f"EIP-197 vector {name} failed: rc={proc.returncode} (expected {expected_rc}), out={out!r}"
            )
        print(f"  [PASS] {name}: rc={proc.returncode}, out={out}")
        results.append({"name": name, "rc": proc.returncode, "status": "PASS"})
    return results


def verify_snarkjs_direction_a(cli: Path, cache: Path, scratch: Path) -> list[dict]:
    print("=== Built-in circuits: moon-zk prove -> snarkjs.groth16.verify ===")
    node_script = r"""
const fs = require('fs');
const snarkjs = require('snarkjs');
(async () => {
  const dir = process.argv[1];
  const vk = JSON.parse(fs.readFileSync(dir + '/verification_key.json', 'utf8'));
  const pub = JSON.parse(fs.readFileSync(dir + '/public.json', 'utf8'));
  const proof = JSON.parse(fs.readFileSync(dir + '/proof.json', 'utf8'));
  const ok = await snarkjs.groth16.verify(vk, pub, proof);
  if (!ok) {
    console.error('snarkjs.groth16.verify returned FALSE for valid moon-zk proof in ' + dir);
    process.exit(1);
  }
  // Tamper public[0]
  const badPub = pub.slice();
  badPub[0] = (BigInt(badPub[0]) + 1n).toString();
  const okBadPub = await snarkjs.groth16.verify(vk, badPub, proof);
  if (okBadPub) {
    console.error('snarkjs accepted tampered public input in ' + dir);
    process.exit(1);
  }
  // Tamper pi_a (negate y mod p)
  const p = 21888242871839275222246405745257275088696311157297823662689037894645226208583n;
  const badProof = JSON.parse(JSON.stringify(proof));
  badProof.pi_a[1] = ((p - BigInt(badProof.pi_a[1])) % p).toString();
  const okBadProof = await snarkjs.groth16.verify(vk, pub, badProof);
  if (okBadProof) {
    console.error('snarkjs accepted tampered pi_a in ' + dir);
    process.exit(1);
  }
  if (process.argv[2]) {
    if (!await snarkjs.wtns.check(dir + '/circuit.r1cs', process.argv[2], console)) {
      throw new Error('snarkjs rejected the explicit .wtns export');
    }
  }
  console.log('SNARKJS_VERIFY_OK');
  process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
"""
    results = []
    for name, extra_args in CIRCUITS:
        out_dir = scratch / name
        witness_file = scratch / "cubic-private.wtns"
        witness_args = ["--out-witness", str(witness_file)] if name == "cubic" else []
        t0 = time.perf_counter()
        run_cli(cli, "prove", name, "--local-setup", "--out-dir", str(out_dir), *extra_args, *witness_args)
        prove_ms = (time.perf_counter() - t0) * 1000.0
        proc = subprocess.run(
            ["node", "-e", node_script, str(out_dir), *([str(witness_file)] if witness_args else [])],
            cwd=cache,
            check=True,
            capture_output=True,
            text=True,
        )
        assert "SNARKJS_VERIFY_OK" in proc.stdout, proc.stdout + proc.stderr
        assert (out_dir / "Groth16Verifier.sol").read_text(encoding="utf-8").find("contract Groth16Verifier") >= 0
        assert len(json.loads((out_dir / "calldata.txt").read_text(encoding="utf-8"))) == 4
        assert (out_dir / "circuit.r1cs").read_bytes()[:4] == b"r1cs"
        assert {p.name for p in out_dir.iterdir()} == PUBLIC_ARTIFACTS
        if witness_args:
            assert witness_file.read_bytes()[:4] == b"wtns"
            print("  [PASS] public-only directory; snarkjs.wtns.check accepts explicit separate .wtns export")
        summary = json.loads((out_dir / "summary.json").read_text(encoding="utf-8"))
        print(
            f"  [PASS] {name}: constraints={summary['num_constraints']}, "
            f"wires={summary['num_wires']}, snarkjs=TRUE, tamper=FALSE ({prove_ms:.1f} ms)"
        )
        results.append(
            {
                "circuit": name,
                "constraints": summary["num_constraints"],
                "wires": summary["num_wires"],
                "prove_ms": round(prove_ms, 1),
                "snarkjs_valid": True,
                "tamper_rejected": True,
            }
        )
    return results


def run_cli(cli: Path, *args: str, expected: int = 0, timeout: int = 300) -> str:
    proc = subprocess.run([str(cli), *args], capture_output=True, text=True,
                          encoding="utf-8", timeout=timeout)
    if proc.returncode != expected:
        raise AssertionError(f"CLI {args[0]} returned {proc.returncode}, expected {expected}: {proc.stdout}{proc.stderr}")
    return proc.stdout.strip()


LinearCombination = list[tuple[int, int]]
Constraint = tuple[LinearCombination, LinearCombination, LinearCombination]


@dataclass(frozen=True)
class Iden3Fixture:
    name: str
    public_outputs: int
    public_inputs: int
    private_inputs: int
    witness: list[int]
    constraints: list[Constraint]

    @property
    def public(self) -> list[str]:
        count = self.public_outputs + self.public_inputs
        return [str(value) for value in self.witness[1:1 + count]]

    def write(self, directory: Path, prime: int = FR_MODULUS) -> tuple[Path, Path]:
        """Encode external iden3 binaries without invoking moon-zk."""
        directory.mkdir()
        num_wires = len(self.witness)
        field_header = struct.pack("<I", 32) + prime.to_bytes(32, "little")

        def binary(magic: bytes, version: int, *sections: bytes) -> bytes:
            return magic + struct.pack("<II", version, len(sections)) + b"".join(
                struct.pack("<IQ", kind, len(data)) + data for kind, data in enumerate(sections, 1)
            )

        def encode_lc(terms: LinearCombination) -> bytes:
            return struct.pack("<I", len(terms)) + b"".join(
                struct.pack("<I", wire) + (coefficient % prime).to_bytes(32, "little")
                for wire, coefficient in terms
            )

        header = field_header + struct.pack(
            "<IIIIQI", num_wires, self.public_outputs, self.public_inputs,
            self.private_inputs, num_wires, len(self.constraints),
        )
        r1cs_file = directory / f"{self.name}.r1cs"
        r1cs_file.write_bytes(binary(
            b"r1cs", 1, header,
            b"".join(encode_lc(lc) for row in self.constraints for lc in row),
            b"".join(struct.pack("<Q", i) for i in range(num_wires)),
        ))
        wtns_file = directory / f"{self.name}.wtns"
        wtns_file.write_bytes(binary(
            b"wtns", 2, field_header + struct.pack("<I", num_wires),
            b"".join(value.to_bytes(32, "little") for value in self.witness),
        ))
        return r1cs_file, wtns_file


def mul_fixture(n_public: int, rhs: int = 91) -> Iden3Fixture:
    public = [rhs, 7][:n_public]
    private = [7, 13] if n_public < 2 else [13]
    witness = [1, *public, *private]
    constraint = ([(1 + min(n_public, 1), 1)], [(len(witness) - 1, 1)],
                  [(1, 1)] if n_public else [(0, rhs)])
    return Iden3Fixture(f"mul-public-{n_public}", min(1, n_public), max(0, n_public - 1),
                        len(private), witness, [constraint])


def multiplication_chain_fixture(rounds: int = 96, prime: int = FR_MODULUS) -> Iden3Fixture:
    # Public result, multiplier and offset, followed by a private seed.
    witness = [1, 0, 13, 17, 7]
    constraints = []
    current = 4
    for step in range(1, rounds + 1):
        value = witness[current] * (witness[current] + witness[2] + step * witness[3])
        output = 1 if step == rounds else len(witness)
        constraints.append(([(current, 1)], [(current, 1), (2, 1), (3, step)], [(output, 1)]))
        if output == 1:
            witness[1] = value % prime
        else:
            witness.append(value % prime)
        current = output
    return Iden3Fixture(f"mul-chain-{rounds}", 1, 2, 1, witness, constraints)


def range_fixture() -> Iden3Fixture:
    # The public product and sum bind two private 64-bit integers to the public salt.
    left = 0xC0123456789ABCDE
    right = 0xFEDCBA9876543210
    salt = 301
    witness = [1, (left + salt) * right, salt, left + right, left, right]
    constraints = []
    for wire, value in ((4, left), (5, right)):
        terms = []
        for bit in range(64):
            index = len(witness)
            witness.append((value >> bit) & 1)
            constraints.append(([(index, 1)], [(index, 1), (0, -1)], []))
            terms.append((index, 1 << bit))
        constraints.append((terms, [(0, 1)], [(wire, 1)]))
    constraints.extend([
        ([(4, 1), (5, 1)], [(0, 1)], [(3, 1)]),
        ([(4, 1), (2, 1)], [(5, 1)], [(1, 1)]),
    ])
    return Iden3Fixture("range-2x64", 1, 2, 2, witness, constraints)


def verify_external_r1cs(cli: Path, cache: Path, scratch: Path) -> list[tuple[Iden3Fixture, Path]]:
    print("=== External iden3 circuits: snarkjs r1cs.info/wtns.check -> moon-zk setup/prove -> independent verification ===")
    check_fixture = r"""
const assert = require('node:assert/strict');
const snarkjs = require('snarkjs');
(async () => {
  const [r1cs, wtns, dimensions] = process.argv.slice(1);
  const info = await snarkjs.r1cs.info(r1cs);
  assert.deepEqual(
    [info.nConstraints, info.nVars, info.nOutputs, info.nPubInputs, info.nPrvInputs],
    JSON.parse(dimensions),
  );
  assert.equal(await snarkjs.wtns.check(r1cs, wtns, console), true);
  console.log('  [PASS] snarkjs.r1cs.info + snarkjs.wtns.check');
  process.exit(0);
})().catch(e => { console.error(e); process.exit(1); });
"""
    check_proof = r"""
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const snarkjs = require('snarkjs');
const ff = require('ffjavascript');
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
(async () => {
  const [key, out, repeat, expectedPub, badProof, ...badPublic] = process.argv.slice(1);
  const vk = read(key);
  const pub = read(path.join(out, 'public.json'));
  const proof = read(path.join(out, 'proof.json'));
  assert.deepEqual(pub, JSON.parse(expectedPub));
  let verify = candidate => snarkjs.groth16.verify(vk, pub, candidate);
  if (!pub.length) {
    // snarkjs@0.7.4 calls multiExpAffine with an empty scalar buffer.
    await assert.rejects(() => verify(proof), /Scalar size does not match/);
    const curve = await ff.getCurveFromName('bn128', true);
    const g1 = value => curve.G1.fromObject(ff.utils.unstringifyBigInts(value));
    const g2 = value => curve.G2.fromObject(ff.utils.unstringifyBigInts(value));
    verify = candidate => curve.pairingEq(
      curve.G1.neg(g1(candidate.pi_a)), g2(candidate.pi_b),
      g1(vk.IC[0]), g2(vk.vk_gamma_2),
      g1(candidate.pi_c), g2(vk.vk_delta_2),
      g1(vk.vk_alpha_1), g2(vk.vk_beta_2),
    );
    console.log('  [PASS] reproduced snarkjs zero-public empty-MSM error; using independent ffjavascript pairing');
  }
  assert.equal(await verify(proof), true);
  const repeatedProof = read(path.join(repeat, 'proof.json'));
  assert.notDeepEqual(repeatedProof, proof);
  assert.deepEqual(read(path.join(repeat, 'public.json')), pub);
  assert.equal(await verify(repeatedProof), true);
  for (const file of badPublic) {
    assert.equal(await snarkjs.groth16.verify(vk, read(file), proof), false);
  }
  assert.equal(await verify(read(badProof)), false);
  console.log('  [PASS] external proof and independently reblinded proof verified, tampering rejected');
  process.exit(0);
})().catch(e => { console.error(e); process.exit(1); });
"""
    evm_inputs = []
    for fixture in (mul_fixture(2), mul_fixture(0), multiplication_chain_fixture(), range_fixture()):
        dimensions = [len(fixture.constraints), len(fixture.witness), fixture.public_outputs,
                      fixture.public_inputs, fixture.private_inputs]
        print(f"  {fixture.name}: {dimensions[0]} constraints, {dimensions[1]} wires, "
              f"{len(fixture.public)} public signals")
        r1cs, wtns = fixture.write(scratch / fixture.name)
        subprocess.run(["node", "-e", check_fixture, str(r1cs), str(wtns), json.dumps(dimensions)],
                       cwd=cache, check=True, timeout=120)
        keys, out, repeat = (r1cs.parent / name for name in ("keys", fixture.name, "repeat"))
        run_cli(cli, "setup-r1cs", str(r1cs), "--out-dir", str(keys))
        assert {p.name for p in keys.iterdir()} == {"proving_key.json", "verification_key.json"}
        pk, vk = keys / "proving_key.json", keys / "verification_key.json"
        for target in (out, repeat):
            run_cli(cli, "prove-r1cs", str(r1cs), "--proving-key", str(pk),
                    "--witness", str(wtns), "--out-dir", str(target))
            assert {p.name for p in target.iterdir()} == {
                "proof.json", "public.json", "Groth16Verifier.sol", "calldata.txt",
            }
            assert run_cli(cli, "verify", str(vk), str(target / "public.json"),
                           str(target / "proof.json")) == "VERIFIED"

        bad_public = []
        for i, signal in enumerate(fixture.public):
            changed = fixture.public
            changed[i] = str((int(signal) + 1) % FR_MODULUS)
            path = r1cs.parent / f"bad-public-{i}.json"
            path.write_text(json.dumps(changed), encoding="utf-8")
            assert run_cli(cli, "verify", str(vk), str(path), str(out / "proof.json"),
                           expected=1) == "REJECTED"
            bad_public.append(str(path))
        bad_proof = r1cs.parent / "bad-proof.json"
        proof = json.loads((out / "proof.json").read_text(encoding="utf-8"))
        proof["pi_a"][1] = str(-int(proof["pi_a"][1]) % FP_MODULUS)
        bad_proof.write_text(json.dumps(proof), encoding="utf-8")
        assert run_cli(cli, "verify", str(vk), str(out / "public.json"), str(bad_proof),
                       expected=1) == "REJECTED"
        print("  [PASS] native verification accepted both proofs and rejected tampering")
        subprocess.run(["node", "-e", check_proof, str(vk), str(out), str(repeat),
                        json.dumps(fixture.public), str(bad_proof), *bad_public],
                       cwd=cache, check=True, timeout=120)
        evm_inputs.append((fixture, out))

        if fixture.name == "mul-public-0":
            alternative, _ = mul_fixture(0, rhs=92).write(scratch / "alternative")
            error_out = scratch / "rejected"
            msg = run_cli(cli, "prove-r1cs", str(alternative), "--proving-key", str(pk),
                          "--witness", str(wtns), "--out-dir", str(error_out), expected=2)
            assert "for this exact .r1cs file" in msg and not error_out.exists(), msg
            invalid = scratch / "unsatisfied.wtns"
            invalid.write_bytes(wtns.read_bytes()[:-32] + (14).to_bytes(32, "little"))
            msg = run_cli(cli, "prove-r1cs", str(r1cs), "--proving-key", str(pk),
                          "--witness", str(invalid), "--out-dir", str(error_out), expected=2)
            assert msg == "UnsatisfiedConstraint: private witness does not satisfy the circuit", msg
            assert not error_out.exists()
            print("  [PASS] same-shape different circuit and unsatisfied witness rejected before public output")
    return evm_inputs


def verify_independent_membership(cli: Path, cache: Path, scratch: Path) -> None:
    print("=== Independent verifier: depth-4 Poseidon membership ===")
    setup = scratch / "setup"
    alternate_setup = scratch / "alternate-setup"
    prover = scratch / "prover"
    verifier = scratch / "verifier"
    prover.mkdir()
    verifier.mkdir()

    for key_dir in (setup, alternate_setup):
        run_cli(cli, "setup", "poseidon_merkle", "--out-dir", str(key_dir))
        assert {p.name for p in key_dir.iterdir()} == {"proving_key.json", "verification_key.json"}
    shutil.copyfile(setup / "proving_key.json", prover / "proving_key.json")
    shutil.copyfile(setup / "verification_key.json", verifier / "verification_key.json")
    shutil.copyfile(alternate_setup / "verification_key.json", verifier / "wrong_key.json")
    (verifier / "approved_root.json").write_text(json.dumps(APPROVED_ROOT), encoding="utf-8")
    assert (verifier / "verification_key.json").read_bytes() != (verifier / "wrong_key.json").read_bytes()
    print("  [PASS] Setup persisted PK/VK only; verifier pinned its own VK and demo registry root before proving")

    inputs = {"leaf": "1234567", "s0": "11", "s1": "22", "s2": "33", "s3": "44",
              "dir0": "1", "dir1": "0", "dir2": "1", "dir3": "0"}
    for name, leaf in (("member", "1234567"), ("repeat", "1234567"), ("foreign", "1234568")):
        witness_inputs = prover / f"{name}.json"
        witness_inputs.write_text(json.dumps({**inputs, "leaf": leaf}), encoding="utf-8")
        out = prover / name
        run_cli(cli, "prove", "poseidon_merkle", "--proving-key", str(prover / "proving_key.json"),
                "--inputs", str(witness_inputs), "--out-dir", str(out))
        assert {p.name for p in out.iterdir()} == PUBLIC_ARTIFACTS
        inbox = verifier / name
        inbox.mkdir()
        for filename in ("proof.json", "public.json"):
            shutil.copyfile(out / filename, inbox / filename)
    assert (verifier / "member" / "public.json").read_bytes() == (verifier / "repeat" / "public.json").read_bytes()
    assert (verifier / "member" / "proof.json").read_bytes() != (verifier / "repeat" / "proof.json").read_bytes()
    print("  [PASS] Prover loaded the persisted PK; same witness yielded distinct proofs")

    for key, inbox, expected, message in (
        ("verification_key.json", "member", 0, "VERIFIED"),
        ("verification_key.json", "repeat", 0, "VERIFIED"),
        ("verification_key.json", "foreign", 1, "REJECTED: unapproved Merkle root"),
        ("wrong_key.json", "member", 1, "REJECTED"),
    ):
        output = run_cli(cli, "verify", str(verifier / key), str(verifier / inbox / "public.json"),
                         str(verifier / inbox / "proof.json"), "--expected-root", APPROVED_ROOT, expected=expected)
        assert output == message, output
        print(f"  [PASS] moon-zk verify ({key}, {inbox}): {output}")

    node_script = r"""
const fs = require('node:fs');
const path = require('node:path');
const snarkjs = require('snarkjs');
const dir = process.argv[1];
const read = file => JSON.parse(fs.readFileSync(path.join(dir, file), 'utf8'));
const approved = read('approved_root.json');
const vk = read('verification_key.json');
const wrongVk = read('wrong_key.json');
const load = name => [read(name + '/public.json'), read(name + '/proof.json')];
const check = async (key, [signals, proof]) => {
  if (signals.length !== 1 || signals[0] !== approved) return 'REJECTED_ROOT';
  return await snarkjs.groth16.verify(key, signals, proof) ? 'VERIFIED' : 'REJECTED_KEY';
};
(async () => {
  const member = load('member');
  const repeat = load('repeat');
  const foreign = load('foreign');
  // A valid proof about another root must still fail the verifier's policy.
  if (!await snarkjs.groth16.verify(vk, ...foreign)) throw new Error('foreign proof invalid');
  const cases = [
    ['approved member', vk, member, 'VERIFIED'],
    ['reblinded member', vk, repeat, 'VERIFIED'],
    ['valid proof for foreign root', vk, foreign, 'REJECTED_ROOT'],
    ['trusted root with wrong verification key', wrongVk, member, 'REJECTED_KEY'],
  ];
  for (const [label, key, bundle, expected] of cases) {
    const result = await check(key, bundle);
    if (result !== expected) throw new Error(label + ': ' + result);
    console.log('  [PASS] snarkjs@0.7.4 ' + label + ': ' + result);
  }
  process.exit(0);
})().catch(err => { console.error(err); process.exit(1); });
"""
    subprocess.run(["node", "-e", node_script, str(verifier)], cwd=cache, check=True)


def verify_snarkjs_direction_b(cli: Path, cache: Path, scratch: Path) -> dict:
    print("=== Official snarkjs full Groth16 -> moon-zk verify ===")
    EXTERNAL_OUT.mkdir(parents=True, exist_ok=True)
    r1cs, wtns = mul_fixture(1).write(scratch / "snarkjs-setup")
    # and run the full official snarkjs pipeline: powersOfTau -> phase2 -> zKey -> prove -> exportVK
    gen_script = r"""
const fs = require('fs');
const path = require('path');
const snarkjs = require('snarkjs');
const ffjavascript = require('ffjavascript');

(async () => {
  const [outDir, r1csFile, wtnsFile] = process.argv.slice(1);
  const tmpDir = path.dirname(r1csFile);
  const ptau0 = path.join(tmpDir, 'pot4_0.ptau');
  const ptau1 = path.join(tmpDir, 'pot4_final.ptau');
  const zkeyFile = path.join(tmpDir, 'mul.zkey');

  const curve = await ffjavascript.getCurveFromName('bn128');
  await snarkjs.powersOfTau.newAccumulator(curve, 4, ptau0);
  await snarkjs.powersOfTau.preparePhase2(ptau0, ptau1);
  await snarkjs.zKey.newZKey(r1csFile, ptau1, zkeyFile);
  const vk = await snarkjs.zKey.exportVerificationKey(zkeyFile);
  const { proof, publicSignals } = await snarkjs.groth16.prove(zkeyFile, wtnsFile);
  const selfOk = await snarkjs.groth16.verify(vk, publicSignals, proof);
  if (!selfOk) throw new Error('snarkjs self-verify failed!');

  fs.writeFileSync(path.join(outDir, 'verification_key.json'), JSON.stringify(vk, null, 2));
  fs.writeFileSync(path.join(outDir, 'proof.json'), JSON.stringify(proof, null, 2));
  fs.writeFileSync(path.join(outDir, 'public.json'), JSON.stringify(publicSignals, null, 2));
  console.log('SNARKJS_GENERATED_OK', JSON.stringify(publicSignals));
  process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
"""
    proc = subprocess.run(
        ["node", "-e", gen_script, str(EXTERNAL_OUT), str(r1cs), str(wtns)],
        cwd=cache,
        check=True,
        capture_output=True,
        text=True,
    )
    assert "SNARKJS_GENERATED_OK" in proc.stdout, proc.stdout + proc.stderr

    vk_p = EXTERNAL_OUT / "verification_key.json"
    pub_p = EXTERNAL_OUT / "public.json"
    proof_p = EXTERNAL_OUT / "proof.json"

    # 1. Valid snarkjs proof -> moon-zk verify must PASS (exit 0)
    t0 = time.perf_counter()
    v_proc = subprocess.run(
        [str(cli), "verify", str(vk_p), str(pub_p), str(proof_p)],
        capture_output=True,
        text=True,
    )
    verify_ms = (time.perf_counter() - t0) * 1000.0
    if v_proc.returncode != 0 or "VERIFIED" not in v_proc.stdout:
        raise AssertionError(f"moon-zk rejected valid snarkjs proof: {v_proc.stdout} {v_proc.stderr}")

    # 2. Tampered public.json -> moon-zk verify must REJECT (exit 1)
    bad_pub_p = DEMO_OUT / "bad_snarkjs_public.json"
    bad_pub_p.write_text('["92"]', encoding="utf-8")
    bad_proc = subprocess.run(
        [str(cli), "verify", str(vk_p), str(bad_pub_p), str(proof_p)],
        capture_output=True,
        text=True,
    )
    if bad_proc.returncode == 0 or "REJECTED" not in bad_proc.stdout:
        raise AssertionError(f"moon-zk accepted tampered snarkjs public input: {bad_proc.stdout}")

    print(f"  [PASS] official snarkjs Groth16 (7*13=91) -> moon-zk verify = VERIFIED ({verify_ms:.1f} ms), tampered = REJECTED")
    return {"valid_verified": True, "tamper_rejected": True, "verify_ms": round(verify_ms, 1)}


@dataclass(frozen=True)
class CeremonyCircuit:
    name: str
    constraints: int
    wires: int
    public: list[str]
    r1cs: Path
    witness: Path

    @property
    def zkey(self) -> Path:
        return self.r1cs.parent / "final.zkey"


def run_node(cache: Path, script: str, *args: Path | str, timeout: int = 300) -> None:
    subprocess.run(["node", "-e", script, *(str(arg) for arg in args)],
                   cwd=cache, check=True, timeout=timeout)


def prepare_zkey_ceremony(cli: Path, cache: Path, scratch: Path) -> list[CeremonyCircuit]:
    print("=== snarkjs@0.7.4 Powers of Tau and circuit-specific Phase 2 ===")
    scratch.mkdir()
    cases = []
    for fixture in (multiplication_chain_fixture(), range_fixture()):
        r1cs, wtns = fixture.write(scratch / fixture.name)
        cases.append(CeremonyCircuit(fixture.name, len(fixture.constraints), len(fixture.witness),
                                     fixture.public, r1cs, wtns))
    poseidon = scratch / "poseidon_merkle"
    wtns = scratch / "poseidon_merkle.wtns"
    run_cli(cli, "prove", "poseidon_merkle", "--local-setup", "--leaf", "1234567",
            "--out-dir", str(poseidon), "--out-witness", str(wtns))
    summary = json.loads((poseidon / "summary.json").read_text(encoding="utf-8"))
    assert summary["num_constraints"] == 989
    public = json.loads((poseidon / "public.json").read_text(encoding="utf-8"))
    cases.append(CeremonyCircuit("poseidon_merkle", 989, summary["num_wires"],
                                 public, poseidon / "circuit.r1cs", wtns))

    run_ceremony(cache, scratch, cases, "bn128", 10)
    return cases


def run_ceremony(cache: Path, scratch: Path, cases: list[CeremonyCircuit], curve_name: str, power: int) -> None:
    # The exported .r1cs and .wtns are the only moon-zk artifacts used in setup.
    # Each contributor draws independent demo entropy from the OS.
    ceremony = r"""
const assert = require('node:assert/strict');
const { randomBytes } = require('node:crypto');
const path = require('node:path');
const snarkjs = require('snarkjs');
const ff = require('ffjavascript');
const [base, curveName, power, ...files] = process.argv.slice(1);
const entropy = () => randomBytes(64).toString('hex');
(async () => {
    const curve = await ff.getCurveFromName(curveName);
    const [initial, alice, bob, prepared] = ['initial', 'alice', 'bob', 'prepared']
        .map(name => path.join(base, name + '.ptau'));
    await snarkjs.powersOfTau.newAccumulator(curve, Number(power), initial);
    await snarkjs.powersOfTau.contribute(initial, alice, 'Phase 1 Alice', entropy());
    await snarkjs.powersOfTau.contribute(alice, bob, 'Phase 1 Bob', entropy());
    await snarkjs.powersOfTau.preparePhase2(bob, prepared);
    assert.equal(await snarkjs.powersOfTau.verify(prepared), true);
    console.log('  [PASS] Powers of Tau: power ' + power + ', two verified contributions');

    for (let i = 0; i < files.length; i += 2) {
        const [r1cs, wtns] = files.slice(i, i + 2);
        const dir = path.dirname(r1cs);
        const [init, first, final] = ['initial', 'alice', 'final'].map(name => path.join(dir, name + '.zkey'));
        assert.equal(await snarkjs.wtns.check(r1cs, wtns), true);
        await snarkjs.zKey.newZKey(r1cs, prepared, init);
        await snarkjs.zKey.contribute(init, first, 'Phase 2 Alice', entropy());
        await snarkjs.zKey.contribute(first, final, 'Phase 2 Bob', entropy());
        assert.equal(await snarkjs.zKey.verifyFromR1cs(r1cs, prepared, final), true);
        console.log('  [PASS] ' + path.basename(dir) + ': two Phase-2 contributions, zkey verify OK');
    }
    await curve.terminate();
    process.exit(0);
})().catch(error => { console.error(error); process.exit(1); });
"""
    run_node(cache, ceremony, scratch, curve_name, str(power),
             *(p for case in cases for p in (case.r1cs, case.witness)), timeout=1800)


ZKEY_PROOF_FILES = {"verification_key.json", "proof.json", "public.json",
                    "Groth16Verifier.sol", "calldata.txt"}


def verify_ceremony_zkeys(cli: Path, cache: Path, cases: list[CeremonyCircuit]) -> list[tuple[dict, Path, Path]]:
    print("=== Prove directly from the contributed zkeys ===")
    oracle = r"""
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const snarkjs = require('snarkjs');
const [zkey, inspected, out, repeat, ...bad] = process.argv.slice(1);
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
(async () => {
    const key = await snarkjs.zKey.exportVerificationKey(zkey);
    assert.deepEqual(read(inspected).verification_key, key);
    const signals = read(path.join(out, 'public.json'));
    const proof = read(path.join(out, 'proof.json'));
    for (const directory of [out, repeat]) {
        assert.deepEqual(read(path.join(directory, 'verification_key.json')), key);
        assert.equal(await snarkjs.groth16.verify(key, signals, read(path.join(directory, 'proof.json'))), true);
    }
    for (const file of bad) {
        const value = read(file);
        const [input, candidate] = Array.isArray(value) ? [value, proof] : [signals, value];
        assert.equal(await snarkjs.groth16.verify(key, input, candidate), false, file);
    }
    process.exit(0);
})().catch(error => { console.error(error); process.exit(1); });
"""
    results = []
    for case in cases:
        directory = case.zkey.parent
        inspected = directory / "inspected.json"
        info = json.loads(run_cli(cli, "inspect-zkey", str(case.zkey), "--format", "json"))
        inspected.write_text(json.dumps(info), encoding="utf-8")
        domain = 1 << (case.constraints + len(case.public)).bit_length()
        assert (info["protocol"], info["curve"]) == ("groth16", "bn128")
        assert info["num_variables"] == case.wires
        assert info["num_public"] == len(case.public)
        assert info["domain_size"] == domain and info["num_contributions"] == 2

        out, repeat = (directory / prefix for prefix in ("proof", "repeat"))
        for target in (out, repeat):
            run_cli(cli, "prove-zkey", str(case.zkey), "--witness", str(case.witness),
                    "--out-dir", str(target))
            assert {p.name for p in target.iterdir()} == ZKEY_PROOF_FILES
            assert json.loads((target / "public.json").read_text(encoding="utf-8")) == case.public
            assert run_cli(cli, "verify", str(target / "verification_key.json"),
                           str(target / "public.json"), str(target / "proof.json")) == "VERIFIED"
        proof_path = out / "proof.json"
        vk_path = out / "verification_key.json"
        public_path = out / "public.json"
        proof = json.loads(proof_path.read_text(encoding="utf-8"))
        reblinded = json.loads((repeat / "proof.json").read_text(encoding="utf-8"))
        assert all(proof[field] != reblinded[field] for field in ("pi_a", "pi_b", "pi_c"))

        tampered = []
        for i, signal in enumerate(case.public):
            signals = case.public.copy()
            signals[i] = str((int(signal) + 1) % FR_MODULUS)
            bad = directory / f"bad-public-{i}.json"
            bad.write_text(json.dumps(signals), encoding="utf-8")
            assert run_cli(cli, "verify", str(vk_path), str(bad), str(proof_path), expected=1) == "REJECTED"
            tampered.append(bad)
        for point in ("pi_a", "pi_b", "pi_c"):
            altered = json.loads(proof_path.read_text(encoding="utf-8"))
            y = altered[point][1]
            altered[point][1] = ([str(-int(part) % FP_MODULUS) for part in y]
                                 if isinstance(y, list) else str(-int(y) % FP_MODULUS))
            bad = directory / f"bad-{point}.json"
            bad.write_text(json.dumps(altered), encoding="utf-8")
            assert run_cli(cli, "verify", str(vk_path), str(public_path), str(bad), expected=1) == "REJECTED"
            tampered.append(bad)
        run_node(cache, oracle, case.zkey, inspected, out, repeat, *tampered)
        if case.name == "mul-chain-96":
            invalid = directory / "invalid.wtns"
            data = bytearray(case.witness.read_bytes())
            data[-32:] = ((int.from_bytes(data[-32:], "little") + 1) % FR_MODULUS).to_bytes(32, "little")
            invalid.write_bytes(data)
            rejected = directory / "rejected"
            message = run_cli(cli, "prove-zkey", str(case.zkey), "--witness", str(invalid),
                              "--out-dir", str(rejected), expected=2)
            assert "proof failed local verification" in message and not rejected.exists(), message
        print(f"  [PASS] {case.name}: VK coordinates match, both proofs verified, all mutations rejected")
        results.append(({"circuit": case.name, "constraints": case.constraints, "wires": case.wires,
                         "public": len(case.public), "domain": domain, "contributions": 2}, out, repeat))
    return results




PLONK_CIRCUITS = [*CIRCUITS, ("eddsa_poseidon", [])]
PLONK_ARTIFACTS = {"verification_key.json", "proof.json", "public.json",
                   "PlonkVerifier.sol", "calldata.txt"}


def prepare_plonk_ptau(cache: Path, scratch: Path) -> Path:
    scratch.mkdir()
    subprocess.run(["node", str(ROOT / "demo" / "prepare_plonk_ptau.cjs"),
                    str(cache), str(scratch), "15"], cwd=ROOT, check=True, timeout=180)
    return scratch / "shared.ptau"


def evm_oracle(cache: Path, *directories: Path, verbose: bool = True) -> dict[Path, dict]:
    run = subprocess.run(
        ["node", str(ROOT / "demo" / "verify_evm.cjs"), str(cache), *(str(d) for d in directories)],
        cwd=ROOT, capture_output=True, encoding="utf-8", timeout=180,
    )
    if verbose:
        print(run.stdout, end="")
    if run.returncode:
        raise RuntimeError(run.stderr)
    return {Path(row["directory"]): row for row in
            (json.loads(line.removeprefix("EVM_RESULT ")) for line in run.stdout.splitlines()
             if line.startswith("EVM_RESULT "))}


def bls_evm_oracle(cache: Path, *directories: Path, verbose: bool = True) -> dict[Path, dict]:
    run = subprocess.run(
        ["node", str(ROOT / "demo" / "verify_bls_evm.cjs"), str(cache), *(str(d) for d in directories)],
        cwd=ROOT, capture_output=True, encoding="utf-8", timeout=240,
    )
    if verbose:
        print(run.stdout, end="")
    if run.returncode:
        raise RuntimeError(run.stderr)
    return {Path(row["directory"]): row for row in
            (json.loads(line.removeprefix("EVM_RESULT ")) for line in run.stdout.splitlines()
             if line.startswith("EVM_RESULT "))}


def verify_plonk(cli: Path, cache: Path, scratch: Path, ceremony: list[CeremonyCircuit]) -> dict:
    print("=== Shared PLONK Powers of Tau: MoonBit, snarkjs 0.7.4 and local EVM ===")
    ptau = prepare_plonk_ptau(cache, scratch / "universal")
    ptau_digest = hashlib.sha256(ptau.read_bytes()).hexdigest()
    srs = scratch / "universal.mzks"
    run_cli(cli, "kzg-import", str(ptau), "--degree", "32773", "--out", str(srs))
    srs_digest = hashlib.sha256(srs.read_bytes()).hexdigest()
    rows = []
    outputs = []
    tau_g2 = None
    for name, flags in PLONK_CIRCUITS:
        out = scratch / ("plonk_" + name)
        # The first case exercises direct .ptau proving; later cases share the
        # serialized prefix extracted from that exact ceremony.
        source = ptau if name == "cubic" else srs
        message = run_cli(cli, "plonk-prove", name, "--srs", str(source),
                          *flags, "--out-dir", str(out))
        assert {p.name for p in out.iterdir()} == PLONK_ARTIFACTS
        dimensions = re.search(r"(\d+) R1CS constraints, (\d+) gates, domain (\d+)", message)
        assert dimensions
        constraints, gates, domain = map(int, dimensions.groups())
        assert domain <= 32768
        vk_path, public_path, proof_path = (out / file for file in
                                           ("verification_key.json", "public.json", "proof.json"))
        key = json.loads(vk_path.read_text(encoding="utf-8"))
        if tau_g2 is None:
            tau_g2 = key["X_2"]
        assert key["X_2"] == tau_g2
        verify = lambda vk, signals, proof, code=0: run_cli(
            cli, "plonk-verify", str(vk), str(signals), str(proof), expected=code)
        verify(vk_path, public_path, proof_path)
        for index, item in enumerate(json.loads(public_path.read_text(encoding="utf-8"))):
            modified = json.loads(public_path.read_text(encoding="utf-8"))
            modified[index] = str((int(item) + 1) % FR_MODULUS)
            tampered_public = scratch / "bad_plonk_public.json"
            tampered_public.write_text(json.dumps(modified), encoding="utf-8")
            verify(vk_path, tampered_public, proof_path, 1)
        changed = json.loads(proof_path.read_text(encoding="utf-8"))
        changed["Wxi"][1] = str((-int(changed["Wxi"][1])) % FP_MODULUS)
        bad_proof_path = scratch / "bad_plonk_proof.json"
        bad_proof_path.write_text(json.dumps(changed), encoding="utf-8")
        verify(vk_path, public_path, bad_proof_path, 1)
        rows.append({"circuit": name, "constraints": constraints, "gates": gates, "domain": domain})
        outputs.append(out)

    # Preprocessing can be run independently, pinned, and reused at the verifier.
    setup = scratch / "plonk_setup_cubic"
    run_cli(cli, "plonk-setup", "cubic", "--srs", str(srs), "--out-dir", str(setup))
    assert {p.name for p in setup.iterdir()} == {"verification_key.json", "PlonkVerifier.sol"}
    assert (setup / "verification_key.json").read_bytes() == (outputs[0] / "verification_key.json").read_bytes()
    repeat = scratch / "plonk_cubic_reblinded"
    run_cli(cli, "plonk-prove", "cubic", "--srs", str(srs), "--out-dir", str(repeat))
    assert (repeat / "proof.json").read_bytes() != (outputs[0] / "proof.json").read_bytes()
    assert (repeat / "verification_key.json").read_bytes() == (setup / "verification_key.json").read_bytes()
    run_cli(cli, "plonk-verify", str(outputs[1] / "verification_key.json"),
            str(outputs[0] / "public.json"), str(outputs[0] / "proof.json"), expected=1)
    subprocess.run(["node", str(ROOT / "demo" / "verify_plonk.cjs"), str(cache),
                    "verify", *(str(out) for out in outputs), str(repeat)],
                   cwd=ROOT, check=True, timeout=120)

    # Exercise the external R1CS/WTNS CLI with the original range fixture.
    range_case = ceremony[1]
    range_out = scratch / "plonk_external_range"
    run_cli(cli, "plonk-prove", str(range_case.r1cs), "--srs", str(srs),
            "--witness", str(range_case.witness), "--out-dir", str(range_out))
    assert {p.name for p in range_out.iterdir()} == PLONK_ARTIFACTS
    subprocess.run(["node", str(ROOT / "demo" / "verify_plonk.cjs"), str(cache), "verify", str(range_out)],
                   cwd=ROOT, check=True, timeout=120)

    # snarkjs 0.7.4 joins +C in its constant-factor R1CS-to-PLONK
    # branch. Write equivalent (A-C)*1=0 rows for the reverse proving oracle.
    fixture = range_fixture()
    normalized = replace(fixture, name="range-2x64-zero-rhs", constraints=[
        (a + [(wire, -coeff) for wire, coeff in c], b, []) if b == [(0, 1)] else (a, b, c)
        for a, b, c in fixture.constraints
    ])
    r1cs, witness = normalized.write(scratch / normalized.name)
    prepared = ceremony[0].r1cs.parent.parent / "prepared.ptau"
    reverse = []
    for name, r1cs_path, wtns_path in (
        (ceremony[0].name, ceremony[0].r1cs, ceremony[0].witness),
        (normalized.name, r1cs, witness),
    ):
        out = scratch / ("official_plonk_" + name)
        out.mkdir()
        subprocess.run(["node", str(ROOT / "demo" / "verify_plonk.cjs"), str(cache),
                        "prove", str(prepared), str(r1cs_path), str(wtns_path), str(out)],
                       cwd=ROOT, check=True, timeout=120)
        vk, public, proof = (out / file for file in ("verification_key.json", "public.json", "proof.json"))
        run_cli(cli, "plonk-verify", str(vk), str(public), str(proof))
        changed = json.loads(proof.read_text(encoding="utf-8"))
        changed["eval_zw"] = str((int(changed["eval_zw"]) + 1) % FR_MODULUS)
        bad = out / "bad.json"
        bad.write_text(json.dumps(changed), encoding="utf-8")
        run_cli(cli, "plonk-verify", str(vk), str(public), str(bad), expected=1)
        reverse.append(name)
        print(f"  [PASS] snarkjs PLONK → MoonBit: {name}")

    eddsa_groth = scratch / "groth16_eddsa_poseidon"
    run_cli(cli, "prove", "eddsa_poseidon", "--local-setup", "--out-dir", str(eddsa_groth))
    assert {p.name for p in eddsa_groth.iterdir()} == PUBLIC_ARTIFACTS
    assert (eddsa_groth / "public.json").read_bytes() == (outputs[-1] / "public.json").read_bytes()
    evm = evm_oracle(cache, outputs[0], Path("--repeat"), repeat, *outputs[1:], range_out, eddsa_groth)
    for row, out in zip(rows, outputs, strict=True):
        row.update({key: evm[out][key] for key in ("createGas", "verifyGas", "runtimeBytes")})
    return {"ptau_sha256": ptau_digest, "mzks_sha256": srs_digest, "rows": rows, "reverse": reverse,
            "contracts": {d.name: row for d, row in evm.items()},
            "eddsa_groth16": evm[eddsa_groth], "external_range": evm[range_out]}


def verify_bls_groth16(cli: Path, cache: Path, scratch: Path) -> list[dict]:
    print("=== BLS12-381 Groth16 / snarkjs@0.7.4 ===")
    scratch.mkdir()
    cases = []
    for fixture in (mul_fixture(1), multiplication_chain_fixture(120, BLS_FR)):
        r1cs, wtns = fixture.write(scratch / fixture.name, BLS_FR)
        cases.append(CeremonyCircuit(fixture.name, len(fixture.constraints), len(fixture.witness),
                                     fixture.public, r1cs, wtns))
    run_ceremony(cache, scratch, cases, "bls12381", 7)
    oracle = r"""
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const snarkjs = require('snarkjs');
const [zkey, wtns] = process.argv.slice(1);
const base = path.dirname(zkey);
const read = (dir, file) => JSON.parse(fs.readFileSync(path.join(base, dir, file + '.json')));
const write = (file, value) => fs.writeFileSync(path.join(base, file + '.json'), JSON.stringify(value));
const tamper = proof => ({ ...proof, pi_a: proof.pi_c });
const change = signals => [(BigInt(signals[0]) + 1n).toString(), ...signals.slice(1)];
(async () => {
  const vk = await snarkjs.zKey.exportVerificationKey(zkey);
  assert.equal(vk.curve, 'bls12381');
  const {proof, publicSignals} = await snarkjs.groth16.prove(zkey, wtns);
  assert.equal(await snarkjs.groth16.verify(vk, publicSignals, proof), true);
  for (const dir of ['contributed', 'local']) {
    const key = read(dir, 'verification_key');
    if (dir === 'contributed') assert.deepEqual(key, vk);
    const signals = read(dir, 'public'), candidate = read(dir, 'proof');
    assert.deepEqual(signals, publicSignals);
    assert.equal(candidate.curve, 'bls12381');
    assert.equal(await snarkjs.groth16.verify(key, signals, candidate), true);
    assert.equal(await snarkjs.groth16.verify(key, change(signals), candidate), false);
    assert.equal(await snarkjs.groth16.verify(key, signals, tamper(candidate)), false);
  }
  write('vk', vk);
  write('proof', proof);
  write('public', publicSignals);
  write('changed', change(publicSignals));
  write('tampered', tamper(proof));
  process.exit(0);
})().catch(error => { console.error(error); process.exit(1); });
"""
    rows = []
    for case in cases:
        base = case.r1cs.parent
        times = {}
        for mode, command, source in (("contributed", "bls-groth16-prove-zkey", case.zkey),
                                      ("local", "bls-groth16-prove", case.r1cs)):
            out = base / mode
            samples = []
            for trial in range(3):
                dest = out if not trial else base / f"{mode}-{trial}"
                timing = json.loads(run_cli(cli, command, str(source), "--witness", str(case.witness),
                                            "--out-dir", str(dest), "--check-roundtrip"))
                assert timing["contributions"] == (2 if mode == "contributed" else 0)
                samples.append(timing)
            times[mode] = {field: median(sample[field] for sample in samples)
                           for field in ("prove_ms", "verify_ms")}
            assert {p.name for p in out.iterdir()} == {"proof.json", "verification_key.json", "public.json"}
            assert json.loads((out / "public.json").read_text()) == case.public
        run_node(cache, oracle, case.zkey, case.witness)
        for signals, proof, code in (("public", "proof", 0), ("changed", "proof", 1), ("public", "tampered", 1)):
            result = run_cli(cli, "bls-groth16-verify", str(base / "vk.json"), str(base / f"{signals}.json"),
                             str(base / f"{proof}.json"), expected=code)
            assert result == ("REJECTED" if code else "VERIFIED")
        print(f"  [PASS] {case.name} A/B/C, full VK, binary round trips, proof and public tamper rejected. Native median ms {times}")
        evm_dir = base / "evm-contributed"
        evm_rep = base / "evm-contributed-repeat"
        for dest in (evm_dir, evm_rep):
            run_cli(cli, "bls-groth16-prove-zkey", str(case.zkey), "--witness", str(case.witness),
                    "--out-dir", str(dest), "--solidity")
            assert {p.name for p in dest.iterdir()} == {
                "proof.json", "verification_key.json", "public.json", "BlsGroth16Verifier.sol", "calldata.txt",
            }
        evm = bls_evm_oracle(cache, evm_dir, Path("--repeat"), evm_rep)[evm_dir]
        del evm["directory"]
        rows.append({"name": case.name, "constraints": case.constraints, "evm": evm, **times})
    # Also verify built-in BLS Groth16 cubic (1 public) and private_product (0 public) on Pectra EVM.
    for name in ("cubic", "private_product"):
        evm_dir = scratch / f"groth16-{name}-evm"
        run_cli(cli, "bls-groth16-prove", name, "--out-dir", str(evm_dir), "--solidity")
        evm = bls_evm_oracle(cache, evm_dir)[evm_dir]
        del evm["directory"]
        rows.append({"name": name, "constraints": 3 if name == "cubic" else 1, "evm": evm})
    return rows


def verify_bls_plonk(cli: Path, cache: Path, scratch: Path) -> dict:
    from verify_bls import trusted_setup

    print("=== BLS12-381 universal PLONK / snarkjs@0.7.4 ===")
    ptau = scratch / "prepared.ptau"  # Verified in run_ceremony, two Phase-1 contributors.
    digest = hashlib.sha256(ptau.read_bytes()).hexdigest()
    print("  power 7 SHA-256", digest)
    chain = multiplication_chain_fixture(16, BLS_FR)
    r1cs, wtns = chain.write(scratch / chain.name, BLS_FR)
    fixtures = [("cubic", ["35"]), ("factor", ["91"]), ("range8", ["173"]),
                ("private_product", []), (chain.name, chain.public)]
    sources = [(name, public, ptau) for name, public in fixtures]
    setup = trusted_setup()
    sources.append(("ethereum", ["35"], setup))
    rows, bundles = [], []
    tau = None
    for name, public, source in sources:
        base = scratch / ("plonk-" + name)
        circuit = "cubic" if source == setup else name
        extra = []
        if name == chain.name:
            circuit, extra = str(r1cs), ["--witness", str(wtns)]
        args = [circuit, "--srs", str(source)]
        key = base / "key" / "verification_key.json"
        if source == ptau:
            run_cli(cli, "bls-plonk-preprocess", *args, "--out-dir", str(key.parent))
        else:
            # Also exercise the legacy Deneb Lagrange-only conversion.
            n, m, *points = setup.read_text(encoding="ascii").split()
            legacy = scratch / "deneb.json"
            legacy.write_text(json.dumps({"g1_lagrange": points[:int(n)],
                                          "g2_monomial": points[int(n):int(n)+int(m)]}))
            run_cli(cli, "bls-plonk-preprocess", circuit, "--srs", str(legacy), "--out-dir", str(key.parent))
        vk = json.loads(key.read_text())
        assert vk["curve"] == "bls12381" and vk["nPublic"] == len(public)
        if tau is None:
            tau = vk["X_2"]
        assert (vk["X_2"] == tau) == (source == ptau)
        samples, proofs = [], []
        for trial in range(3):
            out = base / str(trial)
            sample = json.loads(run_cli(cli, "bls-plonk-prove", *args, *extra, "--out-dir", str(out)))
            assert {p.name for p in out.iterdir()} == {"verification_key.json", "proof.json", "public.json"}
            assert json.loads((out / "verification_key.json").read_text()) == vk
            assert json.loads((out / "public.json").read_text()) == public
            samples.append(sample)
            proofs.append((out / "proof.json").read_text())
        assert len(set(proofs)) == 3
        inputs, proof = out / "public.json", out / "proof.json"
        assert run_cli(cli, "bls-plonk-verify", str(key), str(inputs), str(proof)) == "VERIFIED"
        changed = json.loads(proofs[-1])
        changed["Wxi"] = changed["A"]
        bad = base / "changed.json"
        bad.write_text(json.dumps(changed))
        assert run_cli(cli, "bls-plonk-verify", str(key), str(inputs), str(bad), expected=1) == "REJECTED"
        if public:
            bad.write_text(json.dumps([str(int(public[0]) + 1), *public[1:]]))
            assert run_cli(cli, "bls-plonk-verify", str(key), str(bad), str(proof), expected=1) == "REJECTED"
        if name == "factor":
            wrong = bundles[0].parent / "key" / key.name
            assert run_cli(cli, "bls-plonk-verify", str(wrong), str(inputs), str(proof), expected=1) == "REJECTED"
        bundles.append(out)
        times = {k: median(s[k] for s in samples) for k in ("preprocess_ms", "prove_ms", "verify_ms")}
        evm_info = None
        if name in ("cubic", "private_product", chain.name):
            evm_dir = base / "evm"
            evm_rep = base / "evm-repeat"
            for dest in (evm_dir, evm_rep):
                run_cli(cli, "bls-plonk-prove", *args, *extra, "--out-dir", str(dest), "--solidity")
                assert {p.name for p in dest.iterdir()} == {
                    "verification_key.json", "proof.json", "public.json", "BlsPlonkVerifier.sol", "calldata.txt",
                }
            evm_info = bls_evm_oracle(cache, evm_dir, Path("--repeat"), evm_rep)[evm_dir]
            del evm_info["directory"]
        rows.append(dict(name=name, gates=sample["gates"], domain=sample["domain"], samples=samples,
                         evm=evm_info, **times))
        print(f"  [PASS] {name} native, public={len(public)}, gates={sample['gates']}, "
              f"domain={sample['domain']}, median ms {times}")

    run_node(cache, r"""
const fs = require('node:fs'), path = require('node:path');
const assert = require('node:assert/strict'), snarkjs = require('snarkjs');
(async () => {
  for (const dir of process.argv.slice(1)) {
    const read = name => JSON.parse(fs.readFileSync(path.join(dir, name + '.json')));
    const vk = read('verification_key'), proof = read('proof'), inputs = read('public');
    assert.equal(await snarkjs.plonk.verify(vk, inputs, proof), true);
    assert.equal(await snarkjs.plonk.verify(vk, inputs, {...proof, Wxi: proof.A}), false);
    if (inputs.length) {
      inputs[0] = (BigInt(inputs[0]) + 1n).toString();
      assert.equal(await snarkjs.plonk.verify(vk, inputs, proof), false);
    }
    console.log('  [PASS] snarkjs.plonk.verify', path.basename(path.dirname(dir)));
  }
  process.exit(0);
})().catch(e => {console.error(e); process.exit(1)});
""", *bundles)
    # Reverse direction: snarkjs owns its binary PLONK key. MoonBit receives only JSON.
    official = scratch / "official-bls-plonk"
    official.mkdir()
    subprocess.run(["node", str(ROOT / "demo" / "verify_plonk.cjs"), str(cache), "prove",
                    str(ptau), str(r1cs), str(wtns), str(official)], cwd=ROOT, check=True, timeout=120)
    key, inputs, proof = (official / f"{name}.json" for name in ("verification_key", "public", "proof"))
    assert json.loads(key.read_text())["X_2"] == tau
    assert json.loads(inputs.read_text()) == chain.public
    assert run_cli(cli, "bls-plonk-verify", str(key), str(inputs), str(proof)) == "VERIFIED"
    bad = official / "changed.json"
    changed = json.loads(proof.read_text())
    changed["eval_s2"] = str((int(changed["eval_s2"]) + 1) % BLS_FR)
    bad.write_text(json.dumps(changed))
    assert run_cli(cli, "bls-plonk-verify", str(key), str(inputs), str(bad), expected=1) == "REJECTED"
    for i, signal in enumerate(chain.public):
        altered = chain.public.copy()
        altered[i] = str((int(signal) + 1) % BLS_FR)
        bad.write_text(json.dumps(altered))
        assert run_cli(cli, "bls-plonk-verify", str(key), str(bad), str(proof), expected=1) == "REJECTED"
    print(f"  [PASS] snarkjs PLONK -> MoonBit: {chain.name}, all signal and eval_s2 changes rejected")
    return {"ptau_sha256": digest, "setup_sha256": hashlib.sha256(setup.read_bytes()).hexdigest(),
            "reverse": chain.name, "rows": rows}


def verify_plonk_batches(cli, prefix, scratch, sources, prime):
    """snarkjs verifies each proof independently. MoonBit checks the same set in one pairing."""
    def item(base):
        return [json.loads((base / f"{part}.json").read_text())
                for part in ("verification_key", "public", "proof")]

    reference = [item(base) for base in sources]
    native = [item(base / f"native-{i}") for base in sources for i in range(3)]
    path = scratch / "batch.json"
    for batch in (reference, native, reference + native):
        path.write_text(json.dumps(batch))
        assert run_cli(cli, prefix + "plonk-verify-batch", str(path)) == "true"
        changed = json.loads(path.read_text())
        signals = changed[-1][1]
        signals[0] = str((int(signals[0]) + 1) % prime)
        path.write_text(json.dumps(changed))
        assert run_cli(cli, prefix + "plonk-verify-batch", str(path), expected=1) == "false"
    print("  [PASS] two circuits, snarkjs / native / mixed PLONK batches and tamper rejection")


def verify_plonk_zkeys(cli: Path, cache: Path, scratch: Path, ptau: Path, prime: int,
                       baseline: Path | None = None) -> list[dict]:
    """Use the same snarkjs key for both provers, including chained additions."""
    curve, prefix = ("bn128", "") if prime == FR_MODULUS else ("bls12381", "bls-")
    print(f"=== {curve} binary PLONK zkeys / snarkjs@{SNARKJS_VERSION} ===")
    scratch.mkdir()
    rows, bundles, sources = [], [], []
    oracle = ["node", str(ROOT / "demo" / "verify_plonk.cjs"), str(cache)]
    for fixture in (mul_fixture(1), multiplication_chain_fixture(16, prime), mul_fixture(0)):
        base = scratch / fixture.name
        r1cs, witness = fixture.write(base, prime)
        # In 0.7.4 computeT reads L1 from a zero-length buffer for nPublic=0.
        action = "prove" if fixture.public else "setup"
        subprocess.run([*oracle, action, str(ptau), str(r1cs), str(witness), str(base)],
                       cwd=ROOT, check=True, timeout=120)
        key = base / "snarkjs-plonk.zkey"
        exported = base / "moon-vk.json"
        reference = json.loads((base / "verification_key.json").read_text())
        info = json.loads(run_cli(cli, prefix + "plonk-inspect-zkey", str(key), "--format", "json"))
        run_cli(cli, prefix + "plonk-export-vk", str(key), "--out", str(exported))
        assert info["verification_key"] == reference == json.loads(exported.read_text())
        assert info["curve"] == curve and info["protocol"] == "plonk"
        assert info["num_variables"] - info["num_additions"] == len(fixture.witness)
        assert info["num_public"] == len(fixture.public)
        assert info["num_constraints"] == len(fixture.constraints) + len(fixture.public) + info["num_additions"]
        assert info["domain_size"] == 1 << reference["power"]
        if len(fixture.constraints) > 1:
            assert info["num_additions"] == 32
        digest = None
        if baseline:
            def fixed_digest(binary):
                result = run_cli(binary, "bench-application", curve + "-plonk", str(key), str(witness))
                return json.loads(result)["sha256"]

            digest = fixed_digest(cli)
            assert len(digest) == 64 and fixed_digest(baseline) == digest
            print(f"  [PASS] {curve} {fixture.name} fixed proof SHA-256 {digest}")
        samples, proofs = [], set()
        for trial in range(3):
            out = base / f"native-{trial}"
            sample = json.loads(run_cli(cli, prefix + "plonk-prove-zkey", str(key), "--witness",
                                        str(witness), "--out-dir", str(out), "--check-roundtrip"))
            assert sample["roundtrip_checked"] is True
            assert {p.name for p in out.iterdir()} == {"proof.json", "public.json", "verification_key.json"}
            assert json.loads((out / "verification_key.json").read_text()) == reference
            assert json.loads((out / "public.json").read_text()) == fixture.public
            proofs.add((out / "proof.json").read_bytes())
            samples.append(sample)
            bundles.append(out)
        assert len(proofs) == 3
        if fixture.public:
            sources.append(base)
            signals, proof = base / "public.json", base / "proof.json"
            assert json.loads(signals.read_text()) == fixture.public
            verify = [prefix + "plonk-verify", str(exported)]
            # The two CLI verifiers share exit codes but print different messages.
            run_cli(cli, *verify, str(signals), str(proof))
            changed = base / "changed.json"
            obj = json.loads(proof.read_text())
            obj["Wxi"] = obj["A"]
            changed.write_text(json.dumps(obj))
            run_cli(cli, *verify, str(signals), str(changed), expected=1)
            for i, signal in enumerate(fixture.public):
                bad = fixture.public.copy()
                bad[i] = str((int(signal) + 1) % prime)
                changed.write_text(json.dumps(bad))
                run_cli(cli, *verify, str(changed), str(proof), expected=1)
        wrong = replace(fixture, witness=[*fixture.witness[:-1], (fixture.witness[-1] + 1) % prime])
        _, bad_witness = wrong.write(base / "wrong", prime)
        run_cli(cli, prefix + "plonk-prove-zkey", str(key), "--witness", str(bad_witness),
                "--out-dir", str(base / "invalid"), expected=2)
        assert not (base / "invalid").exists()
        times = {k: median(s[k] for s in samples) for k in ("decode_ms", "prove_ms", "verify_ms")}
        rows.append(dict(curve=curve, name=fixture.name, size=key.stat().st_size,
                         gates=info["num_constraints"], domain=info["domain_size"],
                         reverse=bool(fixture.public), fixed_sha256=digest, samples=samples, **times))
        print(f"  [PASS] {fixture.name}, byte round trip, full VK, wrong witness rejected, "
              f"reverse={bool(fixture.public)}, median ms {times}")
    subprocess.run([*oracle, "verify", *map(str, bundles)], cwd=ROOT, check=True, timeout=120)
    verify_plonk_batches(cli, prefix, scratch, sources, prime)
    return rows


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline-cli", type=Path, help="Compare fixed-blinding hashes for the six PLONK keys")
    baseline = parser.parse_args().baseline_cli
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    cli = ensure_native_cli()
    cache = ensure_oracles()

    from application_circuits import CASES, verify_applications
    applications = verify_applications(cli, cache)
    assert len(applications) == 8
    for curve, names in CASES.items():
        assert {a["name"] for a in applications if a["curve"] == curve} == set(names)
    eip_res = verify_eip197_vectors(cli)
    with tempfile.TemporaryDirectory(prefix="verify-", dir=DEMO_OUT) as temp:
        scratch = Path(temp)
        bls_rows = verify_bls_groth16(cli, cache, scratch / "bls12381")
        bls_plonk = verify_bls_plonk(cli, cache, scratch / "bls12381")
        binary_rows = verify_plonk_zkeys(cli, cache, scratch / "binary-bls",
                                       scratch / "bls12381" / "prepared.ptau", BLS_FR, baseline)
        dir_a = verify_snarkjs_direction_a(cli, cache, scratch)
        verify_independent_membership(cli, cache, scratch)
        evm_inputs = verify_external_r1cs(cli, cache, scratch)
        dir_b = verify_snarkjs_direction_b(cli, cache, scratch)
        ceremony = prepare_zkey_ceremony(cli, cache, scratch / "ceremony")
        binary_rows += verify_plonk_zkeys(cli, cache, scratch / "binary-bn",
                                         scratch / "ceremony" / "prepared.ptau", FR_MODULUS, baseline)
        zkey_results = verify_ceremony_zkeys(cli, cache, ceremony)
        evm = subprocess.run(
            ["node", str(ROOT / "demo" / "verify_evm.cjs"), str(cache),
             *(str(directory) for _, directory in evm_inputs), str(scratch / "poseidon_commit"),
             *(arg for _, out, repeat in zkey_results for arg in (str(out), "--repeat", str(repeat)))],
            cwd=ROOT, capture_output=True, encoding="utf-8", timeout=120,
        )
        print(evm.stdout, end="")
        if evm.returncode:
            raise RuntimeError(evm.stderr)
        plonk_results = verify_plonk(cli, cache, scratch, ceremony)
        evm_results = {}
        for line in evm.stdout.splitlines():
            if line.startswith("EVM_RESULT "):
                gas = json.loads(line.removeprefix("EVM_RESULT "))
                evm_results[Path(gas["directory"])] = gas

    lines = [
        "# `moon-zk` External Oracle Verification Summary",
        "",
        "## 1. Ethereum EIP-197 Pairing Vectors",
        f"- Passed: **{len(eip_res)} / {len(eip_res)}** (including off-curve G1, non-canonical Fp, non-subgroup G2, non-identity pairing, and bad length).",
        "",
        "## 2. Bidirectional Official `snarkjs@0.7.4` Groth16 Cross-Verification",
        "",
        "### Direction A: `moon-zk` Prover -> Official `snarkjs.groth16.verify`",
        "| Circuit | Constraints | Wires | Native CLI local setup + proof/export (ms) | `snarkjs` Valid | Tamper Rejected |",
        "| --- | ---: | ---: | ---: | :---: | :---: |",
    ]
    for row in dir_a:
        lines.append(
            f"| `{row['circuit']}` | {row['constraints']} | {row['wires']} | {row['prove_ms']} | PASS | PASS |"
        )
    lines += [
        "",
        "### Direction B: Official `snarkjs` Full Groth16 -> `moon-zk verify`",
        f"- Authentic `snarkjs` (`powersOfTau` -> `preparePhase2` -> `zKey.newZKey` -> `groth16.prove`) verified by `moon-zk`: **PASS** ({dir_b['verify_ms']} ms); tampered public signal rejected: **PASS**.",
        "",
        "## 3. Independent Poseidon Merkle verifier",
        "- Pinned VK and registry root before proving. Approved member and reblinded proof passed in moon-zk and snarkjs@0.7.4.",
        "- A valid proof for an unapproved root and a proof checked against a different setup's VK were both rejected.",
        "",
        "## 4. External iden3 and local EVM",
        "| Fixture | Constraints | Wires | Public signals | Native | snarkjs | Local EVM |",
        "| --- | ---: | ---: | ---: | :---: | :---: | :---: |",
    ]
    for fixture, _ in evm_inputs:
        oracle = "PASS" if fixture.public else "ffjavascript PASS"
        lines.append(
            f"| `{fixture.name}` | {len(fixture.constraints)} | {len(fixture.witness)} | "
            f"{len(fixture.public)} | PASS | {oracle} | PASS |"
        )
    lines += [
        "",
        "- snarkjs checked the dimensions and witness of every fixture. Native and snarkjs "
        "verification accepted valid and reblinded proofs and rejected changes to each public signal "
        "and to the G1 proof coordinate. The zero-public fixture used ffjavascript after "
        "reproducing the snarkjs@0.7.4 empty-MSM error.",
        "- solc compiled all four fixture verifiers and the built-in Poseidon commitment. EthereumJS "
        "deployed them and accepted valid calldata, rejecting altered A/B/C coordinates, tampered "
        "or out-of-field public signals, and unexpected signals for the zero-public circuit.",
        "",
        "## 5. Contributed snarkjs zkeys → moon-zk native, snarkjs and local EVM",
        "",
        "Power 10 Powers of Tau and each circuit's Phase 2 had two contributions. "
        "snarkjs verified the prepared Powers of Tau and each final proving key.",
        "",
        "| Circuit | Constraints | Wires | Public | Domain | Phase-2 contributions | VK coordinates | Native / snarkjs / EVM | CREATE gas | Verify gas |",
        "| --- | ---: | ---: | ---: | ---: | ---: | :---: | :---: | ---: | ---: |",
    ]
    for row, out, _ in zkey_results:
        gas = evm_results[out]
        lines.append(
            f"| {row['circuit']} | {row['constraints']} | {row['wires']} | {row['public']} | "
            f"{row['domain']} | {row['contributions']} | Exact | PASS / PASS / PASS | "
            f"{gas['createGas']} | {gas['verifyGas']} |"
        )
    lines += [
        "",
        "The VK comparison includes the alpha/beta GT precomputation. All three verifiers "
        "accepted two independently blinded proofs and rejected changes to each public signal "
        "and each of A, B and C. Gas counts EVM execution only, with solc 0.8.30 and Shanghai.",
    ]

    lines += [
        "",
        "## 6. Shared Powers of Tau PLONK and Baby Jubjub",
        "",
        f"- Power 15 ptau SHA-256: {plonk_results['ptau_sha256']}",
        f"- Degree 32,773 MZKS SHA-256: {plonk_results['mzks_sha256']}",
        f"- Official snarkjs PLONK → native CLI: {', '.join(plonk_results['reverse'])}.",
        "",
        "| Circuit | R1CS constraints | PLONK gates | Domain | Native / snarkjs / EVM | CREATE gas | Verify gas |",
        "| --- | ---: | ---: | ---: | :---: | ---: | ---: |",
    ]
    for row in plonk_results["rows"]:
        lines.append(f"| {row['circuit']} | {row['constraints']} | {row['gates']} | {row['domain']} | "
                     f"PASS / PASS / PASS | {row['createGas']} | {row['verifyGas']} |")
    eddsa_gas = plonk_results["eddsa_groth16"]
    lines.append(f"\nEdDSA Groth16 EVM CREATE {eddsa_gas['createGas']} gas, verify {eddsa_gas['verifyGas']} gas.")
    (DEMO_OUT / "plonk-oracle.json").write_text(json.dumps(plonk_results, indent=2) + "\n", encoding="utf-8")

    lines.extend([
        "", "## 7. BLS12-381 Groth16 with snarkjs@0.7.4", "",
        "Verified power-7 Powers of Tau and both final zkeys with two contributions per phase. "
        "Each direction rejected changed public signals and changed proof points. "
        "Native Release medians in ms cover three runs per path, excluding setup, key import, round trips and file I/O.",
        "", "| Circuit | Constraints | Contributed prove / verify | Local prove / verify | A / B / C |",
        "|---|---:|---:|---:|---|",
    ])
    for row in bls_rows:
        if "contributed" not in row:
            continue
        a, c = row["contributed"], row["local"]
        lines.append(f"| {row['name']} | {row['constraints']} | {a['prove_ms']:.2f} / {a['verify_ms']:.2f} | "
                     f"{c['prove_ms']:.2f} / {c['verify_ms']:.2f} | PASS / PASS / PASS |")
    lines.extend([
        "", "## 8. BLS12-381 universal PLONK", "",
        f"- Shared power-7 snarkjs ptau SHA-256 {bls_plonk['ptau_sha256']}",
        f"- Ethereum setup SHA-256 {bls_plonk['setup_sha256']} (legacy and monomial VK match)",
        f"- Official snarkjs PLONK verified by MoonBit on {bls_plonk['reverse']}, all public signals and eval_s2 tamper-tested.",
        "- Native Release medians of three runs in ms, excluding SRS loading, entropy and I/O.",
        "- Native and snarkjs rejected changed openings and changed public signals where present.",
        "", "| Circuit | Gates | Domain | Preprocess | Prove | Verify | Native / snarkjs |",
        "|---|---:|---:|---:|---:|---:|---|",
    ])
    for row in bls_plonk["rows"]:
        lines.append(f"| {row['name']} | {row['gates']} | {row['domain']} | {row['preprocess_ms']:.2f} | "
                     f"{row['prove_ms']:.2f} | {row['verify_ms']:.2f} | PASS / PASS |")
    (DEMO_OUT / "bls-plonk-oracle.json").write_text(json.dumps(bls_plonk, indent=2) + "\n", encoding="utf-8")
    lines.extend([
        "", "## 9. Binary PLONK zkey interoperability", "",
        "Full VK equality, exact re-encoding, wrong-witness rejection and three independent proofs per key.",
        "Native Release medians in ms exclude re-encoding, entropy, witness decoding and file I/O.",
        "Both verifiers reject modified openings and signals where applicable. snarkjs 0.7.4 computeT "
        "cannot prove with zero public signals. Its setup and verifier are exercised for those rows.", "",
        "| Curve | Circuit | Bytes | Gates | Domain | Decode | Prove | Verify | Native → JS | JS → native |",
        "|---|---|---:|---:|---:|---:|---:|---:|---|---|",
    ])
    for row in binary_rows:
        lines.append(f"| {row['curve']} | {row['name']} | {row['size']} | {row['gates']} | {row['domain']} | "
                     f"{row['decode_ms']:.2f} | {row['prove_ms']:.2f} | {row['verify_ms']:.2f} | PASS | "
                     f"{'PASS' if row['reverse'] else 'n/a'} |")
    (DEMO_OUT / "plonk-zkey-oracle.json").write_text(json.dumps(binary_rows, indent=2) + "\n", encoding="utf-8")
    lines.extend(["", "## 10. Application zkeys", "",
                  "Both curves passed mixed PLONK batches of four proofs per application "
                  "and rejected a changed opening in either group.", "",
                  "| Circuit | R1CS | Protocol | Domain | Runtime B | CREATE gas | Verify gas |",
                  "|---|---:|---|---:|---:|---:|---:|"])
    for app in applications:
        evm = app.get("evm", {})
        lines.append(f"| {app['name']} | {app['constraints']} | {app['protocol']} | {app['domain']} | "
                     f"{evm.get('runtimeBytes', 'n/a')} | {evm.get('createGas', 'n/a')} | "
                     f"{evm.get('verifyGas', 'n/a')} |")
    summary_path = DEMO_OUT / "zk-oracle-summary.md"
    summary_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    # Emit only after all cross-verifiers, tamper tests and EVM calls have succeeded.
    def contract(case, row):
        return dict(case=case, **{k: row[k] for k in
                    ("protocol", "runtimeBytes", "createGas", "verifyGas", "negativeRejected")})

    bls_contracts = [contract(r["name"], r["evm"]) for r in
                     [*bls_rows, *bls_plonk["rows"], *applications]
                     if r.get("evm", {}) and r["evm"].get("curve") == "bls12381"]
    bn_contracts = [contract("/".join(d.relative_to(scratch).parts), row) for d, row in evm_results.items()]
    bn_contracts += [contract(r["name"], r["evm"]) for r in applications if r["curve"] == "bn128"]
    bn_contracts += [contract(name, row) for name, row in plonk_results["contracts"].items()]
    results = {
        "snarkjs": SNARKJS_VERSION, "eip197": len(eip_res),
        "contracts": {"bn128": bn_contracts, "bls12381": bls_contracts},
        "applications": applications,
        "additional_suites": {
            "bn128_groth16": {"forward": [r["circuit"] for r in dir_a], "reverse": ["mul-public-1"]},
            "bls12381_groth16": {"both": [r["name"] for r in bls_rows if "contributed" in r]},
            "bn128_plonk": {"forward": [r["circuit"] for r in plonk_results["rows"]], "reverse": plonk_results["reverse"]},
            "bls12381_plonk": {"forward": [r["name"] for r in bls_plonk["rows"]], "reverse": [bls_plonk["reverse"]]},
        },
        "binary_plonk": [{k: r[k] for k in ("name", "curve", "reverse", "fixed_sha256")} for r in binary_rows],
    }
    (DEMO_OUT / "zk-oracle.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(f"\nALL ORACLES PASSED! Summary written to {summary_path}")


if __name__ == "__main__":
    main()
