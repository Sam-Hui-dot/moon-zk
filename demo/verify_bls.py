"""Native conformance against pinned Ethereum and RFC 9380 vectors."""

import hashlib
import json
import random
import re
import shutil
import ssl
import subprocess
import tarfile
import tempfile
import time
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from datetime import timezone
from email.utils import parsedate_to_datetime
from http.client import HTTPException, IncompleteRead
from itertools import groupby
from pathlib import Path, PurePosixPath
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

from bls_arithmetic_oracle import P, arithmetic_cases

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "demo" / ".bls-cache"
GETH_COMMIT = "b9f3a3d964ed3d31e710ec7dd66da9181477ecb2"
CKZG_COMMIT = "7043f4d4dd7cedf510294d1336a24522c423d09d"
GETH_BASE = f"https://raw.githubusercontent.com/ethereum/go-ethereum/{GETH_COMMIT}/core/vm/testdata/precompiles"
GETH_SHA256 = {
    "blsG1Add.json": "5422535e26e76c5ce11b463db4efb8031ced35e18062348a6a63bd392c555cac",
    "blsG1Mul.json": "617b956de9b3bbbdda8c46d7702c2d82e2c93bc44c4986031875fc826a8e30d2",
    "blsG1MultiExp.json": "b2603f681b9695e6ceb3cc7562c3c922b6db709882c26e84050774c0db7ce33a",
    "blsG2Add.json": "dda1457ba7e3d48dc48fc37f827c69d1a76e3b40652ddfb085db8e3914baf5a0",
    "blsG2Mul.json": "a7d52d2f6f9031dbce0a5af27b95ac81a500d3f35713b175b6e468c2a518099d",
    "blsG2MultiExp.json": "f9b3fabe719b89883be935d7482805ac1fe734419e5ec77707dc262b0fdad926",
    "blsMapG1.json": "0306496993880223cb3d56a718de6746dc3cfee77dae572b9ba30bbbc64d2b24",
    "blsMapG2.json": "8e3aa0a738693ef2b2eac2f12dfad9252642c30129bf8bfeab79dd59e7186700",
    "blsPairing.json": "163ca9fe1345bd310afe399350b008e2e649e2e0539caca5fb4e7281e1896f85",
    "fail-blsG1Add.json": "240555c02a269e381af81fc58cca0e4a36ef186938d8e994a56da0fd2f9a2ad1",
    "fail-blsG1Mul.json": "54328387084e0419884e06172053e876ac20efedb65a19ea736d778fde516c70",
    "fail-blsG1MultiExp.json": "68d9429031d410a16493dc13e0be795dd0ff603609dfc943f016c4b85438ce36",
    "fail-blsG2Add.json": "a153b084e499c1c4a5ae86c9d09869d6398212e1816ce2d33011c4f6b3e374bd",
    "fail-blsG2Mul.json": "a75ba7cb25b8d13271e0b75e882d8fafe5995d7ca45e79dd14ae035a04d6ae60",
    "fail-blsG2MultiExp.json": "31a6f97c0993dd46da273cc8de4cbf39293cb4a49caae949f37ca97964930dbc",
    "fail-blsMapG1.json": "2dd3304500423bdf5aa1fa1d3886307f32b88b3cc913727d7ebc8adf0c0e8323",
    "fail-blsMapG2.json": "101e4e994c1c265a8f49b1ea220f7ee9e9b208a63473fcd86a55a0d5e4a2bd37",
    "fail-blsPairing.json": "438333fb984ac7adef12bfad2d797f32d7c2480f8eaacf21bed16ae22453bf79"
}
CKZG_BASE = f"https://raw.githubusercontent.com/ethereum/c-kzg-4844/{CKZG_COMMIT}"
CKZG_ARCHIVE = f"https://codeload.github.com/ethereum/c-kzg-4844/tar.gz/{CKZG_COMMIT}"
CKZG_SHA256 = "f3770ae12cb5abe5991b4c09d25ae28a01b1c4f575d3107075e2970c99b7971b"
SETUP_SHA256 = "d39b9f2d047cc9dca2de58f264b6a09448ccd34db967881a6713eacacf0f26b7"
CONSENSUS_VERSION = "v1.5.0"
CONSENSUS_SHA256 = "708f8325edc15e567496bdbcc375128b696760e5147dd8bf619de726e4628985"
BLS_TESTS_VERSION = "v0.1.0"
BLS_TESTS_SHA256 = "be9f43d5977cc375b02c5699102746eb6efcb428e5ed4d8412d2ae7a3f1882fc"
H2C_COMMIT = "664b13592116cecc9e52fb192dcde0ade36f904e"
H2C_SHA256 = "9fe3b80a3da49af69ec75642c7176c42d794a0b46a0b43744734606f908218ad"
CONSENSUS_BLS = {
    "sign": (("privkey", "message"), 10),
    "verify": (("pubkey", "message", "signature"), 28),
    "aggregate": (None, 5),
    "fast_aggregate_verify": (("pubkeys", "message", "signature"), 12),
    "eth_fast_aggregate_verify": (("pubkeys", "message", "signature"), 12),
    "aggregate_verify": (("pubkeys", "messages", "signature"), 5),
    "eth_aggregate_pubkeys": (None, 8),
}
EIP2537 = {
    "0b": ("G1Add",), "0c": ("G1MultiExp", "G1Mul"), "0d": ("G2Add",),
    "0e": ("G2MultiExp", "G2Mul"), "0f": ("Pairing",),
    "10": ("MapG1",), "11": ("MapG2",),
}
DENEB = {
    "blob_to_kzg_commitment": (("blob",), 11),
    "compute_kzg_proof": (("blob", "z"), 52),
    "verify_kzg_proof": (("commitment", "z", "y", "proof"), 122),
    "compute_blob_kzg_proof": (("blob", "commitment"), 15),
    "verify_blob_kzg_proof": (("blob", "commitment", "proof"), 29),
    "verify_blob_kzg_proof_batch": (("blobs", "commitments", "proofs"), 24),
}
FULU = {
    "compute_cells": (("blob",), 11),
    "compute_cells_and_kzg_proofs": (("blob",), 11),
    "recover_cells_and_kzg_proofs": (("cell_indices", "cells"), 18),
    "verify_cell_kzg_proof_batch": (("commitments", "cell_indices", "cells", "proofs"), 32),
}
GETH_ERRORS = {
    "invalid input length": "InvalidInput",
    "invalid field element top bytes": "InvalidFieldElement",
    "invalid fp.Element encoding": "InvalidFieldElement",
    "invalid point: not on curve": "InvalidCurvePoint",
    "g1 point is not on correct subgroup": "InvalidSubgroup",
    "g2 point is not on correct subgroup": "InvalidSubgroup",
}


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def retry_after(headers):
    value = (headers or {}).get("Retry-After", "").strip()
    if value.isascii() and value.isdigit():
        # Bound conversion even for arbitrarily long decimal headers.
        digits = value.lstrip("0") or "0"
        return 60 if len(digits) > 2 else min(60, int(digits))
    try:
        date = parsedate_to_datetime(value)
        if date.tzinfo is None:
            date = date.replace(tzinfo=timezone.utc)
        return min(60, max(0, date.timestamp() - time.time()))
    except (ValueError, TypeError, OverflowError, OSError):
        return 0


