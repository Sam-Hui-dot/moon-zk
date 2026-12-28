"""Reconstruct the include graph from two local archives without extracting dependency code."""
import argparse
import hashlib
import json
import posixpath
import re
import tarfile
from pathlib import Path

COMMIT = "c322e17468dd601729a2c6544807c742939553ab"
AUDIT = Path(__file__).parent / "circom/zk-kit-audit.json"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def checked_inventory():
    inventory = json.loads(AUDIT.read_text(encoding="utf-8"))
    canonical = json.dumps(inventory, sort_keys=True, separators=(",", ":")).encode()
    expected = "45e0ebbfd0c99666b63deb1b86503b69c2b596e0fe25c07e1b5bbb9b1722f703"
    if inventory["commit"] != COMMIT or digest(canonical) != expected:
        raise ValueError("unexpected zk-kit include graph, license or SHA-256")
    return inventory


SOURCE = AUDIT.parent
UPSTREAM = SOURCE / "upstream/zk-kit"
LOCAL = SOURCE / "adapters"
TEMPLATES = {"lt64": "safe-comparators.circom", "unpack": "unpack-element.circom",
             "bls_lt64": "safe-comparators.circom"}


def build_inventory():
    upstream = checked_inventory()
    files = dict(upstream["license_sha256"])
    for name in set(TEMPLATES.values()):
        path = "packages/utils/src/" + name
        row = upstream["files"][path]
        if row["package_license"] != "MIT":
            raise ValueError("unexpected template license")
        files[path] = row["sha256"]
    if {p.relative_to(UPSTREAM).as_posix() for p in UPSTREAM.rglob("*") if p.is_file()} != set(files):
        raise ValueError("unexpected upstream files")
    for path, expected in files.items():
        data = (UPSTREAM / path).read_bytes()
        if digest(data) != expected:
            raise ValueError("upstream byte mismatch: " + path)
        if path.endswith(".circom") and includes(data) != ["bitify.circom"]:
            raise ValueError("unexpected include")
    local = {}
    for name, deps in [("bitify.circom", []), ("compare.circom", [TEMPLATES["lt64"]]),
                       ("unpack.circom", [TEMPLATES["unpack"]])]:
        data = (LOCAL / name).read_bytes()
        if not data.startswith(b"// SPDX-License-Identifier: Apache-2.0\n") or includes(data) != deps:
            raise ValueError("unexpected local license or includes")
        local[name] = dict(sha256=digest(data), includes=deps)
    return dict(upstream=upstream, compiled=dict(license="MIT", files=files, local_license="Apache-2.0",
                                                local=local, templates=TEMPLATES,
                                                resolution="isolated directory, local bitify.circom"))


def archive(path):
    with tarfile.open(path) as tar:
        return {m.name.split("/", 1)[1]: tar.extractfile(m).read() for m in tar if m.isfile()}


def includes(data):
    src = re.sub(r"//[^\n]*|/\*.*?\*/", "", data.decode(), flags=re.S)
    return re.findall(r'\binclude\s*"([^"]+)"\s*;', src)


def audit(upstream, library):
    kit, lib = archive(upstream), archive(library)
    if b'resolution: "circomlib@npm:2.0.5"' not in kit["yarn.lock"]:
        raise ValueError("unexpected lockfile")
    package = json.loads(lib["package.json"])
    if package["version"] != "2.0.5" or package["license"] != "GPL-3.0":
        raise ValueError("unexpected dependency release")
    graph, files = {}, {}

    def walk(name):
        if name in graph:
            return
        graph[name] = []
        for dep in includes(lib[name]):
            target = posixpath.normpath(posixpath.join(posixpath.dirname(name), dep))
            graph[name].append(target)
            walk(target)

    for name, data in sorted(kit.items()):
        if not name.endswith(".circom"):
            continue
        base = name.split("/")[1]
        meta = json.loads(kit[f"packages/{base}/package.json"])
        direct = []
        for inc in includes(data):
            local = posixpath.join(posixpath.dirname(name), inc)
            if local in kit:
                direct.append(local)
            else:
                target = inc.removeprefix("circomlib/") if inc.startswith("circomlib/") else "circuits/" + inc
                walk(target)
                direct.append("circomlib/" + target)
        files[name] = dict(sha256=digest(data), package_license=meta["license"], includes=direct,
                           templates=re.findall(r"\btemplate\s+(\w+)\s*\(", data.decode()))
    return dict(repository="privacy-scaling-explorations/zk-kit.circom", commit=COMMIT,
                license_sha256={k: digest(kit[k]) for k in ("LICENSE", "packages/utils/LICENSE")},
                files=files, circomlib=dict(version=package["version"], license=package["license"],
                                            archive_sha256=digest(library.read_bytes()), includes=graph))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kit", type=Path)
    parser.add_argument("circomlib", type=Path)
    args = parser.parse_args()
    if audit(args.kit, args.circomlib) != checked_inventory():
        raise ValueError("archives differ from pinned inventory")
    print("PASS zk-kit inventory", COMMIT)
