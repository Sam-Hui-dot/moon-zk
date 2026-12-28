///|
let usage : String =
  #|Circuits: cubic|factor|mimc7|merkle_mimc|range8|poseidon_merkle|poseidon_merkle_d8|poseidon_commit|eddsa_poseidon
  #|moon-zk setup <circuit> --out-dir NEW_DIR
  #|moon-zk setup-r1cs CIRCUIT.r1cs --out-dir NEW_DIR
  #|moon-zk prove-r1cs CIRCUIT.r1cs --proving-key FILE --witness INPUT.wtns --out-dir NEW_DIR
  #|moon-zk inspect-zkey CIRCUIT.zkey [--format json]
  #|moon-zk [bls-groth16-|plonk-|bls-plonk-]prove-zkey CIRCUIT.zkey --batch PATHS.json --out-dir NEW_DIR
  #|moon-zk prove-zkey CIRCUIT.zkey --witness INPUT.wtns --out-dir NEW_DIR [--check-roundtrip]
  #|moon-zk prove <circuit> (--proving-key FILE | --local-setup) [--inputs FILE] [--out-dir NEW_DIR] [--out-witness PRIVATE_FILE]
  #|              [--x N] [--a N] [--b N] [--preimage N] [--key N] [--leaf N] [--s0 N ... --s3 N] [--dir0 0|1 ... --dir3 0|1] [--val N] [--salt N]
  #|moon-zk verify <vk.json> <public.json> <proof.json> [--expected-root ROOT]
  #|moon-zk kzg-import CEREMONY.ptau --degree N --out FILE
  #|moon-zk [bls-]plonk-inspect-zkey CIRCUIT.zkey [--format json]
  #|moon-zk [bls-]plonk-export-vk CIRCUIT.zkey --out VK.json
  #|moon-zk [bls-]plonk-prove-zkey CIRCUIT.zkey --witness INPUT.wtns --out-dir NEW_DIR [--check-roundtrip] [--solidity]
  #|  Append --solidity for BN254 or Pectra EIP-2537 BLS12-381 PLONK verifier and calldata.
  #|moon-zk plonk-setup <circuit|FILE.r1cs> --srs FILE --out-dir NEW_DIR
  #|moon-zk plonk-prove <circuit|FILE.r1cs> --srs FILE [--witness FILE.wtns | --inputs FILE | circuit flags] --out-dir NEW_DIR
  #|moon-zk plonk-verify <vk.json> <public.json> <proof.json>
  #|moon-zk [bls-]plonk-verify-batch BATCH.json
  #|moon-zk bench-application MODE KEY INPUT
  #|moon-zk bench-dual CIRCUIT --srs FILE --iters N
  #|moon-zk bench-kzg SRS --degree N --iters N
  #|moon-zk eip197 <hex_input>
  #|moon-zk bls-groth16-prove <cubic|factor|range8|private_product> --out-dir NEW_DIR [--solidity]
  #|moon-zk bls-groth16-prove CIRCUIT.r1cs --witness INPUT.wtns --out-dir NEW_DIR [--check-roundtrip] [--solidity]
  #|moon-zk bls-groth16-prove-zkey CIRCUIT.zkey --witness INPUT.wtns --out-dir NEW_DIR [--check-roundtrip] [--solidity]
  #|moon-zk bls-plonk-preprocess CIRCUIT --srs PTAU_OR_SETUP --out-dir NEW_DIR [--solidity]
  #|moon-zk bls-plonk-prove CIRCUIT --srs PTAU_OR_SETUP [--witness INPUT.wtns] --out-dir NEW_DIR [--solidity]
  #|  CIRCUIT: cubic, factor, range8, private_product or FILE.r1cs (requires --witness to prove)
  #|moon-zk bls-plonk-verify VK.json PUBLIC.json PROOF.json
  #|moon-zk bls-groth16-verify VK.json PUBLIC.json PROOF.json
  #|moon-zk bls-pubkey SK_HEX
  #|moon-zk bls-sign SK_HEX MESSAGE_HEX
  #|moon-zk bls-verify PK_HEX MESSAGE_HEX SIGNATURE_HEX
  #|moon-zk bls-aggregate SIGNATURE_HEX [SIGNATURE_HEX ...]
  #|moon-zk bls-fast-aggregate-verify MESSAGE_HEX SIGNATURE_HEX PK_HEX [PK_HEX ...]
  #|  Fast aggregate verification assumes proof of possession for every public key.
  #|moon-zk bls-eip2537 OP (HEX | --file HEX_FILE)
  #|moon-zk eip4844-commit --setup PATH --blob BINARY_FILE
  #|moon-zk eip4844-prove --setup PATH --blob BINARY_FILE (--commitment HEX | --z HEX)
  #|moon-zk eip4844-verify --setup PATH --commitment HEX --proof HEX (--blob BINARY_FILE | --z HEX --y HEX)
  #|moon-zk eip4844-versioned-hash --commitment HEX
  #|moon-zk eip7594-cells --setup PATH --blob BINARY_FILE [--cells-only]
  #|moon-zk eip7594-recover --setup PATH --input CELLS.json
  #|moon-zk eip7594-verify-batch --setup PATH --input BATCH.json
  #|moon-zk inspect <cubic|factor|mimc7|merkle_mimc|range8> [--format text|md|json|r1cs-svg|pairing-svg] [--out FILE]
  #|moon-zk bench [--iters N] [--circuit CIRCUIT|poseidon_merkle_d10]

