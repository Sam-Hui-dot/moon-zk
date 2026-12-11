///|
let bls_fp12_frobenius_c1 : FixedArray[BlsFp2] = [
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x760900000002fffdUL,
      l1: 0xebf4000bc40c0002UL,
      l2: 0x5f48985753c758baUL,
      l3: 0x77ce585370525745UL,
      l4: 0x5c071a97a256ec6dUL,
      l5: 0x15f65ec3fa80e493UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x07089552b319d465UL,
      l1: 0xc6695f92b50a8313UL,
      l2: 0x97e83cccd117228fUL,
      l3: 0xa35baecab2dc29eeUL,
      l4: 0x1ce393ea5daace4dUL,
      l5: 0x08f2220fb0fb66ebUL,
    }),
    BlsFp::from_montgomery({
      l0: 0xb2f66aad4ce5d646UL,
      l1: 0x5842a06bfc497cecUL,
      l2: 0xcf4895d42599d394UL,
      l3: 0xc11b9cba40a8e8d0UL,
      l4: 0x2e3813cbe5a0de89UL,
      l5: 0x110eefda88847fafUL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0xecfb361b798dba3aUL,
      l1: 0xc100ddb891865a2cUL,
      l2: 0x0ec08ff1232bda8eUL,
      l3: 0xd5c13cc6f1ca4721UL,
      l4: 0x47222a47bf7b5c04UL,
      l5: 0x0110f184e51c5f59UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x3e2f585da55c9ad1UL,
      l1: 0x4294213d86c18183UL,
      l2: 0x382844c88b623732UL,
      l3: 0x92ad2afd19103e18UL,
      l4: 0x1d794e4fac7cf0b9UL,
      l5: 0x0bd592fc7d825ec8UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x7bcfa7a25aa30fdaUL,
      l1: 0xdc17dec12a927e7cUL,
      l2: 0x2f088dd86b4ebef1UL,
      l3: 0xd1ca2087da74d4a7UL,
      l4: 0x2da2596696cebc1dUL,
      l5: 0x0e2b7eedbbfd87d2UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x30f1361b798a64e8UL,
      l1: 0xf3b8ddab7ece5a2aUL,
      l2: 0x16a8ca3ac61577f7UL,
      l3: 0xc26a2ff874fd029bUL,
      l4: 0x3636b76660701c6eUL,
      l5: 0x051ba4ab241b6160UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x3726c30af242c66cUL,
      l1: 0x7c2ac1aad1b6fe70UL,
      l2: 0xa04007fbba4b14a2UL,
      l3: 0xef517c3266341429UL,
      l4: 0x0095ba654ed2226bUL,
      l5: 0x02e370eccc86f7ddUL,
    }),
    BlsFp::from_montgomery({
      l0: 0x82d83cf50dbce43fUL,
      l1: 0xa2813e53df9d018fUL,
      l2: 0xc6f0caa53c65e181UL,
      l3: 0x7525cf528d50fe95UL,
      l4: 0x4a85ed50f4798a6bUL,
      l5: 0x171da0fd6cf8eebdUL,
    }),
  ),
]

///|
/// Degree-12 extension field F_{p^12} = F_{p^6}[w] / (w^2 - v), target group GT of BLS12-381.
/// Elements are represented as c0 + c1*w.
#derive(Debug, Eq, Hash)
pub struct BlsFp12 {
  c0 : BlsFp6
  c1 : BlsFp6
}

///|
pub extend BlsFp12 with @debug.Debug::{to_repr}

///|
pub extend BlsFp12 with Eq::{not_equal, equal}

///|
pub extend BlsFp12 with Hash::{hash, hash_combine}

///|
pub fn BlsFp12::new(c0 : BlsFp6, c1 : BlsFp6) -> BlsFp12 {
  { c0, c1, }
}

///|
pub fn BlsFp12::zero() -> BlsFp12 {
  { c0: BlsFp6::zero(), c1: BlsFp6::zero(), }
}

///|
pub fn BlsFp12::one() -> BlsFp12 {
  { c0: BlsFp6::one(), c1: BlsFp6::zero(), }
}

///|
pub fn BlsFp12::is_zero(self : BlsFp12) -> Bool {
  self.c0.is_zero() && self.c1.is_zero()
}

///|
pub fn BlsFp12::is_one(self : BlsFp12) -> Bool {
  self == BlsFp12::one()
}

///|
pub fn BlsFp12::add(self : BlsFp12, other : BlsFp12) -> BlsFp12 {
  { c0: self.c0.add(other.c0), c1: self.c1.add(other.c1), }
}

///|
pub fn BlsFp12::sub(self : BlsFp12, other : BlsFp12) -> BlsFp12 {
  { c0: self.c0.sub(other.c0), c1: self.c1.sub(other.c1), }
}

///|
pub fn BlsFp12::neg(self : BlsFp12) -> BlsFp12 {
  { c0: self.c0.neg(), c1: self.c1.neg(), }
}

///|
/// Conjugation in F_{p^12} (equal to x^(p^6), and equal to inverse in the cyclotomic subgroup).
pub fn BlsFp12::conjugate(self : BlsFp12) -> BlsFp12 {
  { c0: self.c0, c1: self.c1.neg(), }
}

