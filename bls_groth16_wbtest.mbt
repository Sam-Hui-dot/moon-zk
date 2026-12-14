///|
test "BLS Groth16 validates every proof and VK slot before using subgroup arithmetic" {
  let (c, w) = bls_circuit_cubic(BlsFr::from_int(3))
  let (pk, vk) = bls_groth16_setup_deterministic_for_test(c, seed=9UL)
  let proof = bls_groth16_prove_deterministic_for_test(
    pk,
    c,
    w,
    blinding_seed=8UL,
  )
  let inputs = c.public_inputs(w)
  let torsion = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_int(2))
  let mut twist = BlsG2::identity()
  for i in 0..<16 {
    let x = BlsFp2::new(BlsFp::from_int(i), BlsFp::from_int(i + 1))
    if x.square().mul(x).add(bls_g2_b).sqrt() is Some(y) {
      twist = BlsG2::from_xy(x, y)
      break
    }
  }
  assert_false(twist.is_in_subgroup())
  let noncanonical = BlsFp::from_montgomery(bls_fp_modulus)
  let broken : Array[BlsProof] = []
  let keys : Array[BlsVerifyingKey] = []
  for
    p in [
      torsion,
      { ..proof.a, y: BlsFp::zero(), },
      { ..proof.a, x: noncanonical, },
      { ..proof.a, infinity: true, },
    ] {
    broken.push({ ..proof, a: p, })
    broken.push({ ..proof, c: p, })
    keys.push({ ..vk, alpha_g1: p, })
    keys.push({ ..vk, ic: [p, vk.ic[1]], })
    keys.push({ ..vk, ic: [vk.ic[0], p], })
  }
  for
    q in [
      twist,
      { ..proof.b, y: BlsFp2::zero(), },
      { ..proof.b, x: BlsFp2::new(noncanonical, BlsFp::one()), },
      BlsG2::identity(),
    ] {
    broken.push({ ..proof, b: q, })
    keys.push({ ..vk, beta_g2: q, })
    keys.push({ ..vk, gamma_g2: q, })
    keys.push({ ..vk, delta_g2: q, })
  }
  for bad in broken {
    assert_false(bls_groth16_verify(vk, inputs, bad))
    assert_false(bls_groth16_verify_batch(vk, [inputs, inputs], [proof, bad]))
  }
  for key in keys {
    assert_false(bls_groth16_verify(key, inputs, proof))
    assert_false(
      bls_groth16_verify_batch(key, [inputs, inputs], [proof, proof]),
    )
    assert_true(
      (Ok(bls_vk_to_snarkjs_json(key)) catch { e => Err(e) }) is Err(_),
    )
  }
  for
    bad in [
      { ..proof, a: torsion, },
      { ..proof, c: torsion, },
      { ..proof, b: twist, },
    ] {
    let raw = bls_proof_to_snarkjs_json(bad).stringify()
    assert_true(
      (Ok(bls_proof_from_snarkjs_str(raw)) catch { e => Err(e) })
      is Err(InvalidSubgroup(_)),
    )
  }
  let fields = bls_vk_json_fields(vk)
  fields.set(
    "IC",
    jarr([bls_g1_to_snarkjs_json(torsion), bls_g1_to_snarkjs_json(vk.ic[1])]),
  )
  assert_true(
    (Ok(bls_vk_from_json(Json::object(fields))) catch { e => Err(e) })
    is Err(InvalidSubgroup(_)),
  )
  let fields = bls_vk_json_fields(vk)
  fields.set("vk_gamma_2", bls_g2_to_snarkjs_json(twist))
  assert_true(
    (Ok(bls_vk_from_json(Json::object(fields))) catch { e => Err(e) })
    is Err(InvalidSubgroup(_)),
  )
}

///|
test "BLS snarkjs rejects malformed triples, decimals, metadata and GT" {
  for
    raw in [
      "[\"00\"]",
      "[\"-1\"]",
      "[1]",
      "[\"\{bls_fr_modulus.to_decimal()}\"]",
    ] {
    assert_true(
      (Ok(bls_public_inputs_from_snarkjs_str(raw)) catch { e => Err(e) })
      is Err(_),
    )
  }
  let prime = "4002409555221667393417789825735904156556882819939007885332058136124031650490837864442687629129015664037894272559787"
  for x in ["00", "-1", " 1", prime, prime + "0"] {
    assert_true(
      (Ok(bls_snarkjs_fp(jstr(x), "x")) catch { e => Err(e) }) is Err(_),
    )
  }
  for triple in [["1", "2", "0"], ["0", "2", "2"], ["0", "0", "1"], ["0", "0"]] {
    assert_true(
      (Ok(bls_g1_from_snarkjs_json(jarr(triple.map(jstr)), ctx="A")) catch {
        e => Err(e)
      })
      is Err(_),
    )
  }
  let (c, _) = bls_circuit_cubic(BlsFr::one())
  let (_, vk) = bls_groth16_setup_deterministic_for_test(c, seed=1UL)
  for
    (field, bad) in [
      ("curve", jstr("bn128")),
      ("protocol", jstr("plonk")),
      ("nPublic", Json::number(0.0)),
      ("vk_alphabeta_12", jarr([])),
    ] {
    let fields = bls_vk_json_fields(vk)
    fields.set(field, bad)
    assert_true(
      (Ok(bls_vk_from_json(Json::object(fields))) catch { e => Err(e) })
      is Err(_),
    )
  }
}