///|
#cfg(not(target="wasm-gc"))
fn os_entropy() -> Bytes raise @moon-zk.ZkError {
  guard @env.rand(2048) is Some(entropy) else {
    raise @moon-zk.ZkError::InvalidInput(
      "OS cryptographic random source unavailable",
    )
  }
  entropy
}

///|
fn parse_int_arg(flag : String, raw : String) -> Int32 raise @moon-zk.ZkError {
  @string.parse_int(raw) catch {
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "invalid integer for \{flag}: \{raw}",
      )
  }
}

///|
fn next_flag(
  args : Array[String],
  index : Int32,
) -> String raise @moon-zk.ZkError {
  let flag = args[index]
  guard index + 1 < args.length() && !args[index + 1].has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput("\{flag} requires a value")
  }
  if args[:index].contains(flag) {
    raise @moon-zk.ZkError::InvalidInput("duplicate option \{flag}")
  }
  args[index + 1]
}

///|
fn hex_to_bytes(raw : String) -> Bytes raise @moon-zk.ZkError {
  let trimmed = raw.trim()
  let clean = if trimmed.has_prefix("0x") || trimmed.has_prefix("0X") {
    trimmed[2:].to_owned()
  } else {
    trimmed.to_owned()
  }
  if clean.length() % 2 != 0 {
    raise @moon-zk.ZkError::InvalidInput("hex input must have even length")
  }
  let n = clean.length() / 2
  let arr : FixedArray[Byte] = FixedArray::make(n, b'\x00')
  fn nib(c : Int32) -> Int32 raise @moon-zk.ZkError {
    if c >= 48 && c <= 57 {
      c - 48
    } else if c >= 97 && c <= 102 {
      c - 87
    } else if c >= 65 && c <= 70 {
      c - 55
    } else {
      raise @moon-zk.ZkError::InvalidInput("invalid hex char code \{c}")
    }
  }
  for i = 0; i < n; i = i + 1 {
    let hi = nib(clean[i * 2].to_int())
    let lo = nib(clean[i * 2 + 1].to_int())
    arr[i] = ((hi << 4) | lo).to_byte()
  }
  Bytes::from_array(arr)
}

///|
fn build_named_circuit(
  name : String,
  params : Map[String, String],
) -> (@moon-zk.R1cs, Array[@moon-zk.Fr]) raise @moon-zk.ZkError {
  let allowed_inputs = match name {
    "cubic" => ["x"]
    "factor" => ["a", "b"]
    "mimc7" => ["preimage", "key"]
    "merkle_mimc" => ["leaf", "s0", "s1", "dir0", "dir1"]
    "poseidon_merkle" =>
      ["leaf", "s0", "s1", "s2", "s3", "dir0", "dir1", "dir2", "dir3"]
    "poseidon_merkle_d8" => ["leaf"]
    "poseidon_commit" => ["val", "preimage", "key"]
    "eddsa_poseidon" => ["ax", "ay", "rx", "ry", "message", "s"]
    "range8" => ["val", "salt"]
    _ => raise @moon-zk.ZkError::InvalidInput("unknown circuit: \{name}")
  }
  for key, _ in params {
    if !allowed_inputs.contains(key) {
      raise @moon-zk.ZkError::InvalidInput(
        "unexpected input \{key} for circuit \{name}",
      )
    }
  }
  fn get_fr(k : String, def : String) -> @moon-zk.Fr raise @moon-zk.ZkError {
    let raw = match params.get(k) {
      Some(v) => v
      None => def
    }
    @moon-zk.Fr::from_str(raw)
  }
  fn get_direction(k : String, default : Bool) -> Bool raise @moon-zk.ZkError {
    match params.get(k) {
      None => default
      Some("0") => false
      Some("1") => true
      _ => raise @moon-zk.ZkError::InvalidInput("\{k} must be 0 or 1")
    }
  }
  match name {
    "cubic" => @moon-zk.circuit_cubic(get_fr("x", "3"))
    "factor" => @moon-zk.circuit_factor(get_fr("a", "17"), get_fr("b", "23"))
    "mimc7" =>
      @moon-zk.circuit_mimc7(
        get_fr("preimage", "12345"),
        get_fr("key", "67890"),
      )
    "merkle_mimc" =>
      @moon-zk.circuit_merkle_mimc(
        get_fr("leaf", "111"),
        get_fr("s0", "222"),
        get_direction("dir0", true),
        get_fr("s1", "333"),
        get_direction("dir1", false),
      )
    "poseidon_merkle" =>
      @moon-zk.circuit_merkle_poseidon(
        get_fr("leaf", "1234567"),
        [
          get_fr("s0", "11"),
          get_fr("s1", "22"),
          get_fr("s2", "33"),
          get_fr("s3", "44"),
        ],
        [
          get_direction("dir0", true),
          get_direction("dir1", false),
          get_direction("dir2", true),
          get_direction("dir3", false),
        ],
      )
    "poseidon_merkle_d8" =>
      @moon-zk.circuit_merkle_poseidon(
        get_fr("leaf", "1234567"),
        Array::makei(8, i => @moon-zk.Fr::from_int(11 * (i + 1))),
        Array::makei(8, i => i % 2 == 0),
      )
    "poseidon_commit" => {
      let amt_raw = match params.get("val") {
        Some(v) => v
        None => "2500"
      }
      let amt = parse_int_arg("--val", amt_raw)
      @moon-zk.circuit_poseidon_commit(
        get_fr("preimage", "987654321"),
        get_fr("key", "123456789"),
        amt,
        max_bits=16,
      )
    }
    "eddsa_poseidon" =>
      if params.is_empty() {
        @moon-zk.circuit_eddsa_poseidon_demo()
      } else {
        fn required(k : String) -> @moon-zk.Fr raise @moon-zk.ZkError {
          guard params.get(k) is Some(v) else {
            raise @moon-zk.ZkError::InvalidInput("missing EdDSA input \{k}")
          }
          @moon-zk.Fr::from_str(v)
        }
        let key = @moon-zk.BabyJubPoint::from_xy(required("ax"), required("ay"))
        let r = @moon-zk.BabyJubPoint::from_xy(required("rx"), required("ry"))
        @moon-zk.circuit_eddsa_poseidon(key, required("message"), {
          r,
          s: required("s"),
        })
      }
    "range8" => {
      let v_raw = match params.get("val") {
        Some(v) => v
        None => "173"
      }
      let v_int = parse_int_arg("--val", v_raw)
      @moon-zk.circuit_range8(v_int, get_fr("salt", "9999"))
    }
    _ => raise @moon-zk.ZkError::InvalidInput("unknown circuit: \{name}")
  }
}

