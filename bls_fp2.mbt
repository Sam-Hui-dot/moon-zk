///|
/// Quadratic extension field F_{p^2} = F_p[u] / (u^2 + 1).
/// Elements are represented as c0 + c1 * u.
#valtype
#derive(Debug, Eq, Hash)
pub struct BlsFp2 {
  c0 : BlsFp
  c1 : BlsFp
}

///|
pub extend BlsFp2 with @debug.Debug::{to_repr}

///|
pub extend BlsFp2 with Eq::{not_equal, equal}

///|
pub extend BlsFp2 with Hash::{hash, hash_combine}

///|
pub fn BlsFp2::new(c0 : BlsFp, c1 : BlsFp) -> BlsFp2 {
  { c0, c1, }
}

///|
pub fn BlsFp2::zero() -> BlsFp2 {
  { c0: BlsFp::zero(), c1: BlsFp::zero(), }
}

///|
pub fn BlsFp2::one() -> BlsFp2 {
  { c0: BlsFp::one(), c1: BlsFp::zero(), }
}

///|
pub fn BlsFp2::is_zero(self : BlsFp2) -> Bool {
  self.c0.is_zero() && self.c1.is_zero()
}

///|
pub fn BlsFp2::add(self : BlsFp2, other : BlsFp2) -> BlsFp2 {
  { c0: self.c0.add(other.c0), c1: self.c1.add(other.c1), }
}

///|
pub fn BlsFp2::sub(self : BlsFp2, other : BlsFp2) -> BlsFp2 {
  { c0: self.c0.sub(other.c0), c1: self.c1.sub(other.c1), }
}

///|
pub fn BlsFp2::neg(self : BlsFp2) -> BlsFp2 {
  { c0: self.c0.neg(), c1: self.c1.neg(), }
}

///|
fn BlsFp2::half(self : BlsFp2) -> BlsFp2 {
  { c0: self.c0.half(), c1: self.c1.half(), }
}

///|
pub fn BlsFp2::double(self : BlsFp2) -> BlsFp2 {
  { c0: self.c0.double(), c1: self.c1.double(), }
}

///|
/// Karatsuba multiplication in F_{p^2}: (a0 + a1*u)(b0 + b1*u) = (a0*b0 - a1*b1) + ((a0+a1)(b0+b1) - a0*b0 - a1*b1)*u.
pub fn BlsFp2::mul(self : BlsFp2, other : BlsFp2) -> BlsFp2 {
  let aa = self.c0.mul(other.c0)
  let bb = self.c1.mul(other.c1)
  let c0 = aa.sub(bb)
  // Delay reduction of both sums until the Montgomery product.
  let a = self.c0.v.add_low(self.c1.v)
  let b = other.c0.v.add_low(other.c1.v)
  let c1 = BlsFp::from_montgomery(bls_fp_mont(a, b)).sub(aa).sub(bb)
  { c0, c1, }
}

///|
/// Optimized squaring in F_{p^2}: (a0 + a1*u)^2 = (a0+a1)(a0-a1) + (2*a0*a1)*u.
pub fn BlsFp2::square(self : BlsFp2) -> BlsFp2 {
  let ab = self.c0.mul(self.c1)
  let sum = self.c0.v.add_low(self.c1.v)
  let c0 = BlsFp::from_montgomery(bls_fp_mont(sum, self.c0.sub(self.c1).v))
  let c1 = ab.double()
  { c0, c1, }
}

///|
/// Multiply by scalar in F_p.
pub fn BlsFp2::mul_fp(self : BlsFp2, s : BlsFp) -> BlsFp2 {
  { c0: self.c0.mul(s), c1: self.c1.mul(s), }
}

///|
/// Multiply by the tower non-residue 1 + u.
pub fn BlsFp2::mul_by_nonresidue(self : BlsFp2) -> BlsFp2 {
  { c0: self.c0.sub(self.c1), c1: self.c0.add(self.c1), }
}

///|
pub fn BlsFp2::lexicographically_largest(self : BlsFp2) -> Bool {
  if self.c1.is_zero() {
    self.c0.lexicographically_largest()
  } else {
    self.c1.lexicographically_largest()
  }
}

///|
fn BlsFp2::sgn0(self : BlsFp2) -> Bool {
  self.c0.sgn0() || (self.c0.is_zero() && self.c1.sgn0())
}

///|
pub fn BlsFp2::sqrt(self : BlsFp2) -> BlsFp2? {
  if self.c1.is_zero() {
    if self.c0.sqrt() is Some(root) {
      return Some(BlsFp2::new(root, BlsFp::zero()))
    }
    return self.c0.neg().sqrt().map(root => BlsFp2::new(BlsFp::zero(), root))
  }
  guard self.c0.square().add(self.c1.square()).sqrt() is Some(norm) else {
    return None
  }
  let half = bls_fp_half_plus_one
  let candidate = self.c0.add(norm).mul(half)
  let root = match candidate.sqrt() {
    Some(root) => root
    None => self.c0.sub(norm).mul(half).sqrt().unwrap()
  }
  Some(BlsFp2::new(root, self.c1.mul(root.double().inv().unwrap())))
}

///|
/// Frobenius endomorphism (conjugation): (c0 + c1*u)^p = c0 - c1*u.
pub fn BlsFp2::conjugate(self : BlsFp2) -> BlsFp2 {
  { c0: self.c0, c1: self.c1.neg(), }
}

///|
/// Frobenius map x -> x^(p^k) in F_{p^2}.
pub fn BlsFp2::frobenius_map(self : BlsFp2, power : Int32) -> BlsFp2 {
  if (power & 1) == 1 {
    self.conjugate()
  } else {
    self
  }
}

///|
/// Multiplicative inverse in F_{p^2}. Returns None for 0.
pub fn BlsFp2::inv(self : BlsFp2) -> BlsFp2? {
  let norm = self.c0.square().add(self.c1.square())
  match norm.inv() {
    None => None
    Some(t) => Some({ c0: self.c0.mul(t), c1: self.c1.mul(t).neg(), })
  }
}

///|
pub impl Add for BlsFp2 with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsFp2 with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Mul for BlsFp2 with fn mul(self, other) {
  self.mul(other)
}

///|
pub impl Neg for BlsFp2 with fn neg(self) {
  self.neg()
}

///|
let bls_fp_half_plus_one : BlsFp = BlsFp::from_montgomery({
  l0: 0x1804000000015554UL,
  l1: 0x855000053ab00001UL,
  l2: 0x633cb57c253c276fUL,
  l3: 0x6e22d1ec31ebb502UL,
  l4: 0xd3916126f2d14ca2UL,
  l5: 0x17fbb8571a006596UL,
})
