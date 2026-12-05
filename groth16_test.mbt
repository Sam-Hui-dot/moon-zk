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
    let (pk, vk) = @moon-zk.groth16_setup_deterministic_for_test(
      r1cs,
      seed=1000UL + idx.to_uint64(),
    )
    let proof = @moon-zk.groth16_prove_deterministic_for_test(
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

///|
test "Groth16 persists the proving key and uses independent proof entropy" {
  let (r1cs, witness) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL))
  // Fixed scalar candidates are test fixtures, not entropy sources.
  let setup_bytes = b"\x02".repeat(32) +
    b"\x03".repeat(32) +
    b"\x04".repeat(32) +
    b"\x05".repeat(32) +
    b"\x06".repeat(32)
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, setup_bytes[:])
  let key_json = @moon-zk.proving_key_to_json(pk)
  let restored = @moon-zk.proving_key_from_str(key_json.stringify())
  assert_eq(restored, pk)
  let blind1 = b"\xff".repeat(32) +
    b"\x00".repeat(32) +
    b"\x07".repeat(32) +
    b"\x08".repeat(32)
  let blind2 = b"\x09".repeat(32) + b"\x0a".repeat(32)
  let first = @moon-zk.groth16_prove(restored, r1cs, witness, blind1[:])
  let second = @moon-zk.groth16_prove(restored, r1cs, witness, blind2[:])
  assert_true(first != second)
  assert_true(@moon-zk.groth16_verify(vk, r1cs.public_inputs(witness), first))
  assert_true(@moon-zk.groth16_verify(vk, r1cs.public_inputs(witness), second))
  assert_true(
    (Ok(@moon-zk.groth16_setup(r1cs, b""[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  assert_true(
    (Ok(@moon-zk.groth16_prove(restored, r1cs, witness, blind1[:96])) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  guard key_json is Object(fields) else { fail("expected proving key object") }
  fields.set("a_query", Json::array([]))
  assert_true(
    (Ok(@moon-zk.proving_key_from_str(key_json.stringify())) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
}
