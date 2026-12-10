"""Differential BN254 checks against Python integers, without a crypto dependency."""

import argparse
from collections import Counter
from dataclasses import dataclass
from functools import cache
from itertools import islice, product
from pathlib import Path
import random
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
P = 21888242871839275222246405745257275088696311157297823662689037894645226208583
R = 21888242871839275222246405745257275088548364400416034343698204186575808495617
RADIX = 1 << 256
MASK = RADIX - 1
SEED = 0x5A32424E323534
FAMILIES = ("u256", "fp", "fr", "fq2", "fq6", "fq12", "g1", "g2")


@dataclass(frozen=True)
class Vector:
    family: str
    op: str
    args: tuple[int, ...]
    expected: tuple[int, ...] | None

    def line(self):
        if self.op == "msm":
            # The MSM header and table indices are decimal. Field words are hex.
            count, *words = self.args
            table_end = count * (2 if self.family == "g1" else 4)
            table = [hex(x) for x in words[:table_end]]
            entries = [str(x) if i % 2 == 0 else hex(x) for i, x in enumerate(words[table_end:])]
            return " ".join((self.family, self.op, str(count), *table, *entries))
        args = (str(x) if self.op == "from_int" or (self.op == "frob" and i == len(self.args) - 1)
                else hex(x)
                for i, x in enumerate(self.args))
        return " ".join((self.family, self.op, *args))

    def result(self):
        return "-" if self.expected is None else " ".join(f"0x{x:064x}" for x in self.expected)


def edge_values():
    values = {0, 1, 2, MASK, MASK - 1}
    limb = (1 << 64) - 1
    values.update(sum(limb << (64 * i) for i, bit in enumerate(bits) if bit)
                  for bits in product((0, 1), repeat=4))
    for bit in (31, 32, 63, 64, 65, 95, 96, 127, 128, 129, 191, 192, 193, 253, 254, 255, 256):
        values.update((1 << bit) + d for d in range(-2, 3))
    for m in (P, R):
        for center in (*range(m, RADIX, m), RADIX % m, RADIX ** 2 % m, pow(RADIX, -1, m)):
            values.update(center + d for d in range(-3, 4))
    return sorted(x for x in values if 0 <= x <= MASK)


EDGES = edge_values()


def sample(rng, pool, i, limit):
    if i < len(pool):
        return pool[i]
    if i % 4 == 0:
        return (rng.choice(pool) + rng.randrange(-65536, 65536)) % limit
    return rng.randrange(limit)


def wide_vectors(rng):
    for i in range(4096):
        a = sample(rng, EDGES, i, RADIX)
        b = EDGES[-i - 1] if i < len(EDGES) else sample(rng, EDGES, i, RADIX)
        value = a * b
        yield Vector("u256", "mul_wide", (a, b), (value >> 256, value & MASK))


