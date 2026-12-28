///|
/// Curve constant b for BLS12-381 G2.
let bls_g2_b : BlsFp2 = BlsFp2::new(BlsFp::from_u64(4UL), BlsFp::from_u64(4UL))

///|
/// Affine point on BLS12-381 G2 (y^2 = x^3 + 4(1+u) over F_{p^2}).
#derive(Debug, Eq, Hash)
#valtype
pub struct BlsG2 {
  x : BlsFp2
  y : BlsFp2
  infinity : Bool
}

///|
pub extend BlsG2 with @debug.Debug::{to_repr}

///|
pub extend BlsG2 with Eq::{not_equal, equal}

///|
pub extend BlsG2 with Hash::{hash, hash_combine}

///|
/// Jacobian projective point on BLS12-381 G2 (represents affine (x/z^2, y/z^3), infinity when z == 0).
#derive(Debug)
#valtype
pub struct BlsG2Projective {
  x : BlsFp2
  y : BlsFp2
  z : BlsFp2
}

///|
pub extend BlsG2Projective with @debug.Debug::{to_repr}

///|
pub fn BlsG2::identity() -> BlsG2 {
  { x: BlsFp2::zero(), y: BlsFp2::zero(), infinity: true, }
}

///|
/// Generator specified by EIP-2537.
pub fn BlsG2::generator() -> BlsG2 {
  {
    x: BlsFp2::new(
      BlsFp::from_montgomery({
        l0: 0xf5f28fa202940a10UL,
        l1: 0xb3f5fb2687b4961aUL,
        l2: 0xa1a893b53e2ae580UL,
        l3: 0x9894999d1a3caee9UL,
        l4: 0x6f67b7631863366bUL,
        l5: 0x058191924350bcd7UL,
      }),
      BlsFp::from_montgomery({
        l0: 0xa5a9c0759e23f606UL,
        l1: 0xaaa0c59dbccd60c3UL,
        l2: 0x3bb17e18e2867806UL,
        l3: 0x1b1ab6cc8541b367UL,
        l4: 0xc2b6ed0ef2158547UL,
        l5: 0x11922a097360edf3UL,
      }),
    ),
    y: BlsFp2::new(
      BlsFp::from_montgomery({
        l0: 0x4c730af860494c4aUL,
        l1: 0x597cfa1f5e369c5aUL,
        l2: 0xe7e6856caa0a635aUL,
        l3: 0xbbefb5e96e0d495fUL,
        l4: 0x07d3a975f0ef25a2UL,
        l5: 0x0083fd8e7e80dae5UL,
      }),
      BlsFp::from_montgomery({
        l0: 0xadc0fc92df64b05dUL,
        l1: 0x18aa270a2b1461dcUL,
        l2: 0x86adac6a3be4eba0UL,
        l3: 0x79495c4ec93da33aUL,
        l4: 0xe7175850a43ccaedUL,
        l5: 0x0b2bc2a163de1bf2UL,
      }),
    ),
    infinity: false,
  }
}

///|
pub fn BlsG2::is_identity(self : BlsG2) -> Bool {
  self.infinity
}

///|
/// Verify whether the point lies on y^2 = x^3 + 4(1+u) (identity is always on curve).
pub fn BlsG2::is_on_curve(self : BlsG2) -> Bool {
  if self.infinity {
    return true
  }
  self.y.square() == self.x.square().mul(self.x).add(bls_g2_b)
}

///|
/// Construct a checked BlsG2 point from (x, y).
/// Note: (0, 0) is rejected here; use `BlsG2::identity()` or `from_eip2537_bytes` for infinity.
pub fn BlsG2::from_xy(x : BlsFp2, y : BlsFp2) -> BlsG2 raise ZkError {
  let pt : BlsG2 = { x, y, infinity: false, }
  if !pt.is_on_curve() {
    raise ZkError::InvalidCurvePoint("BLS12-381 G2 point is off curve")
  }
  pt
}

///|
/// Construct from coordinates where (0, 0) represents the point at infinity (EIP-2537 convention).
pub fn BlsG2::from_xy_or_zero(x : BlsFp2, y : BlsFp2) -> BlsG2 raise ZkError {
  if x.is_zero() && y.is_zero() {
    return BlsG2::identity()
  }
  BlsG2::from_xy(x, y)
}

///|
/// Negate a BlsG2 point.
pub fn BlsG2::neg(self : BlsG2) -> BlsG2 {
  if self.infinity {
    self
  } else {
    { x: self.x, y: self.y.neg(), infinity: false, }
  }
}

///|
pub fn BlsG2::to_projective(self : BlsG2) -> BlsG2Projective {
  if self.infinity {
    BlsG2Projective::identity()
  } else {
    { x: self.x, y: self.y, z: BlsFp2::one(), }
  }
}

