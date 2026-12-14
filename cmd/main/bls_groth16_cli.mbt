///|
async fn cmd_bls_groth16_verify(args : Array[String]) -> Int32 {
  guard args is [_, vk, inputs, proof] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let ok = @moon-zk.bls_verify_snarkjs_json(
    @fs.read_file(vk).text(),
    @fs.read_file(inputs).text(),
    @fs.read_file(proof).text(),
  )
  println(if ok { "VERIFIED" } else { "REJECTED" })
  if ok {
    0
  } else {
    1
  }
}

///|
// The local path creates fresh single-party keys. Only export public artifacts.
// Time the library calls independently of key import/setup, OS entropy and JSON.
async fn cmd_bls_groth16_prove(args : Array[String], from_zkey : Bool) -> Int32 {
  let (path, witness_path, dir, roundtrip) = match args {
    [_, path, "--witness", witness, "--out-dir", dir] =>
      (path, witness, dir, false)
    [_, path, "--witness", witness, "--out-dir", dir, "--check-roundtrip"] =>
      (path, witness, dir, true)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let raw = @fs.read_file(witness_path).binary()
  let witness = @moon-zk.bls_decode_iden3_wtns(raw[:])
  if roundtrip && @moon-zk.bls_encode_iden3_wtns(witness) != raw {
    raise @moon-zk.ZkError::InvalidInput("wtns round trip differs")
  }
  let data = @fs.read_file(path).binary()
  let entropy = os_entropy()
  let (vk, contributions, (proof, prove_ms)) = if from_zkey {
    let key = @moon-zk.bls_zkey_from_bytes(data[:])
    if roundtrip && @moon-zk.bls_zkey_to_bytes(key) != data[:] {
      raise @moon-zk.ZkError::InvalidZkey("lossy zkey round trip")
    }
    let result = timed_ms(() => {
      @moon-zk.bls_groth16_prove_zkey(key, witness, entropy[:])
    })
    (
      @moon-zk.bls_zkey_verification_key(key),
      @moon-zk.bls_zkey_info(key).num_contributions,
      result,
    )
  } else {
    let r1cs = @moon-zk.bls_decode_iden3_r1cs(data[:])
    if roundtrip && @moon-zk.bls_encode_iden3_r1cs(r1cs) != data {
      raise @moon-zk.ZkError::InvalidR1cs("r1cs round trip differs")
    }
    r1cs.check_witness(witness)
    let (pk, vk) = @moon-zk.bls_groth16_setup(r1cs, os_entropy()[:])
    let result = timed_ms(() => {
      @moon-zk.bls_groth16_prove(pk, r1cs, witness, entropy[:])
    })
    (vk, 0, result)
  }
  let inputs = witness[1:vk.ic.length()].to_owned()
  let (ok, verify_ms) = timed_ms(() => {
    @moon-zk.bls_groth16_verify(vk, inputs, proof)
  })
  guard ok else {
    raise @moon-zk.ZkError::InvalidProof("BLS Groth16 self-verification failed")
  }
  let vk_json = @moon-zk.bls_vk_to_snarkjs_json(vk)
  @fs.mkdir(dir, recursive=true)
  @fs.write_file(
    "\{dir}/verification_key.json",
    vk_json.stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    "\{dir}/proof.json",
    @moon-zk.bls_proof_to_snarkjs_json(proof).stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    "\{dir}/public.json",
    @moon-zk.bls_public_inputs_to_snarkjs_json(inputs).stringify(),
    create_mode=CreateNew,
  )
  let report : Json = {
    "prove_ms": Json::number(prove_ms),
    "verify_ms": Json::number(verify_ms),
    "contributions": Json::number(contributions.to_double()),
  }
  println(report.stringify())
  0
}
