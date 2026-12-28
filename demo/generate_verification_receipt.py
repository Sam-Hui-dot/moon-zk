"""Build the Z20 evidence receipt. --check works offline in a source checkout."""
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
import benchmark_z19 as perf
import benchmark_z20 as batch
from audit_zkkit import TEMPLATES, build_inventory
from profile_zkey import STAGES
from verify_circom import ASSETS, VERSION, SUITES, inputs, kit_inputs, poseidon_parameters
from verify_zk import DEMO_OUT, ROOT, SNARKJS_CACHE, SNARKJS_VERSION, native_bin

Z19 = "c2aaaa92aca9fcb248cd47a6ea9008149c449216"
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
            "application-keys/manifest.json", "z19/benchmark.json", "z19/circom.json",
            "z19/profile-base.json", "z19/profile-z19.json", "z19/ablation.json", "z20/benchmark.json", "z20/fixed.json")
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


# The original ten-case, five-runtime series belongs to the frozen release.
# Keep its exact samples available to the existing tables and regression tests.
def archived_benchmark():
    return json.loads(command("git", "show", f"{perf.BASE}:docs/verification-receipt.json"))["benchmark"]


def validate_circom(report):
    name, sha = report["asset"], report["sha256"]
    require((name, sha) in ASSETS.values() and report["version"] == VERSION, "wrong Circom release")
    require(report["invalid_witness_rejected"] == ["non-boolean direction", "insufficient balance",
            "bn128 lt64 overflow", "bls12381 lt64 overflow"] and report["bound_rejected"] == ["p", "p+1", "2^254-1"],
            "missing Circom witness negative")
    require(report["zk_kit"] == build_inventory()["compiled"], "wrong compiled dependency tree")
    rows = report["cases"]
    expected = [("member", "bn128", 5222, 5234, 7183, 8, 21),
                ("balance", "bn128", 715, 716, 1098, 7, 20),
                ("lt64", "bn128", 198, 198, 387, 7, 20),
                ("unpack", "bn128", 514, 361, 1011, 10, 23),
                ("spend", "bls12381", 1038, 1042, 1431, 20, 28),
                ("bls_lt64", "bls12381", 198, 198, 387, 19, 27)]
    require(len(rows) == 2*len(expected), "missing Circom run")
    for i, (circuit, curve, n, wires, gates, g_neg, p_neg) in enumerate(expected):
        groth, plonk = rows[2*i:2*i+2]
        prime = SUITES[curve][0]
        _, signals = kit_inputs(circuit) if circuit in TEMPLATES else inputs(circuit, prime, *poseidon_parameters(prime))
        for protocol, r, count in [("groth16", groth, g_neg), ("plonk", plonk, p_neg)]:
            require((r["name"], r["curve"], r["protocol"], r["constraints"], r["wires"]) ==
                    (circuit, curve, protocol, n, wires), "wrong Circom circuit")
            require(r["native_r1cs"] is True and r["public"] == list(map(str, signals)) and r["reverse"] is True and
                    r["snarkjs_rejected"] == r["native_rejected"] == len(signals) + 1, "missing Circom direction")
            expected_gates = gates if protocol == "plonk" else None
            require(r.get("gates") == expected_gates and
                    r["domain"] == 1 << ((expected_gates or n + len(signals) + 1) - 1).bit_length(),
                    "wrong Circom domain")
            evm = r["evm"]
            require(evm["protocol"] == protocol and evm.get("curve", "bn128") == curve and
                    evm["negativeRejected"] == count and all(type(evm[k]) is int and evm[k] > 0
                    for k in ("runtimeBytes", "createGas", "verifyGas")), "Circom EVM mismatch")
            require(r["key"] == f"{circuit}-{protocol}.zkey" and r["witness"] == f"{circuit}-{protocol}.wtns"
                    and all(valid_hash(r[k + "_sha256"]) for k in
                            ("key", "witness", "r1cs", "witness_calculator")), "bad Circom artifact")
        require(all(groth[k] == plonk[k] for k in ("r1cs_sha256", "witness_sha256", "witness_calculator_sha256"))
                and groth["key_sha256"] != plonk["key_sha256"], "inconsistent Circom inputs")


