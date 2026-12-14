///|
priv struct BlsPlonkRow {
  a : Int32
  b : Int32
  c : Int32
  qm : BlsFr
  ql : BlsFr
  qr : BlsFr
  qo : BlsFr
  qc : BlsFr
}

///|
priv struct BlsPlonkAddition {
  a : Int32
  b : Int32
  ka : BlsFr
  kb : BlsFr
}

///|
/// Compiled three-wire PLONK gate table with a witness extension recipe.
pub struct BlsPlonkCircuit {
  priv rows : Array[BlsPlonkRow]
  priv additions : Array[BlsPlonkAddition]
  priv num_wires : Int32
  priv num_public : Int32
}

///|
pub fn BlsPlonkCircuit::gate_count(self : BlsPlonkCircuit) -> Int32 {
  self.rows.length()
}

///|
pub fn BlsPlonkCircuit::domain_size(self : BlsPlonkCircuit) -> Int32 {
  next_power_of_two(self.gate_count().max(8)).0
}

///|
fn bls_plonk_split_lc(
  lc : BlsLinearCombination,
) -> (BlsFr, Array[(Int32, BlsFr)]) {
  let merged : Map[Int32, BlsFr] = Map([])
  for (wire, coeff) in lc.terms {
    merged.set(wire, merged.get(wire).unwrap_or(BlsFr::zero()) + coeff)
  }
  let terms = []
  for wire, coeff in merged {
    if wire != 0 && !coeff.is_zero() {
      terms.push((wire, coeff))
    }
  }
  (merged.get(0).unwrap_or(BlsFr::zero()), terms)
}

///|
fn BlsPlonkCircuit::reduce_terms(
  self : BlsPlonkCircuit,
  terms : Array[(Int32, BlsFr)],
  max_terms : Int32,
) -> Unit {
  while terms.length() > max_terms {
    let (b, kb) = terms.pop().unwrap()
    let (a, ka) = terms.pop().unwrap()
    let c = self.num_wires + self.additions.length()
    self.additions.push({ a, b, ka, kb, })
    self.rows.push({
      a,
      b,
      c,
      qm: BlsFr::zero(),
      ql: ka,
      qr: kb,
      qo: -BlsFr::one(),
      qc: BlsFr::zero(),
    })
    terms.push((c, BlsFr::one()))
  }
}

///|
fn bls_plonk_term(
  terms : Array[(Int32, BlsFr)],
  index : Int32,
) -> (Int32, BlsFr) {
  if index < terms.length() {
    terms[index]
  } else {
    (-1, BlsFr::zero())
  }
}

///|
/// Compile arbitrary sparse R1CS linear combinations into three-wire
/// arithmetic gates and copy constraints. Initial rows bind public signals.
pub fn bls_plonk_compile(r1cs : BlsR1cs) -> BlsPlonkCircuit raise ZkError {
  r1cs.check_shape()
  let circuit : BlsPlonkCircuit = {
    rows: [],
    additions: [],
    num_wires: r1cs.num_wires,
    num_public: r1cs.num_public,
  }
  let normalized : Map[Array[(Int32, BlsFr)], Int32] = Map([])
  fn normalize(terms : Array[(Int32, BlsFr)]) -> (Int32, BlsFr) {
    if terms.length() <= 1 {
      return bls_plonk_term(terms, 0)
    }
    if normalized.get(terms) is Some(wire) {
      return (wire, BlsFr::one())
    }
    let reduced = terms.copy()
    circuit.reduce_terms(reduced, 1)
    normalized.set(terms, reduced[0].0)
    reduced[0]
  }
  let zero = BlsFr::zero()
  for i in 0..<r1cs.num_public {
    circuit.rows.push({
      a: i + 1,
      b: -1,
      c: -1,
      qm: zero,
      ql: BlsFr::one(),
      qr: zero,
      qo: zero,
      qc: zero,
    })
  }
  for constraint in r1cs.constraints {
    let (ac, a_terms) = bls_plonk_split_lc(constraint.a)
    let (bc, b_terms) = bls_plonk_split_lc(constraint.b)
    if a_terms.is_empty() || b_terms.is_empty() {
      let factor = if a_terms.is_empty() { ac } else { bc }
      let nonconst = if a_terms.is_empty() {
        constraint.b
      } else {
        constraint.a
      }
      let (qc, terms) = bls_plonk_split_lc(
        nonconst.scale(factor).sub_lc(constraint.c),
      )
      circuit.reduce_terms(terms, 3)
      let (a, ql) = bls_plonk_term(terms, 0)
      let (b, qr) = bls_plonk_term(terms, 1)
      let (c, qo) = bls_plonk_term(terms, 2)
      circuit.rows.push({ a, b, c, qm: zero, ql, qr, qo, qc, })
    } else {
      let (cc, c_terms) = bls_plonk_split_lc(constraint.c)
      let (a, ka) = normalize(a_terms)
      let (b, kb) = normalize(b_terms)
      let (c, kc) = normalize(c_terms)
      circuit.rows.push({
        a,
        b,
        c,
        qm: ka * kb,
        ql: ka * bc,
        qr: ac * kb,
        qo: -kc,
        qc: ac * bc - cc,
      })
    }
  }
  if circuit.gate_count() > 1 << 26 {
    raise ZkError::InvalidR1cs(
      "PLONK gates exceed the BLS12-381 quotient FFT domain",
    )
  }
  circuit
}

