///|
/// Fixed-width little-endian limbs for canonical and Montgomery base field values.
#valtype
#derive(Debug, Eq, Hash)
pub struct BlsFpLimbs {
  l0 : UInt64
  l1 : UInt64
  l2 : UInt64
  l3 : UInt64
  l4 : UInt64
  l5 : UInt64
}

///|
pub extend BlsFpLimbs with @debug.Debug::{to_repr}

///|
pub extend BlsFpLimbs with Eq::{equal, not_equal}

///|
pub extend BlsFpLimbs with Hash::{hash, hash_combine}

///|
pub fn BlsFpLimbs::new(
  l0 : UInt64,
  l1 : UInt64,
  l2 : UInt64,
  l3 : UInt64,
  l4 : UInt64,
  l5 : UInt64,
) -> BlsFpLimbs {
  { l0, l1, l2, l3, l4, l5, }
}

///|
fn BlsFpLimbs::zero() -> BlsFpLimbs {
  BlsFpLimbs::from_u64(0UL)
}

///|
fn BlsFpLimbs::one() -> BlsFpLimbs {
  BlsFpLimbs::from_u64(1UL)
}

///|
fn BlsFpLimbs::from_u64(value : UInt64) -> BlsFpLimbs {
  BlsFpLimbs::new(value, 0UL, 0UL, 0UL, 0UL, 0UL)
}

///|
fn BlsFpLimbs::is_zero(self : BlsFpLimbs) -> Bool {
  (self.l0 | self.l1 | self.l2 | self.l3 | self.l4 | self.l5) == 0UL
}

///|
#inline
fn BlsFpLimbs::add_carry(
  a : BlsFpLimbs,
  b : BlsFpLimbs,
) -> (BlsFpLimbs, UInt64) {
  let { lo: l0, hi: carry, } = adc(a.l0, b.l0, 0UL)
  let { lo: l1, hi: carry, } = adc(a.l1, b.l1, carry)
  let { lo: l2, hi: carry, } = adc(a.l2, b.l2, carry)
  let { lo: l3, hi: carry, } = adc(a.l3, b.l3, carry)
  let { lo: l4, hi: carry, } = adc(a.l4, b.l4, carry)
  let { lo: l5, hi: carry, } = adc(a.l5, b.l5, carry)
  ({ l0, l1, l2, l3, l4, l5, }, carry)
}

///|
#inline
fn BlsFpLimbs::sub_borrow(
  a : BlsFpLimbs,
  b : BlsFpLimbs,
) -> (UInt64, BlsFpLimbs) {
  let { lo: l0, hi: borrow, } = sbb(a.l0, b.l0, 0UL)
  let { lo: l1, hi: borrow, } = sbb(a.l1, b.l1, borrow)
  let { lo: l2, hi: borrow, } = sbb(a.l2, b.l2, borrow)
  let { lo: l3, hi: borrow, } = sbb(a.l3, b.l3, borrow)
  let { lo: l4, hi: borrow, } = sbb(a.l4, b.l4, borrow)
  let { lo: l5, hi: borrow, } = sbb(a.l5, b.l5, borrow)
  (borrow, { l0, l1, l2, l3, l4, l5, })
}

///|
pub let bls_fp_modulus : BlsFpLimbs = {
  l0: 0xb9feffffffffaaabUL,
  l1: 0x1eabfffeb153ffffUL,
  l2: 0x6730d2a0f6b0f624UL,
  l3: 0x64774b84f38512bfUL,
  l4: 0x4b1ba7b6434bacd7UL,
  l5: 0x1a0111ea397fe69aUL,
}

///|
let bls_fp_r : BlsFpLimbs = {
  l0: 0x760900000002fffdUL,
  l1: 0xebf4000bc40c0002UL,
  l2: 0x5f48985753c758baUL,
  l3: 0x77ce585370525745UL,
  l4: 0x5c071a97a256ec6dUL,
  l5: 0x15f65ec3fa80e493UL,
}

///|
let bls_fp_r2 : BlsFpLimbs = {
  l0: 0xf4df1f341c341746UL,
  l1: 0x0a76e6a609d104f1UL,
  l2: 0x8de5476c4c95b6d5UL,
  l3: 0x67eb88a9939d83c0UL,
  l4: 0x9a793e85b519952dUL,
  l5: 0x11988fe592cae3aaUL,
}

///|
let bls_fp_minus_2 : BlsFpLimbs = {
  l0: 0xb9feffffffffaaa9UL,
  l1: 0x1eabfffeb153ffffUL,
  l2: 0x6730d2a0f6b0f624UL,
  l3: 0x64774b84f38512bfUL,
  l4: 0x4b1ba7b6434bacd7UL,
  l5: 0x1a0111ea397fe69aUL,
}

