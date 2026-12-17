///|
/// Fixed-width 256-bit unsigned integer stored as 4 little-endian 64-bit limbs.
#valtype
#derive(Debug, Eq, Hash)
pub struct U256 {
  l0 : UInt64
  l1 : UInt64
  l2 : UInt64
  l3 : UInt64
}

///|
pub extend U256 with @debug.Debug::{to_repr}

///|
pub extend U256 with Eq::{not_equal, equal}

///|
pub extend U256 with Hash::{hash, hash_combine}

///|
pub fn U256::new(l0 : UInt64, l1 : UInt64, l2 : UInt64, l3 : UInt64) -> U256 {
  { l0, l1, l2, l3, }
}

///|
pub fn U256::zero() -> U256 {
  { l0: 0UL, l1: 0UL, l2: 0UL, l3: 0UL, }
}

///|
pub fn U256::one() -> U256 {
  { l0: 1UL, l1: 0UL, l2: 0UL, l3: 0UL, }
}

///|
pub fn U256::from_u64(v : UInt64) -> U256 {
  { l0: v, l1: 0UL, l2: 0UL, l3: 0UL, }
}

///|
pub fn U256::is_zero(self : U256) -> Bool {
  (self.l0 | self.l1 | self.l2 | self.l3) == 0UL
}

///|
/// Compare two U256 values: -1 if self < other, 0 if equal, 1 if self > other.
pub fn U256::cmp(self : U256, other : U256) -> Int32 {
  if self.l3 != other.l3 {
    return if self.l3 < other.l3 { -1 } else { 1 }
  }
  if self.l2 != other.l2 {
    return if self.l2 < other.l2 { -1 } else { 1 }
  }
  if self.l1 != other.l1 {
    return if self.l1 < other.l1 { -1 } else { 1 }
  }
  if self.l0 != other.l0 {
    return if self.l0 < other.l0 { -1 } else { 1 }
  }
  0
}

///|
/// Add with carry. The high word is either zero or one.
#inline
fn adc(a : UInt64, b : UInt64, carry : UInt64) -> WideWord {
  let s1 = a + b
  let c1 : UInt64 = if s1 < a { 1UL } else { 0UL }
  let s2 = s1 + carry
  let c2 : UInt64 = if s2 < s1 { 1UL } else { 0UL }
  { lo: s2, hi: c1 + c2, }
}

///|
/// Subtract with borrow. The high word is either zero or one.
#inline
fn sbb(a : UInt64, b : UInt64, borrow : UInt64) -> WideWord {
  let d1 = a - b
  let b1 : UInt64 = if a < b { 1UL } else { 0UL }
  let d2 = d1 - borrow
  let b2 : UInt64 = if d1 < borrow { 1UL } else { 0UL }
  { lo: d2, hi: b1 + b2, }
}

///|
#valtype
priv struct WideWord {
  lo : UInt64
  hi : UInt64
}

///|
/// Full 64-bit product, with the portable fallback used by backends that lack it.
#intrinsic("%u64.mul_wide")
fn mul_u64_wide(a : UInt64, b : UInt64) -> WideWord {
  let mask = 0xffffffffUL
  let a_lo = a & mask
  let a_hi = a >> 32
  let b_lo = b & mask
  let b_hi = b >> 32
  let cross0 = a_lo * b_hi
  let cross1 = a_hi * b_lo
  let mid = ((a_lo * b_lo) >> 32) + (cross0 & mask) + (cross1 & mask)
  {
    lo: a * b,
    hi: a_hi * b_hi + (cross0 >> 32) + (cross1 >> 32) + (mid >> 32),
  }
}

///|
/// Multiply-accumulate: a + b * c + carry.
#inline
fn mac(a : UInt64, b : UInt64, c : UInt64, carry : UInt64) -> WideWord {
  let product = mul_u64_wide(b, c)
  let p_lo = product.lo
  let s1 = p_lo + a
  let c1 : UInt64 = if s1 < p_lo { 1UL } else { 0UL }
  let s2 = s1 + carry
  let c2 : UInt64 = if s2 < s1 { 1UL } else { 0UL }
  { lo: s2, hi: product.hi + c1 + c2, }
}