///|
async fn emit_text(content : String, out_path : String?) -> Unit {
  match out_path {
    Some(p) => @fs.write_file(p, content, create_mode=CreateOrTruncate)
    None => println(content)
  }
}

///|
async fn cmd_setup(args : Array[String]) -> Int32 {
  guard args is [_, circuit, "--out-dir", dir] && !dir.has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let (r1cs, _) = build_named_circuit(circuit, Map([]))
  write_setup(r1cs, dir)
}

///|
async fn write_setup(
  r1cs : @moon-zk.R1cs,
  dir : String,
  circuit_digest? : String,
) -> Int32 {
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
  let pk_json = @moon-zk.proving_key_to_json(pk)
  if circuit_digest is Some(digest) && pk_json is Object(fields) {
    fields.set("iden3_r1cs_digest", Json::string(digest))
  }
  let vk_json = @moon-zk.vk_to_snarkjs_json(vk).stringify()
  @fs.mkdir(dir, recursive=true)
  @fs.write_file(
    "\{dir}/proving_key.json",
    pk_json.stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file("\{dir}/verification_key.json", vk_json, create_mode=CreateNew)
  println("SETUP: wrote proving_key.json and verification_key.json to \{dir}")
  0
}

///|
fn external_circuit_digest(bytes : Bytes) -> String raise @moon-zk.ZkError {
  let transcript = [
    @moon-zk.Fr::from_u64(0x4944454e33523143UL),
    @moon-zk.Fr::from_u64(bytes.length().to_uint64()),
  ]
  // Each block carries at most 248 bits, so no field reduction is needed.
  let block = FixedArray::make(32, b'\x00')
  let mut offset = 0
  while offset < bytes.length() {
    let size = @cmp.minimum(31, bytes.length() - offset)
    let chunk = bytes[offset:offset + size]
    for i in 1..<32 {
      block[i] = if i <= chunk.length() { chunk[i - 1] } else { b'\x00' }
    }
    transcript.push(@moon-zk.Fr::from_be_bytes(Bytes::from_array(block)[:]))
    offset += size
  }
  @moon-zk.poseidon_hash(transcript).to_decimal()
}

///|
async fn cmd_setup_r1cs(args : Array[String]) -> Int32 {
  guard args is [_, circuit, "--out-dir", dir] && !dir.has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let bytes = @fs.read_file(circuit).binary()
  let r1cs = @moon-zk.decode_iden3_r1cs(bytes[:])
  write_setup(r1cs, dir, circuit_digest=external_circuit_digest(bytes))
}

///|
async fn cmd_prove_r1cs(args : Array[String]) -> Int32 {
  guard args
    is [
      _,
      circuit,
      "--proving-key",
      key,
      "--witness",
      witness_file,
      "--out-dir",
      dir,
    ] &&
    !key.has_prefix("--") &&
    !witness_file.has_prefix("--") &&
    !dir.has_prefix("--") else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let circuit_bytes = @fs.read_file(circuit).binary()
  let r1cs = @moon-zk.decode_iden3_r1cs(circuit_bytes[:])
  let key_json = @fs.read_file(key).text()
  guard @json.parse(key_json, reject_duplicate_keys=true) is Object(fields) &&
    fields.get("iden3_r1cs_digest") is Some(String(digest)) &&
    digest == external_circuit_digest(circuit_bytes) else {
    raise @moon-zk.ZkError::InvalidInput(
      "use the proving key generated by setup-r1cs for this exact .r1cs file",
    )
  }
  let pk = @moon-zk.proving_key_from_str(key_json)
  let witness = @moon-zk.decode_iden3_wtns(
    @fs.read_file(witness_file).binary()[:],
  )
  let proof = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:]) catch {
    @moon-zk.ZkError::UnsatisfiedConstraint(_) =>
      raise @moon-zk.ZkError::UnsatisfiedConstraint(
        "private witness does not satisfy the circuit",
      )
    error => raise error
  }
  let public_inputs = r1cs.public_inputs(witness)
  check_local_proof(pk.vk, public_inputs, proof)
  @fs.mkdir(dir, recursive=true)
  write_public_proof(dir, proof, public_inputs)
  write_solidity(dir, pk.vk, proof, public_inputs)
  println(
    "PROVE: wrote proof.json, public.json, Groth16Verifier.sol and calldata.txt to \{dir}",
  )
  0
}

