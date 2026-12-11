///|
fn bls_reverse_bits(index : Int32, bits : Int32) -> Int32 {
  let mut reversed = 0
  for i in 0..<bits {
    reversed = (reversed << 1) | ((index >> i) & 1)
  }
  reversed
}

///|
/// In-place Radix-2 Cooley-Tukey NTT/FFT over F_r.
/// `a.length()` must be a power of 2 and `omega` a primitive n-th root of unity.
pub fn bls_fft_in_place(a : Array[BlsFr], omega : BlsFr) -> Unit raise ZkError {
  if !bls_valid_fft_domain(a.length(), omega) {
    raise ZkError::InvalidInput(
      "FFT requires a power-of-two size and a primitive root",
    )
  }
  bls_radix2_fft_in_place(a, bls_fr_powers(omega, a.length() / 2))
}

///|
fn bls_radix2_fft_in_place(a : Array[BlsFr], powers : Array[BlsFr]) -> Unit {
  let n = a.length()
  if n <= 1 {
    return
  }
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
  // Butterfly stages
  let mut len = 2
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
pub fn bls_ifft_in_place(a : Array[BlsFr], omega : BlsFr) -> Unit raise ZkError {
  let n = a.length()
  if !bls_valid_fft_domain(n, omega) {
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
  let n_inv = match BlsFr::from_u64(n.to_uint64()).inv() {
    None => raise ZkError::InvalidInput("FFT size cannot be zero")
    Some(v) => v
  }
  bls_radix2_fft_in_place(a, bls_fr_powers(omega_inv, n / 2))
  for i = 0; i < n; i = i + 1 {
    a[i] = a[i].mul(n_inv)
  }
}

///|
fn bls_valid_fft_domain(n : Int32, omega : BlsFr) -> Bool {
  if n == 1 {
    return omega == BlsFr::one()
  }
  n > 1 &&
  (n & (n - 1)) == 0 &&
  omega.pow(U256::from_u64((n / 2).to_uint64())) == BlsFr::one().neg()
}

///|
fn bls_fr_powers(base : BlsFr, length : Int32) -> Array[BlsFr] {
  let mut value = BlsFr::one()
  Array::makei(length, _ => {
    let power = value
    value = value.mul(base)
    power
  })
}
