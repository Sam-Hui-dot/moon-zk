///|
pub let eip7594_field_elements_per_ext_blob : Int32 = 8192

///|
pub let eip7594_field_elements_per_cell : Int32 = 64

///|
pub let eip7594_cells_per_ext_blob : Int32 = 128

///|
pub let eip7594_bytes_per_cell : Int32 = 2048

///|
let cell_width : Int32 = eip7594_field_elements_per_cell

///|
let cell_count : Int32 = eip7594_cells_per_ext_blob

///|
let extended_width : Int32 = eip7594_field_elements_per_ext_blob

///|
let cells_per_blob : Int32 = eip4844_field_elements_per_blob / cell_width

///|
let cell_batch_domain : Bytes = b"RCKZGCBATCH__V1_"

///|
let extended_root : BlsFr = BlsFr::root_of_unity(13) catch {
  _ => abort("invalid extended blob domain")
}

///|
let cell_fft_root : BlsFr = BlsFr::root_of_unity(6) catch {
  _ => abort("invalid cell domain")
}

///|
let cell_index_root : BlsFr = BlsFr::root_of_unity(7) catch {
  _ => abort("invalid cell index domain")
}

///|
let cell_shifts : Array[BlsFr] = {
  let roots = bls_fr_powers(extended_root, cell_count)
  Array::makei(cell_count, i => roots[bls_reverse_bits(i, 7)])
}

///|
let cell_shift_powers : Array[BlsFr] = {
  let roots = bls_fr_powers(cell_index_root, cell_count)
  Array::makei(cell_count, i => roots[bls_reverse_bits(i, 7)])
}

///|
fn BlsKzgSetup::require_cell_setup(self : BlsKzgSetup) -> Unit raise ZkError {
  if self.g1_monomial.is_empty() {
    raise ZkError::InvalidInput(
      "EIP-7594 requires G1 monomial trusted setup points",
    )
  }
}

///|
fn cell_blob_coefficients(blob : BytesView) -> Array[BlsFr] raise ZkError {
  let fields = bls_blob_fields(blob)
  let coefficients = Array::makei(fields.length(), i => {
    fields[bls_reverse_blob_index(i)]
  })
  bls_ifft_in_place(coefficients, extended_root.square())
  coefficients
}

///|
fn cell_encode_extended(evals : Array[BlsFr]) -> Array[Bytes] {
  Array::makei(cell_count, i => {
    let out = Buffer()
    for j in 0..<cell_width {
      out.write_bytesview(
        evals[bls_reverse_bits(i * cell_width + j, 13)].to_be_bytes()[:],
      )
    }
    out.to_bytes()
  })
}

///|
fn cell_extend(coeffs : Array[BlsFr]) -> Array[Bytes] raise ZkError {
  let evals = Array::make(extended_width, BlsFr::zero())
  for i, value in coeffs {
    evals[i] = value
  }
  bls_fft_in_place(evals, extended_root)
  cell_encode_extended(evals)
}

///|
/// Extend a Deneb blob and return 128 Fulu cells in bit-reversed order.
pub fn eip7594_compute_cells(
  setup : BlsKzgSetup,
  blob : BytesView,
) -> Array[Bytes] raise ZkError {
  setup.require_cell_setup()
  eip7594_extend_blob(blob)
}

///|
/// Reed–Solomon extension only. No trusted setup or KZG authentication.
pub fn eip7594_extend_blob(blob : BytesView) -> Array[Bytes] raise ZkError {
  cell_extend(cell_blob_coefficients(blob))
}

///|
/// Recover the 128 cells without generating FK20 proofs. Authenticate
/// untrusted cells against one expected commitment before recovery.
pub fn eip7594_recover_cells(
  cell_indices : Array[UInt64],
  cells : Array[Bytes],
) -> Array[Bytes] raise ZkError {
  cell_encode_extended(cell_recover_evaluations(cell_indices, cells))
}

///|
/// Extend a Deneb blob and generate the 128 compressed FK20 cell proofs.
pub fn eip7594_compute_cells_and_kzg_proofs(
  setup : BlsKzgSetup,
  blob : BytesView,
) -> (Array[Bytes], Array[Bytes]) raise ZkError {
  setup.require_cell_setup()
  let coeffs = cell_blob_coefficients(blob)
  (cell_extend(coeffs), setup.cell_fk20_proofs(coeffs))
}

///|
fn cell_check_index(index : UInt64) -> Int32 raise ZkError {
  if index >= cell_count.to_uint64() {
    raise ZkError::InvalidInput("EIP-7594 cell index must be below 128")
  }
  index.to_int()
}

///|
fn cell_decode(cell : BytesView) -> Array[BlsFr] raise ZkError {
  bls_require_size(cell, eip7594_bytes_per_cell, "Fulu cell")
  let values = Array(capacity=cell_width)
  for i in 0..<cell_width {
    values.push(BlsFr::from_be_bytes(cell[i * 32:(i + 1) * 32]))
  }
  values
}