def download(name, url, sha256):
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / name
    if path.is_file() and digest(path) == sha256:
        return path
    request = Request(url, headers={"User-Agent": "moon-zk-conformance"})
    for attempt in range(5):
        temp = None
        delay = 0
        try:
            with tempfile.NamedTemporaryFile(dir=CACHE, delete=False) as stream:
                temp = Path(stream.name)
                with urlopen(request, timeout=45) as response:
                    length = response.headers.get("Content-Length")
                    shutil.copyfileobj(response, stream)
                    if length is not None and stream.tell() != int(length):
                        raise IncompleteRead(b"")
            if digest(temp) != sha256:
                # A proxy may truncate a response without a Content-Length.
                raise ValueError(f"unexpected SHA-256 for {url}")
            temp.replace(path)
            return path
        except HTTPError as exc:
            exc.close()
            if exc.code not in (429, 500, 502, 503, 504) or attempt == 4:
                raise
            delay = retry_after(exc.headers)
        except (URLError, TimeoutError, ConnectionError, ssl.SSLError, HTTPException, ValueError):
            if attempt == 4:
                raise
        finally:
            if temp is not None:
                temp.unlink(missing_ok=True)
        time.sleep(max(delay, 2**attempt + random.uniform(0, 1)))
    raise AssertionError("unreachable")


