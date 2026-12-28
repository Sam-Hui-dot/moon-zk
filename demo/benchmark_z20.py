"""Serial fresh-process measurements. Run after verify_zk, prepare_original and verify_circom."""
import json
import platform
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

from application_circuits import KEYS, bls_poseidon, bn_fixture, poseidon_parameters
from audit_zkkit import TEMPLATES, build_inventory
from benchmark_z19 import read, sha
from verify_circom import OUT as CIRCOM, compile_case, compiler, kit_inputs
from test_batch import PREFIX
from verify_zk import BLS_FR, DEMO_OUT, FR_MODULUS, ROOT, ensure_native_cli, ensure_oracles, run_cli

OUT = DEMO_OUT / "z20"
SCOPE = ("Five serial rounds with rotated process order. N=1 and N=5 use the same first witness. "
         "Total is one load plus N prove and N verify calls. Wall includes startup, files and exit. "
         "snarkjs load is VK export only. Its prove calls decode further sections.")
TARGETS = ("native_1", "native_5", "snarkjs_1", "snarkjs_5")


def signature(i):
    """Public demo vectors only. Different nonces and messages under the demo key."""
    p = FR_MODULUS
    order = 2736030358979909402780800718157159386076813972158567259200215660948447373041
    x = 5299619240641551281634865583518297030282874472190772894086521144482721001553
    y = 16950150798460657717958625567821834550301663161624707787222815936182638968203

    def times(n):
        a, b = 0, 1
        for _ in range(n):
            k = 168696 * a * b * x * y
            a, b = ((a*y + b*x) * pow(1+k, -1, p) % p, (b*y - 168700*a*x) * pow(1-k, -1, p) % p)
        return a, b

    nonce, message = 29+i, 12345+i
    ax, ay = times(17)
    rx, ry = times(nonce)
    rc, mds = poseidon_parameters(p)
    h = int.from_bytes(b"moon-zk/eddsa/v1", "big")
    for word in [rx, ry, ax, ay, message]:
        state = [0, h, word]
        for r in range(65):
            s = [pow(v + rc[3*r+j], 5 if j == 0 or r < 4 or r >= 61 else 1, p)
                 for j, v in enumerate(state)]
            state = [sum(k*v for k, v in zip(row, s)) % p for row in mds]
        h = state[0]
    return {k: str(v) for k, v in dict(ax=ax, ay=ay, message=message, rx=rx, ry=ry,
                                        s=(nonce+17*h) % order).items()}


def make_inputs(cli, name, folder):
    paths = []
    if name in TEMPLATES:
        folder.mkdir()
        curve = "bls12381" if name == "bls_lt64" else "bn128"
        compiled = compile_case(compiler(), folder / "compiled", curve, name)
        js = compiled.r1cs.parent / f"{name}_js"
    for i in range(5):
        work = folder / str(i)
        work.mkdir(parents=True)
        if name == "eddsa_poseidon_original":
            inputs = work / "inputs.json"
            inputs.write_text(json.dumps(signature(i)))
            path = work / "demo.wtns"
            run_cli(cli, "prove", "eddsa_poseidon", "--inputs", inputs, "--local-setup",
                    "--out-dir", work / "out", "--out-witness", path)
        elif name == "poseidon_merkle_d8":
            case = bn_fixture(cli, work / "base", name, "--leaf", str(1234567+i))
            _, path = case.write(work / "normalized")
        elif name == "bls_poseidon_merkle_d8":
            case = bls_poseidon(merkle=True, leaf=1234567+i)
            _, path = case.write(work / "normalized", BLS_FR)
        elif name in TEMPLATES:
            data, public = kit_inputs(name, i)
            (work / "input.json").write_text(json.dumps(data))
            path = work / "input.wtns"
            subprocess.run(["node", js / "generate_witness.js", js / f"{name}.wasm", work / "input.json", path],
                           check=True, timeout=120)
            raw = path.read_bytes()
            assert public == [int.from_bytes(raw[108+j*32:140+j*32], "little") for j in range(len(public))]
        else:
            raise ValueError(name)
        paths.append(path)
    assert len(set(map(sha, paths))) == 5
    return paths


