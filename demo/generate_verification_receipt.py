"""Build the Z18 evidence receipt. --check works offline in a source checkout."""
import argparse
import hashlib
import json
import math
import re
import statistics
import subprocess
from collections import Counter
from pathlib import Path

import verify_bls as bls
from verify_zk import DEMO_OUT, ROOT, SNARKJS_CACHE, SNARKJS_VERSION, native_bin

BASE = "a1d27c136bc30d0a761946dc2f160d93ed9c4d3e"
RECEIPT = ROOT / "docs/verification-receipt.json"
OFFICIAL = {"Geth Pectra": 928, "c-kzg Deneb": 253, "c-kzg Fulu": 72,
            "Ethereum consensus-spec-tests": 80, "Ethereum bls12-381-tests": 1, "RFC 9380": 25}
LOCAL = {"Batch verification negative cases": 4, "JSON trusted setup": 2, "Legacy Deneb trusted setup": 2}
REFERENCE = {"Python arithmetic and encoding": 681}
PINS = dict(geth_commit=bls.GETH_COMMIT, ckzg_commit=bls.CKZG_COMMIT,
            consensus_version=bls.CONSENSUS_VERSION, batch_version=bls.BLS_TESTS_VERSION,
            rfc9380_vectors_commit=bls.H2C_COMMIT)
ARCHIVES = {
    **bls.GETH_SHA256, "setup.txt": bls.SETUP_SHA256, "ckzg.tar.gz": bls.CKZG_SHA256,
    f"consensus-general-{bls.CONSENSUS_VERSION}.tar.gz": bls.CONSENSUS_SHA256,
    f"bls_tests_json-{bls.BLS_TESTS_VERSION}.tar.gz": bls.BLS_TESTS_SHA256,
    f"h2c-{bls.H2C_COMMIT[:7]}.tar.gz": bls.H2C_SHA256,
}
SAFETY = [
    "Variable-time arithmetic. No constant-time or side-channel protection guarantee.",
    "No independent third-party security audit.",
    "Users must independently authenticate ceremony parameters, verification keys and expected commitments.",
    "Demo witnesses and local setups only. EVM execution gas excludes transaction costs and uses a local VM.",
]
BENCHMARK_SCOPE = "Serial rotated fresh processes, in-memory load + prove + verify. snarkjs load is VK export."
ENGINE = "EthereumJS VM 8.1.1, Shanghai BN254 and custom final Pectra EIP-2537"
EVIDENCE = ("bls-oracle.json", "zk-oracle.json", "peerdas-native.json", "peerdas-wasm.json",
            "benchmark-circuits.json", "application-keys/manifest.json", "application-keys/original.json")
CASES = [(name, curve, protocol, size)
         for name, curve, size in [("poseidon_merkle_d8", "bn128", 2601), ("eddsa_poseidon", "bn128", 7992),
                                   ("bls_poseidon", "bls12381", 868), ("bls_poseidon_merkle_d8", "bls12381", 3497)]
         for protocol in ("groth16", "plonk")] + [
             ("poseidon_merkle_original", "bn128", "groth16", 989),
             ("eddsa_poseidon_original", "bn128", "groth16", 7602)]


def require(condition, message):
    if not condition:
        raise ValueError(message)


def positive(n):
    return type(n) in (int, float) and math.isfinite(n) and n > 0


def digest(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True, separators=(",", ":"), allow_nan=False).encode()).hexdigest()


def valid_hash(s):
    return isinstance(s, str) and re.fullmatch("[0-9a-f]{64}", s) is not None


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def command(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True, encoding="utf-8").strip()


def oracle(data):
    rows = data["cases"]
    counts = Counter(row["suite"] for row in rows)
    require(counts == OFFICIAL | LOCAL | REFERENCE, "wrong oracle suite counts")
    require(all(row["passed"] is True for row in rows), "failed oracle case")
    require(data["total"] == data["passed"] == len(rows) == 2048 and
            data["fulu_passed"] == data["fulu_total"] == 72, "inconsistent oracle totals")
    require(all(data[k] == v for k, v in PINS.items()), "wrong upstream version")
    return dict(official=sum(counts[k] for k in OFFICIAL), local=sum(counts[k] for k in LOCAL),
                python=sum(counts[k] for k in REFERENCE), suites=dict(counts), total=len(rows),
                passed=data["passed"], upstream=PINS, sha256=ARCHIVES)