def prime_vectors(family, m, rng):
    pool = sorted({x % m for x in EDGES})
    radix_inv = pow(RADIX, -1, m)
    mont_edges = sorted({x * radix_inv % m for x in EDGES})
    pairs = list(product((0, 1, m - 2, m - 1), repeat=2))
    for op in ("add", "sub", "mul", "square", "encode", "decode", "inv", "pow"):
        count = 2400 if op in {"inv", "pow"} else 5600
        for i in range(count):
            a = sample(rng, pool, i, m)
            b = pool[-i - 1] if i < len(pool) else sample(rng, pool, i, m)
            if op in {"add", "sub", "mul"} and i < len(pairs):
                a, b = pairs[i]
            elif op in {"add", "sub", "mul", "square"} and len(pool) <= i < len(pool) + len(mont_edges):
                j = i - len(pool)
                a, b = mont_edges[j], mont_edges[-j - 1]
            if op in {"add", "sub", "mul"}:
                value = {"add": a + b, "sub": a - b, "mul": a * b}[op]
                args = (a, b)
            elif op == "pow":
                b = sample(rng, EDGES, i, RADIX)
                # Includes 0^0 as well as zero with a full-width exponent.
                args, value = (a, b), pow(a, b, m)
            elif op == "decode":
                a = sample(rng, EDGES, i, RADIX)
                args, value = (a,), a * radix_inv
            elif op == "encode":
                args, value = (a,), a * RADIX
            elif op == "inv":
                args, value = (a,), pow(a, -1, m) if a else None
            else:
                args, value = (a,), a * a
            expected = None if value is None else (value % m,)
            yield Vector(family, op, args, expected)

    for i in range(2000):
        x = sample(rng, EDGES, i, RADIX) if i % 2 == 0 or i < len(EDGES) else rng.randrange(m)
        yield Vector(family, "canonical", (x,), (x,) if x < m else None)

    signed32 = [-(1 << 31), -(1 << 31) + 1, -2, -1, 0, 1, 2, (1 << 31) - 1]
    for i in range(256):
        x = sample(rng, signed32, i, 1 << 32)
        x = x if x < (1 << 31) else x - (1 << 32)
        yield Vector(family, "from_int", (x,), (x % m,))

    for i in range(4096):
        # Exercise REDC below m*RADIX and with an unrestricted high word.
        upper_limit, high_pool = (m, pool) if i % 2 else (RADIX, EDGES)
        hi = sample(rng, high_pool, i // 2, upper_limit)
        lo = sample(rng, EDGES, i, RADIX)
        if i < 8:
            lo, hi = ((0, 0), (MASK, m - 1), (0, m), (1, m - 1),
                      (0, 2 * m), (0, 1), (MASK, MASK), (1, 0))[i]
        expected = ((lo + (hi << 256)) * radix_inv % m,)
        yield Vector(family, "redc", (lo, hi), expected)

        a = sample(rng, high_pool, i // 2, upper_limit)
        b = high_pool[-(i // 2) - 1] if i // 2 < len(high_pool) else sample(rng, high_pool, i, upper_limit)
        if i == 0:
            a, b = 2 * m, 3 * m
        elif i == 2:
            a, b = MASK, MASK
        yield Vector(family, "mont_mul", (a, b), (a * b * radix_inv % m,))

    if family == "fr":
        for i in range(2048):
            x = sample(rng, EDGES, i, RADIX)
            yield Vector(family, "reduce", (x,), (x % m,))


class PolynomialField:
    """Fp[X]/(X^n + c X^(n/2) + d), using schoolbook convolution."""

    def __init__(self, n, c, d):
        self.n = n
        self.c = c
        self.d = d
        self.one = (1,) + (0,) * (n - 1)

    def mul(self, a, b):
        n = self.n
        k = n // 2
        terms = [0] * (2 * n - 1)
        for i, x in enumerate(a):
            for j, y in enumerate(b):
                terms[i + j] += x * y
        for i in range(2 * n - 2, n - 1, -1):
            terms[i - n] -= self.d * terms[i]
            terms[i - k] -= self.c * terms[i]
        return tuple(x % P for x in terms[:n])

    def power(self, a, exponent):
        result = self.one
        while exponent:
            if exponent & 1:
                result = self.mul(result, a)
            exponent >>= 1
            if exponent:
                a = self.mul(a, a)
        return result

    def inv(self, a):
        if not any(a):
            return None
        # Solve the multiplication-by-a linear system over Fp.
        n = self.n
        columns = [self.mul(a, basis) for basis in self.bases()]
        rows = [list(row) + [rhs] for row, rhs in zip(zip(*columns), self.one)]
        for j in range(n):
            pivot = next(i for i in range(j, n) if rows[i][j])
            rows[j], rows[pivot] = rows[pivot], rows[j]
            scale = pow(rows[j][j], -1, P)
            rows[j] = [x * scale % P for x in rows[j]]
            for i in range(n):
                if i != j and rows[i][j]:
                    factor = rows[i][j]
                    rows[i] = [(x - factor * y) % P for x, y in zip(rows[i], rows[j])]
        return tuple(row[-1] for row in rows)

    def bases(self):
        return [tuple(int(i == j) for i in range(self.n)) for j in range(self.n)]

    @staticmethod
    def apply(columns, a):
        return tuple(sum(x * y for x, y in zip(row, a)) % P for row in zip(*columns))

    def frobenius_powers(self):
        bases = self.bases()
        first = [self.power(b, P) for b in bases]
        maps = [bases]
        for _ in range(1, self.n):
            maps.append([self.apply(first, col) for col in maps[-1]])
        return maps


def tower_to_poly(words):
    n = len(words)
    if n == 2:
        return words
    # v^3 = w^6 = 9 + u. Fq12 serializes its even powers before its odd powers.
    ordered = (words[0:2], words[2:4], words[4:6]) if n == 6 else (
        words[0:2], words[6:8], words[2:4], words[8:10], words[4:6], words[10:12])
    return tuple((a - 9 * b) % P for a, b in ordered) + tuple(b for _, b in ordered)


def poly_to_tower(poly):
    n = len(poly)
    if n == 2:
        return poly
    mid = n // 2
    indices = range(mid) if n == 6 else (0, 2, 4, 1, 3, 5)
    return tuple(word for i in indices for word in ((poly[i] + 9 * poly[i + mid]) % P, poly[i + mid]))


def tower_vectors(family, n, rng):
    field = PolynomialField(n, 0, 1) if n == 2 else PolynomialField(n, -18, 82)
    maps = field.frobenius_powers()
    pool = sorted({x % P for x in EDGES})

    def element(i):
        if i == 0:
            return (0,) * n
        if i <= n:
            return tuple(int(k == i - 1) for k in range(n))
        if i <= 2 * n:
            return tuple(P - 1 if k == i - n - 1 else 0 for k in range(n))
        return tuple(sample(rng, pool, i + k, P) for k in range(n))

    powers = [0, 1, -1, -(1 << 31), (1 << 31) - 1, *range(-2 * n, 2 * n + 1)]
    for op in ("mul", "square", "inv", "frob"):
        for i in range(512):
            words = element(i)
            a = tower_to_poly(words)
            args = words
            if op == "mul":
                b = element((i + 1) % 512)
                args += b
                value = field.mul(a, tower_to_poly(b))
            elif op == "square":
                value = field.mul(a, a)
            elif op == "inv":
                value = field.inv(a)
            else:
                power = powers[i % len(powers)] if i % 2 == 0 else rng.randrange(-1000, 1001)
                # Visit every explicit boundary at least once.
                if i < len(powers):
                    power = powers[i]
                args += (power,)
                value = field.apply(maps[power % n], a)
            yield Vector(family, op, args, None if value is None else poly_to_tower(value))


def q2_add(a, b):
    return ((a[0] + b[0]) % P, (a[1] + b[1]) % P)


def q2_sub(a, b):
    return ((a[0] - b[0]) % P, (a[1] - b[1]) % P)


def q2_mul(a, b):
    x, y = a
    u, v = b
    return ((x * u - y * v) % P, (x * v + y * u) % P)


def q2_div(a, b):
    u, v = b
    inv = pow((u * u + v * v) % P, -1, P)
    return q2_mul(a, (u * inv % P, -v * inv % P))


class AffineCurve:
    """Affine slopes over Fp or Fp[i], and unsigned binary double-and-add."""

    def __init__(self, family):
        self.family = family
        if family == "g1":
            self.add = lambda a, b: (a + b) % P
            self.sub = lambda a, b: (a - b) % P
            self.mul = lambda a, b: a * b % P
            self.div = lambda a, b: a * pow(b, -1, P) % P
            self.two, self.three, self.zero = 2, 3, 0
            self.generator = (1, 2)
            self.width = 2
        else:
            self.add, self.sub, self.mul, self.div = q2_add, q2_sub, q2_mul, q2_div
            self.two, self.three, self.zero = (2, 0), (3, 0), (0, 0)
            self.generator = (
                (10857046999023057135944570762232829481370756359578518086990519993285655852781,
                 11559732032986387107991004021392285783925812861821192530917403151452391805634),
                (8495653923123431417604973247489272438418190587263600148770280649306958101930,
                 4082367875863433681332203403145435568316851327593401208105741076214120093531),
            )
            self.width = 4

    def point_add(self, a, b):
        if a is None or b is None:
            return b if a is None else a
        x, y = a
        u, v = b
        if x == u:
            if self.add(y, v) == self.zero:
                return None
            slope = self.div(self.mul(self.three, self.mul(x, x)), self.mul(self.two, y))
        else:
            slope = self.div(self.sub(v, y), self.sub(u, x))
        xp = self.sub(self.sub(self.mul(slope, slope), x), u)
        yp = self.sub(self.mul(slope, self.sub(x, xp)), y)
        return xp, yp

    def neg(self, a):
        return None if a is None else (a[0], self.sub(self.zero, a[1]))

    @cache
    def scalar(self, point, s):
        result = None
        while s and point is not None:
            if s & 1:
                result = self.point_add(result, point)
            s >>= 1
            if s:
                point = self.point_add(point, point)
        return result

    def words(self, point):
        if point is None:
            return (0,) * self.width
        return point if self.width == 2 else point[0] + point[1]

    def answer(self, point):
        return None if point is None else self.words(point)


def curve_vectors(curve, bank, rng):
    family = curve.family
    g = curve.generator
    two_g = curve.point_add(g, g)
    pair_edges = [(None, None), (None, g), (g, None), (g, g), (g, curve.neg(g)),
                  (g, two_g), (g, curve.neg(two_g))]
    scalar_edges = (0, 1, R - 1, R, R + 1, MASK)
    for op in ("affine", "double_affine", "double_jacobian", "mixed", "add",
               "scalar_affine", "scalar_jacobian"):
        raw = op == "scalar_jacobian"
        boundaries = list(dict.fromkeys(x if raw else x % R for x in (
            *scalar_edges, *(2 ** bit + d for bit in (63, 64, 127, 128, 191, 192, 253, 254, 255)
                             for d in (-1, 0, 1)), *EDGES)))
        for i in range(192):
            p, q = pair_edges[i] if i < len(pair_edges) else rng.choices(bank, k=2)
            args = curve.words(p)
            if op in {"mixed", "add"}:
                args += curve.words(q)
                first = curve.point_add(p, p)
                second = curve.point_add(q, q) if op == "add" else q
                expected = curve.point_add(first, second)
            elif op.startswith("scalar_"):
                # The first operand is nonzero while visiting scalar wrap/limb edges.
                p = g if i < 144 else p
                if i == 191:
                    p = None
                args = curve.words(p)
                s = boundaries[i] if i < 144 else rng.randrange(RADIX if raw else R)
                args += (s,)
                expected = curve.scalar(curve.point_add(p, p) if raw else p, s)
            elif op == "affine":
                expected = p
            else:
                expected = curve.point_add(p, p)
                if op == "double_jacobian":
                    expected = curve.point_add(expected, expected)
            yield Vector(family, op, args, curve.answer(expected))


def msm_vectors(curve, bank, rng):
    # Active-pair count controls both the fallback and signed-window width.
    transitions = (8, 24, 64, 160, 384, 896, 2048, 4608)
    sizes = [0, 1, 2, *(n + d for n in transitions for d in (-1, 0, 1))]
    for i in range(160):
        active = sizes[i] if i < len(sizes) else rng.randrange(8, 42)
        table = [None, *rng.sample(bank[1:], 11), curve.generator, curve.neg(curve.generator)]
        width = 3 + sum(active >= n for n in transitions[1:])
        half = 1 << (width - 1)
        short = [1, half - 1, half, half + 1, 2 * half - 1, 2 * half, 2 * half + 1]
        high = [(v << offset) % R for offset in (0, 63, 64, 127, 128, 191, 192, 245)
                for v in short]
        scalars = [*high, R - 2, R - 1, rng.randrange(1, R)]
        if i < len(sizes):
            # Cycle the full edge set even at the smallest signed-window threshold.
            first = (i * 7) % len(scalars)
            entries = [(1 + j % 11, scalars[(first + j) % len(scalars)] or 1)
                       for j in range(active)]
        else:
            entries = [(rng.randrange(1, 12), rng.choice(scalars) or 1) for _ in range(active)]
        # Provide bucket cancellation and ignored slots without changing active size.
        if active >= 2 and i % 3 == 0:
            entries[:2] = [(12, half), (13, half)]
        if i and i % 2:
            entries += [(0, R - 1), (1, 0)]
            rng.shuffle(entries)
        expected = None
        for index, scalar in entries:
            expected = curve.point_add(expected, curve.scalar(table[index], scalar))
        used = sorted({index for index, _ in entries})
        point_words = tuple(x for index in used for x in curve.words(table[index]))
        # Point references are small integers. Send them in decimal alongside hex scalars.
        remap = {index: j for j, index in enumerate(used)}
        items = tuple(x for index, scalar in entries for x in (remap[index], scalar))
        args = (len(used), *point_words, *items)
        yield Vector(curve.family, "msm", args, curve.answer(expected))


def vectors(seed, families):
    for family in families:
        rng = random.Random(f"{seed}:{family}")
        if family == "u256":
            yield from wide_vectors(rng)
        elif family in {"fp", "fr"}:
            yield from prime_vectors(family, P if family == "fp" else R, rng)
        elif family.startswith("fq"):
            yield from tower_vectors(family, int(family[2:]), rng)
        else:
            curve = AffineCurve(family)
            bank = [None, *(curve.scalar(curve.generator, i) for i in range(1, 33)),
                    *(curve.scalar(curve.generator, rng.randrange(1, R)) for _ in range(32))]
            yield from curve_vectors(curve, bank, rng)
            yield from msm_vectors(curve, bank, rng)
            curve.scalar.cache_clear()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=lambda x: int(x, 0), default=SEED)
    parser.add_argument("--only", choices=FAMILIES, nargs="+")
    args = parser.parse_args()
    package = "cmd/arith_fuzz"
    subprocess.run(["moon", "build", "--target", "native", "--release", "--deny-warn", package],
                   cwd=ROOT, check=True)
    build = ROOT / "_build/native/release/build" / package
    binary = build / ("arith_fuzz.exe" if (build / "arith_fuzz.exe").is_file() else "arith_fuzz")
    print(f"seed={args.seed:#x}")
    cases = vectors(args.seed, tuple(dict.fromkeys(args.only or FAMILIES)))
    passed = Counter()
    failed = Counter()
    distinct = set()
    repro_dir = ROOT / "demo/out/arith_fuzz"
    with tempfile.TemporaryDirectory(prefix="moon-zk-arith-") as scratch:
        path = Path(scratch) / "vectors.txt"
        while batch := list(islice(cases, 2048)):
            lines = [v.line() for v in batch]
            distinct.update(lines)
            path.write_text("\n".join(lines) + "\n", encoding="ascii", newline="\n")
            run = subprocess.run([binary, path], check=True, capture_output=True, text=True, timeout=180)
            actual = run.stdout.splitlines()
            if len(actual) != len(batch):
                raise RuntimeError(f"Driver returned {len(actual)} lines for {len(batch)} vectors: {run.stderr}")
            for vector, line, got in zip(batch, lines, actual):
                key = (vector.family, vector.op)
                expected = vector.result()
                if got == expected:
                    passed[key] += 1
                else:
                    failed[key] += 1
                    if failed[key] == 1:
                        repro_dir.mkdir(parents=True, exist_ok=True)
                        repro = repro_dir / f"{vector.family}-{vector.op}.txt"
                        repro.write_text(line + "\n", encoding="ascii")
                        repro.with_suffix(".result").write_text(
                            f"seed={args.seed:#x}\nexpected={expected}\nactual={got}\n", encoding="utf-8")
                        print(f"DIFF {repro.name}: {expected=} {got=}")

    for family in dict.fromkeys(args.only or FAMILIES):
        matrix = [(op, passed[(f, op)], failed[(f, op)]) for f, op in passed.keys() | failed.keys() if f == family]
        print(f"{family:4} {sum(ok for _, ok, _ in matrix):6} passed"
              f" {sum(bad for _, _, bad in matrix):4} different  "
              + " ".join(f"{op}={ok}/{ok + bad}" for op, ok, bad in sorted(matrix)))
    print(f"TOTAL {passed.total()}/{passed.total() + failed.total()} passed; "
          f"{failed.total()} differences; {len(distinct)} distinct vectors")
    return int(bool(failed))


if __name__ == "__main__":
    raise SystemExit(main())