///|
/// Karatsuba multiplication in F_{p^12}.
pub fn BlsFp12::mul(self : BlsFp12, other : BlsFp12) -> BlsFp12 {
  let aa = self.c0.mul(other.c0)
  let bb = self.c1.mul(other.c1)
  let c0 = bb.mul_by_nonresidue().add(aa)
  let c1 = self.c0.add(self.c1).mul(other.c0.add(other.c1)).sub(aa).sub(bb)
  { c0, c1, }
}

///|
/// Complex squaring in F_{p^12}.
pub fn BlsFp12::square(self : BlsFp12) -> BlsFp12 {
  let ab = self.c0.mul(self.c1)
  let c0 = self.c0
    .add(self.c1)
    .mul(self.c0.add(self.c1.mul_by_nonresidue()))
    .sub(ab)
    .sub(ab.mul_by_nonresidue())
  let c1 = ab.double()
  { c0, c1, }
}

///|
/// Helper for Granger-Scott cyclotomic squaring: compute (a + b*w)^2 in F_{p^4} = F_{p^2}[t]/(t^2 - xi).
fn bls_fp4_square(a : BlsFp2, b : BlsFp2) -> (BlsFp2, BlsFp2) {
  let t0 = a.square()
  let t1 = b.square()
  let r0 = t1.mul_by_nonresidue().add(t0)
  let r1 = a.add(b).square().sub(t0).sub(t1)
  (r0, r1)
}

///|
/// Fast Granger-Scott squaring for elements in the cyclotomic subgroup G_{Phi_6}(F_{p^2}).
pub fn BlsFp12::cyclotomic_square(self : BlsFp12) -> BlsFp12 {
  let z0 = self.c0.c0
  let z4 = self.c0.c1
  let z3 = self.c0.c2
  let z2 = self.c1.c0
  let z1 = self.c1.c1
  let z5 = self.c1.c2

  let (t0, t1) = bls_fp4_square(z0, z1)
  let (t2, t3) = bls_fp4_square(z2, z3)
  let (t4, t5) = bls_fp4_square(z4, z5)

  let out_c0_c0 = t0.sub(z0).double().add(t0)
  let out_c0_c1 = t2.sub(z4).double().add(t2)
  let out_c0_c2 = t4.sub(z3).double().add(t4)
  let t5_xi = t5.mul_by_nonresidue()
  let out_c1_c0 = t5_xi.add(z2).double().add(t5_xi)
  let out_c1_c1 = t1.add(z1).double().add(t1)
  let out_c1_c2 = t3.add(z5).double().add(t3)
  {
    c0: BlsFp6::new(out_c0_c0, out_c0_c1, out_c0_c2),
    c1: BlsFp6::new(out_c1_c0, out_c1_c1, out_c1_c2),
  }
}

///|
/// Multiply by c0 + c1*v + c4*v*w, the BLS12-381 line evaluation shape.
pub fn BlsFp12::mul_by_014(
  self : BlsFp12,
  c0 : BlsFp2,
  c1 : BlsFp2,
  c4 : BlsFp2,
) -> BlsFp12 {
  let a = self.c0.mul_by_01(c0, c1)
  let b = self.c1.mul_by_1(c4)
  let cross = self.c0.add(self.c1).mul_by_01(c0, c1.add(c4)).sub(a).sub(b)
  { c0: a.add(b.mul_by_nonresidue()), c1: cross, }
}

///|
/// Frobenius map x -> x^(p^k).
pub fn BlsFp12::frobenius_map(self : BlsFp12, power : Int32) -> BlsFp12 {
  let k = (power % 12 + 12) % 12
  if k == 0 {
    return self
  }
  let conjugated = if k >= 6 { self.conjugate() } else { self }
  let c1 = conjugated.c1.frobenius_map(k)
  let coefficient = bls_fp12_frobenius_c1[k % 6]
  {
    c0: conjugated.c0.frobenius_map(k),
    c1: BlsFp6::new(
      c1.c0.mul(coefficient),
      c1.c1.mul(coefficient),
      c1.c2.mul(coefficient),
    ),
  }
}

///|
/// Multiplicative inverse in F_{p^12}. Returns None for 0.
pub fn BlsFp12::inv(self : BlsFp12) -> BlsFp12? {
  let norm = self.c0.square().sub(self.c1.square().mul_by_nonresidue())
  match norm.inv() {
    None => None
    Some(t) => Some({ c0: self.c0.mul(t), c1: self.c1.mul(t).neg(), })
  }
}

///|
/// Exponentiation by a 64-bit unsigned integer (used in final exponentiation by BLS12-381 parameter x).
pub fn BlsFp12::cyclotomic_pow_u64(self : BlsFp12, exp : UInt64) -> BlsFp12 {
  let mut res = BlsFp12::one()
  let mut started = false
  for i = 63; i >= 0; i = i - 1 {
    if started {
      res = res.cyclotomic_square()
    }
    if ((exp >> i) & 1UL) == 1UL {
      res = res.mul(self)
      started = true
    }
  }
  res
}

///|
/// General exponentiation by U256.
pub fn BlsFp12::pow(self : BlsFp12, exp : U256) -> BlsFp12 {
  let mut res = BlsFp12::one()
  let mut base = self
  let bits = exp.bit_length()
  for i = 0; i < bits; i = i + 1 {
    if exp.bit(i) {
      res = res.mul(base)
    }
    base = base.square()
  }
  res
}

///|
pub impl Add for BlsFp12 with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsFp12 with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Mul for BlsFp12 with fn mul(self, other) {
  self.mul(other)
}

///|
pub impl Neg for BlsFp12 with fn neg(self) {
  self.neg()
}
