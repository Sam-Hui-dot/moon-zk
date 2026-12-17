///|
// The 4n table holds the fixed columns followed by L1 (and, for imported
// keys, any other public Lagrange columns). All arrays are read-only here.
priv struct PlonkDomain[T] {
  extended : Array[Array[T]]
  forward : Array[T]
  inverse : Array[T]
  scale : T
}

///|
fn[T : Neg] plonk_domain(
  extended : Array[Array[T]],
  forward : Array[T],
  scale : T,
) -> PlonkDomain[T] {
  let n = forward.length() / 2
  let inverse = Array::makei(n / 2, i => {
    if i == 0 {
      forward[0]
    } else {
      -forward[2 * n - 4 * i]
    }
  })
  { extended, forward, inverse, scale, }
}

///|
fn[T] plonk_extend(
  coefficients : Array[T],
  zero : T,
  forward : Array[T],
  fft : (Array[T], Array[T]) -> Unit,
) -> Array[T] {
  let table = Array::make(2 * forward.length(), zero)
  for i, x in coefficients {
    table[i] = x
  }
  fft(table, forward)
  table
}

///|
// At degree 4n..4n+5 only the two four-factor permutation products
// contribute. Multiply their reversed leading coefficients modulo Y^6.
// The three wire degrees are n+1 and deg Z <= n+2. Since n >= 8,
// gamma and beta*k*X cannot reach even the lowest retained degree.
fn[T : Add + Mul + Sub] plonk_high_terms(
  wires : Array[Array[T]],
  z : Array[T],
  fixed : Array[Array[T]],
  omega : T,
  omega_inv : T,
  beta : T,
  alpha : T,
  zero : T,
) -> Array[T] {
  let n = z.length() - 3
  let mut identity = Array::makei(6, i => z[n + 2 - i])
  let mut perm = Array::make(6, zero)
  let mut w = omega_inv * omega_inv * omega_inv
  for i = 5; i >= 0; i = i - 1 {
    perm[i] = identity[i] * w
    w *= omega
  }
  fn product(a : Array[T], b : Array[T]) -> Array[T] {
    Array::makei(6, i => {
      let mut sum = zero
      for j in 0..<=i {
        sum += a[j] * b[i - j]
      }
      sum
    })
  }
  for col, wire in wires {
    let top = Array::makei(6, i => wire[n + 1 - i])
    identity = product(identity, top)
    for i in 2..<6 {
      top[i] += beta * fixed[5 + col][n + 1 - i]
    }
    perm = product(perm, top)
  }
  Array::makei(6, i => alpha * (identity[5 - i] - perm[5 - i]))
}

///|
// An inverse transform of N on the unshifted 4n domain gives N mod
// (X^(4n)-1). Undo the six aliases, then divide by X^n-1 low to high.
// Above 3n+5 all quotient coefficients must vanish. The six high
// coefficients must also match the ones recovered independently.
fn[T : Add + Sub + Mul + Eq] plonk_divide_vanishing(
  samples : Array[T],
  high : Array[T],
  scale4 : T,
  zero : T,
) -> Array[T] raise ZkError {
  let n = samples.length() / 4
  for i in 0..<(4 * n) {
    let prev = if i < n { zero } else { samples[i - n] }
    let wrapped = if i < 6 { high[i] } else { zero }
    let q = prev + wrapped - samples[i] * scale4
    if i >= 3 * n && q != (if i < 3 * n + 6 { high[i - 3 * n] } else { zero }) {
      raise ZkError::UnsatisfiedConstraint("PLONK quotient degree")
    }
    samples[i] = q
  }
  samples
}