def validate_z19(data):
    validate_circom(data["circom"])
    report = data["z19"]
    require(report["baseline_commit"] == perf.BASE and report["iterations"] == 5 and
            report["scope"] == perf.SCOPE and valid_hash(report["native_sha256"]) and
            valid_hash(report["baseline_sha256"]) and report["native_sha256"] != report["baseline_sha256"],
            "wrong Z19 comparison")
    require([tuple(r[k] for k in ("name", "curve", "protocol", "constraints")) for r in report["cases"]] ==
            [CASES[i] for i in (9, 0, 1, 6, 7)], "wrong Z19 workloads")
    require(all(report[k] == data["versions"][k] for k in ("moon", "moonc", "node", "snarkjs"))
            and report["machine"] and report["processor"], "wrong benchmark environment")
    require([r["domain"] for r in report["cases"]] == [8192, 4096, 8192, 4096, 8192],
            "wrong Z19 domains")
    profiles = data["profiles"]
    require(set(profiles) == {"base", "z19"} and all(len(p) == 5 for p in profiles.values()), "missing profiles")
    for r in report["cases"]:
        for h in ("key_sha256", "witness_sha256", "sha256"):
            require(valid_hash(r[h]), "bad Z19 digest")
        require(set(r["samples"]) == set(r["median_ms"]) == set(perf.TARGETS), "missing Z19 target")
        for target, samples in r["samples"].items():
            require(all(positive(s["wall"]) and s["wall"] >= s["total"] for s in samples), "bad wall time")
            med = verify_samples([{k: v for k, v in s.items() if k != "wall"} for s in samples], 5)
            med["wall"] = statistics.median(s["wall"] for s in samples)
            require(med == r["median_ms"][target], "wrong Z19 median")
        for runs in profiles.values():
            p = runs[r["name"] + "-" + r["protocol"] + ".zkey"]
            s = p["stages"]
            require(p["sha256"] == r["sha256"] and set(s) == set(STAGES) and
                    all(positive(v) or (type(v) in (int, float) and v == 0) for v in s.values()) and
                    all(positive(s[k]) for k in ("parse", "curve", "g2", "msm", "fft", "encode", "prove_other"))
                    and (s["g1"] > 0) == (r["curve"] == "bls12381") and
                    all((s[k] > 0) == (r["protocol"] == "plonk") for k in ("check_msm", "check_fft")),
                    "invalid profile")
            for phase, fields in [("load", ("parse", "curve", "g1", "g2", "check_msm", "check_fft")),
                                  ("prove", ("msm", "fft", "prove_other"))]:
                require(positive(p[phase]) and math.isclose(p[phase], sum(s[k] for k in fields), abs_tol=0.1),
                        "wrong profile total")
    for file, content in z19_files(data).items():
        require(data["evidence_sha256"][file] == digest(content), f"evidence mismatch: {file}")
    validate_ablation(data["ablation"])


def z19_files(data):
    return {"z19/circom.json": data["circom"], "z19/benchmark.json": data["z19"],
            "z19/ablation.json": data["ablation"],
            **{f"z19/profile-{k}.json": v for k, v in data["profiles"].items()}}


def validate_ablation(rows):
    require(len(rows) == 16, "missing ablation run")
    for variant, reference, protocol in [("mask", "base", "groth16"), ("field", "mask", "groth16"),
                                         ("group", "mask", "groth16"), ("mac", "mask", "groth16"),
                                         ("fast", "mask", "groth16"), ("seed", "mask", "groth16"),
                                         ("seed", "mask", "plonk"), ("fft", "mask", "plonk")]:
        for curve in ("bn128", "bls12381"):
            r = rows[f"{curve}-{protocol}-{variant}"]
            require(set(r) == {variant, reference}, "wrong ablation arms")
            for samples in r.values():
                require(len(samples) == 3 and all(set(s) == {"load", "prove", "verify"} and
                        all(map(positive, s.values())) for s in samples), "invalid ablation sample")


