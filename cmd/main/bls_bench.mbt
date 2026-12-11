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
        }),
      )
    }
  }
  println(Json::array(rows).stringify())
  0
}
