///|
fn perf_reference_g1(p : BlsG1Projective, k : U256) -> BlsG1Projective {
  let mut acc = BlsG1Projective::identity()
  for i = k.bit_length() - 1; i >= 0; i = i - 1 {
    acc = acc.double()
    if k.bit(i) {
      acc = acc.add(p)
    }
  }
  acc
}

///|
fn perf_reference_g2(p : BlsG2Projective, k : U256) -> BlsG2Projective {
  let mut acc = BlsG2Projective::identity()
  for i = k.bit_length() - 1; i >= 0; i = i - 1 {
    acc = acc.double()
    if k.bit(i) {
      acc = acc.add(p)
    }
  }
  acc
}

///|
test "BLS symmetric square, halving and delayed Fp2 sums match schoolbook" {
  let max = bls_fp_modulus.sub_borrow(BlsFpLimbs::one()).low
  let values = [
    BlsFp::zero(),
    BlsFp::one(),
    BlsFp::one().neg(),
    BlsFp::from_limbs(max),
    BlsFp::from_montgomery(max),
    BlsFp::from_montgomery(BlsFpLimbs::one()),
    BlsFp::from_montgomery(
      BlsFpLimbs::new(
        0xffffffffffffffffUL, 0xffffffffffffffffUL, 0xffffffffffffffffUL, 0xffffffffffffffffUL,
        0xffffffffffffffffUL, 0x19ffffffffffffffUL,
      ),
    ),
  ]
  let mut a = BlsG1::generator().x
  for _ in 0..<128 {
    values.push(a)
    a = a.mul(a).add(BlsFp::one())
  }
  for i, x in values {
    let y = values[(i + 1) % values.length()]
    // Independent shift-and-add multiplication using the canonical multiplier.
    let t = y.to_limbs()
    let mut product = BlsFp::zero()
    for word in [t.l5, t.l4, t.l3, t.l2, t.l1, t.l0] {
      for bit = 63; bit >= 0; bit = bit - 1 {
        product = product.double()
        if ((word >> bit) & 1UL) != 0UL {
          product = product.add(x)
        }
      }
    }
    assert_eq(x.mul(y), product)
    assert_eq(x.square(), x.mul(x))
    assert_eq(x.pow(BlsFpLimbs::zero()), BlsFp::one())
    assert_eq(x.pow(BlsFpLimbs::from_u64(3UL)), x.mul(x).mul(x))
    assert_eq(x.half().double(), x)
    let u = BlsFp2::new(x, y)
    for v in [u, BlsFp2::new(y, x.neg()), BlsFp2::new(x, x)] {
      let want = BlsFp2::new(
        x.mul(v.c0).sub(y.mul(v.c1)),
        x.mul(v.c1).add(y.mul(v.c0)),
      )
      assert_eq(u.mul(v), want)
    }
    assert_eq(u.square(), u.mul(u))
  }
}

///|
fn perf_scalars() -> Array[BlsFr] raise ZkError {
  let d = BlsFr::from_u256(bls_glv_d)
  let one = BlsFr::one()
  let seed = BlsFr::from_u64(bls_seed_abs)
  [
    BlsFr::zero(),
    one,
    one.neg(),
    d.neg(),
    d,
    d.sub(one),
    d.add(one),
    seed,
    seed.sub(one),
    seed.add(one),
    d.mul(seed),
    d.mul(seed).neg(),
    BlsFr::from_u256(
      U256::new(0xffffffffffffffffUL, 0xffffffffffffffffUL, 0UL, 0UL),
    ),
    cell_index_root,
    cell_index_root.inv().unwrap(),
  ]
}

///|
test "BLS GLV and psi splits agree with full integer multiplication at boundaries" {
  let p = BlsG1Projective::generator().double()
  let q = BlsG2Projective::generator().double()
  let d = BlsFr::from_u256(bls_glv_d)
  let seed = BlsFr::from_u64(bls_seed_abs)
  assert_eq(d, seed.square())
  assert_true(p.phi().same_point(perf_reference_g1(p, d.neg().to_u256())))
  assert_true(q.psi().same_point(perf_reference_g2(q, seed.to_u256()).neg()))
  for s in perf_scalars() {
    let k = s.to_u256()
    let (a, b) = bls_glv_split(k)
    assert_true(a.cmp(bls_glv_d) < 0 && b.cmp(bls_glv_d) < 0)
    assert_eq(BlsFr::from_u256(a).add(d.mul(BlsFr::from_u256(b))), s)
    for digit in [a, b] {
      let (lo, hi) = bls_split_seed(digit)
      assert_true(lo < bls_seed_abs && hi < bls_seed_abs)
      assert_eq(
        BlsFr::from_u64(lo).add(seed.mul(BlsFr::from_u64(hi))),
        BlsFr::from_u256(digit),
      )
    }
    let g1 = perf_reference_g1(p, k)
    let g2 = perf_reference_g2(q, k)
    assert_true(p.mul_subgroup(k).same_point(g1))
    assert_true(p.scalar_mul(s).same_point(g1))
    assert_true(q.mul_subgroup(k).same_point(g2))
    assert_true(q.scalar_mul(s).same_point(g2))
    assert_true(BlsG1Projective::identity().mul_subgroup(k).is_identity())
    assert_true(BlsG2Projective::identity().mul_subgroup(k).is_identity())
  }
  let all = 0xffffffffffffffffUL
  let full = U256::new(all, all, all, all)
  assert_true(p.scalar_mul_u256(full).same_point(perf_reference_g1(p, full)))
}

