"""Application witnesses for the independent snarkjs oracle (demo inputs only)."""

import hashlib
import json
import subprocess
import tempfile
import struct
from pathlib import Path

from verify_zk import (BLS_FR, DEMO_OUT, FR_MODULUS, ROOT, CeremonyCircuit,
                       Iden3Fixture, bls_evm_oracle, evm_oracle, run_ceremony, run_cli)


def poseidon_parameters(prime):
    """Field-specific Grain constants and Cauchy matrix from poseidon.mbt."""
    bits = prime.bit_length()
    state = [int(b) for b in f"{1:02b}{0:04b}{bits:012b}{3:012b}{8:010b}{57:010b}"] + [1] * 30

    def bit():
        b = state[62] ^ state[51] ^ state[38] ^ state[23] ^ state[13] ^ state[0]
        state.pop(0)
        state.append(b)
        return b

    def constant():
        while True:
            x = 0
            for _ in range(bits):
                while not bit():
                    bit()
                x = 2 * x + bit()
            if x < prime:
                return x

    for _ in range(160):
        bit()
    rc = [constant() for _ in range(195)]
    mds = [[pow(i + 3 + j, -1, prime) for j in range(3)] for i in range(3)]
    return rc, mds


def bls_poseidon(*, merkle=False, leaf=1234567) -> Iden3Fixture:
    """Two chained Fr compressions or an eight-level private Merkle path."""
    rc, mds = poseidon_parameters(BLS_FR)
    private = [1234567, 789]
    if merkle:
        private = [leaf, *range(11, 89, 11), *([1, 0] * 4)]
    wires, rows = [1, 0, *private], []

    def value(lc):
        return sum(wires[i] * k for i, k in lc) % BLS_FR

    def product(a, b):
        if all(i == 0 for i, _ in a + b):
            return [(0, value(a) * value(b) % BLS_FR)]
        out = [(len(wires), 1)]
        wires.append(value(a) * value(b) % BLS_FR)
        rows.append((a, b, out))
        return out

    def compress(left, right):
        lanes = [[], left, right]
        for r in range(65):
            for j in range(3):
                x = lanes[j] + [(0, rc[3 * r + j])]
                if j == 0 or r < 4 or r >= 61:
                    x2 = product(x, x)
                    x = product(product(x2, x2), x)
                lanes[j] = x
            mixed = []
            for row in mds:
                # Explicit linear wires keep partial rounds narrow. Write L*1=0
                # so the 0.7.4 constant-factor PLONK branch cannot flip the RHS.
                terms = [(i, k * m) for lane, m in zip(lanes, row) for i, k in lane]
                inputs = [(i, k) for i, k in terms if i]
                inputs.append((0, sum(k for i, k in terms if not i) % BLS_FR))
                out = len(wires)
                wires.append(value(inputs))
                rows.append((inputs + [(out, -1)], [(0, 1)], []))
                mixed.append([(out, 1)])
            lanes = mixed
        return lanes[0]

    if merkle:
        # Same private path and convention as the BN254 demo. A one puts
        # the current node on the left. Constrain the bit and both outputs.
        digest = [(2, 1)]
        expected = private[0]
        for level in range(8):
            sibling = [(3 + level, 1)]
            direction = [(11 + level, 1)]
            rows.append((direction, direction + [(0, -1)], []))
            delta = product(direction, digest + [(3 + level, -1)])
            left = sibling + delta
            right = digest + [(delta[0][0], -1)]
            digest = compress(left, right)

            # Direct numeric evaluation checks the path convention and
            # root independently of the witness and linear combinations.
            pair = [expected, private[level + 1]]
            if level % 2:
                pair.reverse()
            state = [0, *pair]
            for r in range(65):
                for j in range(3):
                    x = (state[j] + rc[3 * r + j]) % BLS_FR
                    state[j] = pow(x, 5, BLS_FR) if j == 0 or r < 4 or r >= 61 else x
                state = [sum(x * k for x, k in zip(state, row)) % BLS_FR for row in mds]
            expected = state[0]
            assert value(digest) == expected
    else:
        digest = compress(compress([], [(2, 1)]), [(3, 1)])
    wires[1] = value(digest)
    rows.append((digest + [(1, -1)], [(0, 1)], []))
    name = "bls_poseidon_merkle_d8" if merkle else "bls_poseidon"
    return Iden3Fixture(name, 1, 0, len(private), wires, rows)