///|
fn bls_plonk_cell(witness : Array[BlsFr], wire : Int32) -> BlsFr {
  if wire < 0 {
    BlsFr::zero()
  } else {
    witness[wire]
  }
}

///|
fn BlsPlonkCircuit::fill_wires(
  self : BlsPlonkCircuit,
  witness : Array[BlsFr],
  n : Int32,
) -> (Array[Array[BlsFr]], Array[BlsFr]) raise ZkError {
  if witness.length() != self.num_wires || witness[0] != BlsFr::one() {
    raise ZkError::InvalidInput("invalid PLONK R1CS witness header")
  }
  for x in witness {
    if !x.canonical() {
      raise ZkError::InvalidFieldElement("invalid PLONK witness scalar")
    }
  }
  let values = witness.copy()
  for addition in self.additions {
    values.push(
      addition.ka * values[addition.a] + addition.kb * values[addition.b],
    )
  }
  let wires = Array::makei(3, _ => Array::make(n, BlsFr::zero()))
  let public = witness[1:1 + self.num_public].to_owned()
  for i, row in self.rows {
    let a = bls_plonk_cell(values, row.a)
    let b = bls_plonk_cell(values, row.b)
    let c = bls_plonk_cell(values, row.c)
    let pi = if i < self.num_public { -public[i] } else { BlsFr::zero() }
    if !(row.qm * a * b + row.ql * a + row.qr * b + row.qo * c + row.qc + pi).is_zero() {
      raise ZkError::UnsatisfiedConstraint("PLONK gate \{i}")
    }
    wires[0][i] = a
    wires[1][i] = b
    wires[2][i] = c
  }
  (wires, public)
}

///|
// The fixed columns are Qm, Ql, Qr, Qo, Qc, Sigma1, Sigma2, Sigma3.
fn BlsPlonkCircuit::fixed_columns(
  self : BlsPlonkCircuit,
  roots : Array[BlsFr],
  k1 : BlsFr,
  k2 : BlsFr,
) -> Array[Array[BlsFr]] {
  let n = roots.length()
  let columns = Array::makei(5, _ => Array::make(n, BlsFr::zero()))
  for shift in [BlsFr::one(), k1, k2] {
    columns.push(roots.map(w => w * shift))
  }
  let first : Map[Int32, Int32] = Map([])
  let last : Map[Int32, Int32] = Map([])
  fn copy_edge(from : Int32, to : Int32) -> Unit {
    let shifts = [BlsFr::one(), k1, k2]
    columns[5 + from / n][from % n] = roots[to % n] * shifts[to / n]
  }
  for i, row in self.rows {
    columns[0][i] = row.qm
    columns[1][i] = row.ql
    columns[2][i] = row.qr
    columns[3][i] = row.qo
    columns[4][i] = row.qc
    for col, wire in [row.a, row.b, row.c] {
      if wire >= 0 {
        let pos = col * n + i
        match last.get(wire) {
          Some(prev) => copy_edge(prev, pos)
          None => first.set(wire, pos)
        }
        last.set(wire, pos)
      }
    }
  }
  for wire, pos in first {
    copy_edge(last.get(wire).unwrap(), pos)
  }
  columns
}