def validate_batch(data):
    require(data["zk_kit"] == build_inventory()["upstream"], "zk-kit inventory mismatch")
    report = data["batch"]
    require(report["scope"] == batch.SCOPE and report["iterations"] == 5
            and valid_hash(report["native_sha256"]) and report["processor"] and report["machine"],
            "invalid batch provenance")
    kit = [r for r in data["circom"]["cases"] if r["name"] in TEMPLATES]
    expected = [CASES[i] for i in (9, 0, 1, 6, 7)] + [
        (r["name"], r["curve"], r["protocol"], r["constraints"]) for r in kit]
    require([tuple(row[k] for k in ("name", "curve", "protocol", "constraints"))
             for row in report["cases"]] == expected, "wrong batch workloads")
    require([r["domain"] for r in report["cases"]] == [8192, 4096, 8192, 4096, 8192] +
            [r["domain"] for r in kit], "batch domains")
    for case, original in zip(report["cases"][5:], kit):
        require(case["key_sha256"] == original["key_sha256"] and
                case["witness_sha256"][0] == original["witness_sha256"], "batch and Circom inputs differ")
    inputs = {}
    for case in report["cases"]:
        hashes = case["witness_sha256"]
        require(valid_hash(case["key_sha256"]) and len(hashes) == len(set(hashes)) == 5 and
                all(map(valid_hash, hashes)) and inputs.setdefault(case["name"], hashes) == hashes,
                "missing or mismatched batch inputs")
        require(case["independent_accepts"] == case["cross_rejections"] == 25,
                "missing independent batch checks")
        samples = case["samples"]
        require(set(samples) == set(batch.TARGETS), "missing batch target")
        for target, group in samples.items():
            n = int(target[-1])
            require(len(group) == 5, "missing batch round")
            for sample in group:
                rows = sample["rows"]
                require(len(rows) == n and all(r["index"] == i and r["verified"] is True and
                        positive(r["prove_ms"]) and positive(r["verify_ms"])
                        for i, r in enumerate(rows, 1)), "incomplete witness checks")
                require(all(positive(sample[k]) for k in ("load", "prove", "verify", "total", "wall", "per_proof"))
                        and sample["wall"] >= sample["total"], "invalid batch time")
                for phase in ("prove", "verify"):
                    require(math.isclose(sample[phase], math.fsum(r[phase + "_ms"] for r in rows)/n,
                                         rel_tol=1e-12), "wrong average phase")
                require(math.isclose(sample["total"], sample["load"] + n*(sample["prove"]+sample["verify"]),
                                     rel_tol=1e-12) and sample["per_proof"] == sample["total"]/n,
                        "wrong amortization")
        require(batch.medians(samples) == case["median_ms"], "wrong batch median")
    require(digest(report) == data["evidence_sha256"]["z20/benchmark.json"], "batch digest mismatch")


