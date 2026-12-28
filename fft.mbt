///|
/// Return the smallest power of two >= n (minimum 1) along with its log2.
/// The result must be representable in Int32, so n must be <= 2^30.
pub fn next_power_of_two(n : Int32) -> (Int32, Int32) {
  guard! n <= 1 << 30
  let mut p = 1
  let mut log_p = 0
  while p < n {
    p = p << 1
    log_p = log_p + 1
  }
  (p, log_p)
}

///|
fn qap_domain_size(constraints : Int32) -> (Int32, Int32) raise ZkError {
  if constraints > 1 << 28 {
    raise ZkError::InvalidR1cs("constraint count exceeds the BN254 FFT domain")
  }
  next_power_of_two(constraints)
}

///|
fn valid_fft_domain(n : Int32, omega : Fr) -> Bool {
  if n <= 1 {
    return true
  }
  (n & (n - 1)) == 0 &&
  omega.pow(U256::from_u64((n / 2).to_uint64())) == Fr::one().neg()
}

///|
/// In-place Radix-2 Cooley-Tukey NTT/FFT over F_r.
/// `a.length()` must be a power of 2 and `omega` a primitive n-th root of unity.
pub fn fft_in_place(a : Array[Fr], omega : Fr) -> Unit {
  guard! valid_fft_domain(a.length(), omega)
  radix2_fft_in_place(a, fr_powers(omega, a.length() / 2))
}

///|
fn radix2_fft_in_place(a : Array[Fr], powers : Array[Fr]) -> Unit {
  radix2_fft_core(a, powers, padded4=false)
}

///|
fn radix2_fft_core(a : Array[Fr], powers : Array[Fr], padded4~ : Bool) -> Unit {
  let n = a.length()
  if n <= 1 {
    return
  }
  radix2_prepare(a, padded4~)
  let mut len = if padded4 { 8 } else { 2 }
  while len <= n {
    let step = n / len
    let half = len >> 1
    for i = 0; i < n; i = i + len {
      // The k=0 twiddle is one at every stage.
      let u = a[i]
      let v = a[i + half]
      a[i] = u.add(v)
      a[i + half] = u.sub(v)
      for k in 1..<half {
        let lo = i + k
        let hi = lo + half
        let u = a[lo]
        let v = a[hi].mul(powers[k * step])
        a[lo] = u.add(v)
        a[hi] = u.sub(v)
      }
    }
    if len == n {
      break
    }
    len = len << 1
  }
}

///|
/// In-place inverse Radix-2 NTT/FFT over F_r.
pub fn ifft_in_place(a : Array[Fr], omega : Fr) -> Unit raise ZkError {
  let n = a.length()
  if !valid_fft_domain(n, omega) {
    raise ZkError::InvalidInput(
      "FFT requires a power-of-two size and a primitive root",
    )
  }
  if n <= 1 {
    return
  }
  let omega_inv = match omega.inv() {
    None => raise ZkError::InvalidInput("root of unity cannot be zero")
    Some(v) => v
  }
  let n_inv = match Fr::from_u64(n.to_uint64()).inv() {
    None => raise ZkError::InvalidInput("FFT size cannot be zero")
    Some(v) => v
  }
  radix2_fft_in_place(a, fr_powers(omega_inv, n / 2))
  for i = 0; i < n; i = i + 1 {
    a[i] = a[i].mul(n_inv)
  }
}

///|
/// Evaluate polynomial coefficients on coset shift * <omega> in-place.
/// The shift must be nonzero and the FFT domain must be valid.
pub fn coset_fft_in_place(a : Array[Fr], omega : Fr, shift : Fr) -> Unit {
  guard! !shift.is_zero() && valid_fft_domain(a.length(), omega)
  let mut p = Fr::one()
  for i = 0; i < a.length(); i = i + 1 {
    a[i] = a[i].mul(p)
    p = p.mul(shift)
  }
  radix2_fft_in_place(a, fr_powers(omega, a.length() / 2))
}

///|
/// Interpolate polynomial coefficients from evaluations on coset shift * <omega> in-place.
pub fn coset_ifft_in_place(
  a : Array[Fr],
  omega : Fr,
  shift : Fr,
) -> Unit raise ZkError {
  let shift_inv = match shift.inv() {
    None => raise ZkError::InvalidInput("coset shift cannot be zero")
    Some(v) => v
  }
  ifft_in_place(a, omega)
  let mut p = Fr::one()
  for i = 0; i < a.length(); i = i + 1 {
    a[i] = a[i].mul(p)
    p = p.mul(shift_inv)
  }
}

