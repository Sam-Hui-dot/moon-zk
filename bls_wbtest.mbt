///|
test "BLS12-381 fast subgroup checks agree with full order" {
  let g1 = BlsG1::generator()
  let g2 = BlsG2::generator()
  let torsion_g1 = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_u64(2UL))
  let mut torsion_g2 = None
  for i in 0..<16 {
    let x = BlsFp2::new(BlsFp::from_int(i), BlsFp::from_int(i + 1))
    if x.square().mul(x).add(bls_g2_b).sqrt() is Some(y) {
      let candidate = BlsG2::from_xy(x, y)
      if !candidate
        .to_projective()
        .scalar_mul_u256(bls_fr_modulus)
        .is_identity() {
        torsion_g2 = Some(candidate)
        break
      }
    }
  }
  guard torsion_g2 is Some(torsion_g2) else {
    fail("missing G2 torsion test point")
  }
  assert_false(torsion_g1.is_in_subgroup())
  assert_false(torsion_g2.is_in_subgroup())
  assert_true(g1.is_in_subgroup())
  assert_true(g2.is_in_subgroup())
  let n = BlsFr::from_u64(17UL)
  for
    point in [
      BlsG1::identity(),
      g1,
      g1.scalar_mul(n).to_affine(),
      torsion_g1,
      torsion_g1.to_projective().add_mixed(g1).to_affine(),
    ] {
    assert_eq(
      point.is_in_subgroup(),
      point.to_projective().scalar_mul_u256(bls_fr_modulus).is_identity(),
    )
  }
  for
    point in [
      BlsG2::identity(),
      g2,
      g2.scalar_mul(n).to_affine(),
      torsion_g2,
      torsion_g2.to_projective().add_mixed(g2).to_affine(),
    ] {
    assert_eq(
      point.is_in_subgroup(),
      point.to_projective().scalar_mul_u256(bls_fr_modulus).is_identity(),
    )
  }
}

///|
test "BLS12-381 pairing is nondegenerate, bilinear and shares final exponent" {
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  let a = BlsFr::from_u64(3UL)
  let b = BlsFr::from_u64(7UL)
  let e = bls_pairing(p, q)
  assert_false(e.is_one())
  assert_true(e.pow(bls_fr_modulus).is_one())
  assert_true(
    bls_pairing(p.scalar_mul(a).to_affine(), q.scalar_mul(b).to_affine()) ==
    e.pow(a.mul(b).to_u256()),
  )
  assert_true(bls_pairing_check([(p, q), (p.neg(), q), (BlsG1::identity(), q)]))
  assert_false(bls_pairing_check([(p, q)]))
  let f = bls_miller_loop([(p, q)])
  let cyclo = f.conjugate().mul(f.inv().unwrap())
  let cyclo = cyclo.frobenius_map(2).mul(cyclo)
  assert_true(cyclo.cyclotomic_square() == cyclo.square())
}

///|
test "BLS12-381 Fr roots have exact order and FFT matches direct evaluation" {
  let omega = BlsFr::root_of_unity(32)
  assert_true(omega.pow(U256::from_u64(1UL << 31)) == BlsFr::one().neg())
  assert_true(omega.pow(U256::from_u64(1UL << 32)) == BlsFr::one())
  let input = Array::makei(16, i => BlsFr::from_int(i * i + 3))
  let transformed = input.copy()
  let root = BlsFr::root_of_unity(4)
  bls_fft_in_place(transformed, root)
  for i, value in transformed {
    let x = root.pow(U256::from_u64(i.to_uint64()))
    let mut want = BlsFr::zero()
    for j = input.length() - 1; j >= 0; j = j - 1 {
      want = want.mul(x).add(input[j])
    }
    assert_eq(value, want)
  }
  bls_ifft_in_place(transformed, root)
  assert_eq(transformed, input)
}

///|
test "BLS12-381 compressed standard generators round trip" {
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  assert_eq(BlsG1::from_compressed(p.to_compressed()[:]), p)
  assert_eq(BlsG2::from_compressed(q.to_compressed()[:]), q)
  assert_eq(BlsG2::from_compressed(q.neg().to_compressed()[:]), q.neg())
  assert_eq(
    BlsG2::from_compressed(BlsG2::identity().to_compressed()[:]),
    BlsG2::identity(),
  )
  assert_eq(
    bls_encode_hex(p.to_compressed()[:]),
    "97f1d3a73197d7942695638c4fa9ac0fc3688c4f9774b905a14e3a3f171bac586c55e83ff97a1aeffb3af00adb22c6bb",
  )
  assert_eq(
    bls_encode_hex(q.to_compressed()[:]),
    "93e02b6052719f607dacd3a088274f65596bd0d09920b61ab5da61bbdc7f5049334cf11213945d57e5ac7d055d042b7e024aa2b2f08f0a91260805272dc51051c6e47ad4fa403b02b4510b647ae3d1770bac0326a805bbefd48056c8c121bdb8",
  )
}

///|
test "SHA-256 NIST abc digest" {
  assert_eq(
    bls_encode_hex(sha256(b"abc"[:])[:]),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
}
