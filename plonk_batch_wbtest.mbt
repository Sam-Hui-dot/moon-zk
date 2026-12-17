///|
test "BN254 PLONK batches bind every proof field and require a common tau" {
  let srs = kzg_setup_with_tau(21, Fr::from_int(19))
  let circuits = [
    circuit_cubic(Fr::from_int(3)),
    circuit_factor(Fr::from_int(5), Fr::from_int(7)),
  ]
  let keys = circuits.map(c => plonk_setup(srs, plonk_compile(c.0)))
  let items = []
  assert_false(plonk_verify_batch([]))
  for i in 0..<8 {
    let (r, w) = circuits[i % 2]
    let pk = keys[i % 2]
    let entropy = Bytes::makei(512, j => (1 + j / 32 + i * 4).to_byte())
    let proof = plonk_prove(srs, pk, w, entropy[:])
    items.push((pk.vk, r.public_inputs(w), proof))
    if i == 0 || i == 1 || i == 3 || i == 7 {
      assert_true(plonk_verify_batch(items))
    }
  }
  let (vk, x, p) = items[0]
  let other = kzg_setup_with_tau(21, Fr::from_int(23))
  let key = plonk_setup(other, plonk_compile(circuits[0].0))
  let proof = plonk_prove(
    other,
    key,
    circuits[0].1,
    Bytes::make(512, b'\x15')[:],
  )
  let foreign = (key.vk, x, proof)
  assert_true(plonk_verify_batch([foreign]))
  assert_false(plonk_verify_batch([items[0], foreign]))
  let one = Fr::one()
  let malformed : Fr = { v: fr_modulus, }
  assert_false(plonk_verify_batch([(vk, [], p)]))
  assert_false(plonk_verify_batch([(vk, [malformed], p)]))
  assert_false(plonk_verify_batch([(vk, x, { ..p, eval_a: malformed, })]))
  assert_false(
    plonk_verify_batch([(vk, x, { ..p, z: { ..p.z, infinity: true, }, })]),
  )
  for
    tau in [
      G2Affine::identity(),
      G2Affine::generator(),
      G2Affine::generator().neg(),
    ] {
    assert_false(plonk_verify_batch([({ ..vk, tau_g2: tau, }, x, p)]))
  }
  assert_false(plonk_verify_batch([items[1], ({ ..vk, k2: vk.k1, }, x, p)]))
  for i, item in items {
    let bad = items.copy()
    for j in 0..<item.1.length() {
      let changed = item.1.copy()
      changed[j] += one
      bad[i] = (item.0, changed, item.2)
      assert_false(plonk_verify_batch(bad))
    }
  }
  for
    changed in [
      { ..p, a: p.a.neg(), },
      { ..p, b: p.b.neg(), },
      { ..p, c: p.c.neg(), },
      { ..p, z: p.z.neg(), },
      { ..p, t1: p.t1.neg(), },
      { ..p, t2: p.t2.neg(), },
      { ..p, t3: p.t3.neg(), },
      { ..p, wxi: p.wxi.neg(), },
      { ..p, wxiw: p.wxiw.neg(), },
      { ..p, eval_a: p.eval_a + one, },
      { ..p, eval_b: p.eval_b + one, },
      { ..p, eval_c: p.eval_c + one, },
      { ..p, eval_s1: p.eval_s1 + one, },
      { ..p, eval_s2: p.eval_s2 + one, },
      { ..p, eval_zw: p.eval_zw + one, },
    ] {
    assert_false(plonk_verify_batch([items[1], (vk, x, changed)]))
  }
  let bad = { ..p.a, x: Fp::from_raw(fp_modulus), }
  assert_false(plonk_verify_batch([(vk, x, { ..p, a: bad, })]))
}

///|
test "BLS12-381 PLONK batches bind every proof field and require a common tau" {
  let srs = bls_kzg_setup_deterministic_for_test(21, seed=123UL)
  let circuits = [
    bls_circuit_cubic(BlsFr::from_int(3)),
    bls_circuit_factor(BlsFr::from_int(5), BlsFr::from_int(7)),
  ]
  let keys = circuits.map(c => bls_plonk_preprocess(srs, bls_plonk_compile(c.0)))
  let items = []
  assert_false(bls_plonk_verify_batch([]))
  for i in 0..<8 {
    let (r, w) = circuits[i % 2]
    let pk = keys[i % 2]
    let entropy = Bytes::makei(512, j => (1 + j / 32 + i * 4).to_byte())
    let proof = bls_plonk_prove(srs, pk, w, entropy[:])
    items.push((pk.vk, r.public_inputs(w), proof))
    if i == 0 || i == 1 || i == 3 || i == 7 {
      assert_true(bls_plonk_verify_batch(items))
    }
  }
  let (vk, x, p) = items[0]
  let other = bls_kzg_setup_deterministic_for_test(21, seed=456UL)
  let key = bls_plonk_preprocess(other, bls_plonk_compile(circuits[0].0))
  let proof = bls_plonk_prove(
    other,
    key,
    circuits[0].1,
    Bytes::make(512, b'\x15')[:],
  )
  let foreign = (key.vk, x, proof)
  assert_true(bls_plonk_verify_batch([foreign]))
  assert_false(bls_plonk_verify_batch([items[0], foreign]))
  let one = BlsFr::one()
  let malformed : BlsFr = { v: bls_fr_modulus, }
  assert_false(bls_plonk_verify_batch([(vk, [], p)]))
  assert_false(bls_plonk_verify_batch([(vk, [malformed], p)]))
  assert_false(bls_plonk_verify_batch([(vk, x, { ..p, eval_a: malformed, })]))
  assert_false(
    bls_plonk_verify_batch([(vk, x, { ..p, z: { ..p.z, infinity: true, }, })]),
  )
  for tau in [BlsG2::identity(), BlsG2::generator(), BlsG2::generator().neg()] {
    assert_false(bls_plonk_verify_batch([({ ..vk, tau_g2: tau, }, x, p)]))
  }
  assert_false(bls_plonk_verify_batch([items[1], ({ ..vk, k2: vk.k1, }, x, p)]))
  for i, item in items {
    let bad = items.copy()
    for j in 0..<item.1.length() {
      let changed = item.1.copy()
      changed[j] += one
      bad[i] = (item.0, changed, item.2)
      assert_false(bls_plonk_verify_batch(bad))
    }
  }
  for
    changed in [
      { ..p, a: p.a.neg(), },
      { ..p, b: p.b.neg(), },
      { ..p, c: p.c.neg(), },
      { ..p, z: p.z.neg(), },
      { ..p, t1: p.t1.neg(), },
      { ..p, t2: p.t2.neg(), },
      { ..p, t3: p.t3.neg(), },
      { ..p, wxi: p.wxi.neg(), },
      { ..p, wxiw: p.wxiw.neg(), },
      { ..p, eval_a: p.eval_a + one, },
      { ..p, eval_b: p.eval_b + one, },
      { ..p, eval_c: p.eval_c + one, },
      { ..p, eval_s1: p.eval_s1 + one, },
      { ..p, eval_s2: p.eval_s2 + one, },
      { ..p, eval_zw: p.eval_zw + one, },
    ] {
    assert_false(bls_plonk_verify_batch([items[1], (vk, x, changed)]))
  }
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  assert_false(bls_plonk_verify_batch([(vk, x, { ..p, a: torsion, })]))
  assert_false(
    bls_plonk_verify_batch([({ ..vk, tau_g2: bls_test_twist(), }, x, p)]),
  )
}
