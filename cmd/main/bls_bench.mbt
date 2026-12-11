///|
async fn cmd_bench_bls(args : Array[String]) -> Int32 {
  guard args is [_, setup_path, blob_path, msm_path, samples] else {
    raise @moon-zk.ZkError::InvalidInput("bench-bls SETUP BLOB MSM ITERS")
  }
  let samples = parse_int_arg("ITERS", samples)
  if samples < 1 {
    raise @moon-zk.ZkError::InvalidInput("ITERS must be positive")
  }
  let setup = load_bls_setup(setup_path)
  let blob = @fs.read_file(blob_path).binary()
  let msm = @fs.read_file(msm_path).binary()
  let p = @moon-zk.BlsG1::generator()
  let q = @moon-zk.BlsG2::generator()
  let message = b"moon-zk Beacon BLS benchmark"
  let sk = @moon-zk.bls_key_gen(Bytes::make(32, b'\x42')[:])
  let pk = @moon-zk.bls_sk_to_pk(sk)
  let keys = Array::makei(128, i => {
    @moon-zk.bls_key_gen(Bytes::make(32, i.to_byte())[:])
  })
  let pks = keys.map(@moon-zk.bls_sk_to_pk)
  let signatures = keys.map(key => @moon-zk.bls_sign(key, message[:]))
  let aggregate = @moon-zk.bls_aggregate(signatures)
  let indices = Array::makei(64, i => (2 * i).to_uint64())
  let rows : Array[Json] = []
  for i in 0..<=samples {
    let (pairing, pairing_ms) = timed_ms(() => @moon-zk.bls_pairing(p, q))
    let (msm_output, msm_ms) = timed_ms(() => @moon-zk.eip2537_g1_msm(msm[:]))
    let (commitment, commit_ms) = timed_ms(() => {
      @moon-zk.eip4844_blob_to_kzg_commitment(setup, blob[:])
    })
    let (proof, proof_ms) = timed_ms(() => {
      @moon-zk.eip4844_compute_blob_kzg_proof(setup, blob[:], commitment[:])
    })
    let (verified, verify_ms) = timed_ms(() => {
      @moon-zk.eip4844_verify_blob_kzg_proof(
        setup,
        blob[:],
        commitment[:],
        proof[:],
      )
    })
    let (signature, sign_ms) = timed_ms(() => @moon-zk.bls_sign(sk, message[:]))
    let (sig_verified, sig_verify_ms) = timed_ms(() => {
      @moon-zk.bls_verify(pk[:], message[:], signature[:])
    })
    let (aggregate_verified, fast_aggregate_ms) = timed_ms(() => {
      @moon-zk.bls_fast_aggregate_verify(pks, message[:], aggregate[:])
    })
    let ((cells, cell_proofs), cell_compute_ms) = timed_ms(() => {
      @moon-zk.eip7594_compute_cells_and_kzg_proofs(setup, blob[:])
    })
    let available = Array::makei(64, i => cells[2 * i])
    let available_proofs = Array::makei(64, i => cell_proofs[2 * i])
    let commitments = Array::make(64, commitment)
    let ((recovered, recovered_proofs), cell_recover_ms) = timed_ms(() => {
      @moon-zk.eip7594_recover_cells_and_kzg_proofs(setup, indices, available)
    })
    let (cells_verified, cell_verify_ms) = timed_ms(() => {
      @moon-zk.eip7594_verify_cell_kzg_proof_batch(
        setup, commitments, indices, available, available_proofs,
      )
    })
    if recovered != cells || recovered_proofs != cell_proofs || !cells_verified {
      raise @moon-zk.ZkError::InvalidProof("invalid PeerDAS benchmark result")
    }
    if !sig_verified || !aggregate_verified {
      raise @moon-zk.ZkError::InvalidProof(
        "invalid BLS signature benchmark result",
      )
    }
    if pairing.is_one() || !verified || msm_output.length() != 128 {
      raise @moon-zk.ZkError::InvalidProof("invalid BLS benchmark result")
    }
    if i != 0 {
      rows.push(
        Json::object({
          "pairing": Json::number(pairing_ms),
          "g1_msm": Json::number(msm_ms),
          "blob_commit": Json::number(commit_ms),
          "blob_prove": Json::number(proof_ms),
          "blob_verify": Json::number(verify_ms),
          "bls_sign": Json::number(sign_ms),
          "bls_verify": Json::number(sig_verify_ms),
          "bls_fast_aggregate_verify": Json::number(fast_aggregate_ms),
          "cell_compute": Json::number(cell_compute_ms),
          "cell_recover_64": Json::number(cell_recover_ms),
          "cell_verify_64": Json::number(cell_verify_ms),
        }),
      )
    }
  }
  println(Json::array(rows).stringify())
  0
}
