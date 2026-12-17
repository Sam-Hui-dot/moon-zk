///|
// For BN parameter x, put a = 2x+1, b = 6x²+2x, c = a+b.
// r = a²+bc. The kernel of (u,v) -> u + lambda*v mod r has
// basis (a,c), (b,-a), where lambda = b/a mod r. Multiplying
// (1,2) by this lambda gives (beta,2). beta is stored as beta*R mod p.
let bn_glv_beta : Fp = Fp::from_raw(
  U256::new(
    0x3350c88e13e80b9cUL, 0x7dce557cdb5e56b9UL, 0x6001b4b8b615564aUL, 0x2682e617020217e0UL,
  ),
)

///|
fn G1Affine::phi(self : G1Affine) -> G1Affine {
  { ..self, x: self.x.mul(bn_glv_beta), }
}

///|
fn bn_low_product(x : U256, y : U256) -> U256 {
  let t = wide_product(x, y)
  U256::new(t.l0, t.l1, t.l2, t.l3)
}

///|
// m = floor(2^256*d/r). For k < r the estimate is low by < 1
// before truncation, so 0 <= k*d - q*r < 2r < 2^256. The low
// limbs suffice for the exact remainder, even across a borrow.
fn bn_round(k : U256, d : U256, m : U256) -> U256 {
  let t = wide_product(k, m)
  let q = U256::new(t.l4, t.l5, 0UL, 0UL)
  let rem = bn_low_product(k, d).sub_borrow(bn_low_product(q, fr_modulus)).1
  let half = fr_modulus.shr1()
  if rem.cmp(half) <= 0 {
    q
  } else if rem.cmp(fr_modulus.add_carry(half).0) <= 0 {
    q.add_carry(U256::one()).0
  } else {
    q.add_carry(U256::from_u64(2UL)).0
  }
}

///|
fn bn_signed_diff(x : U256, y : U256) -> (U256, Bool) {
  if x.cmp(y) < 0 {
    (y.sub_borrow(x).1, true)
  } else {
    (x.sub_borrow(y).1, false)
  }
}

///|
// Babai rounding in the above basis. The two rounding errors are
// bounded by 1/2, hence |k1| <= (a+b)/2, |k2| <= (c+a)/2 < 2^126.
// Returns (magnitude, negative) for each coordinate.
fn bn_glv_split(k : U256) -> ((U256, Bool), (U256, Bool)) {
  let a = U256::from_u64(0x89d3256894d213e3UL)
  let b = U256::new(0x8211bbeb7d4f1128UL, 0x6f4d8248eeb859fcUL, 0UL, 0UL)
  let c = U256::new(0x0be4e1541221250bUL, 0x6f4d8248eeb859fdUL, 0UL, 0UL)
  let u = bn_round(k, a, U256::new(0xd91d232ec7e0b3d7UL, 2UL, 0UL, 0UL))
  let v = bn_round(
    k,
    c,
    U256::new(0x5398fd0300ff6565UL, 0x4ccef014a773d2d2UL, 2UL, 0UL),
  )
  let x = bn_low_product(a, u).add_carry(bn_low_product(b, v)).0
  (
    bn_signed_diff(k, x),
    bn_signed_diff(bn_low_product(a, v), bn_low_product(c, u)),
  )
}
