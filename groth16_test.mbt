///|
test "radix-2 fft and ifft roundtrip and coset qap division" {
  let omega = @moon-zk.Fr::root_of_unity(3) // n = 8
  let orig : Array[@moon-zk.Fr] = [
    @moon-zk.Fr::from_u64(3UL),
    @moon-zk.Fr::from_u64(1UL),
    @moon-zk.Fr::from_u64(4UL),
    @moon-zk.Fr::from_u64(1UL),
    @moon-zk.Fr::from_u64(5UL),
    @moon-zk.Fr::from_u64(9UL),
    @moon-zk.Fr::from_u64(2UL),
    @moon-zk.Fr::from_u64(6UL),
  ]
  let buf = orig.copy()
  @moon-zk.fft_in_place(buf, omega)
  @moon-zk.ifft_in_place(buf, omega)
  assert_eq(buf, orig)

  // Coset FFT/IFFT roundtrip
  let shift = @moon-zk.Fr::multiplicative_generator()
  @moon-zk.coset_fft_in_place(buf, omega, shift)
  @moon-zk.coset_ifft_in_place(buf, omega, shift)
  assert_eq(buf, orig)
}

///|
test "groth16 end-to-end setup, prove, verify, tamper rejection, and snarkjs json on all 5 circuits" {
  let circuits : Array[(@moon-zk.R1cs, Array[@moon-zk.Fr])] = [
    @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL)),
    @moon-zk.circuit_factor(
      @moon-zk.Fr::from_u64(17UL),
      @moon-zk.Fr::from_u64(23UL),
    ),
    @moon-zk.circuit_mimc7(
      @moon-zk.Fr::from_u64(12345UL),
      @moon-zk.Fr::from_u64(67890UL),
    ),
    @moon-zk.circuit_merkle_mimc(
      @moon-zk.Fr::from_u64(111UL),
      @moon-zk.Fr::from_u64(222UL),
      true,
      @moon-zk.Fr::from_u64(333UL),
      false,
    ),
    @moon-zk.circuit_range8(173, @moon-zk.Fr::from_u64(9999UL)),
  ]

  for idx = 0; idx < circuits.length(); idx = idx + 1 {
    let (r1cs, witness) = circuits[idx]
    assert_true(r1cs.is_satisfied(witness))
    let (pk, vk) = @moon-zk.groth16_setup(r1cs, seed=1000UL + idx.to_uint64())
    let proof = @moon-zk.groth16_prove(
      pk,
      r1cs,
      witness,
      blinding_seed=2000UL + idx.to_uint64(),
    )
    let pub_in = r1cs.public_inputs(witness)
    assert_true(@moon-zk.groth16_verify(vk, pub_in, proof))

    // Round-trip through snarkjs JSON format
    let vk_str = @moon-zk.vk_to_snarkjs_json(vk).stringify()
    let pub_str = @moon-zk.public_inputs_to_snarkjs_json(pub_in).stringify()
    let proof_str = @moon-zk.proof_to_snarkjs_json(proof).stringify()
    assert_true(@moon-zk.verify_snarkjs_json(vk_str, pub_str, proof_str))

    // Tampered public input must fail
    let bad_pub = pub_in.copy()
    bad_pub[0] = bad_pub[0] + @moon-zk.Fr::one()
    assert_true(!@moon-zk.groth16_verify(vk, bad_pub, proof))

    // Tampered proof pi_a must fail
    let bad_proof = @moon-zk.Proof::new(proof.a.neg(), proof.b, proof.c)
    assert_true(!@moon-zk.groth16_verify(vk, pub_in, bad_proof))

    // Verify native SVG rendering and report generation
    let r1cs_svg = @moon-zk.render_r1cs_svg(r1cs, witness=Some(witness))
    assert_true(r1cs_svg.contains("moon-zk-r1cs"))
    let pair_svg = @moon-zk.render_pairing_svg(
      r1cs.name,
      r1cs.constraints.length(),
      r1cs.num_wires,
      r1cs.num_public,
      true,
      proof,
    )
    assert_true(pair_svg.contains("moon-zk-pairing"))
    let summary = @moon-zk.build_run_summary(r1cs, witness, true)
    assert_true(@moon-zk.render_report_text(summary).contains("PASS"))
    assert_true(@moon-zk.render_report_markdown(summary).contains("PASS"))
  }
}
