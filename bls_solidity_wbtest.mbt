///|
fn bls_circuit_multi_public() -> (BlsR1cs, Array[BlsFr]) raise ZkError {
  let b = BlsR1csBuilder::new("multi_pub")
  let x = BlsFr::from_int(5)
  let y = BlsFr::from_int(7)
  let prod = x * y
  let sum = x + y
  let sq = x * x
  let p0 = b.alloc_public("prod", prod)
  let p1 = b.alloc_public("sum", sum)
  let p2 = b.alloc_public("sq", sq)
  let wx = b.alloc_private("x", x)
  let wy = b.alloc_private("y", y)
  b.enforce(
    BlsLinearCombination::from_wire(wx),
    BlsLinearCombination::from_wire(wy),
    BlsLinearCombination::from_wire(p0),
    label="mul",
  )
  b.enforce(
    BlsLinearCombination::from_wire(wx).add_term(wy, BlsFr::one()),
    BlsLinearCombination::from_const(BlsFr::one()),
    BlsLinearCombination::from_wire(p1),
    label="add",
  )
  b.enforce(
    BlsLinearCombination::from_wire(wx),
    BlsLinearCombination::from_wire(wx),
    BlsLinearCombination::from_wire(p2),
    label="sq",
  )
  b.build()
}

///|
fn assert_eip2537_word(raw : Json, zero_top_16 : Bool) -> Unit raise Error {
  guard raw is String(s) else { fail("expected hex string") }
  assert_eq(s.length(), 66)
  assert_true(s.has_prefix("0x"))
  if zero_top_16 {
    assert_true(s.has_prefix("0x00000000000000000000000000000000"))
  }
}

///|
test "bls solidity infinity encoding and invalid vk rejection" {
  let g1_zero = bls_solidity_g1_words(BlsG1::identity())
  assert_eq(g1_zero.length(), 4)
  for word in g1_zero {
    assert_eq(
      word, "0x0000000000000000000000000000000000000000000000000000000000000000",
    )
  }
  let g2_zero = bls_solidity_g2_words(BlsG2::identity())
  assert_eq(g2_zero.length(), 8)
  for word in g2_zero {
    assert_eq(
      word, "0x0000000000000000000000000000000000000000000000000000000000000000",
    )
  }
  let bad_vk : BlsVerifyingKey = {
    alpha_g1: BlsG1::identity(),
    beta_g2: BlsG2::generator(),
    gamma_g2: BlsG2::generator(),
    delta_g2: BlsG2::generator(),
    ic: [BlsG1::generator()],
  }
  assert_eq(bls_groth16_export_solidity_verifier(bad_vk), "")
  let empty_ic_vk : BlsVerifyingKey = {
    alpha_g1: BlsG1::generator(),
    beta_g2: BlsG2::generator(),
    gamma_g2: BlsG2::generator(),
    delta_g2: BlsG2::generator(),
    ic: [],
  }
  assert_eq(bls_groth16_export_solidity_verifier(empty_ic_vk), "")
  let bad_plonk_vk : BlsPlonkVerificationKey = {
    power: 2,
    num_public: 0,
    k1: BlsFr::one(),
    k2: BlsFr::one(),
    tau_g2: BlsG2::identity(),
    fixed_commitments: [],
  }
  assert_eq(bls_plonk_export_solidity_verifier(bad_plonk_vk), "")
}

