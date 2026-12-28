"""Exercise the four batch commands against public multiplication fixtures."""
import json
import struct
import tempfile
from pathlib import Path

from bls_arithmetic_oracle import G1, P, group_add, group_mul
from verify_zk import DEMO_OUT, ROOT, ensure_native_cli, ensure_oracles, run_cli, run_node

FIX = ROOT / "demo/fixtures/studio"
PREFIX = {("bn128", "groth16"): "", ("bn128", "plonk"): "plonk-",
          ("bls12381", "groth16"): "bls-groth16-", ("bls12381", "plonk"): "bls-plonk-"}

CHECK = """
const assert = require('node:assert/strict');
const fs = require('node:fs');
const [protocol, key, dir] = process.argv.slice(1);
const snark = require('snarkjs');
const read = p => JSON.parse(fs.readFileSync(dir + '/' + p + '.json'));
(async () => {
    const vk = await snark.zKey.exportVerificationKey(key);
    assert.deepEqual(read('verification_key'), vk);
    for (let i = 1; i <= 3; i++) {
        const proof = read(i + '/proof');
        assert(await snark[protocol].verify(vk, read(i + '/public'), proof));
        assert.equal(await snark[protocol].verify(vk, read((i === 2 ? 1 : 2) + '/public'), proof), false);
    }
    process.exit(0);
})().catch(e => {console.error(e);process.exit(1)});
"""


def damaged(data, protocol):
    pos = 12
    for _ in range(struct.unpack_from("<I", data, 8)[0]):
        kind, size = struct.unpack_from("<IQ", data, pos)
        pos += 12
        if kind == (5 if protocol == "groth16" else 14):
            assert size >= 192
            break
        pos += size
    else:
        raise AssertionError("missing G1 table")

    def encode(point):
        return b"".join(((v << 384) % P).to_bytes(48, "little") for v in point)

    t = (0, 2)
    q = group_mul(G1, 2, 1)
    a, b = group_add(G1, t, 1), group_add(q, (0, P - 2), 1)
    assert group_mul(t, 3, 1) is None and group_add(a, b, 1) == group_add(G1, q, 1)
    for raw, reason in [(encode(t), "InvalidSubgroup"), (encode(a) + encode(b), "InvalidSubgroup"),
                        (P.to_bytes(48, "little"), "InvalidFieldElement"), (encode((1, 1)), "InvalidCurvePoint")]:
        yield data[:pos] + raw + data[pos+len(raw):], reason


def exercise(cli, cache, curve, protocol, prefix, tmp):
    key = FIX / f"{curve}-{protocol}.zkey"
    first = FIX / f"{curve}.wtns"
    second = tmp / "second.wtns"
    manifest = tmp / "paths.json"
    manifest.write_text(json.dumps(list(map(str, [first, second, first]))))
    out = tmp / "proofs"
    args = ("--batch", manifest, "--out-dir", out)
    command = prefix + "prove-zkey"
    bad = tmp / "bad.zkey"
    # Nonexistent witness 2 would fail later if the key were ever accepted.
    for data, message in [(key.read_bytes()[:10], "InvalidZkey"),
                          *(damaged(key.read_bytes(), protocol) if curve == "bls12381" else [])]:
        bad.write_bytes(data)
        err = run_cli(cli, command, bad, *args, expected=2)
        assert message in err and "witness " not in err and not out.exists(), err
    wires = bytearray(first.read_bytes())
    wires[76 + 64] = 8
    for invalid in (wires[:10], wires):
        second.write_bytes(invalid)
        err = run_cli(cli, command, key, *args, expected=2)
        assert "witness 2:" in err and not out.exists(), err
    wires[76 + 32] = 104
    second.write_bytes(wires)
    report = json.loads(run_cli(cli, command, key, *args))
    assert len(report["results"]) == 3 and all(r["verified"] for r in report["results"])
    assert (out / "1/proof.json").read_bytes() != (out / "3/proof.json").read_bytes()
    for i in (1, 2, 3):
        assert json.loads((out / str(i) / "public.json").read_text()) == ["104" if i == 2 else "91"]
        run_cli(cli, prefix + "verify", out / "verification_key.json",
                out / ("1" if i == 2 else "2") / "public.json", out / str(i) / "proof.json", expected=1)
    run_node(cache, CHECK, protocol, key, out)
    print("PASS batch", curve, protocol, flush=True)


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    cli, cache = ensure_native_cli(), ensure_oracles()
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    for (curve, protocol), prefix in PREFIX.items():
        with tempfile.TemporaryDirectory(dir=DEMO_OUT) as tmp:
            exercise(cli, cache, curve, protocol, prefix, Path(tmp))


if __name__ == "__main__":
    main()
