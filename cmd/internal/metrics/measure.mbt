///|
fn[T] timed(f : () -> T raise @zk.ZkError) -> (T, Double) raise @zk.ZkError {
  let start = @bench.monotonic_clock_start()
  let value = f()
  (value, @bench.monotonic_clock_end(start) / 1000.0)
}

///|
// Fixed blinding for reproducibility only. Never export these proofs.
fn[K, F, V, P] sample(
  data : Bytes,
  raw : Bytes,
  decode : (BytesView) -> K raise @zk.ZkError,
  witness : (BytesView) -> Array[F] raise @zk.ZkError,
  verifier : (K) -> V,
  count : (V) -> Int32,
  prove : (K, Array[F], BytesView) -> P raise @zk.ZkError,
  verify : (V, Array[F], P) -> Bool,
  encode : (P) -> Json,
) -> Json raise @zk.ZkError {
  let w = witness(raw[:])
  let entropy = Bytes::makei(1024, i => (1 + i / 32).to_byte())
  let (key, load) = timed(() => decode(data[:]))
  let vk = verifier(key)
  let public = w[1:1 + count(vk)].to_owned()
  let (proof, p) = timed(() => prove(key, w, entropy[:]))
  let (valid, v) = timed(() => verify(vk, public, proof))
  guard valid else { raise @zk.ZkError::InvalidProof("benchmark self-check") }
  let digest = @zk.sha256(@utf8.encode(encode(proof).stringify())[:])
  {
    "load": Json::number(load),
    "prove": Json::number(p),
    "verify": Json::number(v),
    "sha256": Json::string(@zk.bls_encode_hex(digest[:])),
  }
}

///|
fn availability(text : String, blob : Bytes) -> Json raise @zk.ZkError {
  let (setup, load) = timed(() => @zk.BlsKzgSetup::from_text(text))
  let (cm, commit) = timed(() => {
    @zk.eip4844_blob_to_kzg_commitment(setup, blob[:])
  })
  let (proof, prove) = timed(() => {
    @zk.eip4844_compute_blob_kzg_proof(setup, blob[:], cm[:])
  })
  let (valid, verify) = timed(() => {
    @zk.eip4844_verify_blob_kzg_proof(setup, blob[:], cm[:], proof[:])
  })
  guard valid else { raise @zk.ZkError::InvalidProof("blob verification") }
  let ((cells, proofs), compute) = timed(() => {
    @zk.eip7594_compute_cells_and_kzg_proofs(setup, blob[:])
  })
  let indices = Array::makei(64, i => (2 * i + 1).to_uint64())
  indices.insert(32, 64UL)
  let available = indices.map(i => cells[i.to_int()])
  let received = indices.map(i => proofs[i.to_int()])
  let expected = Array::make(65, cm)
  let (ok, auth) = timed(() => {
    @zk.eip7594_verify_cell_kzg_proof_batch(
      setup, expected, indices, available, received,
    )
  })
  guard ok else { raise @zk.ZkError::InvalidProof("cell authentication") }
  let ((restored, recovered), recover) = timed(() => {
    @zk.eip7594_recover_cells_and_kzg_proofs(setup, indices, available)
  })
  guard restored == cells && recovered == proofs else {
    raise @zk.ZkError::InvalidProof("cell recovery")
  }
  let bytes = Buffer()
  bytes.write_bytesview(proof[:])
  for p in recovered {
    bytes.write_bytesview(p[:])
  }
  {
    "load": Json::number(load),
    "commit": Json::number(commit),
    "prove": Json::number(prove),
    "verify": Json::number(verify),
    "compute": Json::number(compute),
    "auth": Json::number(auth),
    "recover": Json::number(recover),
    "sha256": Json::string(
      @zk.bls_encode_hex(@zk.sha256(bytes.to_bytes()[:])[:]),
    ),
  }
}

