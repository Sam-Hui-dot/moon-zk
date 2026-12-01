import json
import os
import platform
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEMO_OUT = ROOT / "demo" / "out"
FIXTURES_DIR = ROOT / "demo" / "fixtures" / "snarkjs_external"
SNARKJS_CACHE = ROOT / "demo" / ".snarkjs-cache"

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
    bin_path = native_bin()
    if not bin_path.exists():
        subprocess.run(
            ["moon", "build", "--target", "native", "--release", "--deny-warn", "cmd/main"],
            cwd=ROOT,
            check=True,
        )
    if not bin_path.exists():
        raise FileNotFoundError(f"Native CLI binary not found: {bin_path}")
    return bin_path


def ensure_snarkjs() -> Path:
    pkg_dir = SNARKJS_CACHE / "node_modules" / "snarkjs"
    if not pkg_dir.exists():
        SNARKJS_CACHE.mkdir(parents=True, exist_ok=True)
        npm_cmd = "npm.cmd" if platform.system() == "Windows" else "npm"
        subprocess.run(
            [npm_cmd, "install", "--no-save", "--no-audit", "--no-fund", "snarkjs@0.7.4"],
            cwd=SNARKJS_CACHE,
            check=True,
        )
    return SNARKJS_CACHE


def verify_eip197_vectors(cli: Path) -> list[dict]:
    print("=== [1/3] Ethereum EIP-197 Pairing Oracle ===")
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


def verify_snarkjs_direction_a(cli: Path, cache: Path) -> list[dict]:
    print("=== [2A/3] Direction A: moon-zk prove -> official snarkjs.groth16.verify ===")
    node_script = r"""
const fs = require('fs');
const snarkjs = require('snarkjs');
const ffjavascript = require('ffjavascript');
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
  console.log('SNARKJS_VERIFY_OK');
  process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
"""
    results = []
    for name, extra_args in CIRCUITS:
        out_dir = DEMO_OUT / "circuits" / name
        out_dir.mkdir(parents=True, exist_ok=True)
        t0 = time.perf_counter()
        subprocess.run(
            [str(cli), "prove", name, "--out-dir", str(out_dir)] + extra_args,
            check=True,
            capture_output=True,
            text=True,
        )
        prove_ms = (time.perf_counter() - t0) * 1000.0
        proc = subprocess.run(
            ["node", "-e", node_script, str(out_dir)],
            cwd=cache,
            check=True,
            capture_output=True,
            text=True,
        )
        assert "SNARKJS_VERIFY_OK" in proc.stdout, proc.stdout + proc.stderr
        assert (out_dir / "Groth16Verifier.sol").read_text(encoding="utf-8").find("contract Groth16Verifier") >= 0
        assert (out_dir / "calldata.txt").read_text(encoding="utf-8").strip().startswith("[")
        assert (out_dir / "circuit.r1cs").read_bytes()[:4] == b"r1cs"
        assert (out_dir / "witness.wtns").read_bytes()[:4] == b"wtns"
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


