///|
/// Curve constant b = 3 for BN254 G1: y^2 = x^3 + 3 over F_p.
let g1_b : Fp = Fp::from_u64(3UL)

///|
/// Affine point on BN254 G1 (y^2 = x^3 + 3 over F_p).
#derive(Debug, Eq, Hash)
#valtype
pub struct G1Affine {
  x : Fp
  y : Fp
  infinity : Bool
}

///|
pub extend G1Affine with @debug.Debug::{to_repr}

///|
pub extend G1Affine with Eq::{not_equal, equal}

///|
pub extend G1Affine with Hash::{hash, hash_combine}

///|
/// Jacobian projective point on BN254 G1 (represents affine (x/z^2, y/z^3), infinity when z == 0).
#derive(Debug, Eq, Hash)
#valtype
pub struct G1Projective {
  x : Fp
  y : Fp
  z : Fp
}

///|
pub extend G1Projective with @debug.Debug::{to_repr}

///|
pub extend G1Projective with Eq::{not_equal, equal}

///|
pub extend G1Projective with Hash::{hash, hash_combine}

///|
pub fn G1Affine::identity() -> G1Affine {
  { x: Fp::zero(), y: Fp::zero(), infinity: true, }
}

///|
/// Standard BN254 G1 generator (1, 2).
pub fn G1Affine::generator() -> G1Affine {
  { x: Fp::one(), y: Fp::from_u64(2UL), infinity: false, }
}

///|
pub fn G1Affine::is_identity(self : G1Affine) -> Bool {
  self.infinity
}

///|
/// Verify whether the point lies on y^2 = x^3 + 3 (identity is always on curve).
pub fn G1Affine::is_on_curve(self : G1Affine) -> Bool {
  if self.infinity {
    return true
  }
  self.y.square() == self.x.square().mul(self.x).add(g1_b)
}

///|
/// Construct a checked G1Affine point from (x, y).
/// Note: (0, 0) is rejected here; use `G1Affine::identity()` or `from_eip196_bytes` for infinity.
pub fn G1Affine::from_xy(x : Fp, y : Fp) -> G1Affine raise ZkError {
  let pt : G1Affine = { x, y, infinity: false, }
  if !pt.is_on_curve() {
    raise ZkError::InvalidCurvePoint(
      "G1 point not on curve y^2 = x^3 + 3: (\{x}, \{y})",
    )
  }
  pt
}

///|
/// Construct from coordinates where (0, 0) represents the point at infinity (EIP-196 convention).
pub fn G1Affine::from_xy_or_zero(x : Fp, y : Fp) -> G1Affine raise ZkError {
  if x.is_zero() && y.is_zero() {
    return G1Affine::identity()
  }
  G1Affine::from_xy(x, y)
}

///|
/// Negate a G1Affine point.
pub fn G1Affine::neg(self : G1Affine) -> G1Affine {
  if self.infinity {
    self
  } else {
    { x: self.x, y: self.y.neg(), infinity: false, }
  }
}

///|
pub fn G1Affine::to_projective(self : G1Affine) -> G1Projective {
  if self.infinity {
    G1Projective::identity()
  } else {
    { x: self.x, y: self.y, z: Fp::one(), }
  }
}

///|
/// Encode G1Affine as 64-byte big-endian Ethereum EIP-196/197 format (all zeros for infinity).
pub fn G1Affine::to_eip196_bytes(self : G1Affine) -> Bytes {
  let out : FixedArray[Byte] = FixedArray::make(64, b'\x00')
  if self.infinity {
    return Bytes::from_array(out)
  }
  let xb = self.x.to_be_bytes()
  let yb = self.y.to_be_bytes()
  for i = 0; i < 32; i = i + 1 {
    out[i] = xb[i]
    out[32 + i] = yb[i]
  }
  Bytes::from_array(out)
}

///|
/// Decode G1Affine from 64-byte big-endian Ethereum EIP-196/197 format.
/// Enforces canonical F_p (< p) and curve membership (all-zero = identity).
pub fn G1Affine::from_eip196_bytes(bytes : BytesView) -> G1Affine raise ZkError {
  if bytes.length() != 64 {
    raise ZkError::InvalidCurvePoint(
      "expected 64 bytes for G1 point, got \{bytes.length()}",
    )
  }
  let x = Fp::from_be_bytes(bytes[0:32])
  let y = Fp::from_be_bytes(bytes[32:64])
  G1Affine::from_xy_or_zero(x, y)
}

///|
pub fn G1Projective::identity() -> G1Projective {
  { x: Fp::zero(), y: Fp::one(), z: Fp::zero(), }
}

///|
pub fn G1Projective::generator() -> G1Projective {
  G1Affine::generator().to_projective()
}

///|
pub fn G1Projective::is_identity(self : G1Projective) -> Bool {
  self.z.is_zero()
}

///|
pub fn G1Projective::neg(self : G1Projective) -> G1Projective {
  if self.is_identity() {
    self
  } else {
    { x: self.x, y: self.y.neg(), z: self.z, }
  }
}

///|
/// Convert Jacobian projective point to canonical affine coordinates.
pub fn G1Projective::to_affine(self : G1Projective) -> G1Affine {
  match self.z.inv() {
    None => G1Affine::identity()
    Some(z_inv) => {
      let z_inv2 = z_inv.square()
      let z_inv3 = z_inv2.mul(z_inv)
      { x: self.x.mul(z_inv2), y: self.y.mul(z_inv3), infinity: false, }
    }
  }
}