///|
test "bls groth16 solidity export zero, single, and multi public inputs" {
  // Zero public inputs
  let (r0, w0) = bls_circuit_private_product(
    BlsFr::from_int(7),
    BlsFr::from_int(13),
  )
  let (pk0, vk0) = bls_groth16_setup_deterministic_for_test(r0, seed=101UL)
  let p0 = bls_groth16_prove_deterministic_for_test(
    pk0,
    r0,
    w0,
    blinding_seed=102UL,
  )
  let sol0 = bls_groth16_export_solidity_verifier(
    vk0,
    contract_name="ZeroPubBlsGroth16",
  )
  assert_true(sol0.contains("contract ZeroPubBlsGroth16"))
  assert_true(sol0.contains("uint256[] calldata _pubSignals"))
  assert_true(sol0.contains("if (_pubSignals.length != 0) return false;"))
  assert_true(sol0.contains("staticcall(gas(), 0x0f, p, 1536, p, 32)"))
  assert_true(!sol0.contains("staticcall(gas(), 0x0c"))
  assert_true(!sol0.contains("staticcall(gas(), 0x0b"))
  let cd0 = parse_json_str(bls_groth16_export_solidity_calldata(p0, []))
  guard cd0 is Array([Array(pa0), Array(pb0), Array(pc0), Array(pub0)]) else {
    fail("unexpected calldata0 shape")
  }
  assert_eq(pa0.length(), 4)
  assert_eq(pb0.length(), 8)
  assert_eq(pc0.length(), 4)
  assert_eq(pub0.length(), 0)
  for i in 0..<4 {
    assert_eip2537_word(pa0[i], i % 2 == 0)
    assert_eip2537_word(pc0[i], i % 2 == 0)
  }
  for i in 0..<8 {
    assert_eip2537_word(pb0[i], i % 2 == 0)
  }
  // Verify G2 calldata matches BlsG2::to_eip2537_bytes ([c0, c1] order)
  let b_eip = p0.b.to_eip2537_bytes()
  for i in 0..<8 {
    assert_eq(
      pb0[i],
      Json::string("0x" + bls_encode_hex(b_eip[i * 32:(i + 1) * 32])),
    )
  }

  // Multi public inputs (3 signals) + IC infinity slot test
  let (r3, w3) = bls_circuit_multi_public()
  let (pk3, vk3) = bls_groth16_setup_deterministic_for_test(r3, seed=201UL)
  let p3 = bls_groth16_prove_deterministic_for_test(
    pk3,
    r3,
    w3,
    blinding_seed=202UL,
  )
  let pub3 = r3.public_inputs(w3)
  assert_true(bls_groth16_verify(vk3, pub3, p3))
  let sol3 = bls_groth16_export_solidity_verifier(vk3)
  assert_true(sol3.contains("contract BlsGroth16Verifier"))
  assert_true(sol3.contains("uint256[3] calldata _pubSignals"))
  assert_true(sol3.contains("staticcall(gas(), 0x0c, msm, 480"))
  assert_true(sol3.contains("staticcall(gas(), 0x0b, m, 256, m, 128)"))
  assert_true(sol3.contains("staticcall(gas(), 0x0f, p, 1536, p, 32)"))
  assert_true(sol3.contains("eq(returndatasize(), 128)"))
  assert_true(sol3.contains("eq(returndatasize(), 32)"))
  let cd3 = parse_json_str(bls_groth16_export_solidity_calldata(p3, pub3))
  guard cd3 is Array([_, _, _, Array(sigs3)]) else {
    fail("unexpected calldata3 shape")
  }
  assert_eq(sigs3, [Json::string("35"), Json::string("12"), Json::string("25")])

  // Verify VK containing an identity IC point still exports cleanly
  let ic_with_inf = vk3.ic.copy()
  ic_with_inf[1] = BlsG1::identity()
  let vk_inf : BlsVerifyingKey = { ..vk3, ic: ic_with_inf, }
  let sol_inf = bls_groth16_export_solidity_verifier(vk_inf)
  assert_true(
    sol_inf.contains(
      "uint256 constant IC1_X_HI = 0x0000000000000000000000000000000000000000000000000000000000000000;",
    ),
  )
}

///|
test "bls plonk solidity export zero, single, and multi public inputs" {
  let entropy = Bytes::makei(2048, i => ((i * 73 + 19) & 0xff).to_byte())
  let srs = bls_kzg_local_setup(24, entropy[:])
  let cases = [
    bls_circuit_private_product(BlsFr::from_int(7), BlsFr::from_int(13)),
    bls_circuit_cubic(BlsFr::from_int(3)),
    bls_circuit_multi_public(),
  ]
  let expected_pubs = [0, 1, 3]
  for idx, pair in cases {
    let (r1cs, witness) = pair
    let circuit = bls_plonk_compile(r1cs)
    let pk = bls_plonk_preprocess(srs, circuit)
    let proof_entropy = Bytes::makei(2048, i => {
      ((i * 41 + idx * 17 + 7) & 0xff).to_byte()
    })
    let proof = bls_plonk_prove(srs, pk, witness, proof_entropy[:])
    let pub_in = r1cs.public_inputs(witness)
    assert_eq(pub_in.length(), expected_pubs[idx])
    assert_true(bls_plonk_verify(pk.vk, pub_in, proof))
    let sol = bls_plonk_export_solidity_verifier(
      pk.vk,
      contract_name="BlsPlonkCase\{idx}",
    )
    assert_true(sol.contains("contract BlsPlonkCase\{idx}"))
    assert_true(
      sol.contains("uint256 constant N_PUBLIC = \{expected_pubs[idx]};"),
    )
    assert_true(sol.contains("staticcall(gas(), 0x0c, msm, 2880, out, 128)"))
    assert_true(
      sol.contains("staticcall(gas(), 0x0c, mulIn, 160, scaled, 128)"),
    )
    assert_true(sol.contains("staticcall(gas(), 0x0b, addIn, 256, out, 128)"))
    assert_true(sol.contains("staticcall(gas(), 0x0f, input, 768, output, 32)"))
    let cd = parse_json_str(bls_plonk_export_solidity_calldata(proof, pub_in))
    guard cd is Array([Array(words), Array(sigs)]) else {
      fail("unexpected plonk calldata shape")
    }
    assert_eq(words.length(), 42)
    assert_eq(sigs.length(), expected_pubs[idx])
    for i in 0..<36 {
      assert_eip2537_word(words[i], i % 2 == 0)
    }
    for i in 36..<42 {
      guard words[i] is String(dec) else { fail("expected decimal eval") }
      assert_true(!dec.has_prefix("0x"))
    }
  }
}

