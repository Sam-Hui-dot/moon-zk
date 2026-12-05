///|
let usage : String =
  #|Circuits: cubic|factor|mimc7|merkle_mimc|range8|poseidon_merkle|poseidon_commit
  #|moon-zk setup <circuit> --out-dir NEW_DIR
  #|moon-zk prove <circuit> (--proving-key FILE | --local-setup) [--inputs FILE] [--out-dir NEW_DIR] [--out-witness PRIVATE_FILE]
  #|              [--x N] [--a N] [--b N] [--preimage N] [--key N] [--leaf N] [--s0 N ... --s3 N] [--dir0 0|1 ... --dir3 0|1] [--val N] [--salt N]
  #|moon-zk verify <vk.json> <public.json> <proof.json> [--expected-root ROOT]
  #|moon-zk eip197 <hex_input>
  #|moon-zk inspect <cubic|factor|mimc7|merkle_mimc|range8> [--format text|md|json|r1cs-svg|pairing-svg] [--out FILE]
  #|moon-zk bench [--iters N]

///|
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
  flag : String,
) -> String raise @moon-zk.ZkError {
  guard index + 1 < args.length() else {
    raise @moon-zk.ZkError::InvalidInput("\{flag} requires a value")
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
  guard args is [_, circuit, "--out-dir", dir] else {
    raise @moon-zk.ZkError::InvalidInput(usage)
  }
  let (r1cs, _) = build_named_circuit(circuit, Map([]))
  let (pk, vk) = @moon-zk.groth16_setup(r1cs, os_entropy()[:])
  let pk_json = @moon-zk.proving_key_to_json(pk).stringify()
  let vk_json = @moon-zk.vk_to_snarkjs_json(vk).stringify()
  @fs.mkdir(dir, recursive=true)
  @fs.write_file("\{dir}/proving_key.json", pk_json, create_mode=CreateNew)
  @fs.write_file("\{dir}/verification_key.json", vk_json, create_mode=CreateNew)
  println("SETUP: wrote proving_key.json and verification_key.json to \{dir}")
  0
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
    | "salt" => true
    _ => false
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
      "--proving-key" => key_path = Some(next_flag(args, i, flag))
      "--out-dir" => out_dir = Some(next_flag(args, i, flag))
      "--out-witness" => out_witness = Some(next_flag(args, i, flag))
      "--inputs" => inputs_path = Some(next_flag(args, i, flag))
      other =>
        if other.has_prefix("--") && is_input_name(other[2:].to_owned()) {
          params.set(other[2:].to_owned(), next_flag(args, i, flag))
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
  if inputs_path is Some(path) {
    guard params.is_empty() else {
      raise @moon-zk.ZkError::InvalidInput(
        "choose --inputs or individual circuit flags",
      )
    }
    guard @json.parse(@fs.read_file(path).text()) is Object(inputs) else {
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
  let ok = @moon-zk.groth16_verify(vk, pub_in, proof)
  guard ok else {
    raise @moon-zk.ZkError::InvalidProof(
      "proof failed local verification; check that the proving key matches the circuit",
    )
  }
  let vk_json = @moon-zk.vk_to_snarkjs_json(vk)
  let proof_json = @moon-zk.proof_to_snarkjs_json(proof)
  let pub_json = @moon-zk.public_inputs_to_snarkjs_json(pub_in)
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
      @fs.write_file(
        "\{dir}/proof.json",
        proof_json.stringify(),
        create_mode=CreateNew,
      )
      @fs.write_file(
        "\{dir}/public.json",
        pub_json.stringify(),
        create_mode=CreateNew,
      )
      @fs.write_file(
        "\{dir}/summary.json",
        @moon-zk.render_report_json(summary).stringify(),
        create_mode=CreateNew,
      )
      @fs.write_file("\{dir}/r1cs.svg", r1cs_svg, create_mode=CreateNew)
      @fs.write_file("\{dir}/pairing.svg", pair_svg, create_mode=CreateNew)
      @fs.write_file(
        "\{dir}/Groth16Verifier.sol",
        @moon-zk.export_solidity_verifier(vk),
        create_mode=CreateNew,
      )
      @fs.write_file(
        "\{dir}/calldata.txt",
        @moon-zk.export_solidity_calldata(proof, pub_in),
        create_mode=CreateNew,
      )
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
        "proof": proof_json,
        "public": pub_json,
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
  guard args.length() >= 2 else { raise @moon-zk.ZkError::InvalidInput(usage) }
  let raw_hex = args[1]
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
        format = next_flag(args, i, "--format")
        i = i + 2
      }
      "--out" => {
        out_path = Some(next_flag(args, i, "--out"))
        i = i + 2
      }
      other => raise @moon-zk.ZkError::InvalidInput("unknown flag: \{other}")
    }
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
  let mut i = 1
  while i < args.length() {
    match args[i] {
      "--iters" => {
        iters = parse_int_arg("--iters", next_flag(args, i, "--iters"))
        i = i + 2
      }
      other => raise @moon-zk.ZkError::InvalidInput("unknown flag: \{other}")
    }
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
async fn run(args : Array[String]) -> Int32 {
  match args.get(0) {
    Some("setup") => cmd_setup(args)
    Some("prove") => cmd_prove(args)
    Some("verify") => cmd_verify(args)
    Some("eip197") => cmd_eip197(args)
    Some("inspect") => cmd_inspect(args)
    Some("bench") => cmd_bench(args)
    _ => raise @moon-zk.ZkError::InvalidInput(usage)
  }
}

///|
async fn main {
  let args = @env.args()
  if args.length() == 2 && (args[1] == "--help" || args[1] == "-h") {
    println(usage)
    return
  }
  let exit_code = match
    (@async.with_timeout_opt(120_000, () => run(args[1:].to_owned())) catch {
      error => {
        println(@moon-zk.error_message(error))
        Some(2)
      }
    }) {
    Some(code) => code
    None => {
      println("operation timed out after 120s")
      2
    }
  }
  @env.exit(exit_code)
}