def trusted_setup():
    return download("setup.txt", f"{CKZG_BASE}/src/trusted_setup.txt", SETUP_SHA256)


def geth_cases():
    sources = [(address, prefix + f"bls{name}.json")
               for address, names in EIP2537.items() for name in names for prefix in ("", "fail-")]
    with ThreadPoolExecutor(max_workers=2) as executor:
        files = list(executor.map(lambda item: download(item[1], f"{GETH_BASE}/{item[1]}", GETH_SHA256[item[1]]), sources))
    for (address, name), path in zip(sources, files):
        for vector in json.loads(path.read_text(encoding="utf-8")):
            expected = ({"error": GETH_ERRORS[vector["ExpectedError"]]} if "ExpectedError" in vector
                        else vector["Expected"].lower())
            yield address, f"{name}/{vector['Name']}", ["eip2537", address, vector["Input"]], expected


def read_vector(raw):
    """Read the pinned vector YAML subset, including Fulu index and output lists."""
    lines = iter(raw.splitlines())
    first = next(lines)
    if first not in ("input:", "input: []"):
        raise ValueError("expected input mapping or list")
    inputs = {}
    scalar_list = []
    sequence = None
    for line in lines:
        if line.startswith("output:"):
            break
        top_level_item = re.fullmatch(r"- '(0x[0-9a-f]*)'", line)
        if top_level_item:
            if inputs:
                raise ValueError("mixed input mapping and list")
            scalar_list.append(top_level_item[1][2:])
            continue
        if scalar_list:
            raise ValueError("mixed input list and mapping")
        item = re.fullmatch(r"  - '(0x[0-9a-f]*)'", line)
        if item and sequence is not None:
            sequence.append(item[1][2:])
            continue
        field = re.fullmatch(r"  ([a-z_]+):(?: ('0x[0-9a-f]*'|\[.*))?", line)
        if not field or field[1] in inputs:
            raise ValueError("unexpected vector field")
        key, value = field.groups()
        sequence = [] if value is None else None
        if sequence is not None:
            inputs[key] = sequence
        elif value.startswith("["):
            while not value.endswith("]"):
                continuation = next(lines, "")
                if not continuation.startswith("    "):
                    raise ValueError("expected continued numeric index list")
                value += continuation.strip()
            indices = json.loads(value)
            if not all(type(i) is int and 0 <= i < 2**64 for i in indices):
                raise ValueError("expected uint64 indices")
            inputs[key] = indices
        else:
            inputs[key] = value[3:-1]
    else:
        raise ValueError("expected vector output")

    if line == "output:":
        expected = []
        nested = None
        for entry in lines:
            match = re.fullmatch(r"(- - |  - |- )'(0x[0-9a-f]*)'", entry)
            if not match:
                raise ValueError("expected hex item in vector output")
            prefix, value = match.groups()
            if prefix == "- - ":
                if expected and nested is None:
                    raise ValueError("mixed flat and nested vector output")
                nested = []
                expected.append(nested)
            if prefix == "- " and nested is None:
                expected.append(value[2:])
            elif prefix != "- " and nested is not None:
                nested.append(value[2:])
            else:
                raise ValueError("unexpected vector output indentation")
    else:
        value = line.removeprefix("output: ")
        if value in ("true", "false", "null"):
            expected = json.loads(value)
        elif re.fullmatch(r"'0x[0-9a-f]*'", value):
            expected = value[3:-1]
        else:
            raise ValueError("unexpected vector output")
        if any(lines):
            raise ValueError("unexpected content after vector output")
    return inputs or scalar_list, expected


def ckzg_cases(operations):
    vectors = download("ckzg.tar.gz", CKZG_ARCHIVE, CKZG_SHA256)
    with tarfile.open(vectors, "r|gz") as archive:
        for member in archive:
            parts = PurePosixPath(member.name).parts
            if (len(parts) != 6 or parts[1] != "tests" or parts[2] not in operations
                    or parts[3] != "kzg-mainnet" or parts[-1] != "data.yaml"):
                continue
            operation = parts[2]
            fields, _ = operations[operation]
            with archive.extractfile(member) as stream:
                inputs, output = read_vector(stream.read().decode("ascii"))
            if set(fields) != inputs.keys():
                raise ValueError(f"unexpected vector input fields: {member.name}")
            yield operation, parts[4], [operation, *(inputs[key] for key in fields)], (
                {"error": None} if output is None else output
            )