///|
pub fn BlsG2Projective::identity() -> BlsG2Projective {
  { x: BlsFp2::zero(), y: BlsFp2::one(), z: BlsFp2::zero(), }
}

///|
pub fn BlsG2Projective::generator() -> BlsG2Projective {
  BlsG2::generator().to_projective()
}

///|
pub fn BlsG2Projective::is_identity(self : BlsG2Projective) -> Bool {
  self.z.is_zero()
}

///|
pub fn BlsG2Projective::neg(self : BlsG2Projective) -> BlsG2Projective {
  if self.is_identity() {
    self
  } else {
    { x: self.x, y: self.y.neg(), z: self.z, }
  }
}

///|
/// Convert Jacobian projective point to canonical affine coordinates.
pub fn BlsG2Projective::to_affine(self : BlsG2Projective) -> BlsG2 {
  match self.z.inv() {
    None => BlsG2::identity()
    Some(z_inv) => {
      let z_inv2 = z_inv.square()
      let z_inv3 = z_inv2.mul(z_inv)
      { x: self.x.mul(z_inv2), y: self.y.mul(z_inv3), infinity: false, }
    }
  }
}

///|
/// Jacobian doubling for a = 0.
pub fn BlsG2Projective::double(self : BlsG2Projective) -> BlsG2Projective {
  if self.is_identity() || self.y.is_zero() {
    return BlsG2Projective::identity()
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
pub fn BlsG2Projective::add_mixed(
  self : BlsG2Projective,
  other : BlsG2,
) -> BlsG2Projective {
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
      return BlsG2Projective::identity()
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
pub fn BlsG2Projective::add(
  self : BlsG2Projective,
  other : BlsG2Projective,
) -> BlsG2Projective {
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
      return BlsG2Projective::identity()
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
pub fn BlsG2Projective::sub(
  self : BlsG2Projective,
  other : BlsG2Projective,
) -> BlsG2Projective {
  self.add(other.neg())
}

///|
/// Scalar multiplication [s]P using 4-bit fixed window.
pub fn BlsG2Projective::scalar_mul_u256(
  self : BlsG2Projective,
  s : U256,
) -> BlsG2Projective {
  if self.is_identity() || s.is_zero() {
    return BlsG2Projective::identity()
  }
  let table : FixedArray[BlsG2Projective] = FixedArray::make(
    16,
    BlsG2Projective::identity(),
  )
  table[1] = self
  for i = 2; i < 16; i = i + 1 {
    table[i] = table[i - 1].add(self)
  }
  let mut acc = BlsG2Projective::identity()
  let top = (s.bit_length() - 1) & -4
  for offset = top; offset >= 0; offset = offset - 4 {
    if offset != top {
      acc = acc.double().double().double().double()
    }
    let digit = s.window(offset, 4)
    if digit != 0 {
      acc = acc.add(table[digit])
    }
  }
  acc
}

///|
// On G2[r], -psi acts by |x|. Shamir's trick on four base-|x| digits
// needs one doubling per bit and a 16-entry table of subset sums.
fn BlsG2Projective::mul_subgroup(
  self : BlsG2Projective,
  k : U256,
) -> BlsG2Projective {
  if self.is_identity() || k.is_zero() {
    return BlsG2Projective::identity()
  }
  if k.bit_length() <= 64 {
    return self.scalar_mul_u256(k)
  }
  let (a, b) = bls_glv_split(k)
  let (s0, s1) = bls_split_seed(a)
  let (s2, s3) = bls_split_seed(b)
  let table = FixedArray::make(16, BlsG2Projective::identity())
  table[1] = self
  for j in [2, 4, 8] {
    let term = table[j >> 1].psi().neg()
    table[j] = term
    for i in 1..<j {
      table[j + i] = table[i].add(term)
    }
  }
  let mut acc = BlsG2Projective::identity()
  for i = 63; i >= 0; i = i - 1 {
    let digit = ((s0 >> i) & 1UL) |
      (((s1 >> i) & 1UL) << 1) |
      (((s2 >> i) & 1UL) << 2) |
      (((s3 >> i) & 1UL) << 3)
    acc = acc.double()
    if digit != 0UL {
      acc = acc.add(table[digit.to_int()])
    }
  }
  acc
}

///|
pub fn BlsG2Projective::scalar_mul(
  self : BlsG2Projective,
  s : BlsFr,
) -> BlsG2Projective {
  let k = s.to_u256()
  if k.bit_length() > 160 && self.mul_seed().same_point(self.psi()) {
    self.mul_subgroup(k)
  } else {
    self.scalar_mul_u256(k)
  }
}

///|
pub fn BlsG2::scalar_mul(self : BlsG2, s : BlsFr) -> BlsG2Projective {
  self.to_projective().scalar_mul(s)
}

///|
/// Pippenger multi-scalar multiplication: computes sum_i [scalars[i]] * bases[i].
pub fn bls_g2_msm(
  bases : Array[BlsG2],
  scalars : Array[BlsFr],
) -> BlsG2Projective raise ZkError {
  bls_g2_msm_raw(bases, scalars, subgroup=false)
}

///|
// Only callers with subgroup-checked bases may enable decomposition.
// Keep full integer semantics for arbitrary points accepted by from_xy.
fn bls_g2_msm_raw(
  bases : Array[BlsG2],
  scalars : Array[BlsFr],
  subgroup~ : Bool,
) -> BlsG2Projective raise ZkError {
  if bases.length() != scalars.length() {
    raise ZkError::InvalidInput(
      "bls_g2_msm length mismatch: \{bases.length()} bases vs \{scalars.length()} scalars",
    )
  }
  let identity = BlsG2Projective::identity()
  // Select the small-input path by nonzero terms, including padded MSMs.
  let mut count = 0
  for i, base in bases {
    if !base.infinity && !scalars[i].is_zero() {
      count += 1
    }
  }
  if count < 8 {
    let mut acc = identity
    for i, base in bases {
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
  let split = subgroup && count <= 0x7fffffff / 4
  let capacity = if split { count * 4 } else { count }
  let points : Array[BlsG2] = Array(capacity~)
  let digits : Array[U256] = Array(capacity~)
  let mut bits = 0
  for i, base in bases {
    if base.infinity || scalars[i].is_zero() {
      continue
    }
    let k = scalars[i].to_u256()
    if split && k.bit_length() > 64 {
      let (a, b) = bls_glv_split(k)
      let (s0, s1) = bls_split_seed(a)
      let (s2, s3) = bls_split_seed(b)
      let mut term = base
      for j in 0..<4 {
        let word = match j {
          0 => s0
          1 => s1
          2 => s2
          _ => s3
        }
        if j != 0 {
          term = {
            x: term.x.conjugate().mul(bls_psi_x),
            y: term.y.conjugate().mul(bls_psi_y).neg(),
            infinity: false,
          }
        }
        if word != 0UL {
          points.push(term)
          digits.push(U256::from_u64(word))
        }
      }
      bits = bits.max(64)
    } else {
      points.push(base)
      digits.push(k)
      bits = bits.max(k.bit_length())
    }
  }
  let width = msm_window_width(points.length())
  let bucket_count = 1 << (width - 1)
  let buckets = FixedArray::make(bucket_count, identity)
  let negatives = points.map(BlsG2::neg)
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
      if digit > 0 {
        buckets[digit - 1] = buckets[digit - 1].add_mixed(points[i])
        highest = highest.max(digit)
      } else if digit < 0 {
        buckets[-digit - 1] = buckets[-digit - 1].add_mixed(negatives[i])
        highest = highest.max(-digit)
      }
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
pub impl Add for BlsG2Projective with fn add(self, other) {
  self.add(other)
}

///|
pub impl Sub for BlsG2Projective with fn sub(self, other) {
  self.sub(other)
}

///|
pub impl Neg for BlsG2Projective with fn neg(self) {
  self.neg()
}

///|
/// Variable-time equality of the represented Jacobian points.
pub fn BlsG2Projective::same_point(
  self : BlsG2Projective,
  other : BlsG2Projective,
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
fn BlsG2Projective::mul_seed(self : BlsG2Projective) -> BlsG2Projective {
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
// psi is the twist of the p-power Frobenius, with xi = 1+u.
let bls_psi_x : BlsFp2 = BlsFp2::new(
  BlsFp::from_montgomery({
    l0: 0x0000000000000000UL,
    l1: 0x0000000000000000UL,
    l2: 0x0000000000000000UL,
    l3: 0x0000000000000000UL,
    l4: 0x0000000000000000UL,
    l5: 0x0000000000000000UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x890dc9e4867545c3UL,
    l1: 0x2af322533285a5d5UL,
    l2: 0x50880866309b7e2cUL,
    l3: 0xa20d1b8c7e881024UL,
    l4: 0x14e4f04fe2db9068UL,
    l5: 0x14e56d3f1564853aUL,
  }),
)

///|
let bls_psi_y : BlsFp2 = BlsFp2::new(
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
)

///|
fn BlsG2Projective::psi(self : BlsG2Projective) -> BlsG2Projective {
  {
    x: self.x.conjugate().mul(bls_psi_x),
    y: self.y.conjugate().mul(bls_psi_y),
    z: self.z.conjugate(),
  }
}

///|
pub fn BlsG2::is_in_subgroup(self : BlsG2) -> Bool {
  self.is_on_curve() && self.has_prime_order()
}

///|
// Precondition: affine curve membership has already been checked.
fn BlsG2::has_prime_order(self : BlsG2) -> Bool {
  if self.infinity {
    return true
  }
  let point = self.to_projective()
  point.mul_seed().same_point(point.psi())
}
