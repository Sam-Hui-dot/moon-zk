///|
fn bls_cli_address(raw : String) -> Int32 raise @moon-zk.ZkError {
  match raw {
    "0b" | "0x0b" | "g1-add" => 0x0b
    "0c" | "0x0c" | "g1-msm" => 0x0c
    "0d" | "0x0d" | "g2-add" => 0x0d
    "0e" | "0x0e" | "g2-msm" => 0x0e
    "0f" | "0x0f" | "pairing" => 0x0f
    "10" | "0x10" | "map-fp" => 0x10
    "11" | "0x11" | "map-fp2" => 0x11
    _ =>
      raise @moon-zk.ZkError::InvalidInput("unknown EIP-2537 operation: \{raw}")
  }
}

///|
async fn cmd_bls_eip2537(args : Array[String]) -> Int32 {
  let (operation, payload) = match args {
    [_, op, "--file", path] => (op, hex_to_bytes(@fs.read_file(path).text()))
    [_, op, hex] => (op, hex_to_bytes(hex))
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "bls-eip2537 OP HEX or bls-eip2537 OP --file HEX_FILE",
      )
  }
  let output = @moon-zk.eip2537_precompile(
    bls_cli_address(operation),
    payload[:],
  )
  println(@moon-zk.bls_encode_hex(output[:]))
  0
}

///|
async fn load_bls_setup(path : String) -> @moon-zk.BlsKzgSetup {
  let text = @fs.read_file(path).text()
  if text.trim().has_prefix("{") {
    @moon-zk.BlsKzgSetup::from_json(text)
  } else {
    @moon-zk.BlsKzgSetup::from_text(text)
  }
}

///|
fn bls_cli_flag(
  flags : Map[String, String],
  key : String,
) -> String raise @moon-zk.ZkError {
  guard flags.get(key) is Some(value) else {
    raise @moon-zk.ZkError::InvalidInput("missing \{key}")
  }
  value
}

///|
async fn cmd_eip4844(args : Array[String], command : String) -> Int32 {
  let flags : Map[String, String] = Map([])
  let allowed = match command {
    "eip4844-commit" => ["--setup", "--blob"]
    "eip4844-prove" => ["--setup", "--blob", "--commitment", "--z"]
    "eip4844-verify" =>
      ["--setup", "--blob", "--commitment", "--proof", "--z", "--y"]
    _ => ["--commitment"]
  }
  for i = 1; i < args.length(); i = i + 2 {
    let name = args[i]
    if !allowed.contains(name) || flags.contains(name) {
      raise @moon-zk.ZkError::InvalidInput(
        "unexpected or duplicate option \{name}",
      )
    }
    flags[name] = next_flag(args, i, name)
  }
  if command == "eip4844-versioned-hash" {
    let commitment = hex_to_bytes(bls_cli_flag(flags, "--commitment"))
    println(
      @moon-zk.bls_encode_hex(
        @moon-zk.eip4844_kzg_commitment_to_versioned_hash(commitment[:])[:],
      ),
    )
    return 0
  }
  let setup_path = bls_cli_flag(flags, "--setup")
  let blob = match flags.get("--blob") {
    Some(path) => @fs.read_file(path).binary()
    None => b""
  }
  let (operation, input) = match command {
    "eip4844-commit" => {
      let _ = bls_cli_flag(flags, "--blob")
      ("blob_to_kzg_commitment", [blob])
    }
    "eip4844-prove" => {
      let _ = bls_cli_flag(flags, "--blob")
      match (flags.get("--z"), flags.get("--commitment")) {
        (Some(z), None) => ("compute_kzg_proof", [blob, hex_to_bytes(z)])
        (None, Some(c)) => ("compute_blob_kzg_proof", [blob, hex_to_bytes(c)])
        _ =>
          raise @moon-zk.ZkError::InvalidInput(
            "provide either --z or --commitment",
          )
      }
    }
    _ => {
      let c = hex_to_bytes(bls_cli_flag(flags, "--commitment"))
      let p = hex_to_bytes(bls_cli_flag(flags, "--proof"))
      if flags.contains("--blob") {
        if flags.contains("--z") || flags.contains("--y") {
          raise @moon-zk.ZkError::InvalidInput(
            "--blob cannot be combined with --z or --y",
          )
        }
        ("verify_blob_kzg_proof", [blob, c, p])
      } else {
        let z = hex_to_bytes(bls_cli_flag(flags, "--z"))
        let y = hex_to_bytes(bls_cli_flag(flags, "--y"))
        ("verify_kzg_proof", [c, z, y, p])
      }
    }
  }
  let result = bls_cli_kzg(load_bls_setup(setup_path), operation, input)
  match result {
    String(hex) => {
      println(hex)
      0
    }
    True => {
      println("VALID")
      0
    }
    False => {
      println("INVALID")
      1
    }
    _ => {
      println(result.stringify())
      0
    }
  }
}