///|
/// Compute the QAP quotient polynomial H(X) = (A(X)*B(X) - C(X)) / (X^n - 1)
/// in O(n log n) via Coset FFT. Returns n-1 coefficients [h_0, ..., h_{n-2}].
pub fn compute_qap_h(
  r1cs : R1cs,
  witness : Array[Fr],
) -> Array[Fr] raise ZkError {
  let (a, b, c, log_n) = qap_evaluations(r1cs, witness)
  qap_quotient(a, b, c, log_n)
}

///|
fn fr_powers(base : Fr, length : Int32, start~ : Fr = Fr::one()) -> Array[Fr] {
  let mut power = start
  Array::makei(length, _ => {
    let result = power
    power = power.mul(base)
    result
  })
}

///|
fn qap_evaluations(
  r1cs : R1cs,
  witness : Array[Fr],
) -> (Array[Fr], Array[Fr], Array[Fr], Int32) raise ZkError {
  r1cs.check_witness_header(witness)
  let (n, log_n) = qap_domain_size(r1cs.constraints.length())
  let a = Array::make(n, Fr::zero())
  let b = Array::make(n, Fr::zero())
  let c = Array::make(n, Fr::zero())
  for i, con in r1cs.constraints {
    let av = con.a.eval(witness)
    let bv = con.b.eval(witness)
    let cv = con.c.eval(witness)
    con.check_evaluation(i, av.mul(bv), cv)
    a[i] = av
    b[i] = bv
    c[i] = cv
  }
  (a, b, c, log_n)
}

///|
// Move all three evaluations to the coset and write A*B-C into a.
// Return the inverse twiddles and scale for callers that interpolate again.
fn qap_coset_numerator(
  a : Array[Fr],
  b : Array[Fr],
  c : Array[Fr],
  omega : Fr,
  shift : Fr,
) -> (Array[Fr], Fr) raise ZkError {
  let n = a.length()
  guard Fr::from_u64(n.to_uint64()).inv() is Some(n_inv) &&
    omega.inv() is Some(omega_inv) else {
    raise ZkError::InvalidInput("invalid QAP FFT domain")
  }
  let forward = fr_powers(omega, n / 2)
  let inverse = fr_powers(omega_inv, n / 2)
  let to_coset = fr_powers(shift, n, start=n_inv)

  // Interpolate on the original domain and evaluate on the coset. Fuse
  // the inverse FFT's factor 1/n with the coset's shift^i for all three.
  for poly in [a, b, c] {
    radix2_fft_in_place(poly, inverse)
    for i in 0..<n {
      poly[i] = poly[i].mul(to_coset[i])
    }
    radix2_fft_in_place(poly, forward)
  }
  for i in 0..<n {
    a[i] = a[i].mul(b[i]).sub(c[i])
  }
  (inverse, n_inv)
}

///|
fn qap_quotient(
  a : Array[Fr],
  b : Array[Fr],
  c : Array[Fr],
  log_n : Int32,
) -> Array[Fr] raise ZkError {
  let n = a.length()
  if n == 1 {
    return []
  }
  let omega = Fr::root_of_unity(log_n)
  let shift = Fr::multiplicative_generator()
  let (inverse, n_inv) = qap_coset_numerator(a, b, c, omega, shift)
  // The vanishing polynomial has the same value at every coset point.
  let z_coset = shift.pow(U256::from_u64(n.to_uint64())).sub(Fr::one())
  let z_inv = match z_coset.inv() {
    None => raise ZkError::InvalidR1cs("coset vanishing polynomial is zero")
    Some(v) => v
  }
  radix2_fft_in_place(a, inverse)
  let shift_inv = shift.inv().unwrap()
  let mut scale = n_inv.mul(z_inv)
  for i in 0..<(n - 1) {
    a[i] = a[i].mul(scale)
    scale = scale.mul(shift_inv)
  }
  let _ = a.pop()
  a
}

///|
fn[T] radix2_prepare(a : Array[T], padded4~ : Bool) -> Unit {
  let n = a.length()
  // Bit-reversal permutation
  let mut j = 0
  for i = 1; i < n; i = i + 1 {
    let mut bit = n >> 1
    while (j & bit) != 0 {
      j = j ^ bit
      bit = bit >> 1
    }
    j = j ^ bit
    if i < j {
      let tmp = a[i]
      a[i] = a[j]
      a[j] = tmp
    }
  }
  // With n/4 coefficients and zero padding, bit reversal puts
  // [x, 0, 0, 0] in each block. The first two stages give [x,x,x,x].
  if padded4 {
    for i = 0; i < n; i = i + 4 {
      let x = a[i]
      a[i + 1] = x
      a[i + 2] = x
      a[i + 3] = x
    }
  }
}
