///|
test "Z18 scaled Jacobian doubling agrees with the original coordinates" {
  for
    x in [
      Fp::zero(),
      Fp::one(),
      Fp::one().neg(),
      Fp::from_raw(U256::one()),
      Fp::from_raw(fp_modulus.diff_words(U256::one()).low),
    ] {
    assert_eq(x.half().double(), x)
  }
  let mut p = G2Projective::generator()
  let mut q = BlsG1Projective::generator()
  for _ in 0..<24 {
    let a = p.x.square()
    let b = p.y.square()
    let s = p.x.mul(b).double().double()
    let e = a.double().add(a)
    let x = e.square().sub(s.double())
    let y = e.mul(s.sub(x)).sub(b.square().double().double().double())
    let old : G2Projective = { x, y, z: p.y.mul(p.z).double(), }
    p = p.double()
    assert_eq(p.to_affine(), old.to_affine())
    let a = q.x.square()
    let b = q.y.square()
    let s = q.x.mul(b).double().double()
    let e = a.double().add(a)
    let x = e.square().sub(s.double())
    let y = e.mul(s.sub(x)).sub(b.square().double().double().double())
    let old : BlsG1Projective = { x, y, z: q.y.mul(q.z).double(), }
    q = q.double()
    assert_true(q.same_point(old))
  }
}

///|
test "Z18 signed affine buckets preserve cancellation at active count boundaries" {
  let g = G1Affine::generator()
  let h = BlsG1::generator()
  for n in [2047, 2048, 4097, 8192, 16384] {
    let bases = Array::makei(n, i => if i % 2 == 0 { g } else { g.neg() })
    let scalars = Array::make(n, Fr::from_int(257))
    let result = g1_msm(bases, scalars).to_affine()
    assert_eq(
      result,
      if n % 2 == 0 {
        G1Affine::identity()
      } else {
        g.scalar_mul(scalars[0]).to_affine()
      },
    )
    let points = Array::makei(n, i => if i % 2 == 0 { h } else { h.neg() })
    let weights = Array::make(n, BlsFr::from_int(257))
    let value = bls_g1_msm(points, weights).to_affine()
    assert_eq(
      value,
      if n % 2 == 0 {
        BlsG1::identity()
      } else {
        h.scalar_mul(weights[0]).to_affine()
      },
    )
  }
}

///|
test "Z18 deterministic proofs survive snarkjs encoding and reject changed public inputs" {
  let (r, w) = circuit_cubic(Fr::from_int(3))
  let (pk, vk) = groth16_setup_deterministic_for_test(r, seed=18UL)
  let proof = groth16_prove_deterministic_for_test(pk, r, w, blinding_seed=19UL)
  let copy = proof_from_snarkjs_str(proof_to_snarkjs_json(proof).stringify())
  assert_true(groth16_verify(vk, r.public_inputs(w), copy))
  assert_false(groth16_verify(vk, [Fr::from_int(36)], copy))
  let (r, w) = bls_circuit_cubic(BlsFr::from_int(3))
  let (pk, vk) = bls_groth16_setup_deterministic_for_test(r, seed=18UL)
  let proof = bls_groth16_prove_deterministic_for_test(
    pk,
    r,
    w,
    blinding_seed=19UL,
  )
  let copy = bls_proof_from_snarkjs_str(
    bls_proof_to_snarkjs_json(proof).stringify(),
  )
  assert_true(bls_groth16_verify(vk, r.public_inputs(w), copy))
  assert_false(bls_groth16_verify(vk, [BlsFr::from_int(36)], copy))
}

///|
test "Z18 point loaders reject field overflow, off-curve and torsion" {
  let b = Buffer()
  write_u256_le(b, fp_modulus)
  write_u256_le(b, U256::zero())
  assert_true(
    (Ok(zkey_g1(b.to_bytes()[:], 0)) catch { e => Err(e) })
    is Err(InvalidFieldElement(_)),
  )
  let b = Buffer()
  write_u256_le(b, Fp::one().v)
  write_u256_le(b, U256::zero())
  assert_true(
    (Ok(zkey_g1(b.to_bytes()[:], 0)) catch { e => Err(e) })
    is Err(InvalidCurvePoint(_)),
  )
  let b = Buffer()
  write_bls_limbs_le(b, BlsFp::zero().v)
  write_bls_limbs_le(b, BlsFp::from_int(2).v)
  assert_true(
    (Ok(bls_zkey_g1(b.to_bytes()[:], 0)) catch { e => Err(e) })
    is Err(InvalidSubgroup(_)),
  )
  assert_true(
    (Ok(eip7594_verify_cells_compact([], b"", b"", [], [], [])) catch {
      e => Err(e)
    })
    is Err(InvalidInput(_)),
  )
}

///|
test "Z18 compact cell verification rejects the G2 generator as power 64" {
  let g1 = BlsG1::generator().to_compressed()
  let g2 = BlsG2::generator().to_compressed()
  let bases = Array::make(cell_width, g1)
  let cells = [Bytes::make(eip7594_bytes_per_cell, b'\x00')]
  assert_true(
    (Ok(eip7594_verify_cells_compact(bases, g2, g1, [0UL], cells, [g1])) catch {
      e => Err(e)
    })
    is Err(InvalidCurvePoint(_)),
  )
}