///|
/// 256-bit addition with carry out.
#inline
pub fn U256::add_carry(self : U256, other : U256) -> (U256, UInt64) {
  let sum = self.sum_words(other)
  (sum.low, sum.carry)
}

///|
// Keep the public tuple ABI. Field arithmetic consumes these results by
// value to avoid allocating a pair per addition or reduction.
#valtype
priv struct WordSum {
  low : U256
  carry : UInt64
}

///|
#valtype
priv struct WordDiff {
  low : U256
  borrow : UInt64
}

///|
#inline
fn U256::sum_words(self : U256, other : U256) -> WordSum {
  let { lo: l0, hi: c0, } = adc(self.l0, other.l0, 0UL)
  let { lo: l1, hi: c1, } = adc(self.l1, other.l1, c0)
  let { lo: l2, hi: c2, } = adc(self.l2, other.l2, c1)
  let { lo: l3, hi: c3, } = adc(self.l3, other.l3, c2)
  { low: { l0, l1, l2, l3, }, carry: c3, }
}

///|
/// 256-bit subtraction with borrow out.
#inline
pub fn U256::sub_borrow(self : U256, other : U256) -> (UInt64, U256) {
  let d = self.diff_words(other)
  (d.borrow, d.low)
}

///|
#inline
fn U256::diff_words(self : U256, other : U256) -> WordDiff {
  let { lo: l0, hi: b0, } = sbb(self.l0, other.l0, 0UL)
  let { lo: l1, hi: b1, } = sbb(self.l1, other.l1, b0)
  let { lo: l2, hi: b2, } = sbb(self.l2, other.l2, b1)
  let { lo: l3, hi: b3, } = sbb(self.l3, other.l3, b2)
  { borrow: b3, low: { l0, l1, l2, l3, }, }
}

///|
#valtype
priv struct WideProduct {
  l0 : UInt64
  l1 : UInt64
  l2 : UInt64
  l3 : UInt64
  l4 : UInt64
  l5 : UInt64
  l6 : UInt64
  l7 : UInt64
}

///|
/// 512-bit unsigned product (8 little-endian 64-bit limbs).
pub fn U256::mul_wide(self : U256, other : U256) -> FixedArray[UInt64] {
  let t = wide_product(self, other)
  [t.l0, t.l1, t.l2, t.l3, t.l4, t.l5, t.l6, t.l7]
}

///|
fn wide_product(a : U256, b : U256) -> WideProduct {
  let { lo: l0, hi: c, } = mac(0UL, a.l0, b.l0, 0UL)
  let { lo: l1, hi: c, } = mac(0UL, a.l0, b.l1, c)
  let { lo: l2, hi: c, } = mac(0UL, a.l0, b.l2, c)
  let { lo: l3, hi: l4, } = mac(0UL, a.l0, b.l3, c)

  let { lo: l1, hi: c, } = mac(l1, a.l1, b.l0, 0UL)
  let { lo: l2, hi: c, } = mac(l2, a.l1, b.l1, c)
  let { lo: l3, hi: c, } = mac(l3, a.l1, b.l2, c)
  let { lo: l4, hi: l5, } = mac(l4, a.l1, b.l3, c)

  let { lo: l2, hi: c, } = mac(l2, a.l2, b.l0, 0UL)
  let { lo: l3, hi: c, } = mac(l3, a.l2, b.l1, c)
  let { lo: l4, hi: c, } = mac(l4, a.l2, b.l2, c)
  let { lo: l5, hi: l6, } = mac(l5, a.l2, b.l3, c)

  let { lo: l3, hi: c, } = mac(l3, a.l3, b.l0, 0UL)
  let { lo: l4, hi: c, } = mac(l4, a.l3, b.l1, c)
  let { lo: l5, hi: c, } = mac(l5, a.l3, b.l2, c)
  let { lo: l6, hi: l7, } = mac(l6, a.l3, b.l3, c)
  { l0, l1, l2, l3, l4, l5, l6, l7, }
}