def contracts(rows, expected, negatives):
    require(len(rows) == expected and len({(r["protocol"], r["case"]) for r in rows}) == expected,
            "missing or repeated contract")
    require({r["protocol"] for r in rows} == {"groth16", "plonk"}, "missing verifier protocol")
    for row in rows:
        for key in ("negativeRejected", "createGas", "verifyGas", "runtimeBytes"):
            require(type(row[key]) is int and row[key] > 0, f"invalid EVM {key}")
    rejected = sum(row["negativeRejected"] for row in rows)
    require(rejected == negatives, "wrong EVM rejection count")
    gas = {}
    for protocol in ("groth16", "plonk"):
        group = [row for row in rows if row["protocol"] == protocol]
        gas[protocol] = {"count": len(group)}
        for key in ("createGas", "verifyGas"):
            values = [row[key] for row in group]
            gas[protocol][key] = dict(min=min(values), median=statistics.median(values), max=max(values))
    return dict(verified=len(rows), negative_rejected=rejected, gas_by_protocol=gas, contracts=rows)


def interop(zk, applications):
    require(zk["snarkjs"] == SNARKJS_VERSION and zk["eip197"] == 7, "incomplete zk run")
    binary = zk["binary_plonk"]
    require([(r["curve"], r["name"], r["reverse"]) for r in binary] ==
            [(c, n, n != "mul-public-0") for c in ("bls12381", "bn128")
             for n in ("mul-public-1", "mul-chain-16", "mul-public-0")], "wrong PLONK directions")
    require(all(valid_hash(r["fixed_sha256"]) for r in binary), "missing fixed-blinding comparison")
    suites = zk["additional_suites"]
    for name, sizes in {"bn128_groth16": (7, 1), "bls12381_groth16": (2, 2),
                        "bn128_plonk": (8, 2), "bls12381_plonk": (6, 1)}.items():
        for direction, size in zip(("forward", "reverse"), sizes):
            ids = suites[name].get(direction, suites[name].get("both", []))
            require(len(ids) == len(set(ids)) == size, f"missing {name} {direction}")
    counts = Counter(f"{row['curve']}_{row['protocol']}" for row in applications)
    require(counts == Counter(f"{curve}_{protocol}" for _, curve, protocol, _ in CASES[:8]),
            "missing application direction")
    return dict(application_keys_each_direction=len(applications), eip197=zk["eip197"],
                application_directions={key: {"moon_to_snarkjs": n, "snarkjs_to_moon": n}
                                        for key, n in counts.items()},
                additional_suites=suites, binary_plonk=binary, binary_plonk_forward=len(binary),
                binary_plonk_reverse=sum(r["reverse"] for r in binary),
                zero_public_limit="snarkjs 0.7.4 computeT cannot prove the two zero-public PLONK cases.")


def peer(rows):
    payload = (ROOT / "LICENSE").read_bytes().replace(b"\r\n", b"\n")
    allowed = {(len(content), hashlib.sha256(content).hexdigest())
               for content in (payload, payload.replace(b"\n", b"\r\n"))}
    require(rows["native"]["sha256"] == rows["wasm"]["sha256"], "PeerDAS targets disagree")
    for target in ("native", "wasm"):
        r = rows[target]
        require(r["target"] == target and r["received"] == 65 and r["recovered"] == 128 and
                r["rejected"] == ["63 cells", "duplicate index", "changed byte", "foreign commitment"],
                "missing PeerDAS rejection or recovery")
        require((r["size"], r["sha256"]) in allowed,
                "PeerDAS digest mismatch")
        require(positive(r["positive_ms"]) and positive(r["recovery_ms"]) and
                r["positive_ms"] >= r["recovery_ms"], "invalid PeerDAS timings")
    return rows