///|
test "BLS signed Pippenger with and without decomposition agrees with naive sums" {
  let scalars = perf_scalars()
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  let g1 = Array::makei(scalars.length(), i => {
    if i == 1 {
      BlsG1::identity()
    } else if i % 3 == 0 {
      p.neg()
    } else {
      p
    }
  })
  let g2 = Array::makei(scalars.length(), i => {
    if i == 1 {
      BlsG2::identity()
    } else if i % 3 == 0 {
      q.neg()
    } else {
      q
    }
  })
  let mut a = BlsG1Projective::identity()
  let mut b = BlsG2Projective::identity()
  for i, s in scalars {
    a = a.add(perf_reference_g1(g1[i].to_projective(), s.to_u256()))
    b = b.add(perf_reference_g2(g2[i].to_projective(), s.to_u256()))
  }
  assert_true(bls_g1_msm_raw(g1, scalars, subgroup=true).same_point(a))
  assert_true(bls_g2_msm_raw(g2, scalars, subgroup=true).same_point(b))
  assert_true(bls_g1_msm(g1, scalars).same_point(a))
  assert_true(bls_g2_msm(g2, scalars).same_point(b))
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  let s = BlsFr::one().neg()
  let full = perf_reference_g1(torsion.to_projective(), s.to_u256())
  assert_true(torsion.scalar_mul(s).same_point(full))
  assert_true(bls_g1_msm([torsion], [s]).same_point(full))
}

///|
test "FK20 split radix agrees with scalar FFT on sparse and dense subgroup inputs" {
  let p = BlsG1Projective::generator()
  for root in [cell_index_root, cell_index_root.inv().unwrap()] {
    let powers = bls_fr_powers(root, 64)
    let sparse = root == cell_index_root
    let coeffs = Array::makei(128, i => {
      if sparse && i >= 63 {
        BlsFr::zero()
      } else {
        BlsFr::from_int(i * i + 3)
      }
    })
    let points = coeffs.map(s => perf_reference_g1(p, s.to_u256()))
    bls_cell_g1_fft(points, powers)
    bls_radix2_fft_in_place(coeffs, powers)
    for i in 0..<128 {
      assert_true(
        points[i].same_point(perf_reference_g1(p, coeffs[i].to_u256())),
      )
    }
  }
}

///|
test "BLS sparse multi-Miller loop equals product including neutral pairs" {
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  let t = q.to_projective().double().to_affine()
  let f = bls_miller_loop([(p, q)])
  let g = bls_miller_loop([(p.neg(), t)])
  assert_eq(
    bls_miller_loop([(p, q), (BlsG1::identity(), q), (p.neg(), t)]),
    f.mul(g),
  )
  let a = q.x
  let b = t.x
  let c = q.y
  let z = BlsFp2::zero()
  let dense : BlsFp12 = { c0: BlsFp6::new(a, b, z), c1: BlsFp6::new(z, c, z), }
  assert_eq(f.mul_by_014(a, b, c), f.mul(dense))
}

///|
test "large BLS signed buckets handle cancellation, doubling and dense scalars" {
  let g = BlsG1::generator()
  let signs = Array::makei(2048, i => if i % 2 == 0 { g } else { g.neg() })
  assert_true(bls_g1_msm(signs, Array::make(2048, BlsFr::one())).is_identity())
  let step = BlsFr::from_int(13).inv().unwrap()
  let scalars = bls_fr_powers(step, 2048)
  let mut sum = BlsFr::zero()
  for s in scalars {
    sum += s
  }
  let repeated = Array::make(2048, g)
  assert_true(
    bls_g1_msm_raw(repeated, scalars, subgroup=true).same_point(
      g.scalar_mul(sum),
    ),
  )
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  assert_true(
    bls_g1_msm(Array::make(2048, torsion), Array::make(2048, BlsFr::one())).same_point(
      torsion.scalar_mul(BlsFr::from_int(2048)),
    ),
  )
}