def consensus_cases():
    url = f"https://github.com/ethereum/consensus-spec-tests/releases/download/{CONSENSUS_VERSION}/general.tar.gz"
    path = download(f"consensus-general-{CONSENSUS_VERSION}.tar.gz", url, CONSENSUS_SHA256)
    with tarfile.open(path, "r|gz") as archive:
        for member in archive:
            parts = PurePosixPath(member.name).parts
            if (len(parts) != 8 or parts[:2] != ("tests", "general") or parts[3] != "bls"
                    or parts[-1] != "data.yaml"):
                continue
            fork, operation, name = parts[2], parts[4], parts[6]
            fields, _ = CONSENSUS_BLS[operation]
            with archive.extractfile(member) as stream:
                inputs, output = read_vector(stream.read().decode("ascii"))
            if fields is None and isinstance(inputs, list):
                args = [inputs]
            elif isinstance(inputs, dict) and set(fields or ()) == inputs.keys():
                args = [inputs[key] for key in fields]
            else:
                raise ValueError(f"unexpected BLS vector input: {member.name}")
            yield operation, f"{fork}/{name}", [operation, *args], (
                {"error": None} if output is None else output
            )


def batch_cases():
    # BatchVerify is an extension in ethereum/bls12-381-tests, outside the
    # consensus-spec-tests general release. Fixed entropy is for vectors only.
    url = f"https://github.com/ethereum/bls12-381-tests/releases/download/{BLS_TESTS_VERSION}/bls_tests_json.tar.gz"
    path = download(f"bls_tests_json-{BLS_TESTS_VERSION}.tar.gz", url, BLS_TESTS_SHA256)
    entropy = "42" * 32
    with tarfile.open(path, "r|gz") as archive:
        for member in archive:
            parts = PurePosixPath(member.name).parts
            if not member.isfile() or parts[0] != "batch_verify":
                continue
            with archive.extractfile(member) as stream:
                vector = json.load(stream)
            inputs = vector["input"]
            yield "batch_verify", parts[-1], [
                "batch_verify", inputs["pubkey"], inputs["message"], inputs["signature"], entropy,
            ], vector["output"]


def batch_negative_cases(valid):
    operation, _, (_, pks, msgs, sigs, entropy), _ = valid
    # Swapping two distinct, well-formed signatures preserves their sum but
    # invalidates the individual equations a batch verifier needs to check.
    yield operation, "swapped signatures", [operation, pks, msgs, sigs[::-1], entropy], False
    yield operation, "mismatched counts", [operation, pks, msgs, sigs[:-1], entropy], False
    yield operation, "malformed signature", [operation, pks, msgs, ["00", *sigs[1:]], entropy], False
    yield operation, "insufficient entropy", [operation, pks, msgs, sigs, entropy[:-2]], {"error": "InvalidInput"}


def rfc9380_cases():
    url = f"https://codeload.github.com/cfrg/draft-irtf-cfrg-hash-to-curve/tar.gz/{H2C_COMMIT}"
    path = download(f"h2c-{H2C_COMMIT[:7]}.tar.gz", url, H2C_SHA256)
    xmd = {"expand_message_xmd_SHA256_38.json", "expand_message_xmd_SHA256_256.json"}
    suite = "BLS12381G2_XMD:SHA-256_SSWU_RO_.json"
    with tarfile.open(path, "r|gz") as archive:
        for member in archive:
            parts = PurePosixPath(member.name).parts
            if len(parts) != 4 or parts[1:3] != ("poc", "vectors"):
                continue
            name = parts[-1]
            if name not in xmd and name != suite:
                continue
            with archive.extractfile(member) as stream:
                vectors = json.load(stream)
            if name == suite:
                dst = vectors["dst"].encode("ascii").hex()
                for index, row in enumerate(vectors["vectors"]):
                    point = row["P"]
                    coords = (c for axis in ("x", "y") for c in point[axis].split(","))
                    # EIP-2537 encoding preserves both coordinates and Fp2 component order.
                    output = "".join(int(c, 16).to_bytes(64, "big").hex() for c in coords)
                    yield "hash_to_g2", f"J.10.1/{index}", [
                        "hash_to_g2", row["msg"].encode("ascii").hex(), dst,
                    ], output
            else:
                dst = vectors["DST"].encode("ascii").hex()
                for index, row in enumerate(vectors["tests"]):
                    yield "expand_message_xmd", f"{name}/{index}", [
                        "expand_message_xmd", row["msg"].encode("ascii").hex(), dst,
                        int(row["len_in_bytes"], 16),
                    ], row["uniform_bytes"]


