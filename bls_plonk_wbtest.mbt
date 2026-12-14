///|
test "one BLS SRS proves four R1CS, including range reduction and zero public inputs" {
  let srs = bls_kzg_setup_deterministic_for_test(21, seed=123UL)
  let a = BlsFr::from_int(7)
  let b = BlsFr::from_int(13)
  let examples = [
    bls_circuit_cubic(a),
    bls_circuit_factor(a, b),
    bls_circuit_range8(173),
    bls_circuit_private_product(a, b),
  ]
  let mut previous : BlsPlonkVerificationKey? = None
  for i, (r, w) in examples {
    let entropy = Bytes::makei(512, j => (1 + j / 32 + 16 * i).to_byte())
    let c = bls_plonk_compile(r)
    let pk = bls_plonk_preprocess(srs, c)
    let inputs = r.public_inputs(w)
    let p = bls_plonk_prove(srs, pk, w, entropy[:])
    let vk = bls_plonk_vk_from_snarkjs_str(
      bls_plonk_vk_to_snarkjs_json(pk.vk).stringify(),
    )
    assert_eq(vk.tau_g2, srs.verifier_point())
    let decoded = bls_plonk_proof_from_snarkjs_str(
      bls_plonk_proof_to_snarkjs_json(p).stringify(),
    )
    assert_eq(decoded, p)
    assert_true(bls_plonk_verify(vk, inputs, decoded))
    if previous is Some(other) {
      assert_false(bls_plonk_verify(other, inputs, p))
    }
    previous = Some(vk)
    let bad = w.copy()
    bad[bad.length() - 1] += BlsFr::one()
    assert_true(
      (Some(bls_plonk_prove(srs, pk, bad, entropy[:])) catch { _ => None })
      is None,
    )
  }
  let tiny = bls_kzg_setup_deterministic_for_test(12, seed=123UL)
  assert_true(
    (Some(bls_plonk_preprocess(tiny, bls_plonk_compile(examples[0].0))) catch {
      _ => None
    })
    is None,
  )
}

///|
fn bls_test_twist() -> BlsG2 raise ZkError {
  for i in 0..<16 {
    let x = BlsFp2::new(BlsFp::from_int(i), BlsFp::from_int(i + 1))
    if x.square().mul(x).add(bls_g2_b).sqrt() is Some(y) {
      let p = BlsG2::from_xy(x, y)
      if !p.is_in_subgroup() {
        return p
      }
    }
  }
  raise ZkError::InvalidInput("missing G2 torsion fixture")
}

///|
test "BLS PLONK binds every commitment, opening and evaluation and checks the entire VK" {
  let srs = bls_kzg_setup_deterministic_for_test(13, seed=9UL)
  let (r, w) = bls_circuit_cubic(BlsFr::from_int(3))
  let pk = bls_plonk_preprocess(srs, bls_plonk_compile(r))
  let vk = pk.vk
  let x = r.public_inputs(w)
  let p = bls_plonk_prove(
    srs,
    pk,
    w,
    Bytes::makei(512, i => (1 + i / 32).to_byte())[:],
  )
  assert_true(bls_plonk_verify(vk, x, p))
  assert_false(bls_plonk_verify(vk, [], p))
  assert_false(bls_plonk_verify(vk, [x[0] + BlsFr::one()], p))
  let malformed : BlsFr = { v: bls_fr_modulus, }
  assert_false(bls_plonk_verify(vk, [malformed], p))
  let invalid = BlsFp::from_montgomery(bls_fp_modulus)
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  let broken = [
    torsion,
    { ..p.a, y: BlsFp::zero(), },
    { ..p.a, x: invalid, },
    { ..p.a, infinity: true, },
  ]
  for i, original in p.commitments() {
    for q in [original.neg(), ..broken] {
      let changed = match i {
        0 => { ..p, a: q, }
        1 => { ..p, b: q, }
        2 => { ..p, c: q, }
        3 => { ..p, z: q, }
        4 => { ..p, t1: q, }
        5 => { ..p, t2: q, }
        6 => { ..p, t3: q, }
        7 => { ..p, wxi: q, }
        _ => { ..p, wxiw: q, }
      }
      assert_false(bls_plonk_verify(vk, x, changed))
    }
  }
  for i, original in p.evaluations() {
    for v in [original + BlsFr::one(), malformed] {
      let changed = match i {
        0 => { ..p, eval_a: v, }
        1 => { ..p, eval_b: v, }
        2 => { ..p, eval_c: v, }
        3 => { ..p, eval_s1: v, }
        4 => { ..p, eval_s2: v, }
        _ => { ..p, eval_zw: v, }
      }
      assert_false(bls_plonk_verify(vk, x, changed))
    }
  }
  for i in 0..<8 {
    for q in broken {
      let fixed_commitments = vk.fixed_commitments.copy()
      fixed_commitments[i] = q
      assert_false(bls_plonk_verify({ ..vk, fixed_commitments, }, x, p))
    }
  }
  let tau = vk.tau_g2
  for
    q in [
      bls_test_twist(),
      BlsG2::identity(),
      { ..tau, y: BlsFp2::zero(), },
      { ..tau, x: BlsFp2::new(invalid, BlsFp::one()), },
    ] {
    assert_false(bls_plonk_verify({ ..vk, tau_g2: q, }, x, p))
    assert_true(
      (Some(BlsKzgSrs::from_points(srs.powers, q)) catch { _ => None }) is None,
    )
  }
  let fields = bls_plonk_json_metadata(bls_plonk_proof_to_snarkjs_json(p))
  for
    (key, value) in [
      ("A", bls_g1_to_snarkjs_json(torsion)),
      ("eval_zw", jstr(bls_fr_modulus.to_decimal())),
      ("eval_b", jstr("01")),
    ] {
    let copy = fields.copy()
    copy.set(key, value)
    assert_true(
      (Some(bls_plonk_proof_from_snarkjs_str(Json::object(copy).stringify())) catch {
        _ => None
      })
      is None,
    )
  }
}