///|
let bls_fp_plus_1_div_4 : BlsFpLimbs = {
  l0: 0xee7fbfffffffeaabUL,
  l1: 0x07aaffffac54ffffUL,
  l2: 0xd9cc34a83dac3d89UL,
  l3: 0xd91dd2e13ce144afUL,
  l4: 0x92c6e9ed90d2eb35UL,
  l5: 0x0680447a8e5ff9a6UL,
}

///|
let bls_fp_half : BlsFpLimbs = {
  l0: 0xdcff7fffffffd555UL,
  l1: 0x0f55ffff58a9ffffUL,
  l2: 0xb39869507b587b12UL,
  l3: 0xb23ba5c279c2895fUL,
  l4: 0x258dd3db21a5d66bUL,
  l5: 0x0d0088f51cbff34dUL,
}

///|
/// One CIOS round for bls_fp_mont. The reduced inputs and 2m < R bound
/// the shifted accumulator to n limbs.
#inline
fn bls_fp_mont_round(t : BlsFpLimbs, a : BlsFpLimbs, b : UInt64) -> BlsFpLimbs {
  let { lo: t0, hi: carry, } = mac(t.l0, a.l0, b, 0UL)
  let { lo: t1, hi: carry, } = mac(t.l1, a.l1, b, carry)
  let { lo: t2, hi: carry, } = mac(t.l2, a.l2, b, carry)
  let { lo: t3, hi: carry, } = mac(t.l3, a.l3, b, carry)
  let { lo: t4, hi: carry, } = mac(t.l4, a.l4, b, carry)
  let { lo: t5, hi: carry, } = mac(t.l5, a.l5, b, carry)
  let top = carry
  let q = t0 * 0x89f3fffcfffcfffdUL
  let { lo: _, hi: carry, } = mac(t0, q, 0xb9feffffffffaaabUL, 0UL)
  let { lo: l0, hi: carry, } = mac(t1, q, 0x1eabfffeb153ffffUL, carry)
  let { lo: l1, hi: carry, } = mac(t2, q, 0x6730d2a0f6b0f624UL, carry)
  let { lo: l2, hi: carry, } = mac(t3, q, 0x64774b84f38512bfUL, carry)
  let { lo: l3, hi: carry, } = mac(t4, q, 0x4b1ba7b6434bacd7UL, carry)
  let { lo: l4, hi: carry, } = mac(t5, q, 0x1a0111ea397fe69aUL, carry)
  { l0, l1, l2, l3, l4, l5: top + carry, }
}

///|
fn bls_fp_mont(a : BlsFpLimbs, b : BlsFpLimbs) -> BlsFpLimbs {
  let t = bls_fp_mont_round(BlsFpLimbs::zero(), a, b.l0)
  let t = bls_fp_mont_round(t, a, b.l1)
  let t = bls_fp_mont_round(t, a, b.l2)
  let t = bls_fp_mont_round(t, a, b.l3)
  let t = bls_fp_mont_round(t, a, b.l4)
  let t = bls_fp_mont_round(t, a, b.l5)
  let (borrow, reduced) = t.sub_borrow(bls_fp_modulus)
  if borrow == 0UL {
    reduced
  } else {
    t
  }
}

///|
/// Element of the BLS12-381 base prime field F_p, stored in Montgomery representation.
#valtype
#derive(Debug, Eq, Hash)
pub struct BlsFp {
  v : BlsFpLimbs
}

///|
pub extend BlsFp with @debug.Debug::{to_repr}

///|
pub extend BlsFp with Eq::{not_equal, equal}

///|
pub extend BlsFp with Hash::{hash, hash_combine}

///|
/// Construct from an already-Montgomery-encoded BlsFpLimbs (internal constant helper).
fn BlsFp::from_montgomery(v : BlsFpLimbs) -> BlsFp {
  { v, }
}

///|
pub fn BlsFp::zero() -> BlsFp {
  { v: BlsFpLimbs::zero(), }
}

///|
pub fn BlsFp::one() -> BlsFp {
  { v: bls_fp_r, }
}

///|
pub fn BlsFp::is_zero(self : BlsFp) -> Bool {
  self.v.is_zero()
}

///|
/// Convert a canonical integer u < p into BlsFp. Raises InvalidFieldElement if u >= p.
pub fn BlsFp::from_limbs(u : BlsFpLimbs) -> BlsFp raise ZkError {
  if u.sub_borrow(bls_fp_modulus).0 == 0UL {
    raise ZkError::InvalidFieldElement("BLS12-381 field element >= p")
  }
  { v: bls_fp_mont(u, bls_fp_r2), }
}

///|
/// Construct BlsFp from a UInt64.
pub fn BlsFp::from_u64(x : UInt64) -> BlsFp {
  { v: bls_fp_mont(BlsFpLimbs::from_u64(x), bls_fp_r2), }
}

///|
/// Construct BlsFp from a signed Int (negative values are negated mod p).
pub fn BlsFp::from_int(x : Int32) -> BlsFp {
  if x >= 0 {
    BlsFp::from_u64(x.to_uint64())
  } else {
    BlsFp::from_u64((-x.to_int64()).reinterpret_as_uint64()).neg()
  }
}