def verify_snarkjs_direction_b(cli: Path, cache: Path) -> dict:
    print("=== [2B/3] Direction B: official snarkjs full Groth16 -> moon-zk verify ===")
    FIXTURES_DIR.mkdir(parents=True, exist_ok=True)
    # Build a real iden3 binary .r1cs + .wtns for x * y = out (x=7, y=13, out=91)
    # and run the full official snarkjs pipeline: powersOfTau -> phase2 -> zKey -> prove -> exportVK
    gen_script = r"""
const fs = require('fs');
const path = require('path');
const snarkjs = require('snarkjs');
const ffjavascript = require('ffjavascript');

function writeU32LE(bufs, v) { const b = Buffer.alloc(4); b.writeUInt32LE(v, 0); bufs.push(b); }
function writeU64LE(bufs, v) { const b = Buffer.alloc(8); b.writeBigUInt64LE(BigInt(v), 0); bufs.push(b); }
function writeFieldLE(bufs, val) {
  let x = BigInt(val);
  const b = Buffer.alloc(32);
  for (let i = 0; i < 32; i++) { b[i] = Number(x & 0xffn); x >>= 8n; }
  bufs.push(b);
}
function section(typeId, body) {
  const h = [];
  writeU32LE(h, typeId);
  writeU64LE(h, body.length);
  return Buffer.concat([...h, body]);
}

function buildR1csBuffer() {
  const r = 21888242871839275222246405745257275088548364400416034343698204186575808495617n;
  // Section 1: Header (n8=32, prime=r, nWires=4, nPubOut=1, nPubIn=0, nPrvIn=2, nLabels=4, mConstraints=1)
  const h1 = [];
  writeU32LE(h1, 32);
  writeFieldLE(h1, r);
  writeU32LE(h1, 4); // wires: 0=1, 1=out (pub), 2=a (priv), 3=b (priv)
  writeU32LE(h1, 1); // nPubOut
  writeU32LE(h1, 0); // nPubIn
  writeU32LE(h1, 2); // nPrvIn
  writeU64LE(h1, 4); // nLabels
  writeU32LE(h1, 1); // mConstraints
  const sec1 = section(1, Buffer.concat(h1));

  // Section 2: Constraints: wire[2] * wire[3] = wire[1]
  const c2 = [];
  // A: 1 term (wire 2, coeff 1)
  writeU32LE(c2, 1); writeU32LE(c2, 2); writeFieldLE(c2, 1n);
  // B: 1 term (wire 3, coeff 1)
  writeU32LE(c2, 1); writeU32LE(c2, 3); writeFieldLE(c2, 1n);
  // C: 1 term (wire 1, coeff 1)
  writeU32LE(c2, 1); writeU32LE(c2, 1); writeFieldLE(c2, 1n);
  const sec2 = section(2, Buffer.concat(c2));

  // Section 3: Wire2LabelId map
  const m3 = [];
  for (let i = 0; i < 4; i++) writeU64LE(m3, i);
  const sec3 = section(3, Buffer.concat(m3));

  const hdr = [Buffer.from('r1cs')];
  writeU32LE(hdr, 1); // version
  writeU32LE(hdr, 3); // nSections
  return Buffer.concat([...hdr, sec1, sec2, sec3]);
}

function buildWtnsBuffer(a, b) {
  const r = 21888242871839275222246405745257275088548364400416034343698204186575808495617n;
  const out = (BigInt(a) * BigInt(b)) % r;
  const h1 = [];
  writeU32LE(h1, 32);
  writeFieldLE(h1, r);
  writeU32LE(h1, 4);
  const sec1 = section(1, Buffer.concat(h1));

  const w2 = [];
  writeFieldLE(w2, 1n);
  writeFieldLE(w2, out);
  writeFieldLE(w2, BigInt(a));
  writeFieldLE(w2, BigInt(b));
  const sec2 = section(2, Buffer.concat(w2));

  const hdr = [Buffer.from('wtns')];
  writeU32LE(hdr, 2); // version
  writeU32LE(hdr, 2); // nSections
  return Buffer.concat([...hdr, sec1, sec2]);
}

(async () => {
  const outDir = process.argv[1];
  const tmpDir = path.join(outDir, '_tmp');
  fs.mkdirSync(tmpDir, { recursive: true });
  const r1csFile = path.join(tmpDir, 'mul.r1cs');
  const wtnsFile = path.join(tmpDir, 'mul.wtns');
  const ptau0 = path.join(tmpDir, 'pot4_0.ptau');
  const ptau1 = path.join(tmpDir, 'pot4_final.ptau');
  const zkeyFile = path.join(tmpDir, 'mul.zkey');

  fs.writeFileSync(r1csFile, buildR1csBuffer());
  fs.writeFileSync(wtnsFile, buildWtnsBuffer(7, 13));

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
  fs.rmSync(tmpDir, { recursive: true, force: true });
  console.log('SNARKJS_GENERATED_OK', JSON.stringify(publicSignals));
  process.exit(0);
})().catch((e) => { console.error(e); process.exit(1); });
"""
    proc = subprocess.run(
        ["node", "-e", gen_script, str(FIXTURES_DIR)],
        cwd=cache,
        check=True,
        capture_output=True,
        text=True,
    )
    assert "SNARKJS_GENERATED_OK" in proc.stdout, proc.stdout + proc.stderr

    vk_p = FIXTURES_DIR / "verification_key.json"
    pub_p = FIXTURES_DIR / "public.json"
    proof_p = FIXTURES_DIR / "proof.json"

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