///|
fn test_ptau(
  g1 : Array[BlsG1],
  g2 : Array[BlsG2],
  bn~ : Bool = false,
  prime~ : BlsFpLimbs = bls_fp_modulus,
) -> Bytes {
  let out = Buffer()
  out.write_bytesview(b"ptau"[:])
  write_u32_le(out, 1U)
  write_u32_le(out, 3U)
  write_u32_le(out, 1U)
  if bn {
    write_u64_le(out, 44UL)
    write_u32_le(out, 32U)
    write_u256_le(out, fp_modulus)
  } else {
    write_u64_le(out, 60UL)
    write_u32_le(out, 48U)
    write_bls_limbs_le(out, prime)
  }
  write_u32_le(out, 1U)
  write_u32_le(out, 1U)
  write_u32_le(out, 2U)
  write_u64_le(out, 96UL * g1.length().to_uint64())
  for p in g1 {
    write_bls_limbs_le(out, p.x.v)
    write_bls_limbs_le(out, p.y.v)
  }
  write_u32_le(out, 3U)
  write_u64_le(out, 192UL * g2.length().to_uint64())
  for p in g2 {
    for c in [p.x.c0, p.x.c1, p.y.c0, p.y.c1] {
      write_bls_limbs_le(out, c.v)
    }
  }
  out.to_bytes()
}

///|
test "BLS ptau checks curve, lengths, subgroup and recurrence before KZG use" {
  let srs = bls_kzg_setup_deterministic_for_test(2, seed=12UL)
  let g = srs.powers
  let h = [BlsG2::generator(), srs.tau_g2]
  let data = test_ptau(g, h)
  let loaded = bls_kzg_srs_from_ptau(data[:], 2)
  assert_eq(loaded.powers, g)
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  for
    raw in [
      test_ptau(g, h, bn=true),
      test_ptau(g, h, prime=BlsFpLimbs::one()),
      test_ptau(g, [h[0]]),
      test_ptau([g[0], g[1]], h),
      test_ptau([g[0], g[2], g[1]], h),
      test_ptau([g[0], g[1], torsion], h),
      test_ptau(g, [h[0], bls_test_twist()]),
      test_ptau([g[0], g[1], BlsG1::identity()], h),
      test_ptau(g, [h[0], h[0]]),
      test_ptau([g[0], g[1], { ..g[2], y: BlsFp::zero(), }], h),
      test_ptau(
        [g[0], g[1], { ..g[2], x: BlsFp::from_montgomery(bls_fp_modulus), }],
        h,
      ),
    ] {
    assert_true(
      (Some(bls_kzg_srs_from_ptau(raw[:], 2)) catch { _ => None }) is None,
    )
  }
  assert_true(
    (Some(bls_kzg_srs_from_ptau(data[:], 3)) catch { _ => None }) is None,
  )
  let x = BlsFr::from_int(5)
  let poly = [BlsFr::one(), x, x]
  let c = bls_kzg_commit(loaded, poly)
  let o = bls_kzg_open(loaded, poly, x)
  assert_eq(o.value, BlsFr::from_int(151))
  assert_true(bls_kzg_verify(h[1], c, x, o))
  assert_false(bls_kzg_verify(h[1], c, x, { ..o, proof: torsion, }))
  assert_false(bls_kzg_verify(h[1], c, x, { ..o, value: x, }))
  assert_false(bls_kzg_verify(h[1], c, x + BlsFr::one(), o))
  assert_true(
    bls_kzg_verify(h[1], BlsG1::identity(), x, bls_kzg_open(loaded, [], x)),
  )
}
