///|
// A G1 FFT uses scalar twiddles over the same domain as the field FFT.
fn bls_cell_g1_fft(
  points : Array[BlsG1Projective],
  powers : Array[BlsFr],
) -> Unit {
  let count = points.length()
  for i in 0..<count {
    let j = bls_reverse_bits(i, 7)
    if i < j {
      let tmp = points[i]
      points[i] = points[j]
      points[j] = tmp
    }
  }
  let mut width = 2
  while width <= count {
    let half = width / 2
    let step = count / width
    for start = 0; start < count; start = start + width {
      for k in 0..<half {
        let lo = start + k
        let hi = lo + half
        let even = points[lo]
        let odd = if k == 0 {
          points[hi]
        } else {
          points[hi].scalar_mul(powers[k * step])
        }
        points[lo] = even.add(odd)
        points[hi] = even.sub(odd)
      }
    }
    width = width * 2
  }
}

///|
fn bls_cell_g1_affine(points : Array[BlsG1Projective]) -> Array[BlsG1] {
  let inverses = points.map(point => point.z)
  batch_invert(inverses, BlsFp::one(), z => z.is_zero(), (a, b) => a.mul(b), z => {
    z.inv()
  })
  Array::makei(points.length(), i => {
    let inverse = inverses[i]
    if inverse.is_zero() {
      BlsG1::identity()
    } else {
      let inverse2 = inverse.square()
      {
        x: points[i].x.mul(inverse2),
        y: points[i].y.mul(inverse2.mul(inverse)),
        infinity: false,
      }
    }
  })
}

///|
fn BlsKzgSetup::cell_fft_bases(self : BlsKzgSetup) -> Array[Array[BlsG1]] {
  if self.cell_fk20_bases is Some(bases) {
    return bases
  }
  let powers = bls_fr_powers(cell_index_root, cell_count / 2)
  let bases = Array::makei(cell_count, _ => {
    Array::make(cell_width, BlsG1::identity())
  })
  // For each residue class modulo 64, reverse the setup powers that can
  // occur in a quotient and zero-pad the column to a circulant of size 128.
  for offset in 0..<cell_width {
    let start = eip4844_field_elements_per_blob - cell_width - 1 - offset
    let points = Array::makei(cell_count, i => {
      if i < cells_per_blob - 1 {
        self.g1_monomial[start - i * cell_width].to_projective()
      } else {
        BlsG1Projective::identity()
      }
    })
    bls_cell_g1_fft(points, powers)
    for row, point in bls_cell_g1_affine(points) {
      bases[row][offset] = point
    }
  }
  self.cell_fk20_bases = Some(bases)
  bases
}

///|
fn BlsKzgSetup::cell_fk20_proofs(
  self : BlsKzgSetup,
  coeffs : Array[BlsFr],
) -> Array[Bytes] raise ZkError {
  // Below degree 128 the quotient by X^64 - h^64 is independent of h.
  if coeffs[2 * cell_width:].iter().all(value => value.is_zero()) {
    let bases = self.g1_monomial[:cell_width].to_owned()
    let scalars = coeffs[cell_width:2 * cell_width].to_owned()
    let proof = bls_g1_msm(bases, scalars).to_affine().to_compressed()
    return Array::make(cell_count, proof)
  }
  let bases = self.cell_fft_bases()
  let powers = bls_fr_powers(cell_index_root, cell_count / 2)
  let weights = Array::makei(cell_count, _ => {
    Array::make(cell_width, BlsFr::zero())
  })
  let inv_count = BlsFr::from_int(cell_count).inv().unwrap()
  // The scalar FFT columns are the first columns of the circulant matrices.
  // Fold the inverse G1 FFT's normalization into the scalar weights.
  for offset in 0..<cell_width {
    let column = Array::make(cell_count, BlsFr::zero())
    let start = coeffs.length() - 1 - offset
    column[0] = coeffs[start]
    for j in 1..<(cells_per_blob - 1) {
      column[cell_count - j] = coeffs[start - j * cell_width]
    }
    bls_radix2_fft_in_place(column, powers)
    for row, value in column {
      weights[row][offset] = value.mul(inv_count)
    }
  }
  let points = Array(capacity=cell_count)
  for row in 0..<cell_count {
    points.push(bls_g1_msm(bases[row], weights[row]))
  }
  let inverse_powers = bls_fr_powers(
    cell_index_root.inv().unwrap(),
    cell_count / 2,
  )
  bls_cell_g1_fft(points, inverse_powers)
  for i in (cells_per_blob - 1)..<cell_count {
    points[i] = BlsG1Projective::identity()
  }
  bls_cell_g1_fft(points, powers)
  let affine = bls_cell_g1_affine(points)
  Array::makei(cell_count, i => affine[bls_reverse_bits(i, 7)].to_compressed())
}