def sample(cli, row, key, paths, tmp, target):
    curve, protocol = row["curve"], row["protocol"]
    n = int(target[-1])
    manifest = tmp / "batch.json"
    manifest.write_text(json.dumps(list(map(str, paths[:n]))))
    out = tmp / "proofs"
    native = target.startswith("native")
    cmd = ([cli, PREFIX[curve, protocol] + "prove-zkey", key, "--batch", manifest, "--out-dir", out]
           if native else ["node", ROOT / "demo/batch_runner.cjs", curve, protocol, key, manifest, out])
    start = time.perf_counter_ns()
    data = json.loads(subprocess.check_output(cmd, timeout=300))
    wall = (time.perf_counter_ns()-start)/1e6
    signals = [read(out / str(i+1) / "public.json") for i in range(n)] if native else read(out)
    assert len(signals) == n == len(data["results"]) and all(x["verified"] for x in data["results"])
    assert all(len(s) > 0 for s in signals)
    assert all(s == [str(int.from_bytes(path.read_bytes()[108+j*32:140+j*32], "little"))
                     for j in range(len(s))] for s, path in zip(signals, paths))
    assert len(set(map(tuple, signals))) == n
    rows = data["results"]
    total = data["key_load_ms"] + sum(r["prove_ms"] + r["verify_ms"] for r in rows)
    if native:
        assert abs(data["total_ms"] - total) < 1e-6 and abs(data["per_proof_ms"] - total/n) < 1e-6
    if native and n == 5:
        # Independent checks are deliberately outside the measurement.
        subprocess.run(["node", ROOT / "demo/batch_runner.cjs", curve, protocol, key, "--check", out],
                       check=True, timeout=120)
    return dict(load=data["key_load_ms"], prove=sum(r["prove_ms"] for r in rows)/n,
                verify=sum(r["verify_ms"] for r in rows)/n, total=total, per_proof=total/n,
                wall=wall, rows=rows)


def medians(samples):
    return {t: {k: statistics.median(r[k] for r in group) for k in
                ("load", "prove", "verify", "total", "per_proof", "wall")} for t, group in samples.items()}


def main():
    if not __debug__:
        raise RuntimeError("Enable assertions")
    cli = ensure_native_cli()
    ensure_oracles()
    OUT.mkdir(exist_ok=True, parents=True)
    report = dict(scope=SCOPE, machine=platform.platform(), processor=platform.processor(),
                  iterations=5, native_sha256=sha(cli), cases=[])
    jobs = [(KEYS, row) for row in read(KEYS / "original.json") + read(KEYS / "manifest.json")
            if row["name"] in ("eddsa_poseidon_original", "poseidon_merkle_d8", "bls_poseidon_merkle_d8")]
    report_input = read(CIRCOM / "circom.json")
    assert build_inventory()["compiled"] == report_input["zk_kit"]
    jobs.extend((CIRCOM, row) for row in report_input["cases"] if row["name"] in TEMPLATES)
    assert len(jobs) == 11
    with tempfile.TemporaryDirectory(dir=OUT) as scratch:
        inputs = {}
        for folder, row in jobs:
            name = row["name"]
            key = folder / row["key"]
            if name not in inputs:
                inputs[name] = make_inputs(cli, name, Path(scratch) / name)
            paths = inputs[name]
            assert sha(key) == row["key_sha256"] and sha(paths[0]) == row["witness_sha256"]
            case = {k: row[k] for k in ("name", "curve", "protocol", "constraints", "domain", "key_sha256")}
            case["witness_sha256"] = list(map(sha, paths))
            samples = case["samples"] = {t: [] for t in TARGETS}
            for i in range(5):
                for target in TARGETS[i % 4:] + TARGETS[:i % 4]:
                    with tempfile.TemporaryDirectory(dir=scratch) as tmp:
                        result = sample(cli, row, key, paths, Path(tmp), target)
                    samples[target].append(result)
                    print(key.name, i+1, target, round(result["per_proof"], 2), flush=True)
            assert sha(key) == row["key_sha256"] and list(map(sha, paths)) == case["witness_sha256"]
            case["independent_accepts"] = case["cross_rejections"] = 5 * len(samples["native_5"])
            case["median_ms"] = medians(samples)
            report["cases"].append(case)
            (OUT / f"{key.stem}.json").write_text(json.dumps(case, indent=2) + "\n", encoding="utf-8")
            print("PASS", key.name, case["median_ms"], flush=True)
    assert sha(cli) == report["native_sha256"]
    (OUT / "benchmark.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
