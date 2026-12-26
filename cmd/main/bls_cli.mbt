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
    [_, op, "--file", path] if !path.has_prefix("--") =>
      (op, @moon-zk.bls_decode_hex(@fs.read_file(path).text()))
    [_, op, hex] => (op, @moon-zk.bls_decode_hex(hex))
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
  parse_bls_setup(@fs.read_file(path).text())
}

///|
fn parse_bls_setup(
  text : String,
) -> @moon-zk.BlsKzgSetup raise @moon-zk.ZkError {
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
    flags[name] = next_flag(args, i)
  }
  if command == "eip4844-versioned-hash" {
    let commitment = @moon-zk.bls_decode_hex(
      bls_cli_flag(flags, "--commitment"),
    )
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
        (Some(z), None) =>
          ("compute_kzg_proof", [blob, @moon-zk.bls_decode_hex(z)])
        (None, Some(c)) =>
          ("compute_blob_kzg_proof", [blob, @moon-zk.bls_decode_hex(c)])
        _ =>
          raise @moon-zk.ZkError::InvalidInput(
            "provide either --z or --commitment",
          )
      }
    }
    _ => {
      let c = @moon-zk.bls_decode_hex(bls_cli_flag(flags, "--commitment"))
      let p = @moon-zk.bls_decode_hex(bls_cli_flag(flags, "--proof"))
      if flags.contains("--blob") {
        if flags.contains("--z") || flags.contains("--y") {
          raise @moon-zk.ZkError::InvalidInput(
            "--blob cannot be combined with --z or --y",
          )
        }
        ("verify_blob_kzg_proof", [blob, c, p])
      } else {
        let z = @moon-zk.bls_decode_hex(bls_cli_flag(flags, "--z"))
        let y = @moon-zk.bls_decode_hex(bls_cli_flag(flags, "--y"))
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
fn bls_cli_key(hex : String) -> @moon-zk.BlsFr raise @moon-zk.ZkError {
  @moon-zk.BlsFr::from_be_bytes(@moon-zk.bls_decode_hex(hex)[:])
}

///|
fn cmd_bls_signature(args : Array[String]) -> Int32 raise @moon-zk.ZkError {
  let result = match args {
    ["bls-pubkey", sk] => bls_hex_json(@moon-zk.bls_sk_to_pk(bls_cli_key(sk)))
    ["bls-sign", sk, message] =>
      bls_hex_json(
        @moon-zk.bls_sign(bls_cli_key(sk), @moon-zk.bls_decode_hex(message)[:]),
      )
    ["bls-verify", pk, message, signature] =>
      Json::boolean(
        @moon-zk.bls_verify(
          @moon-zk.bls_decode_hex(pk)[:],
          @moon-zk.bls_decode_hex(message)[:],
          @moon-zk.bls_decode_hex(signature)[:],
        ),
      )
    ["bls-aggregate", .. signatures] =>
      bls_hex_json(
        @moon-zk.bls_aggregate(
          signatures.to_owned().map(@moon-zk.bls_decode_hex),
        ),
      )
    ["bls-fast-aggregate-verify", message, signature, .. pks] =>
      Json::boolean(
        @moon-zk.bls_fast_aggregate_verify(
          pks.to_owned().map(@moon-zk.bls_decode_hex),
          @moon-zk.bls_decode_hex(message)[:],
          @moon-zk.bls_decode_hex(signature)[:],
        ),
      )
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "invalid BLS signature command arguments; see help",
      )
  }
  match result {
    True => {
      println("VALID")
      0
    }
    False => {
      println("INVALID")
      1
    }
    String(hex) => {
      println(hex)
      0
    }
    _ => abort("unexpected BLS CLI result")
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
  @moon-zk.bls_decode_hex(hex)
}

///|
fn bls_json_cell_index(value : Json) -> UInt64 raise @moon-zk.ZkError {
  // A Double can round a fractional JSON token to an in-range integer.
  guard value is Number(_, repr=Some(raw)) &&
    raw.length() <= 3 &&
    raw.iter().all(c => c >= '0' && c <= '9') else {
    raise @moon-zk.ZkError::InvalidInput(
      "expected an unsigned integer cell index",
    )
  }
  let index = @string.parse_uint64(raw) catch {
    _ => raise @moon-zk.ZkError::InvalidInput("invalid cell index")
  }
  guard index < @moon-zk.eip7594_cells_per_ext_blob.to_uint64() else {
    raise @moon-zk.ZkError::InvalidInput("cell index out of range")
  }
  index
}

///|
fn bls_json_cell_outputs(cells : Array[Bytes], proofs : Array[Bytes]) -> Json {
  Json::array([
    Json::array(cells.map(bls_hex_json)),
    Json::array(proofs.map(bls_hex_json)),
  ])
}

///|
fn bls_cli_cells(
  setup : @moon-zk.BlsKzgSetup,
  operation : String,
  args : ArrayView[Json],
) -> Json raise @moon-zk.ZkError {
  match (operation, args) {
    ("compute_cells", [blob]) =>
      Json::array(
        @moon-zk.eip7594_compute_cells(setup, bls_json_bytes(blob)[:]).map(
          bls_hex_json,
        ),
      )
    ("compute_cells_and_kzg_proofs", [blob]) => {
      let (cells, proofs) = @moon-zk.eip7594_compute_cells_and_kzg_proofs(
        setup,
        bls_json_bytes(blob)[:],
      )
      bls_json_cell_outputs(cells, proofs)
    }
    ("recover_cells_and_kzg_proofs", [Array(indices), Array(cells)]) => {
      let (cells, proofs) = @moon-zk.eip7594_recover_cells_and_kzg_proofs(
        setup,
        indices.map(bls_json_cell_index),
        cells.map(bls_json_bytes),
      )
      bls_json_cell_outputs(cells, proofs)
    }
    (
      "verify_cell_kzg_proof_batch",
      [Array(commitments), Array(indices), Array(cells), Array(proofs)],
    ) =>
      Json::boolean(
        @moon-zk.eip7594_verify_cell_kzg_proof_batch(
          setup,
          commitments.map(bls_json_bytes),
          indices.map(bls_json_cell_index),
          cells.map(bls_json_bytes),
          proofs.map(bls_json_bytes),
        ),
      )
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "invalid PeerDAS operation or arguments",
      )
  }
}

///|
fn bls_parse_requests(
  input : String,
  reject_duplicate_keys~ : Bool,
) -> Json raise {
  @json.parse(input, reject_duplicate_keys~, preserve_number_repr=true)
}

///|
async fn cmd_eip7594(args : Array[String], command : String) -> Int32 {
  let flags : Map[String, String] = Map([])
  let input_key = if command == "eip7594-cells" { "--blob" } else { "--input" }
  let mut cells_only = false
  let mut i = 1
  while i < args.length() {
    let key = args[i]
    if key == "--cells-only" && command == "eip7594-cells" && !cells_only {
      cells_only = true
      i = i + 1
    } else {
      if (key != input_key && key != "--setup") || flags.contains(key) {
        raise @moon-zk.ZkError::InvalidInput(
          "unexpected or duplicate option \{key}",
        )
      }
      flags[key] = next_flag(args, i)
      i = i + 2
    }
  }
  let path = bls_cli_flag(flags, input_key)
  let setup = load_bls_setup(bls_cli_flag(flags, "--setup"))
  if command == "eip7594-cells" {
    let blob = @fs.read_file(path).binary()
    if cells_only {
      println(
        Json::array(
          @moon-zk.eip7594_compute_cells(setup, blob[:]).map(bls_hex_json),
        ).stringify(),
      )
    } else {
      let (cells, proofs) = @moon-zk.eip7594_compute_cells_and_kzg_proofs(
        setup,
        blob[:],
      )
      println(bls_json_cell_outputs(cells, proofs).stringify())
    }
    return 0
  }
  guard bls_parse_requests(
      @fs.read_file(path).text(),
      reject_duplicate_keys=true,
    )
    is Object(fields) else {
    raise @moon-zk.ZkError::InvalidInput(
      "expected a JSON object with PeerDAS inputs",
    )
  }
  let keys = if command == "eip7594-recover" {
    ["cell_indices", "cells"]
  } else {
    ["commitments", "cell_indices", "cells", "proofs"]
  }
  let inputs = keys.map(key => {
    guard fields.get(key) is Some(value) else {
      raise @moon-zk.ZkError::InvalidInput("missing JSON field \{key}")
    }
    value
  })
  if command == "eip7594-recover" {
    println(
      bls_cli_cells(setup, "recover_cells_and_kzg_proofs", inputs[:]).stringify(),
    )
    return 0
  }
  if bls_cli_cells(setup, "verify_cell_kzg_proof_batch", inputs[:]) is True {
    println("VALID")
    0
  } else {
    println("INVALID")
    1
  }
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
    ("expand_message_xmd", [msg, dst, Number(length, ..)]) =>
      bls_hex_json(
        @moon-zk.sha256_expand_message_xmd(
          bls_json_bytes(msg)[:],
          bls_json_bytes(dst)[:],
          length.to_int(),
        ),
      )
    ("hash_to_g2", [msg, dst]) =>
      bls_hex_json(
        @moon-zk.bls_hash_to_g2(bls_json_bytes(msg)[:], bls_json_bytes(dst)[:]).to_eip2537_bytes(),
      )
    ("key_gen", [ikm, info]) =>
      bls_hex_json(
        @moon-zk.bls_key_gen(
          bls_json_bytes(ikm)[:],
          key_info=bls_json_bytes(info)[:],
        ).to_be_bytes(),
      )
    ("pop_prove", [String(sk)]) =>
      bls_hex_json(@moon-zk.bls_pop_prove(bls_cli_key(sk)))
    ("pop_verify", [pk, proof]) =>
      Json::boolean(
        @moon-zk.bls_pop_verify(bls_json_bytes(pk)[:], bls_json_bytes(proof)[:]),
      )
    ("sign", [String(sk), msg]) =>
      bls_hex_json(@moon-zk.bls_sign(bls_cli_key(sk), bls_json_bytes(msg)[:]))
    ("verify", [pk, msg, sig]) =>
      Json::boolean(
        @moon-zk.bls_verify(
          bls_json_bytes(pk)[:],
          bls_json_bytes(msg)[:],
          bls_json_bytes(sig)[:],
        ),
      )
    ("aggregate", [Array(signatures)]) =>
      bls_hex_json(@moon-zk.bls_aggregate(signatures.map(bls_json_bytes)))
    ("fast_aggregate_verify", [Array(pks), msg, sig]) =>
      Json::boolean(
        @moon-zk.bls_fast_aggregate_verify(
          pks.map(bls_json_bytes),
          bls_json_bytes(msg)[:],
          bls_json_bytes(sig)[:],
        ),
      )
    ("eth_fast_aggregate_verify", [Array(pks), msg, sig]) =>
      Json::boolean(
        @moon-zk.bls_eth_fast_aggregate_verify(
          pks.map(bls_json_bytes),
          bls_json_bytes(msg)[:],
          bls_json_bytes(sig)[:],
        ),
      )
    ("aggregate_verify", [Array(pks), Array(msgs), sig]) =>
      Json::boolean(
        @moon-zk.bls_aggregate_verify(
          pks.map(bls_json_bytes),
          msgs.map(bls_json_bytes),
          bls_json_bytes(sig)[:],
        ),
      )
    ("eth_aggregate_pubkeys", [Array(pks)]) =>
      bls_hex_json(@moon-zk.bls_eth_aggregate_pubkeys(pks.map(bls_json_bytes)))
    ("batch_verify", [Array(pks), Array(msgs), Array(sigs), entropy]) =>
      Json::boolean(
        @moon-zk.bls_batch_verify(
          pks.map(bls_json_bytes),
          msgs.map(bls_json_bytes),
          sigs.map(bls_json_bytes),
          bls_json_bytes(entropy)[:],
        ),
      )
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
    (
      "compute_cells"
      | "compute_cells_and_kzg_proofs"
      | "recover_cells_and_kzg_proofs"
      | "verify_cell_kzg_proof_batch",
      _,
    ) => {
      guard setup is Some(setup) else {
        raise @moon-zk.ZkError::InvalidInput(
          "this operation requires a trusted setup",
        )
      }
      bls_cli_cells(setup, op, args)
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
    [_, path, "--setup", setup_path] if !setup_path.has_prefix("--") =>
      (path, Some(load_bls_setup(setup_path)))
    _ =>
      raise @moon-zk.ZkError::InvalidInput(
        "bls-vectors INPUT.json [--setup PATH]",
      )
  }
  guard bls_parse_requests(
      @fs.read_file(path).text(),
      reject_duplicate_keys=false,
    )
    is Array(cases) else {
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
