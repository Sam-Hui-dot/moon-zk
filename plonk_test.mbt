///|
test "PLONK shares one SRS across different R1CS and binds public inputs and openings" {
  let setup = Bytes::from_array(FixedArray::make(2048, b'\x11'))
  let srs = @moon-zk.kzg_local_setup(133, setup[:])
  let entropy = Bytes::from_array(FixedArray::make(2048, b'\x24'))
  let (cubic, cw) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_int(3))
  let (factor, fw) = @moon-zk.circuit_factor(
    @moon-zk.Fr::from_int(17),
    @moon-zk.Fr::from_int(23),
  )
  let pk = @moon-zk.plonk_setup(srs, @moon-zk.plonk_compile(cubic))
  let other = @moon-zk.plonk_setup(srs, @moon-zk.plonk_compile(factor))
  let proof = @moon-zk.plonk_prove(srs, pk, cw, entropy[:])
  let proof2 = @moon-zk.plonk_prove(srs, other, fw, entropy[:])
  let public = cubic.public_inputs(cw)
  assert_true(@moon-zk.plonk_verify(pk.vk, public, proof))
  assert_true(@moon-zk.plonk_verify(other.vk, factor.public_inputs(fw), proof2))
  assert_false(@moon-zk.plonk_verify(other.vk, public, proof))
  assert_false(
    @moon-zk.plonk_verify(pk.vk, [public[0] + @moon-zk.Fr::one()], proof),
  )
  assert_false(
    @moon-zk.plonk_verify(pk.vk, public, {
      ..proof,
      eval_s1: proof.eval_s1 + @moon-zk.Fr::one(),
    }),
  )
  assert_false(
    @moon-zk.plonk_verify(pk.vk, public, { ..proof, wxiw: proof.wxiw.neg(), }),
  )
  let decoded_vk = @moon-zk.plonk_vk_from_snarkjs_str(
    @moon-zk.plonk_vk_to_snarkjs_json(pk.vk).stringify(),
  )
  let decoded_proof = @moon-zk.plonk_proof_from_snarkjs_str(
    @moon-zk.plonk_proof_to_snarkjs_json(proof).stringify(),
  )
  assert_eq(decoded_proof, proof)
  assert_true(@moon-zk.plonk_verify(decoded_vk, public, decoded_proof))
  let wrong = cw.copy()
  wrong[wrong.length() - 1] += @moon-zk.Fr::one()
  assert_true(
    (Some(@moon-zk.plonk_prove(srs, pk, wrong, entropy[:])) catch { _ => None })
    is None,
  )
}

///|
test "PLONK handles zero public inputs and rejects too small SRS" {
  let builder = @moon-zk.CircuitBuilder::new("constant")
  let x = builder.alloc_private("x", @moon-zk.Fr::from_int(10))
  builder.assert_const(x, @moon-zk.Fr::from_int(10), "x = 10")
  let (r1cs, witness) = builder.finalize()
  let circuit = @moon-zk.plonk_compile(r1cs)
  let setup = Bytes::from_array(FixedArray::make(2048, b'\x23'))
  let tiny = @moon-zk.kzg_local_setup(12, setup[:])
  assert_true(
    (Some(@moon-zk.plonk_setup(tiny, circuit)) catch { _ => None }) is None,
  )
  let srs = @moon-zk.kzg_local_setup(13, setup[:])
  let pk = @moon-zk.plonk_setup(srs, circuit)
  let proof = @moon-zk.plonk_prove(
    srs,
    pk,
    witness,
    Bytes::from_array(FixedArray::make(2048, b'\x24'))[:],
  )
  assert_true(@moon-zk.plonk_verify(pk.vk, [], proof))
  assert_false(@moon-zk.plonk_verify(pk.vk, [@moon-zk.Fr::zero()], proof))
}