///|
fn check_local_proof(
  vk : @moon-zk.VerifyingKey,
  public_inputs : Array[@moon-zk.Fr],
  proof : @moon-zk.Proof,
) -> Unit raise @moon-zk.ZkError {
  guard @moon-zk.groth16_verify(vk, public_inputs, proof) else {
    raise @moon-zk.ZkError::InvalidProof(
      "proof failed local verification; check that the proving key matches the circuit",
    )
  }
}

///|
async fn cmd_inspect_zkey(args : Array[String]) -> Int32 {
  let (path, as_json) = match args {
    [_, path] => (path, false)
    [_, path, "--format", "json"] => (path, true)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let key = @moon-zk.zkey_from_bytes(@fs.read_file(path).binary()[:])
  let info = @moon-zk.zkey_info(key)
  let vk = @moon-zk.zkey_verification_key(key)
  if as_json {
    let fields : Map[String, Json] = {
      "protocol": Json::string(info.protocol),
      "curve": Json::string(info.curve),
      "num_variables": Json::number(info.num_variables.to_double()),
      "num_public": Json::number(info.num_public.to_double()),
      "domain_size": Json::number(info.domain_size.to_double()),
      "num_contributions": Json::number(info.num_contributions.to_double()),
      "verification_key": @moon-zk.vk_to_snarkjs_json(vk),
    }
    println(Json::object(fields).stringify())
  } else {
    println("\{info.protocol} / \{info.curve}")
    println("Variables: \{info.num_variables}")
    println("Public inputs: \{info.num_public}")
    println("FFT domain: \{info.domain_size}")
    println("Phase-2 contributions: \{info.num_contributions}")
    println(
      "Verification key: \{vk.ic.length()} IC points, alpha G1 \{@moon-zk.g1_to_snarkjs_json(vk.alpha_g1).stringify()}",
    )
  }
  0
}

///|
async fn cmd_prove_zkey(args : Array[String]) -> Int32 {
  guard args is [_, path, "--witness", witness_path, "--out-dir", dir, .. rest] &&
    !witness_path.has_prefix("--") &&
    !dir.has_prefix("--") &&
    (rest is [] || rest is ["--check-roundtrip"]) else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let data = @fs.read_file(path).binary()
  let key = @moon-zk.zkey_from_bytes(data[:])
  let raw = @fs.read_file(witness_path).binary()
  let witness = @moon-zk.decode_iden3_wtns(raw[:])
  if !rest.is_empty() &&
    (
      @moon-zk.zkey_to_bytes(key) != data[:] ||
      @moon-zk.encode_iden3_wtns(witness) != raw
    ) {
    raise @moon-zk.ZkError::InvalidInput("lossy zkey or wtns round trip")
  }
  let proof = @moon-zk.groth16_prove_zkey(key, witness, os_entropy()[:])
  let vk = @moon-zk.zkey_verification_key(key)
  let public_inputs = witness[1:vk.ic.length()].to_owned()
  check_local_proof(vk, public_inputs, proof)
  @fs.mkdir(dir, recursive=true)
  @fs.write_file(
    "\{dir}/verification_key.json",
    @moon-zk.vk_to_snarkjs_json(vk).stringify(),
    create_mode=CreateNew,
  )
  write_public_proof(dir, proof, public_inputs)
  write_solidity(dir, vk, proof, public_inputs)
  println("PROVE: wrote public proof artifacts to \{dir}")
  0
}

///|
async fn write_public_proof(
  dir : String,
  proof : @moon-zk.Proof,
  public_inputs : Array[@moon-zk.Fr],
) -> Unit {
  @fs.write_file(
    "\{dir}/proof.json",
    @moon-zk.proof_to_snarkjs_json(proof).stringify(),
    create_mode=CreateNew,
  )
  @fs.write_file(
    "\{dir}/public.json",
    @moon-zk.public_inputs_to_snarkjs_json(public_inputs).stringify(),
    create_mode=CreateNew,
  )
}

///|
async fn write_solidity(
  dir : String,
  vk : @moon-zk.VerifyingKey,
  proof : @moon-zk.Proof,
  public_inputs : Array[@moon-zk.Fr],
) -> Unit {
  @fs.write_file(
    "\{dir}/Groth16Verifier.sol",
    @moon-zk.export_solidity_verifier(vk),
    create_mode=CreateNew,
  )
  @fs.write_file(
    "\{dir}/calldata.txt",
    @moon-zk.export_solidity_calldata(proof, public_inputs),
    create_mode=CreateNew,
  )
}

///|
fn is_input_name(key : String) -> Bool {
  match key {
    "x"
    | "a"
    | "b"
    | "preimage"
    | "key"
    | "leaf"
    | "s0"
    | "s1"
    | "s2"
    | "s3"
    | "dir0"
    | "dir1"
    | "dir2"
    | "dir3"
    | "val"
    | "salt"
    | "ax"
    | "ay"
    | "rx"
    | "ry"
    | "s"
    | "message" => true
    _ => false
  }
}

///|
async fn read_named_inputs(
  params : Map[String, String],
  inputs_path : String?,
) -> Unit {
  if inputs_path is Some(path) {
    guard params.is_empty() else {
      raise @moon-zk.ZkError::InvalidInput(
        "choose --inputs or individual circuit flags",
      )
    }
    guard @json.parse(@fs.read_file(path).text(), reject_duplicate_keys=true)
      is Object(inputs) else {
      raise @moon-zk.ZkError::InvalidInput(
        "--inputs must contain a JSON object",
      )
    }
    for key, item in inputs {
      guard is_input_name(key) && item is String(value) else {
        raise @moon-zk.ZkError::InvalidInput(
          "invalid circuit input \{key}: expected a decimal string",
        )
      }
      params.set(key, value)
    }
  }
}

///|
async fn cmd_prove(args : Array[String]) -> Int32 {
  guard args.length() >= 2 else { raise @moon-zk.ZkError::InvalidInput(usage) }
  let circuit = args[1]
  let mut key_path : String? = None
  let mut out_dir : String? = None
  let mut out_witness : String? = None
  let mut inputs_path : String? = None
  let mut local_setup = false
  let params : Map[String, String] = Map([])
  let mut i = 2
  while i < args.length() {
    let flag = args[i]
    match flag {
      "--local-setup" => {
        local_setup = true
        i += 1
        continue
      }
      "--proving-key" => key_path = Some(next_flag(args, i))
      "--out-dir" => out_dir = Some(next_flag(args, i))
      "--out-witness" => out_witness = Some(next_flag(args, i))
      "--inputs" => inputs_path = Some(next_flag(args, i))
      other =>
        if other.has_prefix("--") && is_input_name(other[2:].to_owned()) {
          params.set(other[2:].to_owned(), next_flag(args, i))
        } else {
          raise @moon-zk.ZkError::InvalidInput("unknown flag: \{other}")
        }
    }
    i += 2
  }
  guard local_setup != (key_path is Some(_)) else {
    raise @moon-zk.ZkError::InvalidInput(
      "choose --proving-key FILE or --local-setup",
    )
  }
  read_named_inputs(params, inputs_path)
  let (r1cs, witness) = build_named_circuit(circuit, params)
  let pk = match key_path {
    Some(path) => @moon-zk.proving_key_from_str(@fs.read_file(path).text())
    None => {
      let (pk, _) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
      pk
    }
  }
  let vk = pk.vk
  let proof = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:])
  let pub_in = r1cs.public_inputs(witness)
  check_local_proof(vk, pub_in, proof)
  let ok = true
  let vk_json = @moon-zk.vk_to_snarkjs_json(vk)
  let summary = @moon-zk.build_run_summary(r1cs, witness, ok)

  match out_dir {
    Some(dir) => {
      @fs.mkdir(dir, recursive=true)
      let r1cs_svg = @moon-zk.render_r1cs_svg(r1cs)
      let pair_svg = @moon-zk.render_pairing_svg(
        r1cs.name,
        r1cs.constraints.length(),
        r1cs.num_wires,
        r1cs.num_public,
        ok,
        proof,
      )
      @fs.write_file(
        "\{dir}/verification_key.json",
        vk_json.stringify(),
        create_mode=CreateNew,
      )
      write_public_proof(dir, proof, pub_in)
      @fs.write_file(
        "\{dir}/summary.json",
        @moon-zk.render_report_json(summary).stringify(),
        create_mode=CreateNew,
      )
      @fs.write_file("\{dir}/r1cs.svg", r1cs_svg, create_mode=CreateNew)
      @fs.write_file("\{dir}/pairing.svg", pair_svg, create_mode=CreateNew)
      write_solidity(dir, vk, proof, pub_in)
      @fs.write_file(
        "\{dir}/circuit.r1cs",
        @moon-zk.encode_iden3_r1cs(r1cs),
        create_mode=CreateNew,
      )
      println(@moon-zk.render_report_text(summary))
    }
    None => {
      let obj : Map[String, Json] = {
        "verified": Json::boolean(ok),
        "summary": @moon-zk.render_report_json(summary),
        "vk": vk_json,
        "proof": @moon-zk.proof_to_snarkjs_json(proof),
        "public": @moon-zk.public_inputs_to_snarkjs_json(pub_in),
      }
      println(Json::object(obj).stringify())
    }
  }
  if out_witness is Some(path) {
    @fs.write_file(
      path,
      @moon-zk.encode_iden3_wtns(witness),
      create_mode=CreateNew,
      permission=0o600,
    )
  }
  0
}