///|
/// Montgomery multiplication of two U256 values, a * b * R^-1 mod m.
/// R = 2^256, m is odd with m < 2^255, and inv = -m^-1 mod 2^64.
pub fn mont_mul(a : U256, b : U256, m : U256, inv : UInt64) -> U256 {
  reduce_full_product(wide_product(a, b), m, inv)
}

///|
/// Field operands are canonical, so the product is already below m * R.
fn mont_mul_reduced(a : U256, b : U256, m : U256, inv : UInt64) -> U256 {
  reduce_product(wide_product(a, b), m, inv)
}

///|
fn mont_square(a : U256, m : U256, inv : UInt64) -> U256 {
  // Accumulate one triangle of off-diagonal products.
  let { lo: t1, hi: c, } = mac(0UL, a.l0, a.l1, 0UL)
  let { lo: t2, hi: c, } = mac(0UL, a.l0, a.l2, c)
  let { lo: t3, hi: t4, } = mac(0UL, a.l0, a.l3, c)
  let { lo: t3, hi: c, } = mac(t3, a.l1, a.l2, 0UL)
  let { lo: t4, hi: t5, } = mac(t4, a.l1, a.l3, c)
  let { lo: t5, hi: t6, } = mac(t5, a.l2, a.l3, 0UL)

  // Double it, then add the four diagonal products.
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
  let l7 = (t6 >> 63) + d3.hi + c
  reduce_product({ l0: d0.lo, l1, l2, l3, l4, l5, l6, l7, }, m, inv)
}

///|
/// Montgomery reduction t * R^-1 mod m of any 512-bit value (8 limbs).
/// R = 2^256, m is odd with m < 2^255, and inv = -m^-1 mod 2^64.
pub fn mont_reduce(t : FixedArray[UInt64], m : U256, inv : UInt64) -> U256 {
  reduce_full_product(
    {
      l0: t[0],
      l1: t[1],
      l2: t[2],
      l3: t[3],
      l4: t[4],
      l5: t[5],
      l6: t[6],
      l7: t[7],
    },
    m,
    inv,
  )
}

///|
fn reduce_full_product(t : WideProduct, m : U256, inv : UInt64) -> U256 {
  let mut upper = U256::new(t.l4, t.l5, t.l6, t.l7)
  if upper.cmp(m) < 0 {
    return reduce_product(t, m, inv)
  }
  // Reduce the high half modulo m to put t below m * R. This preserves t mod
  // m and lets the fast reducer use a single final subtraction.
  let shifts = upper.bit_length() - m.bit_length()
  let mut divisor = m
  for _ in 0..<shifts {
    divisor = divisor.add_carry(divisor).0
  }
  for _ in 0..<=shifts {
    let (borrow, difference) = upper.sub_borrow(divisor)
    if borrow == 0UL {
      upper = difference
    }
    divisor = divisor.shr1()
  }
  reduce_product(
    {
      l0: t.l0,
      l1: t.l1,
      l2: t.l2,
      l3: t.l3,
      l4: upper.l0,
      l5: upper.l1,
      l6: upper.l2,
      l7: upper.l3,
    },
    m,
    inv,
  )
}

