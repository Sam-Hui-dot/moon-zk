///|
/// Accumulator in homogeneous coordinates on the M-twist, Y²Z = X³ + b'Z³.
priv struct BlsMillerPoint {
  mut x : BlsFp2
  mut y : BlsFp2
  mut z : BlsFp2
}

///|
fn BlsMillerPoint::double_line(
  self : BlsMillerPoint,
  triple_x : BlsFp,
  minus_y : BlsFp,
) -> (BlsFp2, BlsFp2, BlsFp2) {
  let a = self.x.mul(self.y).half()
  let b = self.y.square()
  let c = self.z.square()
  // e = 3b'Z² with b' = 4(1+u).
  let e = c.double().add(c).mul_by_nonresidue().double().double()
  let f = e.double().add(e)
  let g = b.add(f).half()
  let h = self.y.add(self.z).square().sub(b).sub(c)
  let i = e.sub(b)
  let j = self.x.square()
  let e2 = e.square()
  self.x = a.mul(b.sub(f))
  self.y = g.square().sub(e2.double().add(e2))
  self.z = b.mul(h)
  (i, j.mul_fp(triple_x), h.mul_fp(minus_y))
}

///|
fn BlsMillerPoint::add_line(
  self : BlsMillerPoint,
  q : BlsG2,
  p : BlsG1,
) -> (BlsFp2, BlsFp2, BlsFp2) {
  let theta = self.y.sub(q.y.mul(self.z))
  let lambda = self.x.sub(q.x.mul(self.z))
  let d = lambda.square()
  let e = lambda.mul(d)
  let f = self.z.mul(theta.square())
  let g = self.x.mul(d)
  let h = e.add(f).sub(g.double())
  self.x = lambda.mul(h)
  self.y = theta.mul(g.sub(h)).sub(e.mul(self.y))
  self.z = self.z.mul(e)
  (
    theta.mul(q.x).sub(lambda.mul(q.y)),
    theta.neg().mul_fp(p.x),
    lambda.mul_fp(p.y),
  )
}

///|
/// Unchecked Miller loop. Both points of every pair must belong to their
/// prime-order subgroups. The M-twist
/// evaluates the line at (v*P.x, v*w*P.y), hence coefficients 0, 1 and 4.
pub fn bls_miller_loop(pairs : Array[(BlsG1, BlsG2)]) -> BlsFp12 {
  let active : Array[(BlsG1, BlsG2, BlsMillerPoint, BlsFp, BlsFp)] = []
  for (p, q) in pairs {
    if !p.infinity && !q.infinity {
      active.push(
        (
          p,
          q,
          { x: q.x, y: q.y, z: BlsFp2::one(), },
          p.x.double().add(p.x),
          p.y.neg(),
        ),
      )
    }
  }
  if active.is_empty() {
    return BlsFp12::one()
  }
  let mut f = BlsFp12::one()
  for bit = 62; bit >= 0; bit = bit - 1 {
    if bit != 62 {
      f = f.square()
    }
    let add = ((bls_seed_abs >> bit) & 1UL) != 0UL
    for index, item in active {
      let (p, q, t, triple_x, minus_y) = item
      let (c0, c1, c4) = t.double_line(triple_x, minus_y)
      if bit == 62 && index == 0 {
        let zero = BlsFp2::zero()
        f = { c0: BlsFp6::new(c0, c1, zero), c1: BlsFp6::new(zero, c4, zero), }
      } else {
        f = f.mul_by_014(c0, c1, c4)
      }
      if add {
        let (c0, c1, c4) = t.add_line(q, p)
        f = f.mul_by_014(c0, c1, c4)
      }
    }
  }
  f.conjugate()
}

///|
/// Raise to (p^12 - 1)/r. The hard part uses p-x = r*(x-1)^2/3
/// and r = x^4-x²+1 to decompose (p^4-p²+1)/r in powers of p.
pub fn bls_final_exponentiation(f : BlsFp12) -> BlsFp12 {
  guard f.inv() is Some(inverse) else { return BlsFp12::zero() }
  let easy = f.conjugate().mul(inverse)
  let easy = easy.frobenius_map(2).mul(easy)
  let t = easy.cyclotomic_pow_u64((bls_seed_abs + 1UL) / 3UL)
  let a = t.cyclotomic_pow_u64(bls_seed_abs + 1UL)
  let ax = a.cyclotomic_pow_u64(bls_seed_abs).conjugate()
  let ax2 = ax.cyclotomic_pow_u64(bls_seed_abs).conjugate()
  let ax3 = ax2.cyclotomic_pow_u64(bls_seed_abs).conjugate()
  easy
  .mul(ax3.mul(ax.conjugate()))
  .mul(ax2.mul(a.conjugate()).frobenius_map(1))
  .mul(ax.frobenius_map(2))
  .mul(a.frobenius_map(3))
}

///|
/// Unchecked Optimal Ate pairing. Use bls_pairing_checked for untrusted points.
pub fn bls_pairing(p : BlsG1, q : BlsG2) -> BlsFp12 {
  bls_multi_pairing([(p, q)])
}

///|
/// Unchecked multi-pairing for subgroup points with one final exponentiation.
pub fn bls_multi_pairing(pairs : Array[(BlsG1, BlsG2)]) -> BlsFp12 {
  let f = bls_miller_loop(pairs)
  if f.is_one() {
    f
  } else {
    bls_final_exponentiation(f)
  }
}

///|
/// Optimal Ate pairing with subgroup validation of both input points.
pub fn bls_pairing_checked(p : BlsG1, q : BlsG2) -> BlsFp12 raise ZkError {
  bls_multi_pairing_checked([(p, q)])
}

///|
/// Validate every input point, including pairs containing an identity.
pub fn bls_multi_pairing_checked(
  pairs : Array[(BlsG1, BlsG2)],
) -> BlsFp12 raise ZkError {
  for (p, q) in pairs {
    if !p.is_on_curve() || !q.is_on_curve() {
      raise ZkError::InvalidCurvePoint("BLS12-381 pairing input is off curve")
    }
    p.require_subgroup()
    q.require_subgroup()
  }
  bls_multi_pairing(pairs)
}

///|
/// Check the pairing product, returning false on any invalid subgroup input.
pub fn bls_pairing_check(pairs : Array[(BlsG1, BlsG2)]) -> Bool {
  let result = bls_multi_pairing_checked(pairs) catch { _ => return false }
  result.is_one()
}
