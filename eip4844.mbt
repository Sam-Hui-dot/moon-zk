///|
let bls_blob_challenge_domain : Bytes = b"FSBLOBVERIFY_V1_"

///|
let bls_batch_challenge_domain : Bytes = b"RCKZGBATCH___V1_"

///|
let bls_blob_inverse_width : BlsFr = BlsFr::from_u64(4096UL).inv().unwrap()

///|
let bls_blob_roots : Array[BlsFr] = {
  let powers = bls_fr_powers(
    BlsFr::root_of_unity(12) catch {
      _ => abort("invalid blob domain")
    },
    4096,
  )
  Array::makei(4096, i => powers[bls_reverse_blob_index(i)])
}

///|
fn bls_blob_fields(blob : BytesView) -> Array[BlsFr] raise ZkError {
  bls_require_size(blob, eip4844_bytes_per_blob, "Deneb blob")
  let fields : Array[BlsFr] = Array(capacity=eip4844_field_elements_per_blob)
  for i in 0..<eip4844_field_elements_per_blob {
    fields.push(BlsFr::from_be_bytes(blob[i * 32:(i + 1) * 32]))
  }
  fields
}

///|
fn bls_write_uint64_be(out : Buffer, value : UInt64) -> Unit {
  for i = 7; i >= 0; i = i - 1 {
    out.write_byte((value >> (i * 8)).to_byte())
  }
}

///|
fn bls_hash_to_scalar(payload : BytesView) -> BlsFr {
  let digest = sha256(payload)
  // The digest is always exactly 32 bytes and is reduced modulo r.
  let scalar = U256::from_be_bytes(digest[:]) catch {
    _ => abort("invalid SHA-256 digest length")
  }
  BlsFr::from_u256_mod(scalar)
}

///|
fn bls_blob_challenge(blob : BytesView, commitment : BytesView) -> BlsFr {
  let transcript = Buffer()
  transcript.write_bytesview(bls_blob_challenge_domain[:])
  bls_write_uint64_be(transcript, 0UL)
  bls_write_uint64_be(transcript, eip4844_field_elements_per_blob.to_uint64())
  transcript.write_bytesview(blob)
  transcript.write_bytesview(commitment)
  bls_hash_to_scalar(transcript.to_bytes()[:])
}

///|
// Returns y, the inverses of (z - omega_i), and the evaluation index if
// z is in the domain. The corresponding zero denominator stays zero.
fn bls_evaluate_blob(
  polynomial : Array[BlsFr],
  z : BlsFr,
) -> (BlsFr, Array[BlsFr], Int32?) {
  let mut index = None
  let inverses = Array::makei(eip4844_field_elements_per_blob, i => {
    let root = bls_blob_roots[i]
    if root == z {
      index = Some(i)
    }
    z.sub(root)
  })
  batch_invert(
    inverses,
    BlsFr::one(),
    scalar => scalar.is_zero(),
    (a, b) => a.mul(b),
    scalar => scalar.inv(),
  )
  if index is Some(i) {
    return (polynomial[i], inverses, index)
  }
  let mut sum = BlsFr::zero()
  for i, value in polynomial {
    sum = sum.add(value.mul(bls_blob_roots[i]).mul(inverses[i]))
  }
  let vanishing = z.pow(U256::from_u64(4096UL)).sub(BlsFr::one())
  (sum.mul(vanishing).mul(bls_blob_inverse_width), inverses, None)
}

///|
fn BlsKzgSetup::commit_evaluations(
  self : BlsKzgSetup,
  values : Array[BlsFr],
) -> Bytes raise ZkError {
  bls_g1_msm_raw(self.g1_lagrange, values, subgroup=true)
  .to_affine()
  .to_compressed()
}

///|
fn BlsKzgSetup::open_evaluations(
  self : BlsKzgSetup,
  values : Array[BlsFr],
  z : BlsFr,
) -> (Bytes, BlsFr) raise ZkError {
  let (y, inverses, index) = bls_evaluate_blob(values, z)
  let quotient = Array::makei(values.length(), i => {
    y.sub(values[i]).mul(inverses[i])
  })
  if index is Some(j) {
    // At z = omega_j, q(z) = f'(z). The j-th summand is zero already.
    let mut derivative = BlsFr::zero()
    for i, q in quotient {
      derivative = derivative.sub(q.mul(bls_blob_roots[i]))
    }
    quotient[j] = derivative.mul(z.inv().unwrap())
  }
  (self.commit_evaluations(quotient), y)
}

///|
fn BlsKzgSetup::verify_evaluation(
  self : BlsKzgSetup,
  commitment : BlsG1,
  z : BlsFr,
  y : BlsFr,
  proof : BlsG1,
) -> Bool {
  let tau_minus_z = self.g2_monomial[1]
    .to_projective()
    .sub(BlsG2::generator().to_projective().mul_subgroup(z.to_u256()))
  let c_minus_y = commitment
    .to_projective()
    .sub(BlsG1::generator().to_projective().mul_subgroup(y.to_u256()))
  bls_pairing_check([
    (c_minus_y.to_affine(), BlsG2::generator()),
    (proof.neg(), tau_minus_z.to_affine()),
  ])
}

