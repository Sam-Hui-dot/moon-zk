///|
/// Curve constant b for BLS12-381 G1.
let bls_g1_b : BlsFp = BlsFp::from_u64(4UL)

///|
/// Affine point on BLS12-381 G1 (y^2 = x^3 + 4 over F_p).
#derive(Debug, Eq, Hash)
#valtype
pub struct BlsG1 {
  x : BlsFp
  y : BlsFp
  infinity : Bool
}

///|
pub extend BlsG1 with @debug.Debug::{to_repr}

///|
pub extend BlsG1 with Eq::{not_equal, equal}

///|
pub extend BlsG1 with Hash::{hash, hash_combine}

///|
/// Jacobian projective point on BLS12-381 G1 (represents affine (x/z^2, y/z^3), infinity when z == 0).
#derive(Debug)
#valtype
pub struct BlsG1Projective {
  x : BlsFp
  y : BlsFp
  z : BlsFp
}

///|
pub extend BlsG1Projective with @debug.Debug::{to_repr}

///|
pub fn BlsG1::identity() -> BlsG1 {
  { x: BlsFp::zero(), y: BlsFp::zero(), infinity: true, }
}

///|
/// Generator specified by EIP-2537.
pub fn BlsG1::generator() -> BlsG1 {
  {
    x: BlsFp::from_montgomery({
      l0: 0x5cb38790fd530c16UL,
      l1: 0x7817fc679976fff5UL,
      l2: 0x154f95c7143ba1c1UL,
      l3: 0xf0ae6acdf3d0e747UL,
      l4: 0xedce6ecc21dbf440UL,
      l5: 0x120177419e0bfb75UL,
    }),
    y: BlsFp::from_montgomery({
      l0: 0xbaac93d50ce72271UL,
      l1: 0x8c22631a7918fd8eUL,
      l2: 0xdd595f13570725ceUL,
      l3: 0x51ac582950405194UL,
      l4: 0x0e1c8c3fad0059c0UL,
      l5: 0x0bbc3efc5008a26aUL,
    }),
    infinity: false,
  }
}

///|
pub fn BlsG1::is_identity(self : BlsG1) -> Bool {
  self.infinity
}

///|
/// Verify whether the point lies on y^2 = x^3 + 4 (identity is always on curve).
pub fn BlsG1::is_on_curve(self : BlsG1) -> Bool {
  if self.infinity {
    return true
  }
  self.y.square() == self.x.square().mul(self.x).add(bls_g1_b)
}

///|
/// Construct a checked BlsG1 point from (x, y).
/// Note: (0, 0) is rejected here; use `BlsG1::identity()` or `from_eip2537_bytes` for infinity.
pub fn BlsG1::from_xy(x : BlsFp, y : BlsFp) -> BlsG1 raise ZkError {
  let pt : BlsG1 = { x, y, infinity: false, }
  if !pt.is_on_curve() {
    raise ZkError::InvalidCurvePoint("BLS12-381 G1 point is off curve")
  }
  pt
}

///|
/// Construct from coordinates where (0, 0) represents the point at infinity (EIP-2537 convention).
pub fn BlsG1::from_xy_or_zero(x : BlsFp, y : BlsFp) -> BlsG1 raise ZkError {
  if x.is_zero() && y.is_zero() {
    return BlsG1::identity()
  }
  BlsG1::from_xy(x, y)
}

///|
/// Negate a BlsG1 point.
pub fn BlsG1::neg(self : BlsG1) -> BlsG1 {
  if self.infinity {
    self
  } else {
    { x: self.x, y: self.y.neg(), infinity: false, }
  }
}

///|
pub fn BlsG1::to_projective(self : BlsG1) -> BlsG1Projective {
  if self.infinity {
    BlsG1Projective::identity()
  } else {
    { x: self.x, y: self.y, z: BlsFp::one(), }
  }
}

///|
pub fn BlsG1Projective::identity() -> BlsG1Projective {
  { x: BlsFp::zero(), y: BlsFp::one(), z: BlsFp::zero(), }
}

///|
pub fn BlsG1Projective::generator() -> BlsG1Projective {
  BlsG1::generator().to_projective()
}

///|
pub fn BlsG1Projective::is_identity(self : BlsG1Projective) -> Bool {
  self.z.is_zero()
}

///|
pub fn BlsG1Projective::neg(self : BlsG1Projective) -> BlsG1Projective {
  if self.is_identity() {
    self
  } else {
    { x: self.x, y: self.y.neg(), z: self.z, }
  }
}