///|
fn reduce_product(t : WideProduct, m : U256, inv : UInt64) -> U256 {
  let k = t.l0 * inv
  let { lo: _, hi: c, } = mac(t.l0, k, m.l0, 0UL)
  let { lo: l1, hi: c, } = mac(t.l1, k, m.l1, c)
  let { lo: l2, hi: c, } = mac(t.l2, k, m.l2, c)
  let { lo: l3, hi: c, } = mac(t.l3, k, m.l3, c)
  let { lo: l4, hi: high, } = adc(t.l4, c, 0UL)

  let k = l1 * inv
  let { lo: _, hi: c, } = mac(l1, k, m.l0, 0UL)
  let { lo: l2, hi: c, } = mac(l2, k, m.l1, c)
  let { lo: l3, hi: c, } = mac(l3, k, m.l2, c)
  let { lo: l4, hi: c, } = mac(l4, k, m.l3, c)
  let { lo: l5, hi: high, } = adc(t.l5, c, high)

  let k = l2 * inv
  let { lo: _, hi: c, } = mac(l2, k, m.l0, 0UL)
  let { lo: l3, hi: c, } = mac(l3, k, m.l1, c)
  let { lo: l4, hi: c, } = mac(l4, k, m.l2, c)
  let { lo: l5, hi: c, } = mac(l5, k, m.l3, c)
  let { lo: l6, hi: high, } = adc(t.l6, c, high)

  let k = l3 * inv
  let { lo: _, hi: c, } = mac(l3, k, m.l0, 0UL)
  let { lo: l4, hi: c, } = mac(l4, k, m.l1, c)
  let { lo: l5, hi: c, } = mac(l5, k, m.l2, c)
  let { lo: l6, hi: c, } = mac(l6, k, m.l3, c)
  let { lo: l7, hi: _, } = adc(t.l7, c, high)

  let res : U256 = { l0: l4, l1: l5, l2: l6, l3: l7, }
  res.reduce_once(m)
}

///|
// Precondition: self < 2m. All three 256-bit field moduli have 2m < R.
#inline
fn U256::reduce_once(self : U256, m : U256) -> U256 {
  if self.l3 < m.l3 {
    return self
  }
  let d = self.diff_words(m)
  if d.borrow == 0UL {
    d.low
  } else {
    self
  }
}

///|
fn mont_to_canonical(a : U256, m : U256, inv : UInt64) -> U256 {
  reduce_product(
    {
      l0: a.l0,
      l1: a.l1,
      l2: a.l2,
      l3: a.l3,
      l4: 0UL,
      l5: 0UL,
      l6: 0UL,
      l7: 0UL,
    },
    m,
    inv,
  )
}

///|
/// Get bit at index `i` (0 = LSB, 255 = MSB).
pub fn U256::bit(self : U256, i : Int32) -> Bool {
  if i < 0 || i >= 256 {
    return false
  }
  let limb = if i < 64 {
    self.l0
  } else if i < 128 {
    self.l1
  } else if i < 192 {
    self.l2
  } else {
    self.l3
  }
  ((limb >> (i & 63)) & 1UL) == 1UL
}

///|
/// Number of significant bits (0 for zero).
pub fn U256::bit_length(self : U256) -> Int32 {
  if self.l3 != 0UL {
    256 - self.l3.clz()
  } else if self.l2 != 0UL {
    192 - self.l2.clz()
  } else if self.l1 != 0UL {
    128 - self.l1.clz()
  } else {
    64 - self.l0.clz()
  }
}

///|
/// Read a short window at a nonnegative offset below 256.
fn U256::window(self : U256, offset : Int32, width : Int32) -> Int32 {
  let (low, high) = match offset >> 6 {
    0 => (self.l0, self.l1)
    1 => (self.l1, self.l2)
    2 => (self.l2, self.l3)
    _ => (self.l3, 0UL)
  }
  let shift = offset & 63
  let low = low >> shift
  let bits = if shift + width > 64 { low | (high << (64 - shift)) } else { low }
  bits.to_int() & ((1 << width) - 1)
}

///|
/// A centered radix-2^width digit. The previous window's top bit is
/// the carry in, and this window's top bit is the carry out.
fn U256::signed_window(self : U256, offset : Int32, width : Int32) -> Int32 {
  let (chunk, carry) = if offset == 0 {
    (self.window(0, width), 0)
  } else {
    let bits = self.window(offset - 1, width + 1)
    (bits >> 1, bits & 1)
  }
  let carry_out = chunk >> (width - 1)
  chunk + carry - (carry_out << width)
}