def verify_samples(samples, iterations):
    require(len(samples) == iterations >= 3, "missing cold processes")
    for s in samples:
        require(set(s) == {"load", "prove", "verify", "total"} and all(map(positive, s.values())),
                "invalid benchmark sample")
        # Python 3.12 changed float sum(). Accept the exact pre-3.12 and
        # compensated totals, so checkouts can replay across Python versions.
        phases = (s["load"], s["prove"], s["verify"])
        require(s["total"] in (phases[0] + phases[1] + phases[2], math.fsum(phases)), "wrong total")
    return {k: statistics.median(s[k] for s in samples) for k in samples[0]}


def timings(report, manifest):
    require(len(report["cases"]) == 11 and report["cases"][-1]["name"] == "blob" and
            [r["name"] for r in report["batches"]] == ["bn128-batch", "bls12381-batch"],
            "incomplete benchmark")
    for extra in report["batches"] + report["cases"][-1:]:
        batch = "proofs" in extra
        targets = {"before", "native", "wasm", "wasm-gc"} | ({"snarkjs"} if batch else set())
        require(set(extra["samples"]) == targets and valid_hash(extra["sha256"]), "missing batch/blob data")
        for target, values in extra["samples"].items():
            metrics = ({"individual"} if target == "snarkjs" else {"individual", "batch"}) if batch else {
                "load", "prove", "verify", "commit", "compute", "recover", "auth"}
            require(len(values) == report["iterations"] and
                    all(set(v) == metrics and all(map(positive, v.values())) for v in values),
                    "bad batch/blob samples")
            require(extra["median_ms"][target] == {k: statistics.median(v[k] for v in values) for k in metrics},
                    "wrong batch/blob median")
    rows = []
    for row, inputs in zip(report["cases"][:-1], manifest, strict=True):
        require(all(row[k] == v for k, v in inputs.items()), "benchmark fixture mismatch")
        for field in ("key", "witness"):
            name = inputs[field]
            require(Path(name).name == name and
                    bls.digest(DEMO_OUT / "application-keys" / name) == inputs[field + "_sha256"],
                    "fixture digest mismatch")
        samples = row["samples"]
        require(set(samples) == {"before", "native", "wasm", "wasm-gc", "snarkjs"}, "missing target")
        for target, values in samples.items():
            require(verify_samples(values, report["iterations"]) == row["median_ms"][target], "wrong median")
        rows.append({k: row[k] for k in ("name", "curve", "protocol", "constraints", "domain",
                                        "key_sha256", "witness_sha256", "sha256", "median_ms", "samples")})
    return dict(measured_commit=report["source_commit"], baseline_commit=BASE,
                baseline_sha256=report["baseline_sha256"],
                native_sha256=report["native_sha256"], machine=report["machine"], processor=report["processor"],
                iterations=report["iterations"], cases=rows,
                scope=BENCHMARK_SCOPE)