def validate(data):
    require(data["schema"] == 3 and valid_hash(data["source_sha256"]) and isinstance(data["branch"], str) and data["branch"].strip() and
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
    fixed = data["fixed_comparison"]
    require(fixed["cases"] == z["binary_plonk"] and fixed["native_sha256"] == data["batch"]["native_sha256"]
            and fixed["baseline_sha256"] == data["z19"]["baseline_sha256"]
            and digest(fixed) == data["evidence_sha256"]["z20/fixed.json"], "fixed comparison mismatch")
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
    require(digest(b) == "67cf6a67f67d0759969f0ce514bb2f09e2b9ecb14a95e1f02485e323751328dc",
            "historical benchmark changed")
    validate_z19(data)
    # Historical binaries need not survive a release rebuild. Pin the actual
    # Z19 measurement series, separately from this run's native binary.
    require(digest(data["z19"]) == "eb00a30ac28abaf18e5df58911896ff126c8393a6d9f1edaa7b048bdce381e9b"
            and digest(data["profiles"]) == "0e5132422df7a8680222b93367ca545ee4fec62dd9269d72708af7d8c7f9b394"
            and digest(data["ablation"]) == "083ecbc871785b83dbbc11adb182d0a7e775e6935aacf782a44a0262d37780a8",
            "historical Z19 samples changed")
    validate_batch(data)
    require(data["payload_sha256"] == digest({k: v for k, v in data.items() if k != "payload_sha256"}),
            "receipt digest mismatch")


DOCS = {"README.md", "docs/JUDGING.md", "docs/conformance.md", "docs/verification-receipt.json",
        "CHANGELOG.md", "docs/release-verification.json"}
NORMALIZE = {"moon.mod", ".github/workflows/ci.yml"}


def source_digest(revision=None):
    # Hash Git's canonical blobs, including newly staged files and executable bits.
    # Normalize just the release pins. Paths are included to detect renames.
    entries = {}
    if revision:
        listing = command("git", "ls-tree", "-r", revision)
    else:
        listing = command("git", "ls-files", "--stage")
        dirty = set(command("git", "diff", "--no-renames", "--name-only", "--").splitlines())
        require(not dirty - DOCS - NORMALIZE, f"checkout differs from receipt source: {dirty}")
    for line in listing.splitlines():
        meta, path = line.split("\t", 1)
        if path in DOCS:
            continue
        mode, second, third = meta.split()
        value = third if revision else second
        if path in NORMALIZE:
            text = subprocess.check_output(["git", "show", f"{revision or ''}:{path}"], cwd=ROOT,
                                           text=True, encoding="utf-8")
            normalize = module_without_version if path == "moon.mod" else ci_without_version
            value = digest(normalize(text))
            if not revision:
                require(value == digest(normalize((ROOT / path).read_text(encoding="utf-8"))),
                        "checkout differs from receipt source")
        entries[path] = [mode, value]
    return digest(entries)


def verify_source(source, measured, fingerprint):
    for start, end in [(BASE, measured), (measured, perf.BASE), (perf.BASE, Z19), (Z19, source), (source, "HEAD")]:
        subprocess.run(["git", "merge-base", "--is-ancestor", start, end], cwd=ROOT, check=True)
    require(archived_benchmark()["measured_commit"] == measured, "wrong historical measurement")
    require(source_digest() == fingerprint, "checkout differs from receipt source")
    # A pre-commit run records the frozen parent and the staged source digest.
    # Once pinned, both the committed source and current checkout must match.
    if source == Z19:
        require(command("git", "rev-parse", "HEAD") == Z19, "unpinned receipt")
        return
    require(source_digest("HEAD") == fingerprint, "committed checkout differs from receipt source")
    require(source_digest(source) == fingerprint, "source commit mismatch")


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
    # Different ceremonies produce different hashes. Match the complete
    # workload identities before attaching the separate baseline comparison.
    fixed = files["z20/fixed.json"]
    def identities(rows):
        return [(r["curve"], r["name"], r["reverse"]) for r in rows]
    require(identities(fixed["cases"]) == identities(zk["binary_plonk"]), "fixed comparison suite mismatch")
    b = files["z19/benchmark.json"]
    old = archived_benchmark()
    fingerprint = source_digest()
    source = source or command("git", "rev-parse", "HEAD")
    verify_source(source, old["measured_commit"], fingerprint)
    # Replay uses the original provenance even on a merged or detached checkout.
    branch = branch or command("git", "branch", "--show-current") or "HEAD"
    current = files["z20/benchmark.json"]
    require(bls.digest(baseline) == b["baseline_sha256"] and
            bls.digest(native_bin()) == current["native_sha256"],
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
    for rows, folder in ((manifest, DEMO_OUT / "application-keys"), (b["cases"], perf.KEYS),
                         (files["z19/circom.json"]["cases"], perf.OUT)):
        for r in rows:
            for field, suffix in (("key", "zkey"), ("witness", "wtns")):
                name = f"{r['name']}-{r['protocol']}.{suffix}"
                require(Path(name).name == name and r.get(field, name) == name and
                        bls.digest(folder / name) == r[field + "_sha256"], "fixture digest mismatch")
    sources = manifest + read(DEMO_OUT / "application-keys/original.json") + files["z19/circom.json"]["cases"]
    for row in current["cases"]:
        source_row = next(r for r in sources if (r["name"], r["protocol"]) == (row["name"], row["protocol"]))
        require(all(source_row[k] == row[k] for k in ("domain", "curve", "key_sha256", "constraints")) and
                row["witness_sha256"][0] == source_row["witness_sha256"], "wrong batch artifacts")
        for field in ("key", "witness"):
            folder = perf.OUT if row["name"] in TEMPLATES else DEMO_OUT / "application-keys"
            require(bls.digest(folder / source_row[field]) == source_row[field + "_sha256"],
                    "changed batch artifact")
    versions = dict(moon=command("moon", "version"), moonc=command("moonc", "-v").splitlines()[0],
                    node=command("node", "-v"),
                    solc=command("node", "-p", "require('./demo/.snarkjs-cache/node_modules/solc').version()"),
                    snarkjs=read(SNARKJS_CACHE / "node_modules/snarkjs/package.json")["version"])
    require(all(versions[k] == b[k] for k in ("moon", "moonc", "node", "snarkjs")), "toolchain changed")
    require(versions["solc"].startswith("0.8.30+"), "unexpected solc")
    data = dict(schema=3, batch=current, fixed_comparison=fixed, zk_kit=build_inventory()["upstream"],
                source_sha256=fingerprint, branch=branch, source_commit=source, versions=versions,
                evidence_sha256={k: digest(v) for k, v in files.items()},
                bls12_381=oracle(files["bls-oracle.json"]),
                interop=interop(dict(zk, binary_plonk=fixed["cases"]), manifest),
                evm=dict(bn128=contracts(zk["contracts"]["bn128"], 22, 295),
                         bls12381=contracts(zk["contracts"]["bls12381"], 11, 240),
                         engine=ENGINE),
                peerdas=peer({t: files[f"peerdas-{t}.json"] for t in ("native", "wasm")}),
                benchmark=old, z19=b, circom=files["z19/circom.json"],
                profiles={k: files[f"z19/profile-{k}.json"] for k in ("base", "z19")},
                ablation=files["z19/ablation.json"], safety=SAFETY)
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
        verify_source(data["source_commit"], data["benchmark"]["measured_commit"], data["source_sha256"])
        if args.baseline_cli:
            replay = generate(args.baseline_cli, data["source_commit"], data["branch"])
            require(data == replay, "local evidence differs")
    else:
        if not args.baseline_cli:
            parser.error("generation requires --baseline-cli from 34bd66a")
        data = generate(args.baseline_cli)
        args.output.write_text(json.dumps(data, indent=2, allow_nan=False) + "\n", encoding="utf-8")
    print("PASS", data["source_commit"], "payload_sha256", data["payload_sha256"])


if __name__ == "__main__":
    main()
