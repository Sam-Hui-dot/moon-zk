import json
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
FIXTURES_DIR = ROOT / "demo" / "fixtures" / "snarkjs_external"

CIRCUIT_PRESETS = [
    {
        "id": "cubic",
        "title": "Cubic Equation (x^3 + x + 5 = y)",
        "tag": "Classic",
        "description": "Vitalik's canonical R1CS/QAP example: prove knowledge of secret x satisfying x^3 + x + 5 = y without revealing x.",
        "fields": [{"key": "x", "label": "Secret x", "default": "3"}],
    },
    {
        "id": "factor",
        "title": "Finite-Field Product (a * b = N)",
        "tag": "Privacy",
        "description": "Prove a*b = N in BN254 Fr with a and b different from 1. The product is modulo the field order.",
        "fields": [
            {"key": "a", "label": "Secret factor a", "default": "17"},
            {"key": "b", "label": "Secret factor b", "default": "23"},
        ],
    },
    {
        "id": "mimc7",
        "title": "MiMC-7 Hash Preimage",
        "tag": "Hash ZK",
        "description": "10-round algebraic MiMC-7 permutation over BN254 F_r: prove knowledge of (preimage, key) hashing to public digest.",
        "fields": [
            {"key": "preimage", "label": "Secret preimage", "default": "12345"},
            {"key": "key", "label": "Secret key", "default": "67890"},
        ],
    },
    {
        "id": "merkle_mimc",
        "title": "2-Level MiMC Merkle Membership",
        "tag": "Merkle",
        "description": "Prove that a secret leaf belongs to a public MiMC-7 Merkle root via boolean direction selectors and conditional swaps.",
        "fields": [
            {"key": "leaf", "label": "Secret leaf", "default": "111"},
            {"key": "sibling0", "label": "Sibling level 0", "default": "222"},
            {"key": "sibling1", "label": "Sibling level 1", "default": "333"},
        ],
    },
    {
        "id": "range8",
        "title": "8-Bit Range Proof + Commitment",
        "tag": "Range",
        "description": "Prove secret value lies in [0, 255] via 8 boolean bit constraints while matching a public MiMC-7 commitment H(value, salt).",
        "fields": [
            {"key": "value", "label": "Secret value (0..255)", "default": "173"},
            {"key": "salt", "label": "Secret salt", "default": "9999"},
        ],
    },
    {
        "id": "poseidon_merkle",
        "title": "4-Level Poseidon Merkle Membership",
        "tag": "Merkle",
        "description": "Prove knowledge of a secret leaf and authentication path for a public Poseidon Merkle root.",
        "fields": [
            {"key": "leaf", "label": "Secret leaf", "default": "1234567"},
            *(
                {"key": f"sibling{i}", "label": f"Sibling level {i}", "default": str(value)}
                for i, value in enumerate((11, 22, 33, 44))
            ),
            *(
                {"key": f"dir{i}", "label": f"Direction level {i} (0 or 1)", "default": str(value)}
                for i, value in enumerate((1, 0, 1, 0))
            ),
        ],
    },
    {
        "id": "poseidon_commit",
        "title": "Poseidon Commitment + 16-Bit Range",
        "tag": "Privacy",
        "description": "Prove knowledge of a Poseidon commitment opening and a 16-bit amount.",
        "fields": [
            {"key": "preimage", "label": "Secret preimage", "default": "987654321"},
            {"key": "key", "label": "Secret key", "default": "123456789"},
            {"key": "value", "label": "Secret amount (0..65535)", "default": "2500"},
        ],
    },
    {
        "id": "eddsa_poseidon",
        "title": "Private Baby Jubjub EdDSA Signature",
        "tag": "Signature",
        "description": "Prove knowledge of a valid signature under a public key and message. Leave every field blank to use the fixed sample signature.",
        "fields": [
            {"key": key, "label": label, "default": ""}
            for key, label in (
                ("ax", "Public key Ax"), ("ay", "Public key Ay"),
                ("message", "Public message"), ("rx", "Private signature Rx"),
                ("ry", "Private signature Ry"), ("s", "Private signature S"),
            )
        ],
    },
]