///|
/// Convert Jacobian projective point to canonical affine coordinates.
pub fn BlsG1Projective::to_affine(self : BlsG1Projective) -> BlsG1 {
  match self.z.inv() {
    None => BlsG1::identity()
    Some(z_inv) => {
      let z_inv2 = z_inv.square()
      let z_inv3 = z_inv2.mul(z_inv)
      { x: self.x.mul(z_inv2), y: self.y.mul(z_inv3), infinity: false, }
    }
  }
}

///|
/// Jacobian doubling for a = 0.
pub fn BlsG1Projective::double(self : BlsG1Projective) -> BlsG1Projective {
  if self.is_identity() || self.y.is_zero() {
    return BlsG1Projective::identity()
  }
  // Scale the usual Jacobian result by (1/4, 1/8, 1/2).
  // M = 3 X² / 2, S = X Y². This saves repeated field additions.
  let a = self.x.square()
  let m = a.add(a.half())
  let b = self.y.square()
  let s = self.x.mul(b)
  let x3 = m.square().sub(s.double())
  let y3 = m.mul(s.sub(x3)).sub(b.square())
  let z3 = self.y.mul(self.z)
  { x: x3, y: y3, z: z3, }
}

///|
/// Mixed Jacobian-affine addition (madd-2004-hmv).
pub fn BlsG1Projective::add_mixed(
  self : BlsG1Projective,
  other : BlsG1,
) -> BlsG1Projective {
  if other.infinity {
    return self
  }
  if self.is_identity() {
    return other.to_projective()
  }
  let z1z1 = self.z.square()
  let u2 = other.x.mul(z1z1)
  let s2 = other.y.mul(self.z).mul(z1z1)
  if self.x == u2 {
    if self.y == s2 {
      return self.double()
    } else {
      return BlsG1Projective::identity()
    }
  }
  let h = u2.sub(self.x)
  let hh = h.square()
  let hhh = h.mul(hh)
  let r = s2.sub(self.y)
  let v = self.x.mul(hh)
  let x3 = r.square().sub(hhh).sub(v.double())
  let y3 = r.mul(v.sub(x3)).sub(self.y.mul(hhh))
  let z3 = self.z.mul(h)
  { x: x3, y: y3, z: z3, }
}

///|
/// General Jacobian addition (add-2007-bl).
pub fn BlsG1Projective::add(
  self : BlsG1Projective,
  other : BlsG1Projective,
) -> BlsG1Projective {
  if self.is_identity() {
    return other
  }
  if other.is_identity() {
    return self
  }
  let z1z1 = self.z.square()
  let z2z2 = other.z.square()
  let u1 = self.x.mul(z2z2)
  let u2 = other.x.mul(z1z1)
  let s1 = self.y.mul(other.z).mul(z2z2)
  let s2 = other.y.mul(self.z).mul(z1z1)
  if u1 == u2 {
    if s1 == s2 {
      return self.double()
    } else {
      return BlsG1Projective::identity()
    }
  }
  let h = u2.sub(u1)
  let i = h.double().square()
  let j = h.mul(i)
  let r = s2.sub(s1).double()
  let v = u1.mul(i)
  let x3 = r.square().sub(j).sub(v.double())
  let y3 = r.mul(v.sub(x3)).sub(s1.mul(j).double())
  let z3 = self.z.add(other.z).square().sub(z1z1).sub(z2z2).mul(h)
  { x: x3, y: y3, z: z3, }
}

///|
pub fn BlsG1Projective::sub(
  self : BlsG1Projective,
  other : BlsG1Projective,
) -> BlsG1Projective {
  self.add(other.neg())
}

///|
// Both projective and affine phi leave y and z alone.
fn BlsG1Projective::phi(self : BlsG1Projective) -> BlsG1Projective {
  { ..self, x: self.x.mul(bls_g1_beta), }
}

///|
fn BlsG1Projective::odd_multiples(
  self : BlsG1Projective,
) -> FixedArray[BlsG1Projective] {
  let table = FixedArray::make(8, self)
  let twice = self.double()
  for i in 1..<8 {
    table[i] = table[i - 1].add(twice)
  }
  table
}

///|
fn bls_g1_digit(
  table : FixedArray[BlsG1Projective],
  digit : Int32,
) -> BlsG1Projective {
  if digit < 0 {
    table[-digit >> 1].neg()
  } else {
    table[digit >> 1]
  }
}

