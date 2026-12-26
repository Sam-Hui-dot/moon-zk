///|
async fn cmd_plonk_zkey(args : Array[String], bls : Bool) -> Int32 {
  let solidity = args
    is ["plonk-prove-zkey" | "bls-plonk-prove-zkey", .., "--solidity"]
  let args = if solidity { args[:args.length() - 1].to_owned() } else { args }
  let mut contract = None
  let (path, witness, output, roundtrip) = match args {
    ["plonk-inspect-zkey" | "bls-plonk-inspect-zkey", path]
    | [
      "plonk-inspect-zkey"
      | "bls-plonk-inspect-zkey",
      path,
      "--format",
      "json",
    ] => (path, None, None, false)
    ["plonk-export-vk" | "bls-plonk-export-vk", path, "--out", out] if !out.has_prefix(
        "--",
      ) => (path, None, Some(out), false)
    [
      "plonk-prove-zkey"
      | "bls-plonk-prove-zkey",
      path,
      "--witness",
      w,
      "--out-dir",
      dir,
      .. rest,
    ] if !w.has_prefix("--") &&
      !dir.has_prefix("--") &&
      (rest is [] || rest is ["--check-roundtrip"]) =>
      (path, Some(@fs.read_file(w).binary()), Some(dir), rest.length() == 1)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let data = @fs.read_file(path).binary()
  let entropy = if witness is Some(_) { os_entropy() } else { b"" }
  let report : Map[String, Json] = Map([])
  let files : Map[String, Json] = Map([])
  let (info, vk_json, decode_ms) = if bls {
    let (key, elapsed) = timed_ms(() => {
      @moon-zk.bls_plonk_zkey_from_bytes(data[:])
    })
    if roundtrip && @moon-zk.bls_plonk_zkey_to_bytes(key) != data[:] {
      raise @moon-zk.ZkError::InvalidZkey("lossy PLONK zkey round trip")
    }
    let vk = @moon-zk.bls_plonk_zkey_verification_key(key)
    if witness is Some(bytes) {
      let wires = @moon-zk.bls_decode_iden3_wtns(bytes[:])
      if roundtrip && @moon-zk.bls_encode_iden3_wtns(wires) != bytes {
        raise @moon-zk.ZkError::InvalidInput("lossy wtns round trip")
      }
      let (proof, prove_ms) = timed_ms(() => {
        @moon-zk.bls_plonk_prove_zkey(key, wires, entropy[:])
      })
      let inputs = wires[1:1 + vk.num_public].to_owned()
      let (ok, verify_ms) = timed_ms(() => {
        @moon-zk.bls_plonk_verify(vk, inputs, proof)
      })
      guard ok else {
        raise @moon-zk.ZkError::InvalidProof("PLONK self-verification failed")
      }
      if solidity {
        contract = Some(
          (
            "BlsPlonkVerifier.sol",
            @moon-zk.bls_plonk_export_solidity_verifier(vk),
            @moon-zk.bls_plonk_export_solidity_calldata(proof, inputs),
          ),
        )
      }
      files.set("proof", @moon-zk.bls_plonk_proof_to_snarkjs_json(proof))
      files.set("public", @moon-zk.bls_public_inputs_to_snarkjs_json(inputs))
      report.set("prove_ms", Json::number(prove_ms))
      report.set("verify_ms", Json::number(verify_ms))
    }
    (
      @moon-zk.bls_plonk_zkey_info(key),
      @moon-zk.bls_plonk_vk_to_snarkjs_json(vk),
      elapsed,
    )
  } else {
    let (key, elapsed) = timed_ms(() => @moon-zk.plonk_zkey_from_bytes(data[:]))
    if roundtrip && @moon-zk.plonk_zkey_to_bytes(key) != data[:] {
      raise @moon-zk.ZkError::InvalidZkey("lossy PLONK zkey round trip")
    }
    let vk = @moon-zk.plonk_zkey_verification_key(key)
    if witness is Some(bytes) {
      let wires = @moon-zk.decode_iden3_wtns(bytes[:])
      if roundtrip && @moon-zk.encode_iden3_wtns(wires) != bytes {
        raise @moon-zk.ZkError::InvalidInput("lossy wtns round trip")
      }
      let (proof, prove_ms) = timed_ms(() => {
        @moon-zk.plonk_prove_zkey(key, wires, entropy[:])
      })
      let inputs = wires[1:1 + vk.num_public].to_owned()
      let (ok, verify_ms) = timed_ms(() => {
        @moon-zk.plonk_verify(vk, inputs, proof)
      })
      guard ok else {
        raise @moon-zk.ZkError::InvalidProof("PLONK self-verification failed")
      }
      if solidity {
        contract = Some(
          (
            "PlonkVerifier.sol",
            @moon-zk.export_plonk_solidity_verifier(vk),
            @moon-zk.export_plonk_solidity_calldata(proof, inputs),
          ),
        )
      }
      files.set("proof", @moon-zk.plonk_proof_to_snarkjs_json(proof))
      files.set("public", @moon-zk.public_inputs_to_snarkjs_json(inputs))
      report.set("prove_ms", Json::number(prove_ms))
      report.set("verify_ms", Json::number(verify_ms))
    }
    (
      @moon-zk.plonk_zkey_info(key),
      @moon-zk.plonk_vk_to_snarkjs_json(vk),
      elapsed,
    )
  }
  report.set("decode_ms", Json::number(decode_ms))
  report.set("curve", Json::string(info.curve))
  report.set("protocol", Json::string(info.protocol))
  report.set("num_variables", Json::number(info.num_variables.to_double()))
  report.set("num_public", Json::number(info.num_public.to_double()))
  report.set("num_additions", Json::number(info.num_additions.to_double()))
  report.set("num_constraints", Json::number(info.num_constraints.to_double()))
  report.set("domain_size", Json::number(info.domain_size.to_double()))
  match output {
    Some(dir) if witness is Some(_) => {
      report.set("roundtrip_checked", Json::boolean(roundtrip))
      files.set("verification_key", vk_json)
      @fs.mkdir(dir, recursive=true)
      if contract is Some((file_name, source, calldata)) {
        @fs.write_file("\{dir}/\{file_name}", source, create_mode=CreateNew)
        @fs.write_file("\{dir}/calldata.txt", calldata, create_mode=CreateNew)
      }
      for name, doc in files {
        @fs.write_file(
          "\{dir}/\{name}.json",
          doc.stringify(),
          create_mode=CreateNew,
        )
      }
    }
    Some(out) => @fs.write_file(out, vk_json.stringify(), create_mode=CreateNew)
    None if args.length() == 2 => {
      println(
        "PLONK / \{info.curve}, \{info.num_variables} variables, \{info.num_public} public, \{info.num_additions} additions, \{info.num_constraints} gates, domain \{info.domain_size}",
      )
      return 0
    }
    None => report.set("verification_key", vk_json)
  }
  println(Json::object(report).stringify())
  0
}
