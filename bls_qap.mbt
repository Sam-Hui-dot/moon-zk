///|
fn BlsR1cs::qap_size(self : BlsR1cs) -> (Int32, Int32) raise ZkError {
  if self.constraints.length() > (1 << 30) - self.num_public - 1 {
    raise ZkError::InvalidR1cs("QAP domain too large")
  }
  next_power_of_two(self.constraints.length() + self.num_public + 1)
}

///|
fn bls_qap_evaluations(
  r1cs : BlsR1cs,
  witness : Array[BlsFr],
) -> (Array[BlsFr], Array[BlsFr], Array[BlsFr], Int32) raise ZkError {
  r1cs.check_witness_header(witness)
  let (n, log_n) = r1cs.qap_size()
  let a = Array::make(n, BlsFr::zero())
  let b = Array::make(n, BlsFr::zero())
  let c = Array::make(n, BlsFr::zero())
  for i, con in r1cs.constraints {
    let av = con.a.eval(witness)
    let bv = con.b.eval(witness)
    let cv = con.c.eval(witness)
    con.check_evaluation(i, av.mul(bv), cv)
    a[i] = av
    b[i] = bv
    c[i] = cv
  }
  // As in snarkjs, append one A-only row for ONE and each public wire.
  for i in 0..<(r1cs.num_public + 1) {
    a[r1cs.constraints.length() + i] = witness[i]
  }
  (a, b, c, log_n)
}

///|
// Move all three evaluations to the coset and write A*B-C into a.
// Return the inverse twiddles and scale for callers that interpolate again.
fn bls_qap_coset_numerator(
  a : Array[BlsFr],
  b : Array[BlsFr],
  c : Array[BlsFr],
  omega : BlsFr,
  shift : BlsFr,
) -> (Array[BlsFr], BlsFr) raise ZkError {
  let n = a.length()
  guard BlsFr::from_u64(n.to_uint64()).inv() is Some(n_inv) &&
    omega.inv() is Some(omega_inv) else {
    raise ZkError::InvalidInput("invalid QAP FFT domain")
  }
  let forward = bls_fr_powers(omega, n / 2)
  let inverse = bls_fr_powers(omega_inv, n / 2)
  let to_coset = bls_fr_powers(shift, n)
  for i in 0..<n {
    to_coset[i] = to_coset[i].mul(n_inv)
  }

  // Interpolate on the original domain and evaluate on the coset. Fuse
  // the inverse FFT's factor 1/n with the coset's shift^i for all three.
  for poly in [a, b, c] {
    bls_radix2_fft_in_place(poly, inverse)
    for i in 0..<n {
      poly[i] = poly[i].mul(to_coset[i])
    }
    bls_radix2_fft_in_place(poly, forward)
  }
  for i in 0..<n {
    a[i] = a[i].mul(b[i]).sub(c[i])
  }
  (inverse, n_inv)
}

///|
fn bls_qap_quotient(
  a : Array[BlsFr],
  b : Array[BlsFr],
  c : Array[BlsFr],
  log_n : Int32,
) -> Array[BlsFr] raise ZkError {
  let n = a.length()
  if n == 1 {
    return []
  }
  let omega = BlsFr::root_of_unity(log_n)
  let shift = BlsFr::multiplicative_generator()
  let (inverse, n_inv) = bls_qap_coset_numerator(a, b, c, omega, shift)
  // The vanishing polynomial has the same value at every coset point.
  let z_coset = shift.pow(U256::from_u64(n.to_uint64())).sub(BlsFr::one())
  let z_inv = match z_coset.inv() {
    None => raise ZkError::InvalidR1cs("coset vanishing polynomial is zero")
    Some(v) => v
  }
  bls_radix2_fft_in_place(a, inverse)
  let shift_inv = shift.inv().unwrap()
  let mut scale = n_inv.mul(z_inv)
  for i in 0..<(n - 1) {
    a[i] = a[i].mul(scale)
    scale = scale.mul(shift_inv)
  }
  let _ = a.pop()
  a
}