///|
/// Commit to a Deneb blob of 4096 canonical big-endian Fr values.
pub fn eip4844_blob_to_kzg_commitment(
  setup : BlsKzgSetup,
  blob : BytesView,
) -> Bytes raise ZkError {
  setup.commit_evaluations(bls_blob_fields(blob))
}

///|
/// Open the blob polynomial at z, returning the compressed proof and canonical y.
pub fn eip4844_compute_kzg_proof(
  setup : BlsKzgSetup,
  blob : BytesView,
  z : BytesView,
) -> (Bytes, Bytes) raise ZkError {
  let (proof, y) = setup.open_evaluations(
    bls_blob_fields(blob),
    BlsFr::from_be_bytes(z),
  )
  (proof, y.to_be_bytes())
}

///|
/// Verify the KZG claim that the committed polynomial evaluates to y at z.
pub fn eip4844_verify_kzg_proof(
  setup : BlsKzgSetup,
  commitment : BytesView,
  z : BytesView,
  y : BytesView,
  proof : BytesView,
) -> Bool raise ZkError {
  setup.verify_evaluation(
    BlsG1::from_compressed(commitment),
    BlsFr::from_be_bytes(z),
    BlsFr::from_be_bytes(y),
    BlsG1::from_compressed(proof),
  )
}

///|
/// Open the blob polynomial at the Deneb Fiat–Shamir challenge.
pub fn eip4844_compute_blob_kzg_proof(
  setup : BlsKzgSetup,
  blob : BytesView,
  commitment : BytesView,
) -> Bytes raise ZkError {
  let _ = BlsG1::from_compressed(commitment)
  let polynomial = bls_blob_fields(blob)
  setup.open_evaluations(polynomial, bls_blob_challenge(blob, commitment)).0
}

///|
pub fn eip4844_verify_blob_kzg_proof(
  setup : BlsKzgSetup,
  blob : BytesView,
  commitment : BytesView,
  proof : BytesView,
) -> Bool raise ZkError {
  let c = BlsG1::from_compressed(commitment)
  let p = BlsG1::from_compressed(proof)
  let polynomial = bls_blob_fields(blob)
  let z = bls_blob_challenge(blob, commitment)
  let (y, _, _) = bls_evaluate_blob(polynomial, z)
  setup.verify_evaluation(c, z, y, p)
}

///|
/// Verify Deneb blob proofs with a shared pairing check. Three empty lists
/// return true. Malformed inputs raise; well-formed false claims return false.
pub fn eip4844_verify_blob_kzg_proof_batch(
  setup : BlsKzgSetup,
  blobs : Array[Bytes],
  commitments : Array[Bytes],
  proofs : Array[Bytes],
) -> Bool raise ZkError {
  let count = blobs.length()
  if count != commitments.length() || count != proofs.length() {
    raise ZkError::InvalidInput("Deneb batch arrays must have equal lengths")
  }
  if count == 0 {
    return true
  }
  let transcript = Buffer()
  transcript.write_bytesview(bls_batch_challenge_domain[:])
  bls_write_uint64_be(transcript, eip4844_field_elements_per_blob.to_uint64())
  bls_write_uint64_be(transcript, count.to_uint64())
  let points : Array[BlsG1] = Array(capacity=count)
  let openings : Array[BlsG1] = Array(capacity=count)
  let zs : Array[BlsFr] = Array(capacity=count)
  let ys : Array[BlsFr] = Array(capacity=count)
  for i in 0..<count {
    let blob = blobs[i][:]
    let commitment = commitments[i][:]
    let proof = proofs[i][:]
    points.push(BlsG1::from_compressed(commitment))
    openings.push(BlsG1::from_compressed(proof))
    let polynomial = bls_blob_fields(blob)
    let z = bls_blob_challenge(blob, commitment)
    let (y, _, _) = bls_evaluate_blob(polynomial, z)
    zs.push(z)
    ys.push(y)
    transcript.write_bytesview(commitment)
    transcript.write_bytesview(z.to_be_bytes()[:])
    transcript.write_bytesview(y.to_be_bytes()[:])
    transcript.write_bytesview(proof)
  }
  let weights = bls_fr_powers(
    bls_hash_to_scalar(transcript.to_bytes()[:]),
    count,
  )
  let weighted_zs = Array::makei(count, i => weights[i].mul(zs[i]))
  let mut weighted_y = BlsFr::zero()
  for i in 0..<count {
    weighted_y = weighted_y.add(weights[i].mul(ys[i]))
  }
  let left = bls_g1_msm_raw(openings, weights, subgroup=true).to_affine()
  let right = bls_g1_msm_raw(points, weights, subgroup=true)
    .add(bls_g1_msm_raw(openings, weighted_zs, subgroup=true))
    .sub(BlsG1::generator().to_projective().mul_subgroup(weighted_y.to_u256()))
    .to_affine()
  bls_pairing_check([
    (left.neg(), setup.g2_monomial[1]),
    (right, BlsG2::generator()),
  ])
}

///|
/// Derive the EIP-4844 versioned hash from a canonical KZG commitment.
pub fn eip4844_kzg_commitment_to_versioned_hash(
  commitment : BytesView,
) -> Bytes raise ZkError {
  let _ = BlsG1::from_compressed(commitment)
  let hash = sha256(commitment)
  Bytes::makei(32, i => if i == 0 { b'\x01' } else { hash[i] })
}