///|
async fn cmd_verify(args : Array[String]) -> Int32 {
  let (vk_path, pub_path, proof_path, expected_root) = match args {
    [_, vk, pub_inputs, proof] => (vk, pub_inputs, proof, None)
    [_, vk, pub_inputs, proof, "--expected-root", root] =>
      (vk, pub_inputs, proof, Some(@moon-zk.Fr::from_str(root)))
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let pub_inputs = @moon-zk.public_inputs_from_snarkjs_str(
    @fs.read_file(pub_path).text(),
  )
  if expected_root is Some(root) {
    guard pub_inputs is [actual] && actual == root else {
      println("REJECTED: unapproved Merkle root")
      return 1
    }
  }
  let vk = @moon-zk.vk_from_snarkjs_str(@fs.read_file(vk_path).text())
  let proof = @moon-zk.proof_from_snarkjs_str(@fs.read_file(proof_path).text())
  let ok = @moon-zk.groth16_verify(vk, pub_inputs, proof)
  if ok {
    println("VERIFIED")
    0
  } else {
    println("REJECTED")
    1
  }
}

///|
fn cmd_eip197(args : Array[String]) -> Int32 raise @moon-zk.ZkError {
  guard args is [_, raw_hex] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let bytes = if raw_hex == "empty" || raw_hex.length() == 0 {
    Bytes::make(0, b'\x00')
  } else {
    hex_to_bytes(raw_hex)
  }
  let ok = @moon-zk.eip197_ecpairing(bytes[:])
  if ok {
    println("VALID")
    0
  } else {
    println("INVALID")
    1
  }
}

///|
async fn cmd_inspect(args : Array[String]) -> Int32 {
  guard args.length() >= 2 else { raise @moon-zk.ZkError::InvalidInput(usage) }
  let circuit = args[1]
  let mut format = "text"
  let mut out_path : String? = None
  let params : Map[String, String] = Map([])
  let mut i = 2
  while i < args.length() {
    match args[i] {
      "--format" => {
        format = next_flag(args, i)
        i = i + 2
      }
      "--out" => {
        out_path = Some(next_flag(args, i))
        i = i + 2
      }
      other => raise @moon-zk.ZkError::InvalidInput("unknown flag: \{other}")
    }
  }
  guard ["text", "md", "json", "r1cs-svg", "pairing-svg"].contains(format) else {
    raise @moon-zk.ZkError::InvalidInput("unknown inspect format: \{format}")
  }
  let (r1cs, witness) = build_named_circuit(circuit, params)
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
  let proof = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:])
  let ok = @moon-zk.groth16_verify(vk, r1cs.public_inputs(witness), proof)
  let summary = @moon-zk.build_run_summary(r1cs, witness, ok)
  let content = match format {
    "md" => @moon-zk.render_report_markdown(summary)
    "json" => @moon-zk.render_report_json(summary).stringify()
    "r1cs-svg" => @moon-zk.render_r1cs_svg(r1cs, witness=Some(witness))
    "pairing-svg" =>
      @moon-zk.render_pairing_svg(
        r1cs.name,
        r1cs.constraints.length(),
        r1cs.num_wires,
        r1cs.num_public,
        ok,
        proof,
      )
    _ => @moon-zk.render_report_text(summary)
  }
  emit_text(content, out_path)
  0
}