///|
pub fn measure(
  mode : Bytes,
  key : Bytes,
  input : Bytes,
) -> String raise @zk.ZkError {
  let result = match mode {
    b"bn128-groth16" =>
      sample(
        key,
        input,
        @zk.zkey_from_bytes,
        @zk.decode_iden3_wtns,
        @zk.zkey_verification_key,
        vk => vk.ic.length() - 1,
        @zk.groth16_prove_zkey,
        (vk, x, p) => @zk.groth16_verify(vk, x, p) catch { _ => false },
        @zk.proof_to_snarkjs_json,
      )
    b"bn128-plonk" =>
      sample(
        key,
        input,
        @zk.plonk_zkey_from_bytes,
        @zk.decode_iden3_wtns,
        @zk.plonk_zkey_verification_key,
        vk => vk.num_public,
        @zk.plonk_prove_zkey,
        @zk.plonk_verify,
        @zk.plonk_proof_to_snarkjs_json,
      )
    b"bls12381-groth16" =>
      sample(
        key,
        input,
        @zk.bls_zkey_from_bytes,
        @zk.bls_decode_iden3_wtns,
        @zk.bls_zkey_verification_key,
        vk => vk.ic.length() - 1,
        @zk.bls_groth16_prove_zkey,
        (vk, x, p) => @zk.bls_groth16_verify(vk, x, p) catch { _ => false },
        @zk.bls_proof_to_snarkjs_json,
      )
    b"bls12381-plonk" =>
      sample(
        key,
        input,
        @zk.bls_plonk_zkey_from_bytes,
        @zk.bls_decode_iden3_wtns,
        @zk.bls_plonk_zkey_verification_key,
        vk => vk.num_public,
        @zk.bls_plonk_prove_zkey,
        @zk.bls_plonk_verify,
        @zk.bls_plonk_proof_to_snarkjs_json,
      )
    b"bn128-batch" | b"bls12381-batch" =>
      batch(
        mode == b"bls12381-batch",
        @utf8.decode_lossy(key[:]),
        Some(input == b"batch-first"),
      )
    b"blob" => availability(@utf8.decode_lossy(key[:]), input)
    _ => raise @zk.ZkError::InvalidInput("unknown benchmark")
  }
  result.stringify()
}

///|
// Each item contains the three standard snarkjs JSON documents in order.
fn[V, F, P] batch_sample(
  raw : String,
  batch_first : Bool?,
  vk : (String) -> V raise @zk.ZkError,
  inputs : (String) -> Array[F] raise @zk.ZkError,
  proof : (String) -> P raise @zk.ZkError,
  single : (V, Array[F], P) -> Bool,
  verify : (Array[(V, Array[F], P)]) -> Bool,
) -> Json raise @zk.ZkError {
  let parsed = @json.parse(raw, reject_duplicate_keys=true) catch {
    _ => raise @zk.ZkError::InvalidJson("invalid batch JSON")
  }
  guard parsed is Array(rows) else {
    raise @zk.ZkError::InvalidJson("expected batch array")
  }
  let items = []
  for row in rows {
    guard row is Array([v, x, p]) else {
      raise @zk.ZkError::InvalidJson("expected [vk,public,proof]")
    }
    items.push((vk(v.stringify()), inputs(x.stringify()), proof(p.stringify())))
  }
  guard batch_first is Some(first) else { return Json::boolean(verify(items)) }
  guard items.length() == 8 else {
    raise @zk.ZkError::InvalidInput("expected eight proofs")
  }
  fn individual() -> Bool {
    for (v, x, p) in items {
      if !single(v, x, p) {
        return false
      }
    }
    true
  }
  fn combined() -> Bool {
    verify(items)
  }
  // Warm both code paths before alternating the order of timed samples.
  guard individual() && combined() else {
    raise @zk.ZkError::InvalidProof("batch warmup")
  }
  let (a, ta) = timed(() => if first { combined() } else { individual() })
  let (b, tb) = timed(() => if first { individual() } else { combined() })
  guard a && b else { raise @zk.ZkError::InvalidProof("batch benchmark") }
  {
    "individual": Json::number(if first { tb } else { ta }),
    "batch": Json::number(if first { ta } else { tb }),
    "sha256": Json::string(
      @zk.bls_encode_hex(@zk.sha256(@utf8.encode(raw)[:])[:]),
    ),
  }
}

///|
pub fn batch(
  bls : Bool,
  raw : String,
  batch_first : Bool?,
) -> Json raise @zk.ZkError {
  if bls {
    batch_sample(
      raw, batch_first, @zk.bls_plonk_vk_from_snarkjs_str, @zk.bls_public_inputs_from_snarkjs_str,
      @zk.bls_plonk_proof_from_snarkjs_str, @zk.bls_plonk_verify, @zk.bls_plonk_verify_batch,
    )
  } else {
    batch_sample(
      raw, batch_first, @zk.plonk_vk_from_snarkjs_str, @zk.public_inputs_from_snarkjs_str,
      @zk.plonk_proof_from_snarkjs_str, @zk.plonk_verify, @zk.plonk_verify_batch,
    )
  }
}