///|
// Recover the extended evaluations in natural FFT order.
fn cell_recover_evaluations(
  indices : Array[UInt64],
  cells : Array[Bytes],
) -> Array[BlsFr] raise ZkError {
  let count = indices.length()
  if count != cells.length() || count < cells_per_blob || count > cell_count {
    raise ZkError::InvalidInput(
      "EIP-7594 recovery requires 64 to 128 matching indices and cells",
    )
  }
  let present = Array::make(cell_count, false)
  let evals = Array::make(extended_width, BlsFr::zero())
  let mut previous = -1
  for i, index in indices {
    let cell_index = cell_check_index(index)
    if cell_index <= previous {
      raise ZkError::InvalidInput(
        "EIP-7594 recovery indices must be strictly ascending",
      )
    }
    previous = cell_index
    present[cell_index] = true
    for j, value in cell_decode(cells[i][:]) {
      evals[bls_reverse_bits(cell_index * cell_width + j, 13)] = value
    }
  }
  if count == cell_count {
    return evals
  }

  // Z(X) = z(X^64) vanishes on the missing cosets. Build the short z and
  // transform it on the 128-point domain to evaluate Z on the full domain.
  let vanishing = Array::make(cell_count, BlsFr::zero())
  vanishing[0] = BlsFr::one()
  let mut degree = 0
  for i, exists in present {
    if !exists {
      let root = cell_shift_powers[i]
      degree = degree + 1
      for j = degree; j > 0; j = j - 1 {
        vanishing[j] = vanishing[j - 1].sub(root.mul(vanishing[j]))
      }
      vanishing[0] = root.mul(vanishing[0]).neg()
    }
  }
  let short_derivative = Array::makei(cell_count, i => {
    vanishing[i].mul(BlsFr::from_int(i * cell_width))
  })
  bls_fft_in_place(vanishing, cell_index_root)
  bls_fft_in_place(short_derivative, cell_index_root)

  // The known values determine P*Z: at the missing points the product is zero.
  let product = Array::makei(extended_width, i => {
    evals[i].mul(vanishing[i % cell_count])
  })
  bls_ifft_in_place(product, extended_root)
  // At a simple root of Z, P = (P*Z)' / Z'. Transform X*(P*Z)' so
  // X*Z' = 64*X^64*z'(X^64) is shared across each coset.
  for i in 0..<extended_width {
    product[i] = product[i].mul(BlsFr::from_int(i))
  }
  bls_fft_in_place(product, extended_root)
  batch_invert(
    short_derivative,
    BlsFr::one(),
    x => x.is_zero(),
    (a, b) => a.mul(b),
    x => x.inv(),
  )
  for i, exists in present {
    if !exists {
      let coset = bls_reverse_bits(i, 7)
      for j in 0..<cell_width {
        let k = coset + j * cell_count
        evals[k] = product[k].mul(short_derivative[coset])
      }
    }
  }
  evals
}

///|
/// Reconstruct Fulu cells and their proofs from 64 to 128 cells with strictly
/// increasing indices. Verify every untrusted cell against the same expected
/// blob commitment first. Recovery does not authenticate the supplied cells.
pub fn eip7594_recover_cells_and_kzg_proofs(
  setup : BlsKzgSetup,
  cell_indices : Array[UInt64],
  cells : Array[Bytes],
) -> (Array[Bytes], Array[Bytes]) raise ZkError {
  setup.require_cell_setup()
  let evals = cell_recover_evaluations(cell_indices, cells)
  bls_ifft_in_place(evals, extended_root)
  let coeffs = evals[:eip4844_field_elements_per_blob].to_owned()
  (cell_extend(coeffs), setup.cell_fk20_proofs(coeffs))
}

///|
fn cell_batch_challenge(
  commitments : Array[Bytes],
  commitment_indices : Array[Int32],
  cell_indices : Array[UInt64],
  cells : Array[Bytes],
  proofs : Array[Bytes],
) -> BlsFr {
  let transcript = Buffer()
  transcript.write_bytesview(cell_batch_domain[:])
  bls_write_uint64_be(transcript, eip4844_field_elements_per_blob.to_uint64())
  bls_write_uint64_be(transcript, cell_width.to_uint64())
  bls_write_uint64_be(transcript, commitments.length().to_uint64())
  bls_write_uint64_be(transcript, cells.length().to_uint64())
  for commitment in commitments {
    transcript.write_bytesview(commitment[:])
  }
  for i, cell in cells {
    bls_write_uint64_be(transcript, commitment_indices[i].to_uint64())
    bls_write_uint64_be(transcript, cell_indices[i])
    transcript.write_bytesview(cell[:])
    transcript.write_bytesview(proofs[i][:])
  }
  bls_hash_to_scalar(transcript.to_bytes()[:])
}