///|
fn cmd_bench(args : Array[String]) -> Int32 raise @moon-zk.ZkError {
  let mut iters = 3
  let mut circuit = None
  let mut i = 1
  while i < args.length() {
    match args[i] {
      "--iters" => {
        iters = parse_int_arg("--iters", next_flag(args, i))
        i = i + 2
      }
      "--circuit" => {
        circuit = Some(next_flag(args, i))
        i = i + 2
      }
      other => raise @moon-zk.ZkError::InvalidInput("unknown flag: \{other}")
    }
  }
  if iters < 1 {
    raise @moon-zk.ZkError::InvalidInput("--iters out of range")
  }
  if circuit is Some(name) {
    return bench_circuit(name, iters)
  }
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  let mut pair_ok = true
  for _k = 0; _k < iters; _k = _k + 1 {
    let gt = @moon-zk.pairing(g1, g2)
    if gt.is_one() {
      pair_ok = false
    }
  }
  let (r1cs, witness) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_u64(3UL))
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
  let pub_in = r1cs.public_inputs(witness)
  let mut proof = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:])
  for _k = 1; _k < iters; _k = _k + 1 {
    proof = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:])
  }
  let mut ver_ok = true
  for _k = 0; _k < iters; _k = _k + 1 {
    if !@moon-zk.groth16_verify(vk, pub_in, proof) {
      ver_ok = false
    }
  }
  let obj : Map[String, Json] = {
    "iters": Json::number(iters.to_double()),
    "pairing_ok": Json::boolean(pair_ok),
    "verify_ok": Json::boolean(ver_ok),
  }
  println(Json::object(obj).stringify())
  if pair_ok && ver_ok {
    0
  } else {
    1
  }
}