def validate(data):
    require(data["schema"] == 1 and isinstance(data["branch"], str) and data["branch"].strip() and
            re.fullmatch("[0-9a-f]{40}", data["source_commit"]), "invalid source identity")
    require(set(data["versions"]) == {"moon", "moonc", "node", "snarkjs", "solc"}, "missing tool")
    require(data["versions"]["solc"].startswith("0.8.30+") and
            re.fullmatch(r"moon [\w.+-]+(?: \([\w -]+\))?", data["versions"]["moon"]) and
            re.fullmatch(r"v[\w.+-]+(?: \([\w -]+\))?", data["versions"]["moonc"]),
            "unexpected tool versions")
    require(data["safety"] == SAFETY and data["versions"]["snarkjs"] == SNARKJS_VERSION and
            all(data["versions"][k] for k in ("moon", "moonc", "node", "solc")), "missing boundary or version")
    require(set(data["evidence_sha256"]) == set(EVIDENCE) and
            all(map(valid_hash, data["evidence_sha256"].values())), "missing evidence digest")
    o = data["bls12_381"]
    require(o["suites"] == OFFICIAL | LOCAL | REFERENCE and o["sha256"] == ARCHIVES and o["upstream"] == PINS and
            (o["official"], o["local"], o["python"]) == (1359, 8, 681) and
            o["passed"] == o["total"] == sum(o["suites"].values()) == 2048, "oracle mismatch")
    require(data["evm"]["engine"] == ENGINE and data["benchmark"]["scope"] == BENCHMARK_SCOPE,
            "missing measurement scope")
    for curve, n, neg in (("bn128", 22, 295), ("bls12381", 11, 240)):
        group = data["evm"][curve]
        require(contracts(group["contracts"], n, neg) == group, "EVM summary mismatch")
    peer(data["peerdas"])
    z = data["interop"]
    require(z == interop(dict(z, snarkjs=SNARKJS_VERSION), data["benchmark"]["cases"][:8]), "interop mismatch")
    b = data["benchmark"]
    require(re.fullmatch("[0-9a-f]{40}", b["measured_commit"]), "invalid measured revision")
    require(b["baseline_commit"] == BASE and valid_hash(b["baseline_sha256"]) and valid_hash(b["native_sha256"])
            and b["baseline_sha256"] != b["native_sha256"], "invalid binary identity")
    require([(r["name"], r["curve"], r["protocol"], r["constraints"]) for r in b["cases"]] == CASES,
            "missing benchmark case")
    for r in b["cases"]:
        require(all(valid_hash(r[k]) for k in ("key_sha256", "witness_sha256", "sha256")), "missing proof digest")
        require(set(r["samples"]) == {"before", "native", "snarkjs", "wasm", "wasm-gc"} and
                {t: verify_samples(v, b["iterations"]) for t, v in r["samples"].items()} == r["median_ms"],
                "inconsistent benchmark")
    require(data["payload_sha256"] == digest({k: v for k, v in data.items() if k != "payload_sha256"}),
            "receipt digest mismatch")


def verify_source(source, measured):
    require(re.fullmatch("[0-9a-f]{40}", source), "bad commit")
    require(re.fullmatch("[0-9a-f]{40}", measured), "bad measurement commit")
    subprocess.run(["git", "merge-base", "--is-ancestor", BASE, measured], cwd=ROOT, check=True)
    subprocess.run(["git", "merge-base", "--is-ancestor", measured, source], cwd=ROOT, check=True)
    subprocess.run(["git", "merge-base", "--is-ancestor", source, "HEAD"], cwd=ROOT, check=True)
    # Allow only documentation and receipt maintenance after measurement.
    docs = {"README.md", "docs/JUDGING.md", "docs/conformance.md", "docs/verification-receipt.json"}

    def changed(start, *end):
        return set(command("git", "diff", "--no-renames", "--name-only", start, *end, "--").splitlines())

    drift = changed(measured, source) - docs - {"demo/generate_verification_receipt.py", "demo/test_receipt.py"}
    require(not drift, f"measured source changed: {drift}")
    # Check both the committed tree and the checkout. A release may bump the
    # package version, but never change dependencies or other module metadata.
    allowed = docs | {"CHANGELOG.md", "docs/release-verification.json"}
    for end in [("HEAD",), ()]:
        drift = changed(source, *end) - allowed
        for path, normalize in (("moon.mod", module_without_version),
                                (".github/workflows/ci.yml", ci_without_version)):
            if path not in drift:
                continue
            original = subprocess.check_output(["git", "show", f"{source}:{path}"], cwd=ROOT,
                                               text=True, encoding="utf-8")
            if end:
                current = subprocess.check_output(["git", "show", f"HEAD:{path}"], cwd=ROOT,
                                                  text=True, encoding="utf-8")
            else:
                current = (ROOT / path).read_text(encoding="utf-8")
            require(normalize(original) == normalize(current), f"{path} changed beyond release version")
            drift.remove(path)
        require(not drift, f"checkout differs from receipt source: {drift}")


