"""Native conformance against pinned Geth Pectra and c-kzg Deneb vectors."""

import hashlib
import json
import re
import shutil
import subprocess
import tarfile
import tempfile
import time
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from itertools import groupby
from pathlib import Path
from urllib.request import Request, urlopen

from bls_arithmetic_oracle import P, arithmetic_cases
from verify_zk import DEMO_OUT, ROOT, ensure_native_cli

CACHE = ROOT / "demo" / ".bls-cache"
GETH_COMMIT = "b9f3a3d964ed3d31e710ec7dd66da9181477ecb2"
CKZG_COMMIT = "7043f4d4dd7cedf510294d1336a24522c423d09d"
GETH_BASE = f"https://raw.githubusercontent.com/ethereum/go-ethereum/{GETH_COMMIT}/core/vm/testdata/precompiles"
CKZG_BASE = f"https://raw.githubusercontent.com/ethereum/c-kzg-4844/{CKZG_COMMIT}"
CKZG_ARCHIVE = f"https://codeload.github.com/ethereum/c-kzg-4844/tar.gz/{CKZG_COMMIT}"
CKZG_SHA256 = "f3770ae12cb5abe5991b4c09d25ae28a01b1c4f575d3107075e2970c99b7971b"
SETUP_SHA256 = "d39b9f2d047cc9dca2de58f264b6a09448ccd34db967881a6713eacacf0f26b7"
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


def download(name, url, sha256=None):
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / name
    if path.exists() and (sha256 is None or digest(path) == sha256):
        return path
    request = Request(url, headers={"User-Agent": "moon-zk-conformance"})
    for attempt in range(3):
        try:
            with tempfile.NamedTemporaryFile(dir=CACHE, delete=False) as stream:
                temp = Path(stream.name)
                with urlopen(request, timeout=45) as response:
                    shutil.copyfileobj(response, stream)
            if sha256 is not None and digest(temp) != sha256:
                raise ValueError(f"unexpected SHA-256 for {url}")
            temp.replace(path)
            return path
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2**attempt)
        finally:
            if "temp" in locals():
                temp.unlink(missing_ok=True)
    raise AssertionError("unreachable")


def trusted_setup():
    return download("setup.txt", f"{CKZG_BASE}/src/trusted_setup.txt", SETUP_SHA256)


def geth_cases():
    sources = [(address, prefix + f"bls{name}.json")
               for address, names in EIP2537.items() for name in names for prefix in ("", "fail-")]
    with ThreadPoolExecutor(max_workers=6) as executor:
        files = list(executor.map(lambda item: download(item[1], f"{GETH_BASE}/{item[1]}"), sources))
    for (address, name), path in zip(sources, files):
        for vector in json.loads(path.read_text(encoding="utf-8")):
            expected = ({"error": GETH_ERRORS[vector["ExpectedError"]]} if "ExpectedError" in vector
                        else vector["Expected"].lower())
            yield address, f"{name}/{vector['Name']}", ["eip2537", address, vector["Input"]], expected


def read_vector(raw):
    """Read the pinned c-kzg vector YAML subset: hex, booleans, null, hex lists."""
    lines = iter(raw.splitlines())
    if next(lines) != "input:":
        raise ValueError("expected input mapping")
    inputs = {}
    sequence = None
    for line in lines:
        if line.startswith("output:"):
            break
        item = re.fullmatch(r"  - '(0x[0-9a-f]*)'", line)
        if item and sequence is not None:
            sequence.append(item[1][2:])
            continue
        field = re.fullmatch(r"  ([a-z_]+):(?: ('0x[0-9a-f]*'|\[\]))?", line)
        if not field or field[1] in inputs:
            raise ValueError("unexpected vector field")
        key, value = field.groups()
        sequence = [] if value in (None, "[]") else None
        inputs[key] = sequence if sequence is not None else value[3:-1]
    else:
        raise ValueError("expected vector output")

    if line == "output:":
        expected = []
        for entry in lines:
            match = re.fullmatch(r"- '(0x[0-9a-f]*)'", entry)
            if not match:
                raise ValueError("expected hex item in vector output")
            expected.append(match[1][2:])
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
    return inputs, expected


def deneb_cases():
    vectors = download("ckzg.tar.gz", CKZG_ARCHIVE, CKZG_SHA256)
    with tarfile.open(vectors, "r|gz") as archive:
        for member in archive:
            parts = Path(member.name).parts
            if (len(parts) != 6 or parts[1] != "tests" or parts[2] not in DENEB
                    or parts[3] != "kzg-mainnet" or parts[-1] != "data.yaml"):
                continue
            operation = parts[2]
            fields, _ = DENEB[operation]
            with archive.extractfile(member) as stream:
                inputs, output = read_vector(stream.read().decode("ascii"))
            if set(fields) != inputs.keys():
                raise ValueError(f"unexpected vector input fields: {member.name}")
            yield operation, parts[4], [operation, *(inputs[key] for key in fields)], (
                {"error": None} if output is None else output
            )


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


def run_suite(cli, scratch, label, cases, setup=None):
    results = []
    for _, group in groupby(cases, key=lambda case: case[0]):
        group = list(group)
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
    started = time.perf_counter()
    cli = ensure_native_cli()
    DEMO_OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="bls-conformance-", dir=CACHE if CACHE.exists() else DEMO_OUT) as directory:
        scratch = Path(directory)
        geth = list(geth_cases())
        if len(geth) != 928:
            raise ValueError(f"unexpected Geth vector count: {len(geth)}")
        results = run_suite(cli, scratch, "Geth Pectra", geth)
        deneb = list(deneb_cases())
        counts = Counter(op for op, *_ in deneb)
        if counts != {op: count for op, (_, count) in DENEB.items()}:
            raise ValueError(f"unexpected c-kzg vector counts: {counts}")
        setup = trusted_setup()
        results += run_suite(cli, scratch, "c-kzg Deneb", deneb, setup)
        results += run_suite(cli, scratch, "Python arithmetic and encoding",
                             [*arithmetic_cases(), *utility_cases()])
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
        results += run_suite(cli, scratch, "JSON trusted setup", [representative], setup_json)

    counts = Counter((row["suite"], row["operation"], row["passed"]) for row in results)
    summary = [
        "# BLS12-381 external conformance", "",
        f"- Geth Pectra vectors at {GETH_COMMIT}",
        f"- c-kzg Deneb vectors and setup at {CKZG_COMMIT}",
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
        "passed": passed, "total": len(results), "cases": results,
    }, indent=2) + "\n", encoding="utf-8")
    print(markdown)
    if passed != len(results):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