///|
fn[R] timed_ms(
  f : () -> R raise @moon-zk.ZkError,
) -> (R, Double) raise @moon-zk.ZkError {
  let start = @bench.monotonic_clock_start()
  let result = f()
  (result, @bench.monotonic_clock_end(start) / 1000.0)
}

///|
fn bench_circuit(name : String, iters : Int32) -> Int32 raise @moon-zk.ZkError {
  let (r1cs, witness) = if name == "poseidon_merkle_d10" {
    @moon-zk.circuit_merkle_poseidon(
      @moon-zk.Fr::from_u64(1234567UL),
      Array::makei(10, i => @moon-zk.Fr::from_u64((11 * (i + 1)).to_uint64())),
      Array::makei(10, i => i % 2 == 0),
    )
  } else {
    build_named_circuit(name, Map([]))
  }
  let pub_in = r1cs.public_inputs(witness)
  let setup_ms : Array[Double] = []
  let prove_ms : Array[Double] = []
  let verify_ms : Array[Double] = []
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
  for _ in 0..<iters {
    let setup_entropy = os_entropy()
    let (_, elapsed) = timed_ms(() => {
      @moon-zk.groth16_setup(r1cs, setup_entropy[:])
    })
    setup_ms.push(elapsed)
  }
  let proofs : Array[@moon-zk.Proof] = []
  // Warm up proving and verification with the retained key before measuring.
  let warmup = @moon-zk.groth16_prove(pk, r1cs, witness, os_entropy()[:])
  guard @moon-zk.groth16_verify(vk, pub_in, warmup) else {
    raise @moon-zk.ZkError::InvalidProof("benchmark warm-up proof rejected")
  }
  for i in 0..<@cmp.maximum(16, iters) {
    let proof_entropy = os_entropy()
    let (proof, elapsed) = timed_ms(() => {
      @moon-zk.groth16_prove(pk, r1cs, witness, proof_entropy[:])
    })
    if i < 16 {
      proofs.push(proof)
    }
    if i < iters {
      prove_ms.push(elapsed)
      let (ok, elapsed) = timed_ms(() => {
        @moon-zk.groth16_verify(vk, pub_in, proof)
      })
      guard ok else {
        raise @moon-zk.ZkError::InvalidProof("benchmark proof rejected")
      }
      verify_ms.push(elapsed)
    }
  }
  let batches : Map[String, Json] = Map([])
  for size in [4, 8, 16] {
    let items = proofs[:size].to_owned()
    let inputs = Array::make(size, pub_in)
    let sequential_ms : Array[Double] = []
    let batch_ms : Array[Double] = []
    fn sequential() -> Unit raise @moon-zk.ZkError {
      let (_, elapsed) = timed_ms(() => {
        for proof in items {
          guard @moon-zk.groth16_verify(vk, pub_in, proof) else {
            raise @moon-zk.ZkError::InvalidProof("benchmark proof rejected")
          }
        }
      })
      sequential_ms.push(elapsed)
    }
    fn batch() -> Unit raise @moon-zk.ZkError {
      let (ok, elapsed) = timed_ms(() => {
        @moon-zk.groth16_verify_batch(vk, inputs, items)
      })
      guard ok else {
        raise @moon-zk.ZkError::InvalidProof("benchmark batch rejected")
      }
      batch_ms.push(elapsed)
    }
    for i in 0..<iters {
      if i % 2 == 0 {
        sequential()
        batch()
      } else {
        batch()
        sequential()
      }
    }
    batches.set(
      size.to_string(),
      Json::object({
        "sequential_ms": Json::array(sequential_ms.map(x => Json::number(x))),
        "batch_ms": Json::array(batch_ms.map(x => Json::number(x))),
      }),
    )
  }
  let obj : Map[String, Json] = {
    "circuit": Json::string(name),
    "constraints": Json::number(r1cs.constraints.length().to_double()),
    "wires": Json::number(r1cs.num_wires.to_double()),
    "setup_ms": Json::array(setup_ms.map(x => Json::number(x))),
    "prove_ms": Json::array(prove_ms.map(x => Json::number(x))),
    "verify_ms": Json::array(verify_ms.map(x => Json::number(x))),
    "batches": Json::object(batches),
  }
  println(Json::object(obj).stringify())
  0
}

