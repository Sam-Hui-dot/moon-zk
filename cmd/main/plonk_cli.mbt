///|
async fn cmd_kzg_import(args : Array[String]) -> Int32 {
  guard args is [_, ptau, "--degree", degree_raw, "--out", path] &&
    !path.has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let degree = parse_int_arg("--degree", degree_raw)
  let srs = @moon-zk.kzg_srs_from_ptau(@fs.read_file(ptau).binary()[:], degree)
  guard @moon-zk.kzg_validate_srs(srs) else {
    raise @moon-zk.ZkError::InvalidInput(
      "inconsistent Powers of Tau monomial points",
    )
  }
  @fs.write_file(path, @moon-zk.kzg_srs_to_bytes(srs), create_mode=CreateNew)
  println("KZG SRS: degree \{degree}; wrote \{path}")
  0
}

///|
async fn read_plonk_srs(path : String, degree : Int32) -> @moon-zk.KzgSrs {
  let bytes = @fs.read_file(path).binary()
  if bytes.length() >= 4 && bytes[:4] == b"ptau"[:] {
    @moon-zk.kzg_srs_from_ptau(bytes[:], degree)
  } else {
    @moon-zk.kzg_srs_from_bytes(bytes[:])
  }
}

///|
async fn write_plonk_key(
  dir : String,
  vk : @moon-zk.PlonkVerificationKey,
) -> Unit {
  @fs.mkdir(dir, recursive=true)
  @fs.write_file(
    "\{dir}/verification_key.json",
    @moon-zk.plonk_vk_to_snarkjs_json(vk).stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    "\{dir}/PlonkVerifier.sol",
    @moon-zk.export_plonk_solidity_verifier(vk),
    create_mode=CreateNew,
  )
}

///|
async fn cmd_plonk(args : Array[String], prove : Bool) -> Int32 {
  guard args.length() >= 2 else { raise @moon-zk.ZkError::InvalidInput(usage) }
  let circuit = args[1]
  let params : Map[String, String] = Map([])
  let mut srs_path = None
  let mut out_dir = None
  let mut inputs_path = None
  let mut witness_path = None
  for i = 2; i < args.length(); i = i + 2 {
    let flag = args[i]
    let value = next_flag(args, i)
    match flag {
      "--srs" => srs_path = Some(value)
      "--out-dir" => out_dir = Some(value)
      "--inputs" if prove => inputs_path = Some(value)
      "--witness" if prove => witness_path = Some(value)
      _ if prove && flag.has_prefix("--") && is_input_name(flag[2:].to_owned()) =>
        params.set(flag[2:].to_owned(), value)
      _ => raise @moon-zk.ZkError::InvalidInput("unknown PLONK flag \{flag}")
    }
  }
  guard srs_path is Some(srs_file) && out_dir is Some(dir) else {
    raise @moon-zk.ZkError::InvalidInput("PLONK requires --srs and --out-dir")
  }
  let (r1cs, witness) = if circuit.has_suffix(".r1cs") {
    guard params.is_empty() &&
      inputs_path is None &&
      prove == (witness_path is Some(_)) else {
      raise @moon-zk.ZkError::InvalidInput(
        "use --witness FILE only when proving a .r1cs circuit",
      )
    }
    let r1cs = @moon-zk.decode_iden3_r1cs(@fs.read_file(circuit).binary()[:])
    let witness = match witness_path {
      Some(path) => @moon-zk.decode_iden3_wtns(@fs.read_file(path).binary()[:])
      None => []
    }
    (r1cs, witness)
  } else {
    guard witness_path is None else {
      raise @moon-zk.ZkError::InvalidInput("--witness requires a .r1cs circuit")
    }
    read_named_inputs(params, inputs_path)
    build_named_circuit(circuit, params)
  }
  let gates = @moon-zk.plonk_compile(r1cs)
  let srs = read_plonk_srs(srs_file, gates.domain_size() + 5) catch {
    error =>
      raise @moon-zk.ZkError::InvalidInput(
        "PLONK \{gates.gate_count()} gates need degree \{gates.domain_size() + 5}: \{@moon-zk.error_message(error)}",
      )
  }
  let pk = @moon-zk.plonk_setup(srs, gates)
  if prove {
    let proof = @moon-zk.plonk_prove(srs, pk, witness, os_entropy()[:])
    let public = r1cs.public_inputs(witness)
    guard @moon-zk.plonk_verify(pk.vk, public, proof) else {
      raise @moon-zk.ZkError::InvalidProof("local PLONK verification rejected")
    }
    write_plonk_key(dir, pk.vk)
    @fs.write_file(
      "\{dir}/proof.json",
      @moon-zk.plonk_proof_to_snarkjs_json(proof).stringify(),
      create_mode=CreateNew,
    )
    @fs.write_file(
      "\{dir}/public.json",
      @moon-zk.public_inputs_to_snarkjs_json(public).stringify(),
      create_mode=CreateNew,
    )
    @fs.write_file(
      "\{dir}/calldata.txt",
      @moon-zk.export_plonk_solidity_calldata(proof, public),
      create_mode=CreateNew,
    )
  } else {
    write_plonk_key(dir, pk.vk)
  }
  println(
    "PLONK \{r1cs.name}: \{r1cs.constraints.length()} R1CS constraints, \{gates.gate_count()} gates, domain \{gates.domain_size()}",
  )
  0
}