def main() -> None:
    cmd = ["moon", "build", "--target", "js", "--release", "--deny-warn", "web"]
    print("Running:", " ".join(cmd))
    subprocess.run(cmd, cwd=ROOT, check=True)

    built_js = ROOT / "_build" / "js" / "release" / "build" / "web" / "web.js"
    if not built_js.exists():
        raise FileNotFoundError(f"Expected JS build artifact not found: {built_js}")

    DOCS.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ROOT / "LICENSE", DOCS / "LICENSE")
    shutil.copy2(ROOT / "NOTICE", DOCS / "NOTICE")
    target_js = DOCS / "moon-zk.js"
    header = (
        "// Sam-Hui-dot/moon-zk browser bundle — Apache-2.0.\n"
        "// Links portions of moonbitlang/core (Apache-2.0) and embedded third-party components.\n"
        "// Ethereum KZG Ceremony: 64 G1 + 1 G2 monomial points from ethereum/c-kzg-4844\n"
        "// src/trusted_setup.txt (Apache-2.0).\n"
        "// Full license text: ./LICENSE | Third-party notices: ./NOTICE\n"
    )
    cells = json.loads((ROOT / "demo/fixtures/studio/cells.json").read_text(encoding="utf-8"))
    packed = "".join([*cells["g1"], cells["tau64"], cells["commitment"], *cells["proofs"]])
    header += f"globalThis.MOON_ZK_CELL_DATA = {json.dumps(packed)};\n"
    target_js.write_text(header + built_js.read_text(encoding="utf-8"), encoding="utf-8")
    print(f"Wrote {target_js} ({target_js.stat().st_size} bytes) + docs/LICENSE + docs/NOTICE")

    external_fixture = None
    vk_file = FIXTURES_DIR / "verification_key.json"
    pub_file = FIXTURES_DIR / "public.json"
    proof_file = FIXTURES_DIR / "proof.json"
    if vk_file.exists() and pub_file.exists() and proof_file.exists():
        external_fixture = {
            "title": "Official snarkjs@0.7.4 Groth16 Proof (7 * 13 = 91)",
            "vk": json.loads(vk_file.read_text(encoding="utf-8")),
            "public": json.loads(pub_file.read_text(encoding="utf-8")),
            "proof": json.loads(proof_file.read_text(encoding="utf-8")),
        }

    presets_js = DOCS / "presets.js"
    payload = {
        "circuits": CIRCUIT_PRESETS,
        "externalSnarkjs": external_fixture,
    }
    presets_js.write_text(
        "globalThis.MOON_ZK_PRESETS = " + json.dumps(payload, ensure_ascii=False) + ";\n",
        encoding="utf-8",
    )
    print(f"Wrote {presets_js} ({presets_js.stat().st_size} bytes)")

    smoke = r"""
const webcrypto = require('node:crypto').webcrypto;
const requests = [];
globalThis.window = {
  crypto: { getRandomValues(bytes) {
    webcrypto.getRandomValues(bytes);
    requests.push(Buffer.from(bytes));
    return bytes;
  } },
};
require('./docs/moon-zk.js');
require('./docs/presets.js');
const Z = globalThis.MoonZk;
const blsPair = Z.eip2537(0x0f, '00'.repeat(384));
const blsMap = Z.eip2537(0x11, '00'.repeat(128));
if (!blsPair.ok || blsPair.hex !== '00'.repeat(31) + '01' || !blsMap.ok ||
    !/^[0-9a-f]{512}$/.test(blsMap.hex) || Z.eip2537(0x0f, '00').ok) {
  throw new Error('BLS12-381 precompile browser smoke check failed');
}
console.log('WEB_SMOKE_OK BLS12-381 pairing, map Fp2 and malformed length');
const beacon = Z.blsSignatureDemo('626561636f6e');
const changed = Z.blsSignatureDemo('626561636f6e00', '626561636f6e');
if (!beacon.ok || !beacon.verified || !/^[0-9a-f]{192}$/.test(beacon.aggregate) ||
    !changed.ok || changed.verified || beacon.aggregate !== changed.aggregate) {
  throw new Error('Beacon BLS aggregate browser smoke check failed');
}
console.log('WEB_SMOKE_OK Beacon BLS sign, aggregate and tamper detection');
for (const c of globalThis.MOON_ZK_PRESETS.circuits) {
  const params = {};
  for (const f of c.fields) if (f.default !== '') params[f.key] = f.default;
  const requestCount = requests.length;
  const okRes = Z.proveCircuit(c.id, params, { tamper: false });
  if (!okRes.ok || !okRes.verified) throw new Error('web proveCircuit failed for ' + c.id + ': ' + okRes.error);
  if (!okRes.r1cs_svg.includes('moon-zk-r1cs')) throw new Error('missing r1cs svg for ' + c.id);
  if (!okRes.pairing_svg.includes('moon-zk-pairing')) throw new Error('missing pairing svg for ' + c.id);
  const badRes = Z.proveCircuit(c.id, params, { tamper: true });
  if (!badRes.ok || badRes.verified) throw new Error('tampered proof was not rejected for ' + c.id);
  const entropy = requests.slice(requestCount);
  if (entropy.length !== 4 || entropy.some(b => b.length !== 2048) ||
      new Set(entropy.map(b => b.toString('hex'))).size !== 4) {
    throw new Error('separate fresh setup/proof entropy missing for ' + c.id);
  }
  if (JSON.stringify(okRes.vk) === JSON.stringify(badRes.vk)) {
    throw new Error('local setup reused the verification key for ' + c.id);
  }
  console.log('WEB_SMOKE_OK', c.id, 'constraints=' + okRes.summary.num_constraints, 'verified=true', 'tamper=false');
}
const plonk = Z.proveCircuit('cubic', {}, { protocol: 'plonk' });
const reblinded = Z.proveCircuit('cubic', {}, { protocol: 'plonk' });
const other = Z.proveCircuit('factor', {}, { protocol: 'plonk' });
const invalid = Z.proveCircuit('cubic', {}, { protocol: 'plonk', tamper: true });
if (!plonk.verified || !other.verified || !reblinded.verified || invalid.verified ||
    JSON.stringify(plonk.vk.X_2) !== JSON.stringify(other.vk.X_2) ||
    JSON.stringify(plonk.vk) !== JSON.stringify(reblinded.vk) ||
    JSON.stringify(plonk.proof) === JSON.stringify(reblinded.proof)) {
  throw new Error('PLONK browser SRS, blinding or tamper check failed');
}
if (!Z.verifySnarkjs(plonk.vk, plonk.public, plonk.proof).verified) {
  throw new Error('PLONK browser bundle verification failed');
}
console.log('WEB_SMOKE_OK PLONK cubic/factor same_srs=true reblinded=true tamper=rejected');
// Exercise the same dispatch script as the page, including its default BN254 path.
globalThis.self = globalThis;
globalThis.importScripts = file => require('./docs/' + file);
require('./docs/prover-worker.js');
function dispatch(data) {
  let result;
  self.postMessage = value => { result = value; };
  const start = performance.now();
  self.onmessage({ data });
  if (!result) throw new Error('Worker returned no result');
  if (data.demo && result.ok) console.log('WORKER_MS', data.demo, (performance.now() - start).toFixed(1));
  return result;
}
if (!dispatch({ circuit: 'cubic', params: {}, options: {} }).verified) throw new Error('Worker fallback failed');
const before = requests.length;
const groth = dispatch({ demo: 'groth16' });
if (!groth.ok || !groth.verified || !groth.tamperRejected || groth.proof.curve !== 'bls12381' ||
    groth.public[0] !== '35') throw new Error('BLS Groth16 worker failed: ' + JSON.stringify(groth));
console.log('WEB_SMOKE_OK BLS Groth16 cubic verified=true changed_pi_a=rejected');
const shared = dispatch({ demo: 'plonk' });
if (!shared.ok || shared.circuits.length !== 2 ||
    shared.circuits.some(r => !r.verified || !r.tamperRejected || r.proof.curve !== 'bls12381' ||
      !/^[0-9a-f]{192}$/.test(r.tauG2)) ||
    shared.circuits.map(r => r.circuit).join() !== 'cubic,factor' ||
    shared.circuits.map(r => r.public[0]).join() !== '35,91' ||
    shared.circuits[0].tauG2 !== shared.circuits[1].tauG2) {
  throw new Error('BLS PLONK worker failed: ' + JSON.stringify(shared));
}
const fresh = requests.slice(before);
if (fresh.length !== 5 || fresh.some(b => b.length !== 2048) ||
    new Set(fresh.map(b => b.toString('hex'))).size !== 5) throw new Error('BLS entropy reuse');
console.log('WEB_SMOKE_OK BLS PLONK cubic/factor same_srs=true changed_Wxi=rejected');
const fs = require('node:fs');
const assert = require('node:assert/strict');
const hash = require('node:crypto').createHash('sha256');
for (let i = 1; i <= 4096; i++) {
  const field = Buffer.alloc(32);
  field.writeUInt32BE(i, 28);
  hash.update(field);
}
const digest = hash.digest('hex');
function checkExport(row) {
  assert.match(row.solidity, /function verifyProof\(/);
  const args = JSON.parse(row.calldata);
  assert.deepEqual(args.at(-1), row.public);
  if (row.proof.curve === 'bls12381') {
    for (const addr of ['0x0b', '0x0c', '0x0f']) assert.ok(row.solidity.includes('staticcall(gas(), ' + addr));
    assert.match(row.solidity, /contract Bls(Groth16|Plonk)Verifier/);
  }
}
[groth, ...shared.circuits].forEach(checkExport);
console.log('WEB_SMOKE_OK Pectra contracts and calldata 3/3');
const read = file => new Uint8Array(fs.readFileSync('demo/fixtures/studio/' + file));
for (const curve of ['bn128', 'bls12381']) {
  for (const protocol of ['groth16', 'plonk']) {
    const zkey = read(curve + '-' + protocol + '.zkey');
    const witness = () => read(curve + '.wtns');
    const send = (key, wtns) => dispatch({demo: 'proveZkey', curve, protocol, zkey: key, wtns});
    const input = witness();
    const proof = send(zkey, input);
    assert.ok(proof.ok && proof.verified, proof.error);
    assert.ok(input.every(b => !b));
    assert.equal(proof.curve, curve);
    assert.equal(proof.protocol, protocol);
    assert.deepEqual(proof.public, ['91']);
    checkExport(proof);
    const bad = witness();
    bad[108] ^= 1;
    assert.equal(send(zkey, bad).ok, false);
    assert.equal(send(zkey.slice(0, -1), witness()).ok, false);
    assert.equal(send(zkey, witness().slice(0, -1)).ok, false);
    assert.equal(Z.proveZkey(curve, protocol, zkey, witness()).verified, true);
    console.log('WEB_SMOKE_OK proveZkey', curve, protocol, 'verified=true changed_signal/truncated_key/truncated_witness=rejected');
  }
}
assert.equal(dispatch({demo: 'proveZkey'}).ok, false);
assert.equal(dispatch({demo: 'unknown'}).ok, false);
for (const count of [64, 65, 96]) {
  const cells = dispatch({ demo: 'peerdas', count });
  if (!cells.ok || !cells.matched || !cells.shortRejected || !cells.damagedRejected ||
      !cells.proofRejected || cells.sha256 !== digest || !/^[0-9a-f]{96}$/.test(cells.commitment) ||
      ![cells.recoveryMs, cells.shortMs, cells.invalidMs].every(v => Number.isFinite(v) && v >= 0) || cells.total !== 128 ||
      cells.sample.length !== count || cells.sample.some((x, i, a) => x < 0 || x >= 128 || (i && a[i-1] >= x))) {
    throw new Error('PeerDAS worker failed: ' + JSON.stringify(cells));
  }
  console.log('WEB_SMOKE_OK PeerDAS sampled=' + count, 'matched=128 authenticated=true short_63/damaged/proof=rejected');
}
const short = dispatch({ demo: 'peerdas', count: 63 });
if (short.ok || !short.error.includes('64 to 128')) throw new Error('PeerDAS threshold check failed');
globalThis.window.crypto = undefined;
assert.equal(Z.proveZkey('bn128', 'groth16', read('bn128-groth16.zkey'), read('bn128.wtns')).ok, false);
if (Z.blsGroth16Demo().ok || Z.blsPlonkDemo().ok) throw new Error('BLS proving without Web Crypto');
if (Z.proveCircuit('cubic').ok) throw new Error('proving succeeded without Web Crypto');
console.log('WEB_SMOKE_OK missing_web_crypto rejected=true');
const ext = globalThis.MOON_ZK_PRESETS.externalSnarkjs;
if (ext) {
  const vr = Z.verifySnarkjs(ext.vk, ext.public, ext.proof);
  if (!vr.ok || !vr.verified) throw new Error('external snarkjs verify failed: ' + vr.error);
  console.log('WEB_SMOKE_OK external_snarkjs verified=true');
}
"""
    subprocess.run(["node", "-e", smoke], cwd=ROOT, check=True)


if __name__ == "__main__":
    main()