def run_perf_benchmark(cli: Path) -> dict:
    print("=== [3/3] Multi-Backend Performance Benchmark ===")
    # Native bench
    t0 = time.perf_counter()
    subprocess.run([str(cli), "bench", "--iters", "3"], check=True, capture_output=True, text=True)
    native_total_ms = (time.perf_counter() - t0) * 1000.0

    # JS bundle bench (if docs/moon-zk.js exists)
    js_bundle = ROOT / "docs" / "moon-zk.js"
    js_ms = None
    if js_bundle.exists():
        js_bench = (
            "require('./docs/moon-zk.js');\n"
            "const t0 = performance.now();\n"
            "const r = globalThis.MoonZk.proveCircuit('cubic', { x: '3' });\n"
            "const dt = performance.now() - t0;\n"
            "if (!r.ok || !r.verified) throw new Error('JS bench verify failed');\n"
            "console.log(dt.toFixed(1));\n"
        )
        p = subprocess.run(["node", "-e", js_bench], cwd=ROOT, check=True, capture_output=True, text=True)
        js_ms = float(p.stdout.strip().splitlines()[-1])

    # Wasm CLI verify timing via node/wasm? Measure moon test --target wasm
    t0 = time.perf_counter()
    subprocess.run(["moon", "test", "--target", "wasm", "--deny-warn"], cwd=ROOT, check=True, capture_output=True, text=True)
    wasm_suite_ms = (time.perf_counter() - t0) * 1000.0

    print(f"  Native CLI bench (3x pairing+prove+verify): {native_total_ms:.1f} ms")
    if js_ms is not None:
        print(f"  JS Browser Studio cubic (setup+prove+verify): {js_ms:.1f} ms")
    print(f"  Wasm full 10-test suite (all 5 Groth16 circuits): {wasm_suite_ms:.1f} ms")
    return {
        "native_bench_3x_ms": round(native_total_ms, 1),
        "js_cubic_ms": js_ms,
        "wasm_full_suite_ms": round(wasm_suite_ms, 1),
    }


def main() -> None:
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    cli = ensure_native_cli()
    cache = ensure_snarkjs()

    eip_res = verify_eip197_vectors(cli)
    dir_a = verify_snarkjs_direction_a(cli, cache)
    dir_b = verify_snarkjs_direction_b(cli, cache)
    perf = run_perf_benchmark(cli)

    lines = [
        "# `moon-zk` External Oracle Verification Summary",
        "",
        "## 1. Ethereum EIP-197 Pairing Vectors",
        f"- Passed: **{len(eip_res)} / {len(eip_res)}** (including off-curve G1, non-canonical Fp, non-subgroup G2, non-identity pairing, and bad length).",
        "",
        "## 2. Bidirectional Official `snarkjs@0.7.4` Groth16 Cross-Verification",
        "",
        "### Direction A: `moon-zk` Prover -> Official `snarkjs.groth16.verify`",
        "| Circuit | Constraints | Wires | Native Prove+Verify (ms) | `snarkjs` Valid | Tamper Rejected |",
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
        "## 3. Multi-Backend Benchmark",
        f"- Native CLI (`3x` pairing + Groth16 prove + verify): **{perf['native_bench_3x_ms']} ms**",
        f"- Wasm full 10-test suite (including all 5 Groth16 circuits): **{perf['wasm_full_suite_ms']} ms**",
    ]
    if perf["js_cubic_ms"] is not None:
        lines.append(f"- Browser JS bundle (`cubic` setup + prove + verify): **{perf['js_cubic_ms']} ms**")

    summary_path = DEMO_OUT / "zk-oracle-summary.md"
    summary_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"\nALL ORACLES PASSED! Summary written to {summary_path}")


if __name__ == "__main__":
    main()