def bn_fixture(cli: Path, directory: Path, name: str, *flags) -> Iden3Fixture:
    """Read the library's own canonical export and normalize its linear rows."""
    run_cli(cli, "prove", name, *flags, "--local-setup", "--out-dir", str(directory),
            "--out-witness", str(directory / "input.wtns"))
    summary = json.loads((directory / "summary.json").read_text())
    data = (directory / "circuit.r1cs").read_bytes()
    witness = (directory / "input.wtns").read_bytes()
    # iden3 v1/v2, section 2 after the fixed-width header and two section tags.
    assert data[:4] == b"r1cs" and witness[:4] == b"wtns"
    wires = [int.from_bytes(witness[i:i+32], "little") for i in range(76, len(witness), 32)]
    assert len(wires) == summary["num_wires"] and wires[0] == 1
    pos = 100

    def read_lc():
        nonlocal pos
        n, = struct.unpack_from("<I", data, pos)
        pos += 4
        result = {}
        for _ in range(n):
            wire, coeff = struct.unpack_from("<I32s", data, pos)
            pos += 36
            result[wire] = int.from_bytes(coeff, "little")
        return result

    rows, shared, pivots = [], {}, {}

    def short(lc):
        # Reuse a constrained wire for wide Poseidon inputs across x² and x⁵.
        if len(lc) < 4:
            return list(lc.items())
        key = tuple(sorted(lc.items()))
        if key not in shared:
            out = len(wires)
            shared[key] = out
            wires.append(sum(wires[i] * c for i, c in key) % FR_MODULUS)
            # Eliminate previous linear equalities in wire order. The MDS
            # recurrence then uses a few previous outputs instead of a dense
            # sum of all partial rounds. Every new wire has its own equality.
            equation = dict(key)
            equation[out] = -1
            for i in sorted(lc.keys() - {0}):
                if i not in pivots:
                    if i in equation:
                        inv = pow(equation[i], -1, FR_MODULUS)
                        pivots[i] = [(j, k * inv % FR_MODULUS) for j, k in equation.items()]
                        break
                    continue
                scale = equation.get(i, 0)
                for j, coeff in pivots[i]:
                    equation[j] = (equation.get(j, 0) - scale * coeff) % FR_MODULUS
                equation = {j: v for j, v in equation.items() if v}
            rows.append((list(equation.items()), [(0, 1)], []))
        return [(shared[key], 1)]

    for _ in range(summary["num_constraints"]):
        a, b, c = read_lc(), read_lc(), read_lc()
        if not a.keys() - {0} or not b.keys() - {0}:
            # snarkjs 0.7.4 joins +C for constant factors. Emit (kA-C)*1=0.
            if not a.keys() - {0}:
                a, b = b, a
            linear = [(i, (a.get(i, 0) * b.get(0, 0) - c.get(i, 0)) % FR_MODULUS)
                      for i in sorted(a.keys() | c.keys())]
            rows.append(([(i, k) for i, k in linear if k], [(0, 1)], []))
        else:
            rows.append((short(a), short(b), list(c.items())))
    assert pos == 100 + struct.unpack_from("<Q", data, 92)[0]
    case = Iden3Fixture(name, summary["num_public"], 0,
                        summary["num_wires"] - 1 - summary["num_public"], wires, rows)
    assert case.public == summary["public_inputs"]
    return case


KEYS = DEMO_OUT / "application-keys"
CASES = {
    "bn128": ("poseidon_merkle_d8", "eddsa_poseidon"),
    "bls12381": ("bls_poseidon", "bls_poseidon_merkle_d8"),
}