///|
/// Convert back from Montgomery form to canonical BlsFpLimbs in [0, p-1].
pub fn BlsFp::to_limbs(self : BlsFp) -> BlsFpLimbs {
  bls_fp_mont(self.v, BlsFpLimbs::one())
}

///|
pub fn BlsFp::from_be_bytes(bytes : BytesView) -> BlsFp raise ZkError {
  bls_fp_decode(bytes, false)
}

///|
fn bls_fp_decode(bytes : BytesView, compressed : Bool) -> BlsFp raise ZkError {
  if bytes.length() != 48 {
    raise ZkError::InvalidFieldElement("BLS12-381 Fp requires 48 bytes")
  }
  let limbs = FixedArray::make(6, 0UL)
  for i in 0..<48 {
    let word = 5 - i / 8
    let byte = if compressed && i == 0 {
      bytes[i].to_int() & 31
    } else {
      bytes[i].to_int()
    }
    limbs[word] = (limbs[word] << 8) | byte.to_uint64()
  }
  BlsFp::from_limbs(
    BlsFpLimbs::new(limbs[0], limbs[1], limbs[2], limbs[3], limbs[4], limbs[5]),
  )
}

///|
pub fn BlsFp::to_be_bytes(self : BlsFp) -> Bytes {
  let v = self.to_limbs()
  let words : FixedArray[UInt64] = [v.l5, v.l4, v.l3, v.l2, v.l1, v.l0]
  Bytes::makei(48, i => (words[i / 8] >> ((7 - i % 8) * 8)).to_byte())
}

///|
/// Sign for compressed BLS point encodings.
pub fn BlsFp::lexicographically_largest(self : BlsFp) -> Bool {
  let value = self.to_limbs()
  value.sub_borrow(bls_fp_half).0 == 0UL && value != bls_fp_half
}

///|
/// RFC 9380 sgn0, distinct from the lexicographic sign.
fn BlsFp::sgn0(self : BlsFp) -> Bool {
  (self.to_limbs().l0 & 1UL) != 0UL
}

///|
pub fn BlsFp::add(self : BlsFp, other : BlsFp) -> BlsFp {
  let (sum, _) = self.v.add_carry(other.v)
  let (borrow, sub) = sum.sub_borrow(bls_fp_modulus)
  if borrow == 0UL {
    { v: sub, }
  } else {
    { v: sum, }
  }
}

///|
pub fn BlsFp::sub(self : BlsFp, other : BlsFp) -> BlsFp {
  let (borrow, diff) = self.v.sub_borrow(other.v)
  if borrow == 0UL {
    { v: diff, }
  } else {
    let (wrapped, _) = diff.add_carry(bls_fp_modulus)
    { v: wrapped, }
  }
}

///|
pub fn BlsFp::neg(self : BlsFp) -> BlsFp {
  if self.is_zero() {
    self
  } else {
    let (_, diff) = bls_fp_modulus.sub_borrow(self.v)
    { v: diff, }
  }
}

///|
pub fn BlsFp::double(self : BlsFp) -> BlsFp {
  self.add(self)
}

///|
pub fn BlsFp::mul(self : BlsFp, other : BlsFp) -> BlsFp {
  { v: bls_fp_mont(self.v, other.v), }
}

///|
pub fn BlsFp::square(self : BlsFp) -> BlsFp {
  { v: bls_fp_mont(self.v, self.v), }
}

///|
pub fn BlsFp::pow(self : BlsFp, exp : BlsFpLimbs) -> BlsFp {
  let words : FixedArray[UInt64] = [
    exp.l0,
    exp.l1,
    exp.l2,
    exp.l3,
    exp.l4,
    exp.l5,
  ]
  let mut result = BlsFp::one()
  for i = 5; i >= 0; i = i - 1 {
    for bit = 63; bit >= 0; bit = bit - 1 {
      result = result.square()
      if ((words[i] >> bit) & 1UL) != 0UL {
        result = result.mul(self)
      }
    }
  }
  result
}

///|
/// Multiplicative inverse in F_p. Returns None for 0.
pub fn BlsFp::inv(self : BlsFp) -> BlsFp? {
  if self.is_zero() {
    None
  } else {
    Some(self.pow(bls_fp_minus_2))
  }
}

///|
/// Square root in F_p (returns Some(r) with r^2 == self if self is a quadratic residue).
pub fn BlsFp::sqrt(self : BlsFp) -> BlsFp? {
  let cand = self.pow(bls_fp_plus_1_div_4)
  if cand.square() == self {
    Some(cand)
  } else {
    None
  }
}

///|
pub impl Add for BlsFp with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsFp with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Mul for BlsFp with fn mul(self, other) {
  self.mul(other)
}

///|
pub impl Neg for BlsFp with fn neg(self) {
  self.neg()
}