///|
fn g1_batch_to_affine(points : Array[G1Projective]) -> Array[G1Affine] {
  let inverses = points.map(p => p.z)
  batch_invert(inverses, Fp::one(), z => z.is_zero(), (a, b) => a.mul(b), z => {
    z.inv()
  })
  Array::makei(points.length(), i => {
    let inv = inverses[i]
    if inv.is_zero() {
      G1Affine::identity()
    } else {
      let z2 = inv.square()
      let z3 = z2.mul(inv)
      { x: points[i].x.mul(z2), y: points[i].y.mul(z3), infinity: false, }
    }
  })
}

///|
/// Jacobian doubling for a = 0.
pub fn G1Projective::double(self : G1Projective) -> G1Projective {
  if self.is_identity() || self.y.is_zero() {
    return G1Projective::identity()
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
pub fn G1Projective::add_mixed(
  self : G1Projective,
  other : G1Affine,
) -> G1Projective {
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
      return G1Projective::identity()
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
pub fn G1Projective::add(
  self : G1Projective,
  other : G1Projective,
) -> G1Projective {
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
      return G1Projective::identity()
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
pub fn G1Projective::sub(
  self : G1Projective,
  other : G1Projective,
) -> G1Projective {
  self.add(other.neg())
}

///|
/// Variable-time joint width-5 wNAF. BN254 G1 has cofactor one.
pub fn G1Projective::scalar_mul_u256(
  self : G1Projective,
  s : U256,
) -> G1Projective {
  let mut k = s
  while k.cmp(fr_modulus) >= 0 {
    k = k.sub_borrow(fr_modulus).1
  }
  if self.is_identity() || k.is_zero() {
    return G1Projective::identity()
  }
  if k.bit_length() <= 16 {
    let mut acc = self
    for i = k.bit_length() - 2; i >= 0; i = i - 1 {
      acc = acc.double()
      if k.bit(i) {
        acc = acc.add(self)
      }
    }
    return acc
  }
  let ((a, neg_a), (b, neg_b)) = bn_glv_split(k)
  let bits = a.bit_length().max(b.bit_length())
  let da = glv_wnaf(a, bits)
  let db = glv_wnaf(b, bits)
  let two = self.double()
  let odd = [self]
  for i in 1..<8 {
    odd.push(odd[i - 1].add(two))
  }
  let mut acc = G1Projective::identity()
  for i = bits; i >= 0; i = i - 1 {
    acc = acc.double()
    if da[i] != 0 {
      let p = odd[da[i].abs() / 2]
      acc = if (da[i] < 0) != neg_a { acc.sub(p) } else { acc.add(p) }
    }
    if db[i] != 0 {
      let p = odd[db[i].abs() / 2]
      let q = { ..p, x: p.x.mul(bn_glv_beta), }
      acc = if (db[i] < 0) != neg_b { acc.sub(q) } else { acc.add(q) }
    }
  }
  acc
}

///|
pub fn G1Projective::scalar_mul(self : G1Projective, s : Fr) -> G1Projective {
  self.scalar_mul_u256(s.to_u256())
}

///|
pub fn G1Affine::scalar_mul(self : G1Affine, s : Fr) -> G1Projective {
  self.to_projective().scalar_mul(s)
}

///|
/// Pippenger multi-scalar multiplication: computes sum_i [scalars[i]] * bases[i].
pub fn g1_msm(
  bases : Array[G1Affine],
  scalars : Array[Fr],
) -> G1Projective raise ZkError {
  if bases.length() != scalars.length() {
    raise ZkError::InvalidInput(
      "g1_msm length mismatch: \{bases.length()} bases vs \{scalars.length()} scalars",
    )
  }
  let raw = scalars.map(s => s.to_u256())
  g1_msm_raw(bases, raw[:])
}

///|
fn g1_msm_raw(
  bases : Array[G1Affine],
  scalars : ArrayView[U256],
  cache? : KzgBases[G1Affine],
  start~ : Int32 = 0,
) -> G1Projective {
  let identity = G1Projective::identity()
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
      if !base.infinity && !scalars[i].is_zero() {
        acc = acc.add(base.to_projective().scalar_mul_u256(scalars[i]))
      }
    }
    return acc
  }
  let split = count <= 0x3fffffff
  let capacity = if split { 2 * count } else { count }
  let points : Array[G1Affine] = Array(capacity~)
  let negatives : Array[G1Affine] = Array(capacity~)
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
    let k = scalars[i]
    if split && k.bit_length() > 128 {
      let ((a, sa), (b, sb)) = bn_glv_split(k)
      push(start + i, a, false, sa)
      push(start + i, b, true, sb)
    } else {
      push(start + i, k, false, false)
    }
  }
  let n = points.length()
  let width = large_msm_width(n)
  let bucket_count = 1 << (width - 1)
  let buckets = FixedArray::make(bucket_count, identity)
  let batch = if n >= 2048 {
    Some(AffineBuckets::new(bucket_count))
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
pub impl Add for G1Projective with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for G1Projective with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Neg for G1Projective with fn neg(self) {
  self.neg()
}

///|
/// Signed Pippenger uses half as many buckets as unsigned windows. Size the
/// window from active pairs so sparse queries do not pay for empty buckets.
fn msm_window_width(n : Int32) -> Int32 {
  if n < 24 {
    3
  } else if n < 64 {
    4
  } else if n < 160 {
    5
  } else if n < 384 {
    6
  } else if n < 896 {
    7
  } else if n < 2048 {
    8
  } else if n < 4608 {
    9
  } else {
    10
  }
}

///|
fn large_msm_width(n : Int32) -> Int32 {
  // Affine bucket reduction makes insertions cheaper than the final
  // projective running sums. Trade an extra window for half the buckets.
  if n >= 98304 {
    13
  } else if n >= 32768 {
    12
  } else if n >= 16384 {
    11
  } else if n >= 2048 {
    msm_window_width(n / 2)
  } else {
    msm_window_width(n)
  }
}
