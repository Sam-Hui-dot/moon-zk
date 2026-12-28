///|
async fn prove_batch(
  curve : String,
  protocol : String,
  path : String,
  manifest : String,
  dir : String,
) -> Int32 {
  for arg in [path, manifest, dir] {
    guard !arg.is_empty() && !arg.has_prefix("--") else {
      raise @moon-zk.ZkError::InvalidInput(usage)
    }
  }
  guard @json.parse(@fs.read_file(manifest).text()) is Array(paths) &&
    !paths.is_empty() else {
    raise @moon-zk.ZkError::InvalidInput(
      "expected a non-empty array of witness paths",
    )
  }
  let data = @fs.read_file(path).binary()
  let (key, load) = timed_ms(() => @prover.load(curve, protocol, data))
  let rows = []
  let artifacts = []
  let mut total = load
  for i, item in paths {
    guard item is String(file) && !file.is_empty() else {
      raise @moon-zk.ZkError::InvalidInput("witness \{i+1}: expected a path")
    }
    let (proof, signals, p, v, _, _) = try {
      let bytes = @fs.read_file(file).binary()
      key.prove(bytes, os_entropy())
    } catch {
      err =>
        raise @moon-zk.ZkError::InvalidInput(
          "witness \{i+1}: \{@moon-zk.error_message(err)}",
        )
    }
    total += p + v
    artifacts.push((proof, signals))
    rows.push(
      Json::object({
        "index": Json::number((i + 1).to_double()),
        "verified": Json::boolean(true),
        "prove_ms": Json::number(p),
        "verify_ms": Json::number(v),
      }),
    )
  }
  // Defer every write until all witnesses have passed verification.
  @fs.mkdir(dir, recursive=true)
  @fs.write_file(
    "\{dir}/verification_key.json",
    key.verification_key().stringify(),
    create_mode=CreateNew,
  )
  for i, pair in artifacts {
    let folder = "\{dir}/\{i+1}"
    @fs.mkdir(folder, recursive=false)
    @fs.write_file(
      "\{folder}/proof.json",
      pair.0.stringify(),
      create_mode=CreateNew,
    )
    @fs.write_file(
      "\{folder}/public.json",
      pair.1.stringify(),
      create_mode=CreateNew,
    )
  }
  println(
    Json::object({
      "curve": Json::string(curve),
      "protocol": Json::string(protocol),
      "key_load_ms": Json::number(load),
      "results": Json::array(rows),
      "total_ms": Json::number(total),
      "per_proof_ms": Json::number(total / rows.length().to_double()),
    }).stringify(),
  )
  0
}
