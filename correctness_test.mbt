///|
test "Fp and Fr handle zero, the canonical upper bound and Int32 minimum" {
  let fp = @moon-zk.Fp::one().neg()
  let fr = @moon-zk.Fr::one().neg()
  assert_eq(fp + @moon-zk.Fp::one(), @moon-zk.Fp::zero())
  assert_eq(fr + @moon-zk.Fr::one(), @moon-zk.Fr::zero())
  assert_eq(fp.square(), @moon-zk.Fp::one())
  assert_eq(fr.square(), @moon-zk.Fr::one())
  assert_eq(@moon-zk.Fp::zero().sqrt(), Some(@moon-zk.Fp::zero()))
  assert_eq(@moon-zk.Fr::zero().inv(), None)
  assert_eq(
    @moon-zk.Fr::from_int(-2147483648),
    @moon-zk.Fr::from_u64(2147483648UL).neg(),
  )
  let p = @moon-zk.fp_modulus.to_be_bytes()
  let r = @moon-zk.fr_modulus.to_be_bytes()
  assert_true(
    (Ok(@moon-zk.Fp::from_be_bytes(p[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
  assert_true(
    (Ok(@moon-zk.Fr::from_be_bytes(r[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
}

///|
test "tower inversion and final exponentiation preserve zero semantics" {
  let z2 = @moon-zk.Fq2::zero()
  let z6 = @moon-zk.Fq6::zero()
  let z12 = @moon-zk.Fq12::zero()
  assert_eq(z2.inv(), None)
  assert_eq(z6.inv(), None)
  assert_eq(z12.inv(), None)
  assert_eq(z2.frobenius_map(-1), z2)
  assert_eq(z6.frobenius_map(-1), z6)
  assert_eq(z12.frobenius_map(-1), z12)
  assert_eq(@moon-zk.final_exponentiation(z12), z12)
}

///|
test "group and pairing identities agree across MSM, JSON and EIP encodings" {
  let g1_zero = @moon-zk.G1Affine::identity()
  let g2_zero = @moon-zk.G2Affine::identity()
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  assert_eq(
    @moon-zk.g1_from_snarkjs_json(@moon-zk.g1_to_snarkjs_json(g1_zero)),
    g1_zero,
  )
  assert_eq(
    @moon-zk.g2_from_snarkjs_json(@moon-zk.g2_to_snarkjs_json(g2_zero)),
    g2_zero,
  )
  assert_true(g2_zero.is_in_subgroup())
  assert_true(@moon-zk.g1_msm([], []).is_identity())
  assert_true(@moon-zk.g2_msm([], []).is_identity())
  assert_true(
    @moon-zk.g1_msm(Array::make(8, g1), Array::make(8, @moon-zk.Fr::zero())).is_identity(),
  )
  assert_true(
    @moon-zk.g2_msm(Array::make(8, g2), Array::make(8, @moon-zk.Fr::zero())).is_identity(),
  )
  let pairs = [(g1, g2_zero), (g1_zero, g2)]
  assert_true(@moon-zk.multi_pairing_check([]))
  assert_true(@moon-zk.eip197_ecpairing(@moon-zk.eip197_encode_pairs(pairs)[:]))
}

///|
test "snarkjs rejects twist points outside the G2 subgroup" {
  let raw =
    #|[["1","0"],["18278151005453108793778860132295291098363647455926340152056652516292830556603","5912654199736721486680175016176231956195085055698687135131307249486702594212"]]
  let point = @json.parse(raw)
  assert_true(
    (Ok(@moon-zk.g2_from_snarkjs_json(point)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
  )
}

///|
test "inverse FFT rejects invalid domains and coset shifts without changing the input" {
  let one = @moon-zk.Fr::one()
  let two = one + one
  let three = two + one
  let root = @moon-zk.Fr::root_of_unity(1)
  let odd = [one, two, three]
  assert_true(
    (Ok(@moon-zk.ifft_in_place(odd, root)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  assert_eq(odd, [one, two, three])
  let samples = [one, two]
  assert_true(
    (Ok(@moon-zk.ifft_in_place(samples, one)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  assert_true(
    (Ok(@moon-zk.coset_ifft_in_place(samples, root, @moon-zk.Fr::zero())) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  assert_eq(samples, [one, two])
  @moon-zk.fft_in_place(samples, root)
  assert_eq(samples, [three, one.neg()])
  @moon-zk.ifft_in_place(samples, root)
  assert_eq(samples, [one, two])
  @moon-zk.ifft_in_place([], one)
  @moon-zk.ifft_in_place([one], one)
}

///|
test "panic next power of two refuses unrepresentable Int32 results" {
  ignore(@moon-zk.next_power_of_two(1073741825))
}

///|
test "Poseidon separates sponge lengths and agrees with a zero-padded permutation" {
  let zero = @moon-zk.Fr::zero()
  let one = @moon-zk.Fr::one()
  assert_eq(
    @moon-zk.poseidon_permute([]),
    @moon-zk.poseidon_permute([zero, zero, zero]),
  )
  assert_eq(
    @moon-zk.poseidon2(zero, one),
    @moon-zk.poseidon_permute([zero, zero, one])[0],
  )
  assert_true(@moon-zk.poseidon_hash([]) != @moon-zk.poseidon_hash([zero]))
  assert_true(
    @moon-zk.poseidon_hash([one]) != @moon-zk.poseidon_hash([one, zero]),
  )
  assert_true(
    @moon-zk.poseidon_hash([one, zero]) !=
    @moon-zk.poseidon_hash([one, zero, zero]),
  )
}

///|
test "panic Poseidon permutation refuses an oversized state" {
  ignore(@moon-zk.poseidon_permute(Array::make(4, @moon-zk.Fr::zero())))
}

///|
test "one constraint and no public inputs yield an empty quotient and a verified proof" {
  let builder = @moon-zk.R1csBuilder::new("private_square")
  let x = builder.alloc_private("x", @moon-zk.Fr::from_u64(3UL))
  let wire = @moon-zk.LinearCombination::from_wire(x)
  builder.enforce(
    wire,
    wire,
    @moon-zk.LinearCombination::from_const(@moon-zk.Fr::from_u64(9UL)),
  )
  let (circuit, witness) = builder.build()
  assert_eq(@moon-zk.compute_qap_h(circuit, witness), [])
  let invalid = [@moon-zk.Fr::one(), @moon-zk.Fr::from_u64(4UL)]
  assert_true(
    (Ok(@moon-zk.compute_qap_h(circuit, invalid)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::UnsatisfiedConstraint(_)),
  )
  let (pk, vk) = @moon-zk.groth16_setup_deterministic_for_test(
    circuit,
    seed=21UL,
  )
  let proof = @moon-zk.groth16_prove_deterministic_for_test(
    pk,
    circuit,
    witness,
    blinding_seed=22UL,
  )
  assert_true(@moon-zk.groth16_verify(vk, [], proof))
  assert_true(
    (Ok(@moon-zk.groth16_verify(vk, [@moon-zk.Fr::zero()], proof)) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidProof(_)),
  )
}

///|
test "setup and witness checks reject a constraint with an out-of-range wire" {
  let builder = @moon-zk.R1csBuilder::new("invalid_wire")
  let bad = @moon-zk.LinearCombination::from_wire(-1)
  builder.enforce(bad, bad, bad)
  let (circuit, witness) = builder.build()
  assert_true(
    (Ok(circuit.check_witness(witness)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidR1cs(_)),
  )
  assert_true(
    (Ok(@moon-zk.groth16_setup_deterministic_for_test(circuit, seed=1UL)) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidR1cs(_)),
  )
}

///|
test "Groth16 batch handles empty, mismatched and single invalid items" {
  let (circuit, witness) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL))
  let (pk, vk) = @moon-zk.groth16_setup_deterministic_for_test(
    circuit,
    seed=31UL,
  )
  let proof = @moon-zk.groth16_prove_deterministic_for_test(
    pk,
    circuit,
    witness,
    blinding_seed=32UL,
  )
  let pub_inputs = circuit.public_inputs(witness)
  let invalid = [pub_inputs[0] + @moon-zk.Fr::one()]
  assert_true(@moon-zk.groth16_verify_batch(vk, [], []))
  assert_true(
    (Ok(@moon-zk.groth16_verify_batch(vk, [], [proof])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidProof(_)),
  )
  assert_true(!@moon-zk.groth16_verify_batch(vk, [invalid], [proof]))
  assert_true(
    !@moon-zk.groth16_verify_batch(vk, [pub_inputs, invalid], [proof, proof]),
  )
}

///|
test "snarkjs JSON rejects duplicate keys, protocol mismatches and noncanonical signals" {
  let duplicate =
    #|{"protocol":"groth16","pi_a":["1","2"],"pi_a":["1","2"]}
  assert_true(
    (Ok(@moon-zk.proof_from_snarkjs_str(duplicate)) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
  let (circuit, _) = @moon-zk.circuit_cubic(@moon-zk.Fr::one())
  let (_, vk) = @moon-zk.groth16_setup_deterministic_for_test(
    circuit,
    seed=15UL,
  )
  guard! @moon-zk.vk_to_snarkjs_json(vk) is Object(fields)
  fields.set("nPublic", Json::number(0.0))
  assert_true(
    (Ok(@moon-zk.vk_from_snarkjs_str(Json::object(fields).stringify())) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
  fields.set("nPublic", Json::number(1.0))
  fields.set("protocol", Json::string("plonk"))
  assert_true(
    (Ok(@moon-zk.vk_from_snarkjs_str(Json::object(fields).stringify())) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
  fields.set("protocol", Json::string("groth16"))
  fields.set(
    "vk_alpha_1",
    @moon-zk.g1_to_snarkjs_json(@moon-zk.G1Affine::identity()),
  )
  assert_true(
    (Ok(@moon-zk.vk_from_snarkjs_str(Json::object(fields).stringify())) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
  assert_true(
    (Ok(@moon-zk.public_inputs_from_snarkjs_str("[1]")) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidJson(_)),
  )
  let r = @moon-zk.fr_modulus.to_decimal()
  assert_true(
    (Ok(@moon-zk.public_inputs_from_snarkjs_str("[\"\{r}\"]")) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
}

///|
test "iden3 merges summed and cancelled coefficients and rejects duplicate encoded terms" {
  let builder = @moon-zk.R1csBuilder::new("repeated_terms")
  let one = @moon-zk.Fr::one()
  let x = builder.alloc_private("x", one)
  let y = builder.alloc_private("y", one)
  let a = @moon-zk.LinearCombination::from_wire(x).add_term(x, one)
  let rhs = @moon-zk.LinearCombination::from_const(one + one)
    .add_term(x, one)
    .add_term(x, one.neg())
  builder.enforce(a, @moon-zk.LinearCombination::from_wire(y), rhs)
  let (r1cs, witness) = builder.build()
  let decoded = @moon-zk.decode_iden3_r1cs(@moon-zk.encode_iden3_r1cs(r1cs)[:])
  assert_eq(decoded.constraints[0].a.terms, [(x, one + one)])
  assert_eq(decoded.constraints[0].c.terms, [(0, one + one)])
  decoded.check_witness(witness)

  let builder = @moon-zk.R1csBuilder::new("distinct_terms")
  let x = builder.alloc_private("x", one)
  let y = builder.alloc_private("y", one)
  let lc = @moon-zk.LinearCombination::from_wire(x).add_term(y, one)
  builder.enforce(lc, lc, lc)
  let (r1cs, _) = builder.build()
  let raw = @moon-zk.encode_iden3_r1cs(r1cs)
  // Give the second term of the first linear combination the first wire ID.
  let duplicate = replace_binary_bytes(raw, 12 + 12 + 64 + 12 + 4 + 36, b"\x01")
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(duplicate[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidR1cs(_)),
  )
  let wrong_label = replace_binary_bytes(raw, raw.length() - 24, b"\x01")
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(wrong_label[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidR1cs(_)),
  )
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(raw[:raw.length() - 1])) catch {
      e => Err(e)
    })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
}

///|
test "iden3 only ignores unknown sections and empty custom gate sections" {
  let (r1cs, witness) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL))
  let raw = @moon-zk.encode_iden3_r1cs(r1cs)
  let count_four = replace_binary_bytes(raw, 8, b"\x04")
  fn with_section(section : Bytes) -> Bytes {
    let buffer = Buffer()
    buffer.write_bytesview(count_four[:])
    buffer.write_bytesview(section[:])
    buffer.to_bytes()
  }
  let unknown = with_section(
    b"\x63\x00\x00\x00\x01\x00\x00\x00\x00\x00\x00\x00\xff",
  )
  @moon-zk.decode_iden3_r1cs(unknown[:]).check_witness(witness)
  let empty_gates = with_section(
    b"\x04\x00\x00\x00\x04\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00",
  )
  @moon-zk.decode_iden3_r1cs(empty_gates[:]).check_witness(witness)
  let nonempty = replace_binary_bytes(
    empty_gates,
    empty_gates.length() - 4,
    b"\x01",
  )
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(nonempty[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidR1cs(_)),
  )
  let prime = raw[28:60].to_owned()
  let noncanonical = replace_binary_bytes(raw, 12 + 12 + 64 + 12 + 4 + 4, prime)
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(noncanonical[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
}

///|
test "iden3 witness decoding requires the constant wire and canonical field elements" {
  let empty = @moon-zk.encode_iden3_wtns([])
  assert_true(
    (Ok(@moon-zk.decode_iden3_wtns(empty[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  let raw = @moon-zk.encode_iden3_wtns([@moon-zk.Fr::zero()])
  assert_true(
    (Ok(@moon-zk.decode_iden3_wtns(raw[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidInput(_)),
  )
  // The prime in the header is little-endian; use it as a noncanonical element.
  let bad = replace_binary_bytes(raw, 76, raw[28:60].to_owned())
  assert_true(
    (Ok(@moon-zk.decode_iden3_wtns(bad[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
}

///|
test "setup fixed generator queries match direct multiplication" {
  let one = @moon-zk.Fr::one()
  let builder = @moon-zk.R1csBuilder::new("fixed_generator")
  let coefficients = Array::makei(35, i => {
    let c = @moon-zk.Fr::from_int(if i % 2 == 0 { i } else { -i })
    let wire = builder.alloc_private("wire\{i}", one)
    (wire, c)
  })
  let mut sum = @moon-zk.Fr::zero()
  let mut lc = @moon-zk.LinearCombination::zero()
  for (wire, coeff) in coefficients {
    lc = lc.add_term(wire, coeff)
    sum = sum + coeff
  }
  builder.enforce(lc, lc, @moon-zk.LinearCombination::from_const(sum.square()))
  let (circuit, _) = builder.build()
  let (pk, _) = @moon-zk.groth16_setup_deterministic_for_test(
    circuit,
    seed=42UL,
  )
  // A single constraint gives L_0(tau) = 1, so the A and B queries contain
  // exactly each coefficient times the corresponding generator.
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  for (wire, coeff) in coefficients {
    assert_eq(pk.a_query[wire], g1.scalar_mul(coeff).to_affine())
    assert_eq(pk.b_g1_query[wire], g1.scalar_mul(coeff).to_affine())
    assert_eq(pk.b_g2_query[wire], g2.scalar_mul(coeff).to_affine())
  }
}