///|
/// Right-shift by 1 bit.
pub fn U256::shr1(self : U256) -> U256 {
  {
    l0: (self.l0 >> 1) | (self.l1 << 63),
    l1: (self.l1 >> 1) | (self.l2 << 63),
    l2: (self.l2 >> 1) | (self.l3 << 63),
    l3: self.l3 >> 1,
  }
}

///|
/// Multiply by a small UInt64 scalar (<= 2^32) and add an increment, returning (result, overflow).
fn U256::mul_small_add(
  self : U256,
  factor : UInt64,
  addend : UInt64,
) -> (U256, UInt64) {
  let { lo: l0, hi: c0, } = mac(addend, self.l0, factor, 0UL)
  let { lo: l1, hi: c1, } = mac(0UL, self.l1, factor, c0)
  let { lo: l2, hi: c2, } = mac(0UL, self.l2, factor, c1)
  let { lo: l3, hi: c3, } = mac(0UL, self.l3, factor, c2)
  ({ l0, l1, l2, l3, }, c3)
}

///|
/// Divide by 10, returning (quotient, remainder in 0..9).
fn U256::div_rem_10(self : U256) -> (U256, UInt64) {
  // Process in 32-bit chunks from MSB to LSB so 64-bit arithmetic never overflows.
  let chunks : FixedArray[UInt64] = [
    self.l3 >> 32,
    self.l3 & 0xffffffffUL,
    self.l2 >> 32,
    self.l2 & 0xffffffffUL,
    self.l1 >> 32,
    self.l1 & 0xffffffffUL,
    self.l0 >> 32,
    self.l0 & 0xffffffffUL,
  ]
  let q : FixedArray[UInt64] = FixedArray::make(8, 0UL)
  let mut rem : UInt64 = 0UL
  for i = 0; i < 8; i = i + 1 {
    let cur = (rem << 32) | chunks[i]
    q[i] = cur / 10UL
    rem = cur % 10UL
  }
  let res : U256 = {
    l3: (q[0] << 32) | q[1],
    l2: (q[2] << 32) | q[3],
    l1: (q[4] << 32) | q[5],
    l0: (q[6] << 32) | q[7],
  }
  (res, rem)
}

///|
/// Format as canonical lowercase hexadecimal string with `0x` prefix (64 hex chars).
pub fn U256::to_hex(self : U256) -> String {
  let hex_chars = "0123456789abcdef"
  let buf = StringBuilder()
  buf.write_string("0x")
  let limbs : FixedArray[UInt64] = [self.l3, self.l2, self.l1, self.l0]
  for li = 0; li < 4; li = li + 1 {
    let v = limbs[li]
    for sh = 60; sh >= 0; sh = sh - 4 {
      let nib = ((v >> sh) & 0xfUL).to_int()
      buf.write_char(hex_chars[nib].to_int().unsafe_to_char())
    }
  }
  buf.to_string()
}

///|
/// Format as canonical base-10 unsigned decimal string.
pub fn U256::to_decimal(self : U256) -> String {
  if self.is_zero() {
    return "0"
  }
  let digits : Array[Char] = []
  let mut cur = self
  while !cur.is_zero() {
    let (q, rem) = cur.div_rem_10()
    digits.push((48 + rem.to_int()).unsafe_to_char())
    cur = q
  }
  let buf = StringBuilder()
  for i = digits.length() - 1; i >= 0; i = i - 1 {
    buf.write_char(digits[i])
  }
  buf.to_string()
}

///|
pub impl Show for U256 with fn output(self, logger) {
  logger.write_string(self.to_decimal())
}

///|
pub extend U256 with Show::{to_string, output}