///|
fn bls_hex_json(value : Bytes) -> Json {
  Json::string(@moon-zk.bls_encode_hex(value[:]))
}

///|
fn bls_cli_kzg(
  setup : @moon-zk.BlsKzgSetup,
  op : String,
  args : Array[Bytes],
) -> Json raise @moon-zk.ZkError {
  match (op, args) {
    ("blob_to_kzg_commitment", [blob]) =>
      bls_hex_json(@moon-zk.eip4844_blob_to_kzg_commitment(setup, blob[:]))
    ("compute_kzg_proof", [blob, z]) => {
      let (proof, y) = @moon-zk.eip4844_compute_kzg_proof(setup, blob[:], z[:])
      Json::array([bls_hex_json(proof), bls_hex_json(y)])
    }
    ("verify_kzg_proof", [commitment, z, y, proof]) =>
      Json::boolean(
        @moon-zk.eip4844_verify_kzg_proof(
          setup,
          commitment[:],
          z[:],
          y[:],
          proof[:],
        ),
      )
    ("compute_blob_kzg_proof", [blob, commitment]) =>
      bls_hex_json(
        @moon-zk.eip4844_compute_blob_kzg_proof(setup, blob[:], commitment[:]),
      )
    ("verify_blob_kzg_proof", [blob, commitment, proof]) =>
      Json::boolean(
        @moon-zk.eip4844_verify_blob_kzg_proof(
          setup,
          blob[:],
          commitment[:],
          proof[:],
        ),
      )
    _ =>
      raise @moon-zk.ZkError::InvalidInput("invalid KZG operation or arguments")
  }
}

///|
fn bls_json_bytes(value : Json) -> Bytes raise @moon-zk.ZkError {
  guard value is String(hex) else {
    raise @moon-zk.ZkError::InvalidInput("expected a hex string")
  }
  hex_to_bytes(hex)
}

///|
fn bls_vector_request(
  case : Json,
  setup : @moon-zk.BlsKzgSetup?,
) -> Json raise @moon-zk.ZkError {
  guard case is Array([String(op), .. args]) else {
    raise @moon-zk.ZkError::InvalidInput("expected an operation and arguments")
  }
  match (op, args) {
    ("eip2537", [String(address), payload]) => {
      let input = bls_json_bytes(payload)
      bls_hex_json(
        @moon-zk.eip2537_precompile(bls_cli_address(address), input[:]),
      )
    }
    ("field", [String(field), a, b, String(power)]) =>
      bls_oracle_field(
        field,
        bls_json_bytes(a)[:],
        bls_json_bytes(b)[:],
        parse_int_arg("frobenius power", power),
      )
    ("sha256", [payload]) =>
      bls_hex_json(@moon-zk.sha256(bls_json_bytes(payload)[:]))
    ("versioned_hash", [commitment]) =>
      bls_hex_json(
        @moon-zk.eip4844_kzg_commitment_to_versioned_hash(
          bls_json_bytes(commitment)[:],
        ),
      )
    ("verify_blob_kzg_proof_batch", [Array(b), Array(c), Array(p)]) => {
      guard setup is Some(setup) else {
        raise @moon-zk.ZkError::InvalidInput(
          "this operation requires a trusted setup",
        )
      }
      Json::boolean(
        @moon-zk.eip4844_verify_blob_kzg_proof_batch(
          setup,
          b.map(bls_json_bytes),
          c.map(bls_json_bytes),
          p.map(bls_json_bytes),
        ),
      )
    }
    _ =>
      match setup {
        Some(s) => bls_cli_kzg(s, op, args.to_owned().map(bls_json_bytes))
        None =>
          raise @moon-zk.ZkError::InvalidInput(
            "this operation requires a trusted setup",
          )
      }
  }
}

///|
// Run file-based conformance batches while loading the setup only once.
async fn cmd_bls_vectors(args : Array[String]) -> Int32 {
  let (path, setup) = match args {
    [_, path] => (path, None)
    [_, path, "--setup", setup_path] => (path, Some(load_bls_setup(setup_path)))
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "bls-vectors INPUT.json [--setup PATH]",
      )
  }
  guard @json.parse(@fs.read_file(path).text()) is Array(cases) else {
    raise @moon-zk.ZkError::InvalidInput(
      "expected a JSON array of vector requests",
    )
  }
  for case in cases {
    let result = Json::object({ "result": bls_vector_request(case, setup) }) catch {
      err =>
        Json::object({ "error": Json::string(@moon-zk.error_message(err)) })
    }
    println(result.stringify())
  }
  0
}
