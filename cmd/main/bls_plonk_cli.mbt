///|
async fn cmd_bls_plonk_verify(args : Array[String]) -> Int32 {
  guard args is [_, vk, inputs, proof] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let ok = @moon-zk.bls_plonk_verify(
    @moon-zk.bls_plonk_vk_from_snarkjs_str(@fs.read_file(vk).text()),
    @moon-zk.bls_public_inputs_from_snarkjs_str(@fs.read_file(inputs).text()),
    @moon-zk.bls_plonk_proof_from_snarkjs_str(@fs.read_file(proof).text()),
  )
  println(if ok { "VERIFIED" } else { "REJECTED" })
  if ok {
    0
  } else {
    1
  }
}

///|
async fn cmd_bls_plonk(args : Array[String], prove : Bool) -> Int32 {
  let solidity = args is [_, .., "--solidity"]
  let args = if solidity { args[:args.length() - 1].to_owned() } else { args }
  let (source, path, wtns, dir) = match args {
    [_, source, "--srs", path, "--out-dir", dir] if !path.has_prefix("--") &&
      !dir.has_prefix("--") => (source, path, None, dir)
    [_, source, "--srs", path, "--witness", w, "--out-dir", dir] if prove &&
      !path.has_prefix("--") &&
      !w.has_prefix("--") &&
      !dir.has_prefix("--") => (source, path, Some(w), dir)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let seven = @moon-zk.BlsFr::from_int(7)
  let thirteen = @moon-zk.BlsFr::from_int(13)
  let (r1cs, example) = match source {
    "cubic" => @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3))
    "factor" => @moon-zk.bls_circuit_factor(seven, thirteen)
    "range8" => @moon-zk.bls_circuit_range8(173)
    "private_product" => @moon-zk.bls_circuit_private_product(seven, thirteen)
    _ => (@moon-zk.bls_decode_iden3_r1cs(@fs.read_file(source).binary()[:]), [])
  }
  let witness = match wtns {
    Some(file) =>
      @moon-zk.bls_decode_iden3_wtns(@fs.read_file(file).binary()[:])
    None if prove && example.is_empty() =>
      raise @moon-zk.ZkError::InvalidInput("missing --witness")
    None => example
  }
  let (circuit, compile_ms) = timed_ms(() => @moon-zk.bls_plonk_compile(r1cs))
  let degree = circuit.domain_size() + 5
  let file = @fs.read_file(path)
  let bytes = file.binary()
  let srs = if bytes.length() >= 4 && bytes[:4] == b"ptau"[:] {
    @moon-zk.bls_kzg_srs_from_ptau(bytes[:], degree)
  } else {
    @moon-zk.bls_kzg_srs_from_setup(parse_bls_setup(file.text()), degree)
  }
  let (pk, fixed_ms) = timed_ms(() => {
    @moon-zk.bls_plonk_preprocess(srs, circuit)
  })
  let report = {
    "gates": Json::number(circuit.gate_count().to_double()),
    "domain": Json::number(circuit.domain_size().to_double()),
    "preprocess_ms": Json::number(compile_ms + fixed_ms),
  }
  let files = {
    "verification_key": @moon-zk.bls_plonk_vk_to_snarkjs_json(pk.vk),
  }
  let mut calldata = None
  if prove {
    let entropy = os_entropy()
    let (proof, prove_ms) = timed_ms(() => {
      @moon-zk.bls_plonk_prove(srs, pk, witness, entropy[:])
    })
    let inputs = r1cs.public_inputs(witness)
    let (ok, verify_ms) = timed_ms(() => {
      @moon-zk.bls_plonk_verify(pk.vk, inputs, proof)
    })
    guard ok else {
      raise @moon-zk.ZkError::InvalidProof("BLS PLONK self-verification failed")
    }
    report.set("prove_ms", Json::number(prove_ms))
    report.set("verify_ms", Json::number(verify_ms))
    files.set("proof", @moon-zk.bls_plonk_proof_to_snarkjs_json(proof))
    files.set("public", @moon-zk.bls_public_inputs_to_snarkjs_json(inputs))
    if solidity {
      calldata = Some(
        @moon-zk.bls_plonk_export_solidity_calldata(proof, inputs),
      )
    }
  }
  @fs.mkdir(dir, recursive=true)
  if solidity {
    @fs.write_file(
      "\{dir}/BlsPlonkVerifier.sol",
      @moon-zk.bls_plonk_export_solidity_verifier(pk.vk),
      create_mode=CreateNew,
    )
    if calldata is Some(raw) {
      @fs.write_file("\{dir}/calldata.txt", raw, create_mode=CreateNew)
    }
  }
  for name, doc in files {
    @fs.write_file(
      "\{dir}/\{name}.json",
      doc.stringify(),
      create_mode=CreateNew,
    )
  }
  println(Json::object(report).stringify())
  0
}