///|
/// Verify a Fulu batch. An empty batch is valid. Malformed inputs raise a
/// structured error and well-formed invalid claims return false.
pub fn eip7594_verify_cell_kzg_proof_batch(
  setup : BlsKzgSetup,
  commitments : Array[Bytes],
  cell_indices : Array[UInt64],
  cells : Array[Bytes],
  proofs : Array[Bytes],
) -> Bool raise ZkError {
  let count = cells.length()
  if count != commitments.length() ||
    count != cell_indices.length() ||
    count != proofs.length() {
    raise ZkError::InvalidInput("EIP-7594 batch arrays must have equal lengths")
  }
  if count == 0 {
    return true
  }
  setup.require_cell_setup()
  verify_cell_claims(
    setup.g1_monomial[:cell_width].to_owned(),
    setup.g2_monomial[cell_width],
    commitments,
    cell_indices,
    cells,
    proofs,
  )
}

///|
/// Verify a nonempty batch against a single independently authenticated
/// commitment. The caller must authenticate the compressed monomial setup
/// G1[0..64) and G2[64] against the network ceremony before use.
pub fn eip7594_verify_cells_compact(
  g1_powers : Array[Bytes],
  g2_power_64 : Bytes,
  commitment : Bytes,
  indices : Array[UInt64],
  cells : Array[Bytes],
  proofs : Array[Bytes],
) -> Bool raise ZkError {
  if g1_powers.length() != cell_width ||
    cells.is_empty() ||
    indices.length() != cells.length() ||
    proofs.length() != cells.length() {
    raise ZkError::InvalidInput("invalid compact cell batch dimensions")
  }
  let bases = g1_powers.map(raw => BlsG1::from_compressed(raw[:]))
  let tau = BlsG2::from_compressed(g2_power_64[:])
  if bases[0] != BlsG1::generator() ||
    bases.any(p => p.is_identity()) ||
    tau.is_identity() ||
    tau == BlsG2::generator() {
    raise ZkError::InvalidCurvePoint("invalid compact setup point")
  }
  verify_cell_claims(
    bases,
    tau,
    Array::make(cells.length(), commitment),
    indices,
    cells,
    proofs,
  )
}

///|
fn verify_cell_claims(
  low_bases : Array[BlsG1],
  tau_64 : BlsG2,
  commitments : Array[Bytes],
  cell_indices : Array[UInt64],
  cells : Array[Bytes],
  proofs : Array[Bytes],
) -> Bool raise ZkError {
  let count = cells.length()
  let commitment_indices : Array[Int32] = Array(capacity=count)
  let unique_commitments : Array[Bytes] = []
  let commitment_points : Array[BlsG1] = []
  let seen : Map[Bytes, Int32] = Map([])
  for commitment in commitments {
    let index = match seen.get(commitment) {
      Some(index) => index
      None => {
        let index = unique_commitments.length()
        commitment_points.push(BlsG1::from_compressed(commitment[:]))
        seen[commitment] = index
        unique_commitments.push(commitment)
        index
      }
    }
    commitment_indices.push(index)
  }
  let indices = cell_indices.map(cell_check_index)
  let proof_points = proofs.map(proof => BlsG1::from_compressed(proof[:]))
  let decoded_cells = cells.map(cell => cell_decode(cell[:]))
  let weights = bls_fr_powers(
    cell_batch_challenge(
      unique_commitments, commitment_indices, cell_indices, cells, proofs,
    ),
    count,
  )
  let commitment_weights = Array::make(
    unique_commitments.length(),
    BlsFr::zero(),
  )
  let shifted_proof_weights = Array::make(count, BlsFr::zero())
  let weighted_cells : Array[Array[BlsFr]?] = Array::make(cell_count, None)
  for i, values in decoded_cells {
    let index = indices[i]
    let weight = weights[i]
    let slot = commitment_indices[i]
    commitment_weights[slot] = commitment_weights[slot].add(weight)
    shifted_proof_weights[i] = weight.mul(cell_shift_powers[index])
    let column = match weighted_cells[index] {
      Some(column) => column
      None => {
        let column = Array::make(cell_width, BlsFr::zero())
        weighted_cells[index] = Some(column)
        column
      }
    }
    for j, value in values {
      let k = bls_reverse_bits(j, 6)
      column[k] = column[k].add(weight.mul(value))
    }
  }

  // Combine evaluations per coset before interpolating. The inverse FFT
  // gives coefficients on the subgroup; scale by h^(-j) to undo the shift.
  let interpolation = Array::make(cell_width, BlsFr::zero())
  for index, column in weighted_cells {
    if column is Some(values) {
      bls_ifft_in_place(values, cell_fft_root)
      let inverse_shift = cell_shifts[index].inv().unwrap()
      let mut scale = BlsFr::one()
      for j, value in values {
        interpolation[j] = interpolation[j].add(value.mul(scale))
        scale = scale.mul(inverse_shift)
      }
    }
  }
  let lhs = bls_g1_msm_raw(proof_points, weights, subgroup=true).to_affine()
  let rhs = bls_g1_msm_raw(commitment_points, commitment_weights, subgroup=true)
    .sub(bls_g1_msm_raw(low_bases, interpolation, subgroup=true))
    .add(bls_g1_msm_raw(proof_points, shifted_proof_weights, subgroup=true))
    .to_affine()
  bls_pairing_check([(lhs.neg(), tau_64), (rhs, BlsG2::generator())])
}