def utility_cases():
    for length in (0, 1, 55, 56, 63, 64, 65, 128):
        message = bytes(i % 256 for i in range(length))
        yield "sha256", str(length), ["sha256", message.hex()], hashlib.sha256(message).hexdigest()
    identity = bytes(48)
    identity = b"\xc0" + identity[1:]
    output = bytes([1]) + hashlib.sha256(identity).digest()[1:]
    yield "versioned_hash", "identity", ["versioned_hash", identity.hex()], output.hex()
    for name, point in (("no compression", bytes(48)), ("infinity with sign", b"\xe0" + bytes(47)),
                        ("infinity with payload", identity[:-1] + b"\x01"),
                        ("x equals p", bytes([0x80 | (P >> 376)]) + P.to_bytes(48, "big")[1:]),
                        ("non-subgroup", b"\x80" + bytes(47))):
        kind = {"x equals p": "InvalidFieldElement", "non-subgroup": "InvalidSubgroup"}.get(name, "InvalidCurvePoint")
        yield "versioned_hash", name, ["versioned_hash", point.hex()], {"error": kind}


def run_suite(cli, scratch, label, cases, setup=None, *, shared_setup=False):
    results = []
    groups = [cases] if shared_setup else (list(group) for _, group in groupby(cases, key=lambda case: case[0]))
    for group in groups:
        payload = scratch / "requests.json"
        payload.write_text(json.dumps([args for _, _, args, _ in group]), encoding="ascii")
        cmd = [str(cli), "bls-vectors", str(payload)]
        if setup is not None:
            cmd += ["--setup", str(setup)]
        completed = subprocess.run(cmd, cwd=ROOT, encoding="utf-8", capture_output=True, timeout=125)
        if completed.returncode:
            raise RuntimeError(f"CLI failed for {label}/{group[0][0]}: {completed.stdout[-500:]} {completed.stderr}")
        rows = [json.loads(line) for line in completed.stdout.splitlines()]
        if len(rows) != len(group):
            raise ValueError(f"expected {len(group)} CLI results, got {len(rows)}")
        for (operation, name, _, expected), actual in zip(group, rows):
            expected_error = isinstance(expected, dict) and "error" in expected
            if expected_error:
                code = expected["error"]
                error = actual.get("error", "")
                passed = bool(error) and (code is None or error.startswith(code + ":"))
            else:
                passed = actual.get("result", {}) == expected
            row = {"suite": label, "operation": operation, "case": name, "passed": passed,
                   "expected": ("rejection" if expected_error else "false" if expected is False else "success")}
            if not passed:
                row.update(detail=str(actual)[:300], want=str(expected)[:300])
                print(f"FAIL {operation}/{name}: {row['detail']}", flush=True)
            results.append(row)
    return results


