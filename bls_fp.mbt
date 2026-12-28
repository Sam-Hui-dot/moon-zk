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
// All callers use the low 384 bits (including wraparound after a borrow).
#inline
fn BlsFpLimbs::add_low(a : BlsFpLimbs, b : BlsFpLimbs) -> BlsFpLimbs {
  let { lo: l0, hi: carry, } = adc(a.l0, b.l0, 0UL)
  let { lo: l1, hi: carry, } = adc(a.l1, b.l1, carry)
  let { lo: l2, hi: carry, } = adc(a.l2, b.l2, carry)
  let { lo: l3, hi: carry, } = adc(a.l3, b.l3, carry)
  let { lo: l4, hi: carry, } = adc(a.l4, b.l4, carry)
  let { lo: l5, hi: _, } = adc(a.l5, b.l5, carry)
  { l0, l1, l2, l3, l4, l5, }
}

///|
// A value result avoids allocating a tuple per field subtraction.
#valtype
priv struct BlsFpDiff {
  borrow : UInt64
  low : BlsFpLimbs
}

///|
#inline
fn BlsFpLimbs::sub_borrow(a : BlsFpLimbs, b : BlsFpLimbs) -> BlsFpDiff {
  let { lo: l0, hi: borrow, } = sbb(a.l0, b.l0, 0UL)
  let { lo: l1, hi: borrow, } = sbb(a.l1, b.l1, borrow)
  let { lo: l2, hi: borrow, } = sbb(a.l2, b.l2, borrow)
  let { lo: l3, hi: borrow, } = sbb(a.l3, b.l3, borrow)
  let { lo: l4, hi: borrow, } = sbb(a.l4, b.l4, borrow)
  let { lo: l5, hi: borrow, } = sbb(a.l5, b.l5, borrow)
  { borrow, low: { l0, l1, l2, l3, l4, l5, }, }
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
// Add q*p and drop the cancelled low word.
#inline
fn bls_fp_cancel(
  t0 : UInt64,
  t1 : UInt64,
  t2 : UInt64,
  t3 : UInt64,
  t4 : UInt64,
  t5 : UInt64,
) -> BlsFpLimbs {
  let q = t0 * 0x89f3fffcfffcfffdUL
  let { lo: _, hi: carry, } = mac(t0, q, 0xb9feffffffffaaabUL, 0UL)
  let { lo: l0, hi: carry, } = mac(t1, q, 0x1eabfffeb153ffffUL, carry)
  let { lo: l1, hi: carry, } = mac(t2, q, 0x6730d2a0f6b0f624UL, carry)
  let { lo: l2, hi: carry, } = mac(t3, q, 0x64774b84f38512bfUL, carry)
  let { lo: l3, hi: carry, } = mac(t4, q, 0x4b1ba7b6434bacd7UL, carry)
  let { lo: l4, hi: carry, } = mac(t5, q, 0x1a0111ea397fe69aUL, carry)
  { l0, l1, l2, l3, l4, l5: carry, }
}

///|
// Fp2 also uses operands below 2p. The full product fits in 12
// words and is below 4p² < pR, so one final subtraction suffices.
fn bls_fp_mont(a : BlsFpLimbs, b : BlsFpLimbs) -> BlsFpLimbs {
  let { lo: l0, hi: c, } = mac(0UL, a.l0, b.l0, 0UL)
  let { lo: l1, hi: c, } = mac(0UL, a.l0, b.l1, c)
  let { lo: l2, hi: c, } = mac(0UL, a.l0, b.l2, c)
  let { lo: l3, hi: c, } = mac(0UL, a.l0, b.l3, c)
  let { lo: l4, hi: c, } = mac(0UL, a.l0, b.l4, c)
  let { lo: l5, hi: l6, } = mac(0UL, a.l0, b.l5, c)
  let { lo: l1, hi: c, } = mac(l1, a.l1, b.l0, 0UL)
  let { lo: l2, hi: c, } = mac(l2, a.l1, b.l1, c)
  let { lo: l3, hi: c, } = mac(l3, a.l1, b.l2, c)
  let { lo: l4, hi: c, } = mac(l4, a.l1, b.l3, c)
  let { lo: l5, hi: c, } = mac(l5, a.l1, b.l4, c)
  let { lo: l6, hi: l7, } = mac(l6, a.l1, b.l5, c)
  let { lo: l2, hi: c, } = mac(l2, a.l2, b.l0, 0UL)
  let { lo: l3, hi: c, } = mac(l3, a.l2, b.l1, c)
  let { lo: l4, hi: c, } = mac(l4, a.l2, b.l2, c)
  let { lo: l5, hi: c, } = mac(l5, a.l2, b.l3, c)
  let { lo: l6, hi: c, } = mac(l6, a.l2, b.l4, c)
  let { lo: l7, hi: l8, } = mac(l7, a.l2, b.l5, c)
  let { lo: l3, hi: c, } = mac(l3, a.l3, b.l0, 0UL)
  let { lo: l4, hi: c, } = mac(l4, a.l3, b.l1, c)
  let { lo: l5, hi: c, } = mac(l5, a.l3, b.l2, c)
  let { lo: l6, hi: c, } = mac(l6, a.l3, b.l3, c)
  let { lo: l7, hi: c, } = mac(l7, a.l3, b.l4, c)
  let { lo: l8, hi: l9, } = mac(l8, a.l3, b.l5, c)
  let { lo: l4, hi: c, } = mac(l4, a.l4, b.l0, 0UL)
  let { lo: l5, hi: c, } = mac(l5, a.l4, b.l1, c)
  let { lo: l6, hi: c, } = mac(l6, a.l4, b.l2, c)
  let { lo: l7, hi: c, } = mac(l7, a.l4, b.l3, c)
  let { lo: l8, hi: c, } = mac(l8, a.l4, b.l4, c)
  let { lo: l9, hi: l10, } = mac(l9, a.l4, b.l5, c)
  let { lo: l5, hi: c, } = mac(l5, a.l5, b.l0, 0UL)
  let { lo: l6, hi: c, } = mac(l6, a.l5, b.l1, c)
  let { lo: l7, hi: c, } = mac(l7, a.l5, b.l2, c)
  let { lo: l8, hi: c, } = mac(l8, a.l5, b.l3, c)
  let { lo: l9, hi: c, } = mac(l9, a.l5, b.l4, c)
  let { lo: l10, hi: l11, } = mac(l10, a.l5, b.l5, c)
  bls_fp_reduce(
    BlsFpLimbs::new(l0, l1, l2, l3, l4, l5),
    BlsFpLimbs::new(l6, l7, l8, l9, l10, l11),
  )
}

///|
fn bls_fp_reduce(low : BlsFpLimbs, high : BlsFpLimbs) -> BlsFpLimbs {
  // REDC(low + high*R) = REDC(low) + high. Cancelling just the
  // low half keeps each round in six words. The sum is below 2p.
  let mut t = low
  for _ in 0..<6 {
    t = bls_fp_cancel(t.l0, t.l1, t.l2, t.l3, t.l4, t.l5)
  }
  t.add_low(high).reduce_once()
}

///|
// Input < 2p. Most Montgomery products need no subtraction.
fn BlsFpLimbs::reduce_once(self : BlsFpLimbs) -> BlsFpLimbs {
  if self.l5 < bls_fp_modulus.l5 {
    return self
  }
  let d = self.sub_borrow(bls_fp_modulus)
  if d.borrow == 0UL {
    d.low
  } else {
    self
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
  if u.sub_borrow(bls_fp_modulus).borrow == 0UL {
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
  value.sub_borrow(bls_fp_half).borrow == 0UL && value != bls_fp_half
}

///|
/// RFC 9380 sgn0, distinct from the lexicographic sign.
fn BlsFp::sgn0(self : BlsFp) -> Bool {
  (self.to_limbs().l0 & 1UL) != 0UL
}

///|
pub fn BlsFp::add(self : BlsFp, other : BlsFp) -> BlsFp {
  { v: self.v.add_low(other.v).reduce_once(), }
}

///|
// Select either p or zero from a single-bit borrow or parity flag.
#inline
fn bls_fp_correction(bit : UInt64) -> BlsFpLimbs {
  let mask = 0UL - bit
  BlsFpLimbs::new(
    bls_fp_modulus.l0 & mask,
    bls_fp_modulus.l1 & mask,
    bls_fp_modulus.l2 & mask,
    bls_fp_modulus.l3 & mask,
    bls_fp_modulus.l4 & mask,
    bls_fp_modulus.l5 & mask,
  )
}

///|
pub fn BlsFp::sub(self : BlsFp, other : BlsFp) -> BlsFp {
  let d = self.v.sub_borrow(other.v)
  { v: d.low.add_low(bls_fp_correction(d.borrow)), }
}

///|
pub fn BlsFp::neg(self : BlsFp) -> BlsFp {
  if self.is_zero() {
    self
  } else {
    { v: bls_fp_modulus.sub_borrow(self.v).low, }
  }
}

///|
pub fn BlsFp::double(self : BlsFp) -> BlsFp {
  self.add(self)
}

///|
// Modular halving also works on Montgomery representatives (2p < R).
fn BlsFp::half(self : BlsFp) -> BlsFp {
  let t = self.v.add_low(bls_fp_correction(self.v.l0 & 1UL))
  {
    v: BlsFpLimbs::new(
      (t.l0 >> 1) | (t.l1 << 63),
      (t.l1 >> 1) | (t.l2 << 63),
      (t.l2 >> 1) | (t.l3 << 63),
      (t.l3 >> 1) | (t.l4 << 63),
      (t.l4 >> 1) | (t.l5 << 63),
      t.l5 >> 1,
    ),
  }
}

///|
pub fn BlsFp::mul(self : BlsFp, other : BlsFp) -> BlsFp {
  { v: bls_fp_mont(self.v, other.v), }
}

///|
pub fn BlsFp::square(self : BlsFp) -> BlsFp {
  // Compute the 15 cross products once, then double the whole triangle.
  let a = self.v
  let { lo: t1, hi: c, } = mac(0UL, a.l0, a.l1, 0UL)
  let { lo: t2, hi: c, } = mac(0UL, a.l0, a.l2, c)
  let { lo: t3, hi: c, } = mac(0UL, a.l0, a.l3, c)
  let { lo: t4, hi: c, } = mac(0UL, a.l0, a.l4, c)
  let { lo: t5, hi: t6, } = mac(0UL, a.l0, a.l5, c)
  let { lo: t3, hi: c, } = mac(t3, a.l1, a.l2, 0UL)
  let { lo: t4, hi: c, } = mac(t4, a.l1, a.l3, c)
  let { lo: t5, hi: c, } = mac(t5, a.l1, a.l4, c)
  let { lo: t6, hi: t7, } = mac(t6, a.l1, a.l5, c)
  let { lo: t5, hi: c, } = mac(t5, a.l2, a.l3, 0UL)
  let { lo: t6, hi: c, } = mac(t6, a.l2, a.l4, c)
  let { lo: t7, hi: t8, } = mac(t7, a.l2, a.l5, c)
  let { lo: t7, hi: c, } = mac(t7, a.l3, a.l4, 0UL)
  let { lo: t8, hi: t9, } = mac(t8, a.l3, a.l5, c)
  let { lo: t9, hi: t10, } = mac(t9, a.l4, a.l5, 0UL)
  // Add the six diagonal products with a single carry chain.
  let d0 = mul_u64_wide(a.l0, a.l0)
  let { lo: l1, hi: c, } = adc(t1 << 1, d0.hi, 0UL)
  let d1 = mul_u64_wide(a.l1, a.l1)
  let { lo: l2, hi: c, } = adc((t2 << 1) | (t1 >> 63), d1.lo, c)
  let { lo: l3, hi: c, } = adc((t3 << 1) | (t2 >> 63), d1.hi, c)
  let d2 = mul_u64_wide(a.l2, a.l2)
  let { lo: l4, hi: c, } = adc((t4 << 1) | (t3 >> 63), d2.lo, c)
  let { lo: l5, hi: c, } = adc((t5 << 1) | (t4 >> 63), d2.hi, c)
  let d3 = mul_u64_wide(a.l3, a.l3)
  let { lo: l6, hi: c, } = adc((t6 << 1) | (t5 >> 63), d3.lo, c)
  let { lo: l7, hi: c, } = adc((t7 << 1) | (t6 >> 63), d3.hi, c)
  let d4 = mul_u64_wide(a.l4, a.l4)
  let { lo: l8, hi: c, } = adc((t8 << 1) | (t7 >> 63), d4.lo, c)
  let { lo: l9, hi: c, } = adc((t9 << 1) | (t8 >> 63), d4.hi, c)
  let d5 = mul_u64_wide(a.l5, a.l5)
  let { lo: l10, hi: c, } = adc((t10 << 1) | (t9 >> 63), d5.lo, c)
  let l11 = (t10 >> 63) + d5.hi + c
  let low = BlsFpLimbs::new(d0.lo, l1, l2, l3, l4, l5)
  let high = BlsFpLimbs::new(l6, l7, l8, l9, l10, l11)
  { v: bls_fp_reduce(low, high), }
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
  // Four-bit windows amortize the table over 96 digits for sqrt/inv.
  let table = FixedArray::make(16, self)
  for i in 2..<16 {
    table[i] = table[i - 1].mul(self)
  }
  let mut result = BlsFp::one()
  for i = 5; i >= 0; i = i - 1 {
    for bit = 60; bit >= 0; bit = bit - 4 {
      result = result.square().square().square().square()
      let digit = ((words[i] >> bit) & 15UL).to_int()
      if digit != 0 {
        result = result.mul(table[digit])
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
