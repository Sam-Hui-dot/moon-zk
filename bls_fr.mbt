///|
pub let bls_fr_modulus : U256 = {
  l0: 0xffffffff00000001UL,
  l1: 0x53bda402fffe5bfeUL,
  l2: 0x3339d80809a1d805UL,
  l3: 0x73eda753299d7d48UL,
}

///|
let bls_fr_r : U256 = {
  l0: 0x00000001fffffffeUL,
  l1: 0x5884b7fa00034802UL,
  l2: 0x998c4fefecbc4ff5UL,
  l3: 0x1824b159acc5056fUL,
}

///|
let bls_fr_r2 : U256 = {
  l0: 0xc999e990f3f29c6dUL,
  l1: 0x2b6cedcb87925c23UL,
  l2: 0x05d314967254398fUL,
  l3: 0x0748d9d99f59ff11UL,
}

///|
let bls_fr_minus_2 : U256 = {
  l0: 0xfffffffeffffffffUL,
  l1: 0x53bda402fffe5bfeUL,
  l2: 0x3339d80809a1d805UL,
  l3: 0x73eda753299d7d48UL,
}

///|
let bls_fr_omega_32_mont : U256 = {
  l0: 0xb9b58d8c5f0e466aUL,
  l1: 0x5b1b4c801819d7ecUL,
  l2: 0x0af53ae352a31e64UL,
  l3: 0x5bf3adda19e9b27bUL,
}

///|
/// One CIOS round for bls_fr_mont. The reduced inputs and 2m < R bound
/// the shifted accumulator to n limbs.
#inline
fn bls_fr_mont_round(t : U256, a : U256, b : UInt64) -> U256 {
  let { lo: t0, hi: carry, } = mac(t.l0, a.l0, b, 0UL)
  let { lo: t1, hi: carry, } = mac(t.l1, a.l1, b, carry)
  let { lo: t2, hi: carry, } = mac(t.l2, a.l2, b, carry)
  let { lo: t3, hi: carry, } = mac(t.l3, a.l3, b, carry)
  let top = carry
  let q = t0 * 0xfffffffeffffffffUL
  let { lo: _, hi: carry, } = mac(t0, q, 0xffffffff00000001UL, 0UL)
  let { lo: l0, hi: carry, } = mac(t1, q, 0x53bda402fffe5bfeUL, carry)
  let { lo: l1, hi: carry, } = mac(t2, q, 0x3339d80809a1d805UL, carry)
  let { lo: l2, hi: carry, } = mac(t3, q, 0x73eda753299d7d48UL, carry)
  { l0, l1, l2, l3: top + carry, }
}

///|
fn bls_fr_mont(a : U256, b : U256) -> U256 {
  let t = bls_fr_mont_round(U256::zero(), a, b.l0)
  let t = bls_fr_mont_round(t, a, b.l1)
  let t = bls_fr_mont_round(t, a, b.l2)
  let t = bls_fr_mont_round(t, a, b.l3)
  if t.l3 < bls_fr_modulus.l3 {
    return t
  }
  let (borrow, reduced) = t.sub_borrow(bls_fr_modulus)
  if borrow == 0UL {
    reduced
  } else {
    t
  }
}

///|
/// Multiplicative generator of F_r* (7), as specified by Deneb.
pub fn BlsFr::multiplicative_generator() -> BlsFr {
  BlsFr::from_u64(7UL)
}

///|
/// Element of the BLS12-381 scalar prime field F_r, stored in Montgomery representation.
#valtype
#derive(Debug, Eq, Hash)
pub struct BlsFr {
  v : U256
}

///|
pub extend BlsFr with @debug.Debug::{to_repr}

///|
pub extend BlsFr with Eq::{not_equal, equal}

///|
pub extend BlsFr with Hash::{hash, hash_combine}

///|
pub fn BlsFr::zero() -> BlsFr {
  { v: U256::zero(), }
}

///|
pub fn BlsFr::one() -> BlsFr {
  { v: bls_fr_r, }
}

///|
pub fn BlsFr::is_zero(self : BlsFr) -> Bool {
  self.v.is_zero()
}

///|
/// Convert a canonical integer u < r into BlsFr. Raises InvalidFieldElement if u >= r.
pub fn BlsFr::from_u256(u : U256) -> BlsFr raise ZkError {
  if u.cmp(bls_fr_modulus) >= 0 {
    raise ZkError::InvalidFieldElement("BlsFr element >= r: \{u.to_decimal()}")
  }
  { v: bls_fr_mont(u, bls_fr_r2), }
}