///|
// Variable-time Shamir multiplication on G1[r]. Reuse one odd-multiple
// table for both streams since phi commutes with scalar multiplication.
fn BlsG1Projective::mul_subgroup(
  self : BlsG1Projective,
  k : U256,
) -> BlsG1Projective {
  if self.is_identity() || k.is_zero() {
    return BlsG1Projective::identity()
  }
  let (a, b) = bls_glv_split(k)
  if b.is_zero() {
    return self.scalar_mul_u256(a)
  }
  let bits = a.bit_length().max(b.bit_length())
  let lo = glv_wnaf(a, bits)
  let hi = glv_wnaf(b, bits)
  let table = self.odd_multiples()
  let mut acc = BlsG1Projective::identity()
  for i = bits; i >= 0; i = i - 1 {
    acc = acc.double()
    if lo[i] != 0 {
      acc = acc.add(bls_g1_digit(table, lo[i]))
    }
    if hi[i] != 0 {
      acc = acc.add(bls_g1_digit(table, -hi[i]).phi())
    }
  }
  acc
}

///|
/// Integer multiplication on the full curve, including cofactor points.
pub fn BlsG1Projective::scalar_mul_u256(
  self : BlsG1Projective,
  s : U256,
) -> BlsG1Projective {
  let bits = s.bit_length()
  if self.is_identity() || bits == 0 {
    return BlsG1Projective::identity()
  }
  if bits <= 16 {
    let mut acc = self
    for i = bits - 2; i >= 0; i = i - 1 {
      acc = acc.double()
      if s.bit(i) {
        acc = acc.add(self)
      }
    }
    return acc
  }
  let table = self.odd_multiples()
  let digits = glv_wnaf(s, bits)
  let mut acc = BlsG1Projective::identity()
  for i = bits; i >= 0; i = i - 1 {
    acc = acc.double()
    if digits[i] != 0 {
      acc = acc.add(bls_g1_digit(table, digits[i]))
    }
  }
  acc
}

///|
pub fn BlsG1Projective::scalar_mul(
  self : BlsG1Projective,
  s : BlsFr,
) -> BlsG1Projective {
  let k = s.to_u256()
  // Public constructors also admit non-subgroup points.
  if k.bit_length() > 128 && self.same_point(BlsG1Projective::generator()) {
    self.mul_subgroup(k)
  } else {
    self.scalar_mul_u256(k)
  }
}

///|
pub fn BlsG1::scalar_mul(self : BlsG1, s : BlsFr) -> BlsG1Projective {
  self.to_projective().scalar_mul(s)
}

///|
/// Pippenger multi-scalar multiplication: computes sum_i [scalars[i]] * bases[i].
pub fn bls_g1_msm(
  bases : Array[BlsG1],
  scalars : Array[BlsFr],
) -> BlsG1Projective raise ZkError {
  bls_g1_msm_raw(bases, scalars, subgroup=false)
}

