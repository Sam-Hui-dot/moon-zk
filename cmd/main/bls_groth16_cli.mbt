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
  guard args.length() >= 2 else { raise @moon-zk.ZkError::InvalidInput(usage) }
  let path = args[1]
  let mut witness_path = None
  let mut out_dir = None
  let mut roundtrip = false
  let mut solidity = false
  let mut i = 2
  while i < args.length() {
    match args[i] {
      "--witness" => {
        witness_path = Some(next_flag(args, i, "--witness"))
        i += 2
      }
      "--out-dir" => {
        out_dir = Some(next_flag(args, i, "--out-dir"))
        i += 2
      }
      "--check-roundtrip" => {
        roundtrip = true
        i += 1
      }
      "--solidity" => {
        solidity = true
        i += 1
      }
      _ => raise @moon-zk.ZkError::InvalidInput(usage)
    }
  }
  guard out_dir is Some(dir) else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let entropy = os_entropy()
  let (vk, witness, contributions, (proof, prove_ms)) = if from_zkey {
    guard witness_path is Some(w_path) else {
      raise @moon-zk.ZkError::InvalidInput(usage)
    }
    let raw = @fs.read_file(w_path).binary()
    let witness = @moon-zk.bls_decode_iden3_wtns(raw[:])
    if roundtrip && @moon-zk.bls_encode_iden3_wtns(witness) != raw {
      raise @moon-zk.ZkError::InvalidInput("wtns round trip differs")
    }
    let data = @fs.read_file(path).binary()
    let key = @moon-zk.bls_zkey_from_bytes(data[:])
    if roundtrip && @moon-zk.bls_zkey_to_bytes(key) != data[:] {
      raise @moon-zk.ZkError::InvalidZkey("lossy zkey round trip")
    }
    let result = timed_ms(() => {
      @moon-zk.bls_groth16_prove_zkey(key, witness, entropy[:])
    })
    (
      @moon-zk.bls_zkey_verification_key(key),
      witness,
      @moon-zk.bls_zkey_info(key).num_contributions,
      result,
    )
  } else {
    let seven = @moon-zk.BlsFr::from_int(7)
    let thirteen = @moon-zk.BlsFr::from_int(13)
    let (r1cs, witness) = match path {
      "cubic" | "factor" | "range8" | "private_product" => {
        guard witness_path is None && !roundtrip else {
          raise @moon-zk.ZkError::InvalidInput(usage)
        }
        match path {
          "cubic" => @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3))
          "factor" => @moon-zk.bls_circuit_factor(seven, thirteen)
          "range8" => @moon-zk.bls_circuit_range8(173)
          _ => @moon-zk.bls_circuit_private_product(seven, thirteen)
        }
      }
      _ => {
        guard witness_path is Some(w_path) else {
          raise @moon-zk.ZkError::InvalidInput(usage)
        }
        let raw = @fs.read_file(w_path).binary()
        let witness = @moon-zk.bls_decode_iden3_wtns(raw[:])
        if roundtrip && @moon-zk.bls_encode_iden3_wtns(witness) != raw {
          raise @moon-zk.ZkError::InvalidInput("wtns round trip differs")
        }
        let data = @fs.read_file(path).binary()
        let r1cs = @moon-zk.bls_decode_iden3_r1cs(data[:])
        if roundtrip && @moon-zk.bls_encode_iden3_r1cs(r1cs) != data {
          raise @moon-zk.ZkError::InvalidR1cs("r1cs round trip differs")
        }
        (r1cs, witness)
      }
    }
    r1cs.check_witness(witness)
    let (pk, vk) = @moon-zk.bls_groth16_setup(r1cs, os_entropy()[:])
    let result = timed_ms(() => {
      @moon-zk.bls_groth16_prove(pk, r1cs, witness, entropy[:])
    })
    (vk, witness, 0, result)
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
  if solidity {
    @fs.write_file(
      "\{dir}/BlsGroth16Verifier.sol",
      @moon-zk.bls_groth16_export_solidity_verifier(vk),
      create_mode=CreateNew,
    )
    @fs.write_file(
      "\{dir}/calldata.txt",
      @moon-zk.bls_groth16_export_solidity_calldata(proof, inputs),
      create_mode=CreateNew,
    )
  }
  let report : Json = {
    "prove_ms": Json::number(prove_ms),
    "verify_ms": Json::number(verify_ms),
    "contributions": Json::number(contributions.to_double()),
  }
  println(report.stringify())
  0
}