///|
/// Reduce any U256 modulo r into BlsFr (used for deterministic seeds / hashes).
pub fn BlsFr::from_u256_mod(u : U256) -> BlsFr {
  let mut value = u
  while value.cmp(bls_fr_modulus) >= 0 {
    value = value.sub_borrow(bls_fr_modulus).1
  }
  { v: bls_fr_mont(value, bls_fr_r2), }
}

///|
pub fn BlsFr::from_u64(x : UInt64) -> BlsFr {
  { v: bls_fr_mont(U256::from_u64(x), bls_fr_r2), }
}

///|
pub fn BlsFr::from_int(x : Int32) -> BlsFr {
  if x >= 0 {
    BlsFr::from_u64(x.to_uint64())
  } else {
    BlsFr::from_u64((-x.to_int64()).reinterpret_as_uint64()).neg()
  }
}

///|
pub fn BlsFr::to_u256(self : BlsFr) -> U256 {
  bls_fr_mont(self.v, U256::one())
}

///|
pub fn BlsFr::from_decimal(s : String) -> BlsFr raise ZkError {
  BlsFr::from_u256(U256::from_decimal(s))
}

///|
pub fn BlsFr::from_hex(s : String) -> BlsFr raise ZkError {
  BlsFr::from_u256(U256::from_hex(s))
}

///|
pub fn BlsFr::from_str(s : String) -> BlsFr raise ZkError {
  BlsFr::from_u256(U256::from_str(s))
}

///|
pub fn BlsFr::to_decimal(self : BlsFr) -> String {
  self.to_u256().to_decimal()
}

///|
pub fn BlsFr::to_hex(self : BlsFr) -> String {
  self.to_u256().to_hex()
}

///|
pub fn BlsFr::to_be_bytes(self : BlsFr) -> Bytes {
  self.to_u256().to_be_bytes()
}

///|
pub fn BlsFr::from_be_bytes(bytes : BytesView) -> BlsFr raise ZkError {
  BlsFr::from_u256(U256::from_be_bytes(bytes))
}

///|
pub impl Show for BlsFr with fn output(self, logger) {
  logger.write_string(self.to_decimal())
}

///|
pub extend BlsFr with Show::{to_string, output}

///|
pub fn BlsFr::add(self : BlsFr, other : BlsFr) -> BlsFr {
  let (sum, _) = self.v.add_carry(other.v)
  let (borrow, sub) = sum.sub_borrow(bls_fr_modulus)
  if borrow == 0UL {
    { v: sub, }
  } else {
    { v: sum, }
  }
}

///|
pub fn BlsFr::sub(self : BlsFr, other : BlsFr) -> BlsFr {
  let (borrow, diff) = self.v.sub_borrow(other.v)
  if borrow == 0UL {
    { v: diff, }
  } else {
    let (wrapped, _) = diff.add_carry(bls_fr_modulus)
    { v: wrapped, }
  }
}

///|
pub fn BlsFr::neg(self : BlsFr) -> BlsFr {
  if self.is_zero() {
    self
  } else {
    let (_, diff) = bls_fr_modulus.sub_borrow(self.v)
    { v: diff, }
  }
}

///|
pub fn BlsFr::double(self : BlsFr) -> BlsFr {
  self.add(self)
}

///|
pub fn BlsFr::mul(self : BlsFr, other : BlsFr) -> BlsFr {
  { v: bls_fr_mont(self.v, other.v), }
}

///|
pub fn BlsFr::square(self : BlsFr) -> BlsFr {
  { v: bls_fr_mont(self.v, self.v), }
}

///|
pub fn BlsFr::pow(self : BlsFr, exp : U256) -> BlsFr {
  let mut res = BlsFr::one()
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
pub fn BlsFr::inv(self : BlsFr) -> BlsFr? {
  if self.is_zero() {
    None
  } else {
    Some(self.pow(bls_fr_minus_2))
  }
}

///|
/// Primitive 2^log_n-th root of unity in F_r (supports 0 <= log_n <= 32).
pub fn BlsFr::root_of_unity(log_n : Int32) -> BlsFr raise ZkError {
  if log_n < 0 || log_n > 32 {
    raise ZkError::InvalidInput("FFT log_n must be in 0..32, got \{log_n}")
  }
  let mut w : BlsFr = { v: bls_fr_omega_32_mont, }
  let mut k = 32
  while k > log_n {
    w = w.square()
    k = k - 1
  }
  w
}

///|
pub impl Add for BlsFr with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsFr with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Mul for BlsFr with fn mul(self, other) {
  self.mul(other)
}

///|
pub impl Neg for BlsFr with fn neg(self) {
  self.neg()
}
