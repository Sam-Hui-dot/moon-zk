///|
test "Groth16 single and batch verification reject invalid keys" {
  let (circuit, witness) = circuit_cubic(Fr::from_int(3))
  let (pk, vk) = groth16_setup_deterministic_for_test(circuit, seed=1UL)
  let proof = groth16_prove_deterministic_for_test(
    pk,
    circuit,
    witness,
    blinding_seed=2UL,
  )
  let public = circuit.public_inputs(witness)
  let g1_identity = G1Affine::identity()
  let g2_identity = G2Affine::identity()
  let off_curve : G1Affine = { ..g1_identity, infinity: false, }
  let outside_g2 : G2Affine = {
    x: Fq2::one(),
    y: Fq2::new(
      Fp::from_decimal(
        "18278151005453108793778860132295291098363647455926340152056652516292830556603",
      ),
      Fp::from_decimal(
        "5912654199736721486680175016176231956195085055698687135131307249486702594212",
      ),
    ),
    infinity: false,
  }
  assert_true(outside_g2.is_on_curve())
  for
    invalid in [
      { ..vk, ic: [], },
      { ..vk, alpha_g1: g1_identity, },
      { ..vk, beta_g2: g2_identity, },
      { ..vk, gamma_g2: g2_identity, },
      { ..vk, delta_g2: g2_identity, },
      { ..vk, alpha_g1: off_curve, },
      { ..vk, ic: [vk.ic[0], off_curve], },
      { ..vk, beta_g2: outside_g2, },
      { ..vk, gamma_g2: outside_g2, },
      { ..vk, delta_g2: outside_g2, },
    ] {
    assert_false(groth16_verify(invalid, public, proof))
    assert_false(groth16_verify_batch(invalid, [], []))
    assert_false(groth16_verify_batch(invalid, [public], [proof]))
    assert_false(
      groth16_verify_batch(invalid, [public, public], [proof, proof]),
    )
  }
  assert_true(groth16_verify(vk, public, proof))
  assert_true(groth16_verify_batch(vk, [public, public], [proof, proof]))
}

///|
test "Groth16 accepts an identity IC for an empty circuit" {
  let (circuit, witness) = R1csBuilder::new("empty").build()
  let (pk, vk) = groth16_setup_deterministic_for_test(circuit, seed=1UL)
  let proof = groth16_prove_deterministic_for_test(
    pk,
    circuit,
    witness,
    blinding_seed=2UL,
  )
  assert_eq(vk.ic, [G1Affine::identity()])
  assert_true(pk.h_query.is_empty())
  assert_true(groth16_verify(vk, [], proof))
  assert_true(groth16_verify_batch(vk, [[], []], [proof, proof]))
}

///|
test "PLONK verification and Solidity export reject invalid keys" {
  let (r1cs, witness) = circuit_cubic(Fr::from_int(3))
  let circuit = plonk_compile(r1cs)
  let srs = kzg_local_setup(
    circuit.domain_size() + 5,
    Bytes::make(2048, b'\x11')[:],
  )
  let pk = plonk_setup(srs, circuit)
  let proof = plonk_prove(srs, pk, witness, Bytes::make(2048, b'\x24')[:])
  let public = r1cs.public_inputs(witness)
  let vk = pk.vk
  let points = vk.fixed_commitments.copy()
  points[7] = { ..G1Affine::identity(), infinity: false, }
  for
    invalid in [
      { ..vk, power: 29, },
      { ..vk, fixed_commitments: [], },
      { ..vk, fixed_commitments: vk.fixed_commitments[:7].to_owned(), },
      { ..vk, fixed_commitments: points, },
    ] {
    assert_false(plonk_verify(invalid, public, proof))
    assert_eq(export_plonk_solidity_verifier(invalid), "")
  }
  assert_true(plonk_verify(vk, public, proof))
  assert_true(
    export_plonk_solidity_verifier(vk).contains("contract PlonkVerifier"),
  )
}

///|
test "Groth16 Solidity formats infinity as zero coordinates and rejects empty IC" {
  // Infinites with nonzero stored coordinates show that serialization uses the flag.
  let g1 = { ..G1Affine::generator(), infinity: true, }
  let g2 = { ..G2Affine::generator(), infinity: true, }
  let vk : VerifyingKey = {
    alpha_g1: g1,
    beta_g2: g2,
    gamma_g2: g2,
    delta_g2: g2,
    ic: [g1],
  }
  assert_eq(export_solidity_verifier({ ..vk, ic: [], }), "")
  let contract = export_solidity_verifier(vk)
  for constant in ["ALPHA", "IC0"] {
    for coord in ["X", "Y"] {
      assert_true(contract.contains("constant \{constant}_\{coord} = 0;"))
    }
  }
  for constant in ["BETA", "GAMMA", "DELTA"] {
    for coord in ["X1", "X2", "Y1", "Y2"] {
      assert_true(contract.contains("constant \{constant}_\{coord} = 0;"))
    }
  }
  assert_eq(
    export_solidity_calldata(Proof::new(g1, g2, g1), []),
    (
      #|[["0", "0"], [["0", "0"], ["0", "0"]], ["0", "0"], []]
    ),
  )
}
