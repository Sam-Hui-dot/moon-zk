"""Independent big-integer BLS12-381 oracle for demo/verify_bls.py."""

from itertools import product
from random import Random

P = int("1a0111ea397fe69a4b1ba7b6434bacd764774b84f38512bf6730d2a0f6b0f6241eabfffeb153ffffb9feffffffffaaab", 16)
R = int("73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001", 16)
G1 = tuple(int(x, 16) for x in (
    "17f1d3a73197d7942695638c4fa9ac0fc3688c4f9774b905a14e3a3f171bac586c55e83ff97a1aeffb3af00adb22c6bb",
    "08b3f481e3aaa0f1a09e30ed741d8ae4fcf5e095d5d00af600db18cb2c04b3edd03cc744a2888ae40caa232946c5e7e1",
))
G2 = tuple(tuple(int(x, 16) for x in pair) for pair in (
    ("024aa2b2f08f0a91260805272dc51051c6e47ad4fa403b02b4510b647ae3d1770bac0326a805bbefd48056c8c121bdb8",
     "13e02b6052719f607dacd3a088274f65596bd0d09920b61ab5da61bbdc7f5049334cf11213945d57e5ac7d055d042b7e"),
    ("0ce5d527727d6e118cc9cdc6da2e351aadfd9baa8cbdd3a76d429a695160d12c923ac9cc3baca289e193548608b82801",
     "0606c4a02ea734cc32acd2b02bc28b99cb3e287e85a763af267492ab572e99ab3f370d275cec1da1aaa9075ff05f79be"),
))


def hex_word(value, size):
    return value.to_bytes(size, "big").hex()


def power(multiply, one, value, exponent):
    result = one
    while exponent:
        if exponent & 1:
            result = multiply(result, value)
        value = multiply(value, value)
        exponent >>= 1
    return result