///|
// Only callers with subgroup-checked bases may enable decomposition.
// Keep full integer semantics for arbitrary points accepted by from_xy.
fn bls_g1_msm_raw(
  bases : Array[BlsG1],
  scalars : Array[BlsFr],
  subgroup~ : Bool,
  cache? : KzgBases[BlsG1],
  start~ : Int32 = 0,
) -> BlsG1Projective raise ZkError {
  if (cache is None && bases.length() != scalars.length()) ||
    start < 0 ||
    scalars.length() > bases.length() - start {
    raise ZkError::InvalidInput(
      "bls_g1_msm length mismatch: \{bases.length()} bases vs \{scalars.length()} scalars",
    )
  }
  let identity = BlsG1Projective::identity()
  // Select the small-input path by nonzero terms, including padded MSMs.
  let mut count = 0
  for i in 0..<scalars.length() {
    let base = bases[start + i]
    if !base.infinity && !scalars[i].is_zero() {
      count += 1
    }
  }
  if count < 8 {
    let mut acc = identity
    for i in 0..<scalars.length() {
      let base = bases[start + i]
      if base.infinity || scalars[i].is_zero() {
        continue
      }
      let t = base.to_projective()
      let k = scalars[i].to_u256()
      let term = if subgroup { t.mul_subgroup(k) } else { t.scalar_mul_u256(k) }
      acc = acc.add(term)
    }
    return acc
  }
  // Bound the expanded array length as well as its initial capacity.
  let split = subgroup && count <= 0x7fffffff / 2
  let capacity = if split { count * 2 } else { count }
  let points : Array[BlsG1] = Array(capacity~)
  let negatives : Array[BlsG1] = Array(capacity~)
  let digits : Array[U256] = Array(capacity~)
  let mut bits = 0
  fn push(i : Int32, k : U256, image : Bool, neg : Bool) -> Unit {
    if k.is_zero() {
      return
    }
    let base = bases[i]
    let (p, q) = match cache {
      Some(table) =>
        if image {
          (table.phi[i], table.phi_negative[i])
        } else {
          (base, table.negative[i])
        }
      None => {
        let point = if image { base.phi() } else { base }
        (point, point.neg())
      }
    }
    points.push(if neg { q } else { p })
    negatives.push(if neg { p } else { q })
    digits.push(k)
    bits = bits.max(k.bit_length())
  }
  for i in 0..<scalars.length() {
    if bases[start + i].infinity || scalars[i].is_zero() {
      continue
    }
    let k = scalars[i].to_u256()
    if split && k.bit_length() > 128 {
      let (a, b) = bls_glv_split(k)
      push(start + i, a, false, false)
      push(start + i, b, true, true)
    } else {
      push(start + i, k, false, false)
    }
  }
  let n = points.length()
  // Small BLS affine queues still benefit from the original window:
  // the extra passes cost more than the shorter projective reduction.
  let width = if n < 4608 { msm_window_width(n) } else { large_msm_width(n) }
  let bucket_count = 1 << (width - 1)
  let buckets = FixedArray::make(bucket_count, identity)
  let batch = if n >= 2048 {
    Some(BlsAffineBuckets::new(bucket_count))
  } else {
    None
  }
  // The extra bit allows the highest signed digit to carry.
  let top = bits / width * width
  let mut total = identity
  for offset = top; offset >= 0; offset = offset - width {
    if offset != top {
      for _ in 0..<width {
        total = total.double()
      }
    }
    let mut highest = 0
    for i, scalar in digits {
      let digit = scalar.signed_window(offset, width)
      if digit == 0 {
        continue
      }
      let b = digit.abs() - 1
      let p = if digit > 0 { points[i] } else { negatives[i] }
      highest = highest.max(b + 1)
      match batch {
        Some(q) => {
          q.push(b, p, buckets)
          if q.size == q.left.length() {
            q.reduce(buckets)
          }
        }
        None => buckets[b] = buckets[b].add_mixed(p)
      }
    }
    if batch is Some(q) {
      q.finish(buckets, highest)
    }
    let mut running = identity
    let mut window_sum = identity
    for b = highest - 1; b >= 0; b = b - 1 {
      let bucket = buckets[b]
      if !bucket.is_identity() {
        running = running.add(bucket)
        buckets[b] = identity
      }
      window_sum = window_sum.add(running)
    }
    total = total.add(window_sum)
  }
  total
}

///|
pub impl Add for BlsG1Projective with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsG1Projective with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Neg for BlsG1Projective with fn neg(self) {
  self.neg()
}

///|
/// Variable-time equality of the represented Jacobian points.
pub fn BlsG1Projective::same_point(
  self : BlsG1Projective,
  other : BlsG1Projective,
) -> Bool {
  if self.is_identity() || other.is_identity() {
    return self.is_identity() && other.is_identity()
  }
  let zz1 = self.z.square()
  let zz2 = other.z.square()
  self.x.mul(zz2) == other.x.mul(zz1) &&
  self.y.mul(zz2).mul(other.z) == other.y.mul(zz1).mul(self.z)
}

///|
fn BlsG1Projective::mul_seed(self : BlsG1Projective) -> BlsG1Projective {
  // The seed has just six set bits. Avoid a full window table.
  let mut acc = self
  for i = 62; i >= 0; i = i - 1 {
    acc = acc.double()
    if ((bls_seed_abs >> i) & 1UL) != 0UL {
      acc = acc.add(self)
    }
  }
  acc.neg()
}

///|
/// Absolute value of the negative BLS12-381 family parameter.
let bls_seed_abs : UInt64 = 0xd201000000010000UL

///|
/// G1 endomorphism (x, y) -> (beta*x, y), with beta^3 = 1.
let bls_g1_beta : BlsFp = BlsFp::from_montgomery({
  l0: 0x30f1361b798a64e8UL,
  l1: 0xf3b8ddab7ece5a2aUL,
  l2: 0x16a8ca3ac61577f7UL,
  l3: 0xc26a2ff874fd029bUL,
  l4: 0x3636b76660701c6eUL,
  l5: 0x051ba4ab241b6160UL,
})

///|
pub fn BlsG1::is_in_subgroup(self : BlsG1) -> Bool {
  self.is_on_curve() && self.has_prime_order()
}

///|
// Precondition: affine curve membership has already been checked.
fn BlsG1::has_prime_order(self : BlsG1) -> Bool {
  if self.infinity {
    return true
  }
  self
  .to_projective()
  .mul_seed()
  .mul_seed()
  .neg()
  .same_point(self.phi().to_projective())
}

///|
fn BlsG1::phi(self : BlsG1) -> BlsG1 {
  { ..self, x: self.x.mul(bls_g1_beta), }
}