///|
test "bls groth16 calldata round-trips directly through MoonBit EIP-2537 precompiles" {
  let (r3, w3) = bls_circuit_multi_public()
  let (pk3, vk3) = bls_groth16_setup_deterministic_for_test(r3, seed=301UL)
  let p3 = bls_groth16_prove_deterministic_for_test(
    pk3,
    r3,
    w3,
    blinding_seed=302UL,
  )
  let pub3 = r3.public_inputs(w3)
  let parsed = parse_json_str(bls_groth16_export_solidity_calldata(p3, pub3))
  guard parsed is Array([Array(pa), Array(pb), Array(pc), Array(sigs)]) else {
    fail("unexpected calldata JSON")
  }
  fn join_words(arr : Array[Json]) -> Bytes raise Error {
    let buf = Buffer()
    for item in arr {
      guard item is String(h) else { fail("expected hex string") }
      buf.write_bytesview(bls_decode_hex(h)[:])
    }
    buf.to_bytes()
  }
  let a_bytes = join_words(pa)
  let b_bytes = join_words(pb)
  let c_bytes = join_words(pc)
  assert_eq(a_bytes.length(), 128)
  assert_eq(b_bytes.length(), 256)
  assert_eq(c_bytes.length(), 128)
  // Compute vk_x via 0x0c G1MSM + 0x0b G1ADD
  let msm_in = Buffer()
  for i in 0..<sigs.length() {
    msm_in.write_bytesview(vk3.ic[i + 1].to_eip2537_bytes()[:])
    guard sigs[i] is String(dec) else { fail("expected scalar string") }
    let scalar = BlsFr::from_u256(U256::from_decimal(dec))
    msm_in.write_bytesview(scalar.to_be_bytes()[:])
  }
  let msm_out = eip2537_precompile(0x0c, msm_in.to_bytes()[:])
  let add_in = Buffer()
  add_in.write_bytesview(vk3.ic[0].to_eip2537_bytes()[:])
  add_in.write_bytesview(msm_out[:])
  let vkx_bytes = eip2537_precompile(0x0b, add_in.to_bytes()[:])
  // Negate A using BlsG1::from_eip2537_bytes -> neg -> to_eip2537_bytes
  let neg_a_bytes = BlsG1::from_eip2537_bytes(a_bytes[:])
    .neg()
    .to_eip2537_bytes()
  let pair_in = Buffer()
  pair_in.write_bytesview(neg_a_bytes[:])
  pair_in.write_bytesview(b_bytes[:])
  pair_in.write_bytesview(vk3.alpha_g1.to_eip2537_bytes()[:])
  pair_in.write_bytesview(vk3.beta_g2.to_eip2537_bytes()[:])
  pair_in.write_bytesview(vkx_bytes[:])
  pair_in.write_bytesview(vk3.gamma_g2.to_eip2537_bytes()[:])
  pair_in.write_bytesview(c_bytes[:])
  pair_in.write_bytesview(vk3.delta_g2.to_eip2537_bytes()[:])
  let pair_out = eip2537_precompile(0x0f, pair_in.to_bytes()[:])
  assert_eq(pair_out.length(), 32)
  assert_eq(pair_out[31], b'\x01')
  // Swap A instead of -A must return 0
  let bad_pair = Buffer()
  bad_pair.write_bytesview(a_bytes[:])
  bad_pair.write_bytesview(pair_in.to_bytes()[128:])
  let bad_out = eip2537_precompile(0x0f, bad_pair.to_bytes()[:])
  assert_eq(bad_out[31], b'\x00')
}