///|
/// Parse an unsigned decimal string into U256.
pub fn U256::from_decimal(s : String) -> U256 raise ZkError {
  let trimmed = s.trim()
  if trimmed.length() == 0 {
    raise ZkError::InvalidFieldElement("empty decimal string")
  }
  let mut acc = U256::zero()
  for i = 0; i < trimmed.length(); i = i + 1 {
    let code = trimmed[i].to_int()
    if code < 48 || code > 57 {
      raise ZkError::InvalidFieldElement("non-digit in decimal string: \{s}")
    }
    let digit = (code - 48).to_uint64()
    let (next, overflow) = acc.mul_small_add(10UL, digit)
    if overflow != 0UL {
      raise ZkError::InvalidFieldElement("decimal overflows 256 bits: \{s}")
    }
    acc = next
  }
  acc
}

///|
/// Parse an unsigned hexadecimal string (with or without `0x` prefix) into U256.
pub fn U256::from_hex(s : String) -> U256 raise ZkError {
  let trimmed = s.trim()
  let body = if trimmed.has_prefix("0x") || trimmed.has_prefix("0X") {
    trimmed[2:].to_owned()
  } else {
    trimmed.to_owned()
  }
  if body.length() == 0 {
    raise ZkError::InvalidFieldElement("empty hex string")
  }
  let mut acc = U256::zero()
  for i = 0; i < body.length(); i = i + 1 {
    let code = body[i].to_int()
    let nib : UInt64 = if code >= 48 && code <= 57 {
      (code - 48).to_uint64()
    } else if code >= 97 && code <= 102 {
      (code - 87).to_uint64()
    } else if code >= 65 && code <= 70 {
      (code - 55).to_uint64()
    } else {
      raise ZkError::InvalidFieldElement("invalid hex character in: \{s}")
    }
    let (next, overflow) = acc.mul_small_add(16UL, nib)
    if overflow != 0UL {
      raise ZkError::InvalidFieldElement("hex overflows 256 bits: \{s}")
    }
    acc = next
  }
  acc
}

///|
/// Parse either hex (`0x...`) or decimal string into U256.
pub fn U256::from_str(s : String) -> U256 raise ZkError {
  let trimmed = s.trim()
  if trimmed.has_prefix("0x") || trimmed.has_prefix("0X") {
    U256::from_hex(trimmed.to_owned())
  } else {
    U256::from_decimal(trimmed.to_owned())
  }
}

///|
/// Convert to 32-byte big-endian representation (Ethereum EIP-196/197 wire format).
pub fn U256::to_be_bytes(self : U256) -> Bytes {
  let arr : FixedArray[Byte] = FixedArray::make(32, b'\x00')
  let limbs : FixedArray[UInt64] = [self.l3, self.l2, self.l1, self.l0]
  for li = 0; li < 4; li = li + 1 {
    let v = limbs[li]
    for bi = 0; bi < 8; bi = bi + 1 {
      let sh = (7 - bi) * 8
      arr[li * 8 + bi] = ((v >> sh) & 0xffUL).to_int().to_byte()
    }
  }
  Bytes::from_array(arr)
}

///|
/// Decode from 32-byte big-endian slice (Ethereum EIP-196/197 wire format).
pub fn U256::from_be_bytes(bytes : BytesView) -> U256 raise ZkError {
  if bytes.length() != 32 {
    raise ZkError::InvalidFieldElement(
      "expected 32 big-endian bytes, got \{bytes.length()}",
    )
  }
  let limbs : FixedArray[UInt64] = FixedArray::make(4, 0UL)
  for li = 0; li < 4; li = li + 1 {
    let mut v : UInt64 = 0UL
    for bi = 0; bi < 8; bi = bi + 1 {
      v = (v << 8) | bytes[li * 8 + bi].to_int().to_uint64()
    }
    limbs[li] = v
  }
  { l0: limbs[3], l1: limbs[2], l2: limbs[1], l3: limbs[0], }
}
