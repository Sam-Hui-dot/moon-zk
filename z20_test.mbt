///|
test "reusing a checked key after a rejected witness keeps blinding and proof state local" {
  let (bytes, _) = zkey_test_fixture()
  let key = @moon-zk.zkey_from_bytes(bytes[:])
  let vk = @moon-zk.zkey_verification_key(key)
  let wires = [@moon-zk.Fr::one(), @moon-zk.Fr::from_int(2)]
  let mut previous = ""
  for i in 1..<=5 {
    let seed = Bytes::make(128, i.to_byte())
    let proof = @moon-zk.groth16_prove_zkey(key, wires, seed[:])
    let encoded = @moon-zk.proof_to_snarkjs_json(proof).stringify()
    assert_true(encoded != previous && @moon-zk.groth16_verify(vk, [], proof))
    previous = encoded
    let bad = @moon-zk.groth16_prove_zkey(
      key,
      [wires[0], @moon-zk.Fr::from_int(3)],
      Bytes::make(128, (i + 5).to_byte())[:],
    )
    assert_false(@moon-zk.groth16_verify(vk, [], bad))
    assert_eq(@moon-zk.zkey_to_bytes(key), bytes[:])
  }
}
