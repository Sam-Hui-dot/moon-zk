///|
test "v0.2.0 CircuitBuilder gadgets (is_zero, is_equal, mux, num2bits, less_than) + Groth16" {
  let cb = @moon-zk.CircuitBuilder::new("builder_gadgets")
  let a = cb.alloc_private("a", @moon-zk.Fr::from_u64(13UL))
  let b = cb.alloc_private("b", @moon-zk.Fr::from_u64(25UL))
  let lt_pub = cb.alloc_public("lt_out", @moon-zk.Fr::one())
  let eq_pub = cb.alloc_public("eq_out", @moon-zk.Fr::zero())
  let mux_pub = cb.alloc_public("mux_out", @moon-zk.Fr::from_u64(25UL))

  let lt = cb.less_than(a, b, 8, "lt8")
  let eq = cb.is_equal(a, b, "eq_ab")
  let chosen = cb.mux(lt, a, b, "max_ab")
  cb.assert_eq(lt, lt_pub, "check_lt")
  cb.assert_eq(eq, eq_pub, "check_eq")
  cb.assert_eq(chosen, mux_pub, "check_mux")

  let (r1cs, witness) = cb.finalize()
  assert_true(r1cs.is_satisfied(witness))
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, seed=0x20260201UL)
  let proof = @moon-zk.groth16_prove(pk, r1cs, witness)
  assert_true(@moon-zk.groth16_verify(vk, r1cs.public_inputs(witness), proof))
}

///|
test "v0.2.0 BN254 Poseidon Merkle (~490 constraints) Groth16 + iden3 r1cs/wtns roundtrip" {
  let leaf = @moon-zk.Fr::from_u64(1234567UL)
  let sibs = [@moon-zk.Fr::from_u64(11UL), @moon-zk.Fr::from_u64(22UL)]
  let dirs = [true, false]
  let (r1cs, witness) = @moon-zk.circuit_merkle_poseidon(leaf, sibs, dirs)
  assert_true(r1cs.constraints.length() > 480)
  assert_true(r1cs.is_satisfied(witness))

  // Binary iden3 .r1cs and .wtns lossless round-trip
  let r1cs_bytes = @moon-zk.encode_iden3_r1cs(r1cs)
  let wtns_bytes = @moon-zk.encode_iden3_wtns(witness)
  let r1cs2 = @moon-zk.decode_iden3_r1cs(r1cs_bytes[:])
  let witness2 = @moon-zk.decode_iden3_wtns(wtns_bytes[:])
  assert_eq(r1cs2.num_wires, r1cs.num_wires)
  assert_eq(r1cs2.num_public, r1cs.num_public)
  assert_eq(r1cs2.constraints.length(), r1cs.constraints.length())
  assert_true(r1cs2.is_satisfied(witness2))

  // End-to-end Groth16 on the decoded iden3 circuit & witness
  let (pk, vk) = @moon-zk.groth16_setup(r1cs2, seed=0x20260202UL)
  let proof = @moon-zk.groth16_prove(pk, r1cs2, witness2)
  assert_true(@moon-zk.groth16_verify(vk, r1cs2.public_inputs(witness2), proof))
}

///|
test "v0.2.0 Batch Groth16 verify (valid + tampered rejection) and Solidity exporter" {
  let (r1cs, w1) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL))
  let (_, w2) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(5UL))
  let (_, w3) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(7UL))
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, seed=0x20260203UL)
  let p1 = @moon-zk.groth16_prove(pk, r1cs, w1, blinding_seed=11UL)
  let p2 = @moon-zk.groth16_prove(pk, r1cs, w2, blinding_seed=22UL)
  let p3 = @moon-zk.groth16_prove(pk, r1cs, w3, blinding_seed=33UL)
  let pubs1 = r1cs.public_inputs(w1)
  let pubs2 = r1cs.public_inputs(w2)
  let pubs3 = r1cs.public_inputs(w3)

  assert_true(
    @moon-zk.groth16_verify_batch(vk, [pubs1, pubs2, pubs3], [p1, p2, p3]),
  )
  // Tamper one public input in the batch -> must reject!
  let bad_pubs2 = [@moon-zk.Fr::from_u64(9999UL)]
  assert_false(
    @moon-zk.groth16_verify_batch(vk, [pubs1, bad_pubs2, pubs3], [p1, p2, p3]),
  )

  // Solidity Groth16Verifier.sol & calldata export
  let sol = @moon-zk.export_solidity_verifier(vk)
  assert_true(sol.contains("contract Groth16Verifier"))
  assert_true(sol.contains("staticcall(gas(), 8"))
  let cd = @moon-zk.export_solidity_calldata(p1, pubs1)
  assert_true(cd.contains("\"35\""))
}

///|
test "v0.2.1 assert_range, assert_less_than, and circuit_poseidon_commit end-to-end" {
  // 1. Valid range + less_than check
  let cb = @moon-zk.CircuitBuilder::new("range_lt")
  let pub_bound = cb.alloc_public("bound", @moon-zk.Fr::from_u64(100UL))
  let priv_val = cb.alloc_private("val", @moon-zk.Fr::from_u64(42UL))
  cb.assert_range(priv_val, 8, "val_u8")
  cb.assert_less_than(priv_val, pub_bound, 8, "val_lt_bound")
  let (r1cs_ok, w_ok) = cb.finalize()
  r1cs_ok.check_witness(w_ok)

  // 2. Out-of-range value (300 >= 2^8) must fail witness check
  let cb_bad = @moon-zk.CircuitBuilder::new("range_bad")
  let priv_bad = cb_bad.alloc_private("val", @moon-zk.Fr::from_u64(300UL))
  cb_bad.assert_range(priv_bad, 8, "val_u8")
  let bad_failed = try {
    ignore(cb_bad.finalize())
    false
  } catch {
    _ => true
  }
  assert_true(bad_failed)

  // 3. Semaphore-style Poseidon commitment + nullifier + 16-bit range proof
  let (r1cs, w) = @moon-zk.circuit_poseidon_commit(
    @moon-zk.Fr::from_u64(987654321UL),
    @moon-zk.Fr::from_u64(123456789UL),
    2500,
    max_bits=16,
  )
  assert_eq(r1cs.num_public, 2)
  assert_true(r1cs.constraints.length() > 450)
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, seed=0xC0FFEE1234UL)
  let proof = @moon-zk.groth16_prove(pk, r1cs, w, blinding_seed=0xBEEF5678UL)
  let pubs = r1cs.public_inputs(w)
  assert_true(@moon-zk.groth16_verify(vk, pubs, proof))
  // Tampered nullifier_hash must fail verification
  let forged = [pubs[0], pubs[1].add(@moon-zk.Fr::one())]
  assert_false(@moon-zk.groth16_verify(vk, forged, proof))
}
