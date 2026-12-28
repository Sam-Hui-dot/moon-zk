"""Windows rc3 release diagnostic. Instrument a COPY of Moon's C output."""
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys

OUT = Path("demo/out/z19")
KEYS = OUT / "fixtures"
BUILD = Path("_build/native/release/build/cmd/main")
# Exclusive QPC buckets. Never count self-verification as part of load or prove.
STAGES = {
    "parse": r"zkey__from__bytes$",
    "prove_other": r"prove__zkey$",
    "encode": r"proof__to__snarkjs__json$",
    "curve": r"is__on__curve$",
    "g1": r"BlsG1\d+(is__in__subgroup|has__prime__order)$",
    "g2": r"(G2Affine|BlsG2)\d+(has__prime__order|is__in__subgroup)$",
    "msm": r"g[12]__msm__raw(_2einner)?$",
    "fft": r"radix2__fft__(in__place|core)$",
    "check_msm": None,
    "check_fft": None,
}
HEADER = r"""
#include <stdio.h>
__declspec(dllimport) int __stdcall QueryPerformanceCounter(long long*);
__declspec(dllimport) int __stdcall QueryPerformanceFrequency(long long*);
static int stage = -1;
static long long sums[10], last;
static int enter(int next) {
  long long t;
  QueryPerformanceCounter(&t);
  int old = stage;
  if (old >= 0) sums[old] += t - last;
  last = t;
  stage = next;
  return old;
}
static void dump_profile(void) {
  long long f;
  QueryPerformanceFrequency(&f);
  for (int i=0; i<10; i++) fprintf(stderr, "%.6f ", sums[i]*1000.0/f);
}
"""


def instrument(m):
    ret, name, args = m.groups()
    stage = next((i for i, pat in enumerate(STAGES.values()) if pat and re.search(pat, name)), None)
    if stage is None:
        return m[0]
    params = ", ".join(arg.split()[-1] for arg in args.split(","))
    target = str(stage)
    if stage >= 3:
        target = "stage < 0 ? -1 : " + target
    if stage in (6, 7):
        target += " + (stage == 0 ? 2 : 0)"
    return f"""static {ret} prof_{name}({args});
{m[0]}
  int prev = enter({target});
  {ret} result = prof_{name}({params});
  enter(prev);
  {'dump_profile();' if stage == 2 else ''}
  return result;
}}
static {ret} prof_{name}({args}) {{"""


def build():
    src = (BUILD / "main.c").read_text(encoding="utf-8")
    pattern = r"^static ([^\n(]+?) (_M0\w+)\(([^();]*)\) \{"
    (OUT / "prof.c").write_text(HEADER + re.sub(pattern, instrument, src, flags=re.M), encoding="utf-8")
    plan = subprocess.check_output(["moon", "build", "--dry-run", "--target", "native",
                                    "--release", "--deny-warn", "cmd/main"], encoding="utf8")
    home = Path(shutil.which("moon")).parents[1]
    env = os.environ.copy()
    compile_cmd = link = None
    for line in plan.splitlines():
        line = line.strip().replace("$MOON_HOME", home.as_posix())
        if line.startswith(("LIB=", "INCLUDE=")):
            k, v = line.split("=", 1)
            env[k] = v
        if "cl.exe" in line and line.endswith("main.c /MT"):
            compile_cmd = shlex.split(line.replace("./" + BUILD.as_posix() + "/__moonbit_link_core__/main.obj",
                                                   "demo/out/z19/prof.obj").replace(
                                                       "./" + BUILD.as_posix() + "/main.c", "demo/out/z19/prof.c"))
        if "cl.exe" in line and "/Fe" in line and "main.exe" in line:
            link = shlex.split(line.replace("./" + BUILD.as_posix() + "/__moonbit_link_core__/main.obj",
                                            "demo/out/z19/prof.obj").replace(
                                                "./" + BUILD.as_posix() + "/main.exe", "demo/out/z19/prof.exe"))
    if not compile_cmd or not link or not any(arg.endswith("/prof.obj") for arg in compile_cmd) or not any(
            arg.endswith("/prof.exe") for arg in link):
        raise ValueError("Unsupported Moon/MSVC build plan")
    subprocess.run(compile_cmd, env=env, check=True)
    subprocess.run(link, env=env, check=True)


if __name__ == "__main__":
    if sys.argv[1:] not in (["base"], ["z19"]):
        raise SystemExit("Usage: python demo/profile_zkey.py base|z19")
    OUT.mkdir(parents=True, exist_ok=True)
    subprocess.run(["moon", "build", "--target", "native", "--release", "--deny-warn", "cmd/main"], check=True)
    if sys.argv[1] == "base":
        shutil.copytree(OUT.parent / "application-keys", KEYS)
        shutil.copyfile(BUILD / "main.exe", OUT / "base.exe")
    build()
    rows = {}
    for manifest in ("original", "manifest"):
        for r in json.loads((KEYS / (manifest + ".json")).read_text()):
            if r["name"] not in ("eddsa_poseidon_original", "poseidon_merkle_d8", "bls_poseidon_merkle_d8"):
                continue
            result = subprocess.run([OUT / "prof.exe", "bench-application", r["curve"] + "-" + r["protocol"],
                                     KEYS / r["key"], KEYS / r["witness"]], capture_output=True, check=True)
            stages = dict(zip(STAGES, map(float, result.stderr.split()), strict=True))
            print(r["key"], stages, result.stdout, flush=True)
            rows[r["key"]] = dict(stages=stages, **json.loads(result.stdout))
    (OUT / ("profile-" + sys.argv[1] + ".json")).write_text(json.dumps(rows, indent=2))