///|
async fn cmd_plonk_verify(args : Array[String]) -> Int32 {
  guard args is [_, vk_path, public_path, proof_path] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let vk = @moon-zk.plonk_vk_from_snarkjs_str(@fs.read_file(vk_path).text())
  let public = @moon-zk.public_inputs_from_snarkjs_str(
    @fs.read_file(public_path).text(),
  )
  let proof = @moon-zk.plonk_proof_from_snarkjs_str(
    @fs.read_file(proof_path).text(),
  )
  if @moon-zk.plonk_verify(vk, public, proof) {
    println("PLONK VERIFY: PASS")
    0
  } else {
    println("PLONK VERIFY: FAIL")
    1
  }
}

///|
async fn cmd_bench_dual(args : Array[String]) -> Int32 {
  guard args is [_, name, "--srs", path, "--iters", iters] &&
    !path.has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let count = parse_int_arg("--iters", iters)
  guard count > 0 else {
    raise @moon-zk.ZkError::InvalidInput("--iters must be positive")
  }
  let (r1cs, witness) = build_named_circuit(name, Map([]))
  let circuit = @moon-zk.plonk_compile(r1cs)
  let srs = read_plonk_srs(path, circuit.domain_size() + 5)
  let public = r1cs.public_inputs(witness)
  let groth = []
  let plonk = []
  // Warm both protocols, then alternate measurement order.
  for i in -1..<count {
    let instance = os_entropy()
    if i % 2 == 0 {
      groth.push(bench_groth_sample(r1cs, witness, public, instance))
    }
    let (pk, s) = timed_ms(() => {
      @moon-zk.plonk_setup(srs, @moon-zk.plonk_compile(r1cs))
    })
    let (proof, p) = timed_ms(() => {
      @moon-zk.plonk_prove(srs, pk, witness, instance[:])
    })
    let (ok, v) = timed_ms(() => @moon-zk.plonk_verify(pk.vk, public, proof))
    guard ok else {
      raise @moon-zk.ZkError::InvalidProof("PLONK benchmark proof rejected")
    }
    plonk.push(Json::array([s, p, v].map(x => Json::number(x))))
    if i % 2 != 0 {
      groth.push(bench_groth_sample(r1cs, witness, public, instance))
    }
  }
  println(
    Json::object({
      "circuit": Json::string(name),
      "constraints": Json::number(r1cs.constraints.length().to_double()),
      "gates": Json::number(circuit.gate_count().to_double()),
      "domain": Json::number(circuit.domain_size().to_double()),
      "groth16": Json::array(groth[1:].to_owned()),
      "plonk": Json::array(plonk[1:].to_owned()),
      "groth16_bytes": Json::number(256.0),
      "plonk_bytes": Json::number(768.0),
    }).stringify(),
  )
  0
}

///|
fn bench_groth_sample(
  r1cs : @moon-zk.R1cs,
  witness : Array[@moon-zk.Fr],
  public : Array[@moon-zk.Fr],
  entropy : Bytes,
) -> Json raise @moon-zk.ZkError {
  let setup_entropy = os_entropy()
  let ((pk, vk), s) = timed_ms(() => {
    @moon-zk.groth16_setup(r1cs, setup_entropy[:])
  })
  let (proof, p) = timed_ms(() => {
    @moon-zk.groth16_prove(pk, r1cs, witness, entropy[:])
  })
  let (ok, v) = timed_ms(() => @moon-zk.groth16_verify(vk, public, proof))
  guard ok else {
    raise @moon-zk.ZkError::InvalidProof("Groth16 benchmark proof rejected")
  }
  Json::array([s, p, v].map(x => Json::number(x)))
}

///|
async fn cmd_bench_kzg(args : Array[String]) -> Int32 {
  guard args is [_, path, "--degree", raw, "--iters", iters] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let degree = parse_int_arg("--degree", raw)
  let count = parse_int_arg("--iters", iters)
  let srs = read_plonk_srs(path, degree)
  guard count > 0 && degree >= 0 && degree <= srs.max_degree() else {
    raise @moon-zk.ZkError::InvalidInput("KZG benchmark size out of range")
  }
  let poly = Array::makei(degree + 1, i => {
    let bytes = os_entropy()
    @moon-zk.Fr::from_u256_mod(try! @moon-zk.U256::from_be_bytes(bytes[:32])) +
    @moon-zk.Fr::from_int(i)
  })
  let samples = []
  for i in -1..<count {
    let x = @moon-zk.Fr::from_int(i + 29)
    let (commit, c) = timed_ms(() => @moon-zk.kzg_commit(srs, poly))
    let (open, o) = timed_ms(() => @moon-zk.kzg_open(srs, poly, x))
    let (ok, v) = timed_ms(() => {
      @moon-zk.kzg_verify(srs.verifier_point(), commit, x, open)
    })
    guard ok else {
      raise @moon-zk.ZkError::InvalidProof("KZG benchmark opening rejected")
    }
    if i >= 0 {
      samples.push(Json::array([c, o, v].map(x => Json::number(x))))
    }
  }
  println(
    Json::object({
      "degree": Json::number(degree.to_double()),
      "samples_ms": Json::array(samples),
    }).stringify(),
  )
  0
}