def verify_pair(cli, cache, case, curve, protocol, ptau, *, keys=KEYS):
    plonk = protocol == "plonk"
    bn = curve == "bn128"
    directory = case.r1cs.parent
    key = directory / "snarkjs-plonk.zkey" if plonk else case.zkey
    if plonk:
        subprocess.run(["node", ROOT / "demo/verify_plonk.cjs", cache, "setup", ptau,
                        case.r1cs, case.witness, directory], check=True, timeout=600)
    prefix = ("plonk-" if plonk else "") if bn else ("bls-plonk-" if plonk else "bls-groth16-")
    moon = directory / protocol
    flags = ["--solidity"] if (plonk or not bn) else []
    run_cli(cli, prefix + "prove-zkey", str(key), "--witness", str(case.witness),
            "--out-dir", str(moon), "--check-roundtrip", *flags, timeout=600)
    assert json.loads((moon / "public.json").read_text()) == case.public
    if plonk and case.name == "bls_poseidon_merkle_d8":
        # Keep all other witness wires fixed. Each level must reject both
        # a flipped direction and a non-Boolean selector before producing files.
        original = case.witness.read_bytes()
        for level in range(8):
            pos = 76 + 32 * (11 + level)
            for bit in (level % 2, 2):
                bad = directory / "bad-path.wtns"
                bad.write_bytes(original[:pos] + bit.to_bytes(32, "little") + original[pos + 32:])
                invalid = directory / "invalid"
                run_cli(cli, prefix + "prove-zkey", str(key), "--witness", str(bad),
                        "--out-dir", str(invalid), expected=2)
                assert not invalid.exists()
    reference = directory / ("reference-" + protocol)
    reference.mkdir()
    subprocess.run(["node", ROOT / "demo/application_oracle.cjs", cache, protocol,
                    key, case.witness, moon, reference], check=True, timeout=600)
    verify = [prefix + "verify", str(moon / "verification_key.json")]
    signals = str(moon / "public.json")
    proof = str(reference / "proof.json")
    run_cli(cli, *verify, signals, proof)
    run_cli(cli, *verify, signals, str(reference / "tampered.json"), expected=1)
    for i in range(len(case.public)):
        run_cli(cli, *verify, str(reference / f"changed-{i}.json"), proof, expected=1)
    domain = 1 << (case.constraints + len(case.public)).bit_length()
    row = dict(name=case.name, curve=curve, protocol=protocol, constraints=case.constraints,
               wires=case.wires, domain=domain)
    if plonk:
        info = json.loads(run_cli(cli, prefix + "inspect-zkey", str(key), "--format", "json"))
        row.update(domain=info["domain_size"], gates=info["num_constraints"])
        assert info["num_variables"] - info["num_additions"] == case.wires
    if bn:
        row["evm"] = evm_oracle(cache, moon)[moon]
        del row["evm"]["directory"]
    else:
        row["evm"] = bls_evm_oracle(cache, moon)[moon]
        del row["evm"]["directory"]
    for field, source in [("key", key), ("witness", case.witness)]:
        data = source.read_bytes()
        target = keys / f"{case.name}-{protocol}{source.suffix}"
        target.write_bytes(data)
        row[field] = target.name
        row[field + "_sha256"] = hashlib.sha256(data).hexdigest()
    print(f"  [PASS] {case.name} {protocol} {case.constraints} R1CS, domain {row['domain']}, "
          "zkey/wtns round trips, VK equality, bidirectional proofs and tamper rejection", flush=True)
    return row


def verify_applications(cli, cache):
    """Create fresh two-contributor keys. Keep only public demo benchmark inputs."""
    print("=== Application circuits / two curves / two proof systems ===", flush=True)
    KEYS.mkdir(parents=True, exist_ok=True)
    rows = []
    with tempfile.TemporaryDirectory(prefix="application-", dir=DEMO_OUT) as temp:
        for curve, names in CASES.items():
            directory = Path(temp) / curve
            directory.mkdir()
            cases = []
            for name in names:
                if curve == "bn128":
                    fixture = bn_fixture(cli, directory / ("original-" + name), name)
                    prime = FR_MODULUS
                    assert len(fixture.constraints) >= 1500
                else:
                    fixture = bls_poseidon(merkle=name.endswith("_merkle_d8"))
                    prime = BLS_FR
                    assert fixture.name == name
                    if name.endswith("_merkle_d8"):
                        assert 2000 <= len(fixture.constraints) <= 3500
                    else:
                        assert len(fixture.constraints) == 868
                r1cs, witness = fixture.write(directory / name, prime)
                cases.append(CeremonyCircuit(name, len(fixture.constraints), len(fixture.witness),
                                             fixture.public, r1cs, witness))
            run_ceremony(cache, directory, cases, curve, 14 if curve == "bn128" else 13)
            batch = []
            for case in cases:
                for protocol in ("groth16", "plonk"):
                    rows.append(verify_pair(cli, cache, case, curve, protocol, directory / "prepared.ptau"))
                path = case.r1cs.parent / "reference-plonk" / "batch.json"
                group = json.loads(path.read_text())
                assert len(group) == 4 and all(signals == case.public for _, signals, _ in group)
                batch.extend(group)
            assert len(batch) == len({json.dumps(p, sort_keys=True) for _, _, p in batch}) == 8
            assert batch[0][0] != batch[4][0] and batch[0][0]["X_2"] == batch[4][0]["X_2"]
            target = KEYS / f"{curve}-batch.json"
            target.write_text(json.dumps(batch), encoding="utf-8")
            prefix = "" if curve == "bn128" else "bls-"
            assert run_cli(cli, prefix + "plonk-verify-batch", str(target)) == "true"
            for index in (0, 4):
                changed = json.loads(target.read_text())
                changed[index][2]["Wxi"] = changed[index][2]["A"]
                bad = directory / "changed-batch.json"
                bad.write_text(json.dumps(changed))
                assert run_cli(cli, prefix + "plonk-verify-batch", str(bad), expected=1) == "false"
            rows[-1]["batch_sha256"] = hashlib.sha256(target.read_bytes()).hexdigest()
            print(f"  [PASS] {curve} eight distinct snarkjs application proofs in one batch", flush=True)
    (KEYS / "manifest.json").write_text(json.dumps(rows, indent=2) + "\n", encoding="utf-8")
    return rows