///|
async fn run(args : Array[String]) -> Int32 {
  if args is [cmd, path, "--batch", manifest, "--out-dir", dir] {
    let (curve, protocol) = match cmd {
      "prove-zkey" => ("bn128", "groth16")
      "plonk-prove-zkey" => ("bn128", "plonk")
      "bls-groth16-prove-zkey" => ("bls12381", "groth16")
      "bls-plonk-prove-zkey" => ("bls12381", "plonk")
      _ => raise @moon-zk.ZkError::InvalidInput(usage)
    }
    return prove_batch(curve, protocol, path, manifest, dir)
  }
  match args.get(0) {
    Some("setup") => cmd_setup(args)
    Some("setup-r1cs") => cmd_setup_r1cs(args)
    Some("prove") => cmd_prove(args)
    Some("prove-r1cs") => cmd_prove_r1cs(args)
    Some("inspect-zkey") => cmd_inspect_zkey(args)
    Some("prove-zkey") => cmd_prove_zkey(args)
    Some("verify") => cmd_verify(args)
    Some("bls-groth16-prove") => cmd_bls_groth16_prove(args, false)
    Some("bls-groth16-prove-zkey") => cmd_bls_groth16_prove(args, true)
    Some("bls-groth16-verify") => cmd_bls_groth16_verify(args)
    Some("eip197") => cmd_eip197(args)
    Some(
      "bls-pubkey"
      | "bls-sign"
      | "bls-verify"
      | "bls-aggregate"
      | "bls-fast-aggregate-verify",
    ) => cmd_bls_signature(args)
    Some("bls-eip2537") => cmd_bls_eip2537(args)
    Some("bls-vectors") => cmd_bls_vectors(args)
    Some("eip7594-cells" | "eip7594-recover" | "eip7594-verify-batch") =>
      cmd_eip7594(args, args[0])
    Some(
      "eip4844-commit"
      | "eip4844-prove"
      | "eip4844-verify"
      | "eip4844-versioned-hash" as cmd,
    ) => cmd_eip4844(args, cmd)
    Some("inspect") => cmd_inspect(args)
    Some("kzg-import") => cmd_kzg_import(args)
    Some("bls-plonk-preprocess") => cmd_bls_plonk(args, false)
    Some("bls-plonk-prove") => cmd_bls_plonk(args, true)
    Some("bls-plonk-verify") => cmd_bls_plonk_verify(args)
    Some("plonk-inspect-zkey" | "plonk-export-vk" | "plonk-prove-zkey") =>
      cmd_plonk_zkey(args, false)
    Some(
      "bls-plonk-inspect-zkey"
      | "bls-plonk-export-vk"
      | "bls-plonk-prove-zkey",
    ) => cmd_plonk_zkey(args, true)
    Some("plonk-setup") => cmd_plonk(args, false)
    Some("plonk-prove") => cmd_plonk(args, true)
    Some("plonk-verify") => cmd_plonk_verify(args)
    Some("plonk-verify-batch" | "bls-plonk-verify-batch") => {
      guard args is [name, path] else {
        raise @moon-zk.ZkError::InvalidInput(usage)
      }
      let ok = @metrics.batch(
        name == "bls-plonk-verify-batch",
        @fs.read_file(path).text(),
        None,
      )
      println(ok.stringify())
      if ok is True {
        0
      } else {
        1
      }
    }
    Some("bench-application") => {
      guard args is [_, mode, key, input] else {
        raise @moon-zk.ZkError::InvalidInput(usage)
      }
      println(
        @metrics.measure(
          @utf8.encode(mode),
          @fs.read_file(key).binary(),
          if mode == "bn128-batch" || mode == "bls12381-batch" {
            @utf8.encode(input)
          } else {
            @fs.read_file(input).binary()
          },
        ),
      )
      0
    }
    Some("bench-dual") => cmd_bench_dual(args)
    Some("bench-kzg") => cmd_bench_kzg(args)
    Some("bench-bls") => cmd_bench_bls(args)
    Some("bench") => cmd_bench(args)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
}

///|
#cfg(any(target="native", target="wasm"))
async fn main {
  let args = @env.args()
  if args.length() == 2 && (args[1] == "--help" || args[1] == "-h") {
    println(usage)
    return
  }
  let timeout = if args.get(1) == Some("bench") { 1_800_000 } else { 120_000 }
  let exit_code = match
    (@async.with_timeout_opt(timeout, () => run(args[1:].to_owned())) catch {
      error => {
        println(@moon-zk.error_message(error))
        Some(2)
      }
    }) {
    Some(code) => code
    None => {
      println("operation timed out after \{timeout / 1000}s")
      2
    }
  }
  @env.exit(exit_code)
}

///|
#cfg(target="wasm-gc")
fn os_entropy() -> Bytes raise @moon-zk.ZkError {
  guard @fs.random_bytes(2048) is Some(entropy) else {
    raise @moon-zk.ZkError::InvalidInput(
      "Node cryptographic random source unavailable",
    )
  }
  entropy
}

///|
#cfg(target="js")
fn node_args() -> Array[String] {
  @env.args()[1:].to_owned()
}

///|
#cfg(target="wasm-gc")
fn node_args() -> Array[String] {
  @fs.args()
}

///|
// With synchronous Node I/O the command does not suspend.
#cfg(any(target="js", target="wasm-gc"))
fn run_node(work : async () -> Unit noraise) -> Unit = "%async.run"

///|
#cfg(any(target="js", target="wasm-gc"))
fn main {
  let args = node_args()
  if args.length() == 2 && (args[1] == "--help" || args[1] == "-h") {
    println(usage)
    return
  }
  run_node(() => {
    let code = run(args[1:].to_owned()) catch {
      error => {
        println(@moon-zk.error_message(error))
        2
      }
    }
    @env.exit(code)
  })
}