def main():
    from verify_zk import DEMO_OUT, ensure_native_cli

    started = time.perf_counter()
    cli = ensure_native_cli()
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="bls-conformance-", dir=CACHE if CACHE.exists() else DEMO_OUT) as directory:
        scratch = Path(directory)
        geth = list(geth_cases())
        if len(geth) != 928:
            raise ValueError(f"unexpected Geth vector count: {len(geth)}")
        results = run_suite(cli, scratch, "Geth Pectra", geth)
        ckzg = list(ckzg_cases(DENEB | FULU))
        counts = Counter(op for op, *_ in ckzg)
        if counts != {op: count for op, (_, count) in (DENEB | FULU).items()}:
            raise ValueError(f"unexpected c-kzg vector counts: {counts}")
        deneb = [case for case in ckzg if case[0] in DENEB]
        fulu = [case for case in ckzg if case[0] in FULU]
        setup = trusted_setup()
        results += run_suite(cli, scratch, "c-kzg Deneb", deneb, setup, shared_setup=True)
        # Reuse a single setup and FK20 precomputation for every Fulu vector.
        results += run_suite(cli, scratch, "c-kzg Fulu", fulu, setup, shared_setup=True)
        results += run_suite(cli, scratch, "Python arithmetic and encoding",
                             [*arithmetic_cases(), *utility_cases()])
        consensus = list(consensus_cases())
        counts = Counter(op for op, *_ in consensus)
        if counts != {op: count for op, (_, count) in CONSENSUS_BLS.items()}:
            raise ValueError(f"unexpected consensus BLS vector counts: {counts}")
        results += run_suite(cli, scratch, "Ethereum consensus-spec-tests", consensus)
        batch = list(batch_cases())
        if len(batch) != 1:
            raise ValueError(f"unexpected Ethereum batch vector count: {len(batch)}")
        results += run_suite(cli, scratch, "Ethereum bls12-381-tests", batch)
        results += run_suite(cli, scratch, "Batch verification negative cases", batch_negative_cases(batch[0]))
        rfc = list(rfc9380_cases())
        counts = Counter(op for op, *_ in rfc)
        if counts != {"expand_message_xmd": 20, "hash_to_g2": 5}:
            raise ValueError(f"unexpected RFC 9380 vector counts: {counts}")
        results += run_suite(cli, scratch, "RFC 9380", rfc)
        with setup.open(encoding="ascii") as stream:
            g1_count, g2_count = int(next(stream)), int(next(stream))
            values = stream.read().split()
        end = g1_count + g2_count
        setup_json = scratch / "setup.json"
        setup_json.write_text(json.dumps({
            "g1_lagrange": values[:g1_count], "g2_monomial": values[g1_count:end], "g1_monomial": values[end:],
        }), encoding="ascii")
        representative = next(case for case in deneb if case[0] == "blob_to_kzg_commitment"
                              and isinstance(case[3], str) and not case[3].startswith("c0"))
        cells_example = next(case for case in fulu if case[0] == "compute_cells"
                             and isinstance(case[3], list))
        results += run_suite(cli, scratch, "JSON trusted setup", [representative, cells_example],
                             setup_json, shared_setup=True)
        legacy_setup = scratch / "legacy-setup.txt"
        legacy_setup.write_text("\n".join([str(g1_count), str(g2_count), *values[:end]]) + "\n",
                                encoding="ascii")
        legacy_cell_request = (*cells_example[:3], {"error": "InvalidInput"})
        results += run_suite(cli, scratch, "Legacy Deneb trusted setup",
                             [representative, legacy_cell_request], legacy_setup, shared_setup=True)

    counts = Counter((row["suite"], row["operation"], row["passed"]) for row in results)
    summary = [
        "# BLS12-381 external conformance", "",
        f"- Geth Pectra vectors at {GETH_COMMIT}",
        f"- c-kzg Deneb and Fulu vectors and setup at {CKZG_COMMIT}",
        f"- Ethereum consensus-spec-tests {CONSENSUS_VERSION} (general)",
        f"- Ethereum bls12-381-tests {BLS_TESTS_VERSION} (BatchVerify)",
        f"- RFC 9380 vectors at {H2C_COMMIT}",
        f"- Native release elapsed time {time.perf_counter() - started:.1f} s", "",
        "| Suite | Operation | Passed | Total |", "| --- | --- | ---: | ---: |",
    ]
    for suite, operation in sorted({key[:2] for key in counts}):
        passed = counts[suite, operation, True]
        summary.append(f"| {suite} | {operation} | {passed} | {passed + counts[suite, operation, False]} |")
    passed = sum(row["passed"] for row in results)
    summary += ["", f"**{passed}/{len(results)} passed**"]
    markdown = "\n".join(summary) + "\n"
    (DEMO_OUT / "bls-oracle-summary.md").write_text(markdown, encoding="utf-8")
    (DEMO_OUT / "bls-oracle.json").write_text(json.dumps({
        "geth_commit": GETH_COMMIT, "ckzg_commit": CKZG_COMMIT,
        "consensus_version": CONSENSUS_VERSION, "batch_version": BLS_TESTS_VERSION,
        "rfc9380_vectors_commit": H2C_COMMIT, "elapsed_seconds": round(time.perf_counter() - started, 3),
        "fulu_passed": sum(row["passed"] for row in results if row["suite"] == "c-kzg Fulu"),
        "fulu_total": len(fulu),
        "passed": passed, "total": len(results), "cases": results,
    }, indent=2) + "\n", encoding="utf-8")
    print(markdown)
    if passed != len(results):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
