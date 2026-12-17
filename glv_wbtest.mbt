///|
let bn_test_lambda : U256 = U256::new(
  0xb8ca0b2d36636f23UL, 0xcc37a73fec2bc5e9UL, 0x048b6e193fd84104UL, 0x30644e72e131a029UL,
)

///|
fn bn_reference(p : G1Projective, k : U256) -> G1Projective {
  let mut acc = G1Projective::identity()
  for i = k.bit_length() - 1; i >= 0; i = i - 1 {
    acc = acc.double()
    if k.bit(i) {
      acc = acc.add(p)
    }
  }
  acc
}

///|
fn bn_sample(rng : SeedRng) -> U256 {
  U256::new(rng.next_u64(), rng.next_u64(), rng.next_u64(), rng.next_u64())
}

///|
test "BN254 GLV roots, signed Babai reconstruction and full integer point multiplication" {
  let lambda = Fr::from_u256(bn_test_lambda)
  let one = Fr::one()
  assert_eq(lambda.square() + lambda + one, Fr::zero())
  assert_true(bn_glv_beta != Fp::one())
  assert_eq(bn_glv_beta.square().mul(bn_glv_beta), Fp::one())
  let rng = SeedRng::new(0x15UL)
  let all = 0xffffffffffffffffUL
  let cases = [
    Fr::zero(),
    one,
    -one,
    lambda,
    -lambda,
    lambda + one,
    lambda - one,
    Fr::from_u256(U256::new(all, all, 0UL, 0UL)),
    Fr::from_u256(U256::new(0UL, 0UL, 1UL, 0UL)),
  ]
  // Exercise both sides of the nearest-integer boundary in each coordinate.
  for
    d in [
      U256::from_u64(0x89d3256894d213e3UL),
      U256::new(0x0be4e1541221250bUL, 0x6f4d8248eeb859fdUL, 0UL, 0UL),
    ] {
    let inv = Fr::from_u256(d).inv().unwrap()
    let half = Fr::from_u256(fr_modulus.shr1())
    cases.push(half * inv)
    cases.push((half + one) * inv)
  }
  for _ in 0..<8192 {
    cases.push(Fr::from_u256_mod(bn_sample(rng)))
  }
  for k in cases {
    let ((a, sa), (b, sb)) = bn_glv_split(k.to_u256())
    assert_true(a.bit_length() <= 126 && b.bit_length() <= 126)
    let x = Fr::from_u256(a)
    let y = Fr::from_u256(b)
    assert_eq((if sa { -x } else { x }) + lambda * (if sb { -y } else { y }), k)
  }
  let g = G1Projective::generator()
  let mut p = g
  for
    k in [
      fr_modulus,
      U256::new(all, all, all, all),
      ..cases[:80].to_owned().map(Fr::to_u256),
    ] {
    assert_eq(p.to_affine().phi(), bn_reference(p, bn_test_lambda).to_affine())
    assert_eq(p.scalar_mul_u256(k).to_affine(), bn_reference(p, k).to_affine())
    p = bn_reference(g, bn_sample(rng))
  }
}

///|
test "BN254 signed Pippenger agrees with bitwise sums, including queue collisions and cancellation" {
  let rng = SeedRng::new(0x15254UL)
  let g = G1Projective::generator()
  let mut p = g
  let bases = []
  let scalars = []
  let mut expected = G1Projective::identity()
  for n in [0, 1, 7, 8, 37, 256, 2048] {
    for i in bases.length()..<n {
      p = p.add(g)
      let q = if i % 31 == 30 { G1Affine::identity() } else { p.to_affine() }
      let k = if i % 19 == 18 {
        Fr::zero()
      } else {
        Fr::from_u256_mod(bn_sample(rng))
      }
      bases.push(q)
      scalars.push(k)
      expected = expected.add(bn_reference(q.to_projective(), k.to_u256()))
    }
    assert_eq(g1_msm(bases, scalars).to_affine(), expected.to_affine())
  }
  // Repeat the reference sum to exercise the largest window without
  // recomputing each of the identical summands sixteen times.
  let large = Array::makei(32768, i => bases[i % 2048])
  let dense = Array::makei(32768, i => scalars[i % 2048])
  assert_eq(
    g1_msm(large, dense).to_affine(),
    bn_reference(expected, U256::from_u64(16UL)).to_affine(),
  )
  let signs = Array::makei(2048, i => {
    if i % 4 < 2 {
      G1Affine::generator()
    } else {
      G1Affine::generator().neg()
    }
  })
  assert_true(g1_msm(signs, Array::make(2048, Fr::one())).is_identity())
  assert_true(
    g1_msm(
      Array::make(2048, G1Affine::generator()),
      Array::makei(2048, i => if i % 2 == 0 { Fr::one() } else { -Fr::one() }),
    ).is_identity(),
  )
}