class Extension:
    """Flat polynomial arithmetic, independent of the MoonBit field tower."""

    def __init__(self, degree):
        self.degree = degree
        self.one = (1,) + (0,) * (degree - 1)
        axis = (0, 1) + (0,) * (degree - 2)
        frobenius_axis = power(self.mul, self.one, axis, P)
        self.frobenius_basis = [
            power(self.mul, self.one, frobenius_axis, k) for k in range(degree)
        ]
        if degree == 12:
            self.indices = [2 * v + w for w in range(2) for v in range(3)]
        else:
            self.indices = list(range(degree // 2))

    def mul(self, a, b):
        n = self.degree
        coefficients = [0] * (2 * n - 1)
        for i, x in enumerate(a):
            for j, y in enumerate(b):
                coefficients[i + j] += x * y
        # u² = -1. For v or w, (t^(degree/2) - 1)² = -1.
        for k in range(len(coefficients) - 1, n - 1, -1):
            if n == 2:
                coefficients[k - n] -= coefficients[k]
            else:
                coefficients[k - n] -= 2 * coefficients[k]
                coefficients[k - n // 2] += 2 * coefficients[k]
        return tuple(x % P for x in coefficients[:n])

    def from_tower(self, parts):
        if self.degree == 2:
            return tuple(parts)
        coefficients = [0] * self.degree
        for k, i in enumerate(self.indices):
            real, imaginary = parts[2 * k:2 * k + 2]
            coefficients[i] = (real - imaginary) % P
            coefficients[i + self.degree // 2] = imaginary
        return tuple(coefficients)

    def to_tower(self, coefficients):
        if self.degree == 2:
            return coefficients
        parts = []
        for i in self.indices:
            imaginary = coefficients[i + self.degree // 2]
            parts.extend(((coefficients[i] + imaginary) % P, imaginary))
        return parts

    def inv(self, value):
        if not any(value):
            return None
        # Solve multiplication by value times x = 1 over Fp.
        n = self.degree
        columns = [self.mul(value, (0,) * j + (1,) + (0,) * (n - j - 1)) for j in range(n)]
        matrix = [list(row) + [int(i == 0)] for i, row in enumerate(zip(*columns))]
        for i in range(n):
            pivot = next(j for j in range(i, n) if matrix[j][i])
            matrix[i], matrix[pivot] = matrix[pivot], matrix[i]
            scale = pow(matrix[i][i], -1, P)
            matrix[i] = [x * scale % P for x in matrix[i]]
            for j in range(n):
                if j != i:
                    coefficient = matrix[j][i]
                    matrix[j] = [(x - coefficient * y) % P for x, y in zip(matrix[j], matrix[i])]
        return tuple(row[-1] for row in matrix)

    def frobenius(self, value, k):
        for _ in range(k % self.degree):
            value = tuple(sum(x * c for x, c in zip(value, basis)) % P
                          for basis in zip(*self.frobenius_basis))
        return value


def fp2_add(a, b):
    return ((a[0] + b[0]) % P, (a[1] + b[1]) % P)


def fp2_sub(a, b):
    return ((a[0] - b[0]) % P, (a[1] - b[1]) % P)


def fp2_mul(a, b):
    return ((a[0] * b[0] - a[1] * b[1]) % P, (a[0] * b[1] + a[1] * b[0]) % P)


def fp2_inv(a):
    k = pow((a[0] ** 2 + a[1] ** 2) % P, -1, P)
    return (a[0] * k % P, -a[1] * k % P)


def group_add(a, b, group):
    if a is None:
        return b
    if b is None:
        return a
    x, y = a
    other_x, other_y = b
    if group == 1:
        if x == other_x and (y + other_y) % P == 0:
            return None
        slope = ((3 * x * x * pow(2 * y % P, -1, P)) if x == other_x else
                 (other_y - y) * pow((other_x - x) % P, -1, P)) % P
        x3 = (slope * slope - x - other_x) % P
        return x3, (slope * (x - x3) - y) % P
    if x == other_x and fp2_add(y, other_y) == (0, 0):
        return None
    if x == other_x:
        slope = fp2_mul(fp2_mul((3, 0), fp2_mul(x, x)), fp2_inv(fp2_add(y, y)))
    else:
        slope = fp2_mul(fp2_sub(other_y, y), fp2_inv(fp2_sub(other_x, x)))
    x3 = fp2_sub(fp2_sub(fp2_mul(slope, slope), x), other_x)
    return x3, fp2_sub(fp2_mul(slope, fp2_sub(x, x3)), y)


def group_mul(point, scalar, group):
    return power(lambda a, b: group_add(a, b, group), None, point, scalar)


def encode_point(point, group):
    if point is None:
        return "00" * 128 * group
    parts = point if group == 1 else [part for coordinate in point for part in coordinate]
    return "".join(hex_word(part, 64) for part in parts)


def scalar_samples(modulus, bits, rng):
    # Include long runs of all-one limbs, and both sides of the modulus.
    return [0, 1, modulus - 1, modulus - 2, 2**64 - 1, 2**128 - 1,
            (2**bits - 1) % modulus, *(rng.randrange(modulus) for _ in range(8))]


def arithmetic_cases():
    rng = Random(0x25374844)
    for field, modulus, size in (("fp", P, 48), ("fr", R, 32)):
        samples = scalar_samples(modulus, 8 * size, rng)
        limb_count = size // 8
        limb_masks = [
            sum((2**64 - 1) << (64 * j) for j in range(limb_count) if mask & (1 << j)) % modulus
            for mask in range(1 << limb_count)
        ]
        pairs = list(product(samples, repeat=2))
        pairs.extend(zip(limb_masks, reversed(limb_masks)))
        for i, (a, b) in enumerate(pairs):
            expected = [(a + b) % modulus, (a - b) % modulus, a * b % modulus,
                        a * a % modulus, pow(a, -1, modulus) if a else None]
            yield field, str(i), ["field", field, hex_word(a, size), hex_word(b, size), "0"], [
                None if value is None else hex_word(value, size) for value in expected
            ]
        for value in (modulus, modulus + 1, 2**(8 * size) - 1):
            yield field, f"noncanonical-{value - modulus}", [
                "field", field, hex_word(value, size), hex_word(0, size), "0"
            ], {"error": "InvalidFieldElement"}

    for degree in (2, 6, 12):
        field = f"fp{degree}"
        ring = Extension(degree)
        samples = scalar_samples(P, 384, rng)
        operands = [(0,) * degree, (1,) + (0,) * (degree - 1), (P - 1,) * degree]
        operands += [tuple(samples[(i + k) % len(samples)] for k in range(degree)) for i in range(12)]
        encode = lambda value: "".join(hex_word(x, 48) for x in value)
        for i, pa in enumerate(operands):
            pb = operands[-i - 1]
            a, b = ring.from_tower(pa), ring.from_tower(pb)
            k = i - 2
            inverse = ring.inv(a)
            expected = [
                tuple((x + y) % P for x, y in zip(a, b)),
                tuple((x - y) % P for x, y in zip(a, b)),
                ring.mul(a, b), ring.mul(a, a), inverse, ring.frobenius(a, k),
            ]
            if degree == 12:
                sparse = [x if i in (0, 1, 2, 3, 8, 9) else 0 for i, x in enumerate(pb)]
                expected.append(ring.mul(a, ring.from_tower(sparse)))
            yield field, str(i), ["field", field, encode(pa), encode(pb), str(k)], [
                None if value is None else encode(ring.to_tower(value)) for value in expected
            ]

    for group, generator, add_opcode, msm_opcode in ((1, G1, "0b", "0c"), (2, G2, "0d", "0e")):
        field = f"g{group}"
        factors = (0, 1, 2, 3, 11, R - 1)
        points = [group_mul(generator, factor, group) for factor in factors]
        for i, (a, b) in enumerate(product(points, repeat=2)):
            yield field, f"add-{i}", ["eip2537", add_opcode, encode_point(a, group) + encode_point(b, group)], \
                encode_point(group_add(a, b, group), group)
        for i in range(7):
            scalars = scalar_samples(R, 256, rng) + [R, R + 1, 2**256 - 1, 0]
            pairs = [(j % len(points), scalar) for j, scalar in enumerate(scalars[i:] + scalars[:i])]
            payload = "".join(encode_point(points[j], group) + hex_word(scalar, 32) for j, scalar in pairs)
            expected_factor = sum(factors[j] * scalar for j, scalar in pairs) % R
            yield field, f"msm-{i}", ["eip2537", msm_opcode, payload], \
                encode_point(group_mul(generator, expected_factor, group), group)