def module_without_version(text):
    return re.sub(r'(?m)^version = "\d+\.\d+\.\d+"$', 'version = ""', text, count=1)


def ci_without_version(text):
    normalized, count = re.subn(r'(?m)^([ \t]*)"Sam-Hui-dot/moon-zk@\d+\.\d+\.\d+"(,?)$',
                                r'\1"Sam-Hui-dot/moon-zk@"\2', text)
    require(count == 1, "expected one CI consumer version pin")
    return normalized


def generate(baseline, source=None, branch=None):
    files = {f: read(DEMO_OUT / f) for f in EVIDENCE}
    zk = files["zk-oracle.json"]
    b = files["benchmark-circuits.json"]
    source = source or command("git", "rev-parse", "HEAD")
    verify_source(source, b["source_commit"])
    # Replay uses the original provenance even on a merged or detached checkout.
    branch = branch or command("git", "branch", "--show-current") or "HEAD"
    require(bls.digest(baseline) == b["baseline_sha256"] and bls.digest(native_bin()) == b["native_sha256"],
            "binary digest mismatch")
    for name, expected in ARCHIVES.items():
        require(bls.digest(bls.CACHE / name) == expected, f"archive digest mismatch: {name}")
    manifest = files["application-keys/manifest.json"]
    for row in manifest:
        if "batch_sha256" in row:
            require(row["curve"] in ("bn128", "bls12381") and
                    bls.digest(DEMO_OUT / "application-keys" / (row["curve"] + "-batch.json")) == row["batch_sha256"],
                    "PLONK batch digest mismatch")
    require(len(manifest) == 8 and manifest == zk["applications"], "interop/benchmark key mismatch")
    versions = dict(moon=command("moon", "version"), moonc=command("moonc", "-v").splitlines()[0],
                    node=command("node", "-v"),
                    solc=command("node", "-p", "require('./demo/.snarkjs-cache/node_modules/solc').version()"),
                    snarkjs=read(SNARKJS_CACHE / "node_modules/snarkjs/package.json")["version"])
    require(all(versions[k] == b[k] for k in ("moon", "moonc", "node", "snarkjs")), "toolchain changed")
    require(versions["solc"].startswith("0.8.30+"), "unexpected solc")
    data = dict(schema=1, branch=branch, source_commit=source, versions=versions,
                evidence_sha256={k: digest(v) for k, v in files.items()},
                bls12_381=oracle(files["bls-oracle.json"]), interop=interop(zk, manifest),
                evm=dict(bn128=contracts(zk["contracts"]["bn128"], 22, 295),
                         bls12381=contracts(zk["contracts"]["bls12381"], 11, 240),
                         engine=ENGINE),
                peerdas=peer({t: files[f"peerdas-{t}.json"] for t in ("native", "wasm")}),
                benchmark=timings(b, manifest + files["application-keys/original.json"]), safety=SAFETY)
    data["payload_sha256"] = digest(data)
    validate(data)
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Validate committed results without rebuilding")
    parser.add_argument("--baseline-cli", type=Path, help="Require and compare all local evidence, including this binary")
    parser.add_argument("--output", type=Path, default=RECEIPT)
    args = parser.parse_args()
    if args.output.resolve() == (ROOT / "docs/release-verification.json").resolve():
        parser.error("the release receipt is immutable")
    if args.check:
        data = read(args.output)
        validate(data)
        verify_source(data["source_commit"], data["benchmark"]["measured_commit"])
        if args.baseline_cli:
            replay = generate(args.baseline_cli, data["source_commit"], data["branch"])
            require(data == replay, "local evidence differs")
    else:
        if not args.baseline_cli:
            parser.error("generation requires --baseline-cli from a1d27c1")
        data = generate(args.baseline_cli)
        args.output.write_text(json.dumps(data, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    print("PASS", data["source_commit"], "payload_sha256", data["payload_sha256"])


if __name__ == "__main__":
    main()
