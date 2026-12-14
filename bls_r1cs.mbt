///|
/// Linear combination of R1CS wires: sum_i coeff_i * wire[idx_i].
#derive(Debug, Eq)
pub struct BlsLinearCombination {
  terms : Array[(Int32, BlsFr)]
}

///|
pub extend BlsLinearCombination with @debug.Debug::{to_repr}

///|
pub extend BlsLinearCombination with Eq::{not_equal, equal}

///|
pub fn BlsLinearCombination::zero() -> BlsLinearCombination {
  { terms: [], }
}

///|
pub fn BlsLinearCombination::from_wire(wire : Int32) -> BlsLinearCombination {
  { terms: [(wire, BlsFr::one())], }
}

///|
pub fn BlsLinearCombination::from_const(c : BlsFr) -> BlsLinearCombination {
  if c.is_zero() {
    { terms: [], }
  } else {
    { terms: [(0, c)], }
  }
}

///|
pub fn BlsLinearCombination::add_term(
  self : BlsLinearCombination,
  wire : Int32,
  coeff : BlsFr,
) -> BlsLinearCombination {
  if coeff.is_zero() {
    return self
  }
  let next = self.terms.copy()
  next.push((wire, coeff))
  { terms: next, }
}

///|
pub fn BlsLinearCombination::add_lc(
  self : BlsLinearCombination,
  other : BlsLinearCombination,
) -> BlsLinearCombination {
  let next = self.terms.copy()
  for t in other.terms {
    next.push(t)
  }
  { terms: next, }
}

///|
pub fn BlsLinearCombination::sub_lc(
  self : BlsLinearCombination,
  other : BlsLinearCombination,
) -> BlsLinearCombination {
  let next = self.terms.copy()
  for t in other.terms {
    next.push((t.0, t.1.neg()))
  }
  { terms: next, }
}

///|
pub fn BlsLinearCombination::scale(
  self : BlsLinearCombination,
  s : BlsFr,
) -> BlsLinearCombination {
  if s.is_zero() {
    return BlsLinearCombination::zero()
  }
  let next : Array[(Int32, BlsFr)] = []
  for t in self.terms {
    next.push((t.0, t.1.mul(s)))
  }
  { terms: next, }
}

///|
pub fn BlsLinearCombination::eval(
  self : BlsLinearCombination,
  witness : Array[BlsFr],
) -> BlsFr {
  let mut acc = BlsFr::zero()
  for t in self.terms {
    acc = acc.add(t.1.mul(witness[t.0]))
  }
  acc
}

///|
/// A single rank-1 constraint: A(w) * B(w) = C(w).
#derive(Debug, Eq)
pub struct BlsConstraint {
  a : BlsLinearCombination
  b : BlsLinearCombination
  c : BlsLinearCombination
  label : String
}

///|
pub extend BlsConstraint with @debug.Debug::{to_repr}

///|
pub extend BlsConstraint with Eq::{not_equal, equal}

///|
/// Rank-1 Constraint System (R1CS) following Circom/snarkjs wire layout:
/// wire 0 = constant 1, wires 1..=num_public = public signals,
/// wires (num_public+1)..num_wires = private/intermediate signals.
#derive(Debug, Eq)
pub struct BlsR1cs {
  name : String
  num_public : Int32
  num_wires : Int32
  wire_names : Array[String]
  constraints : Array[BlsConstraint]
  priv layout : Array[(UInt32, Bytes)]
}

///|
pub extend BlsR1cs with @debug.Debug::{to_repr}

///|
pub extend BlsR1cs with Eq::{not_equal, equal}

///|
fn BlsR1cs::check_shape(self : BlsR1cs) -> Unit raise ZkError {
  if self.num_wires <= 0 ||
    self.num_public < 0 ||
    self.num_public >= self.num_wires {
    raise ZkError::InvalidR1cs("invalid circuit wire counts")
  }
  for i, con in self.constraints {
    for lc in [con.a, con.b, con.c] {
      for (wire, _) in lc.terms {
        if wire < 0 || wire >= self.num_wires {
          raise ZkError::InvalidR1cs(
            "constraint #\{i}: wire \{wire} out of bounds",
          )
        }
      }
    }
  }
}

///|
/// Check whether a full witness vector satisfies every constraint in the R1CS.
pub fn BlsR1cs::check_witness(
  self : BlsR1cs,
  witness : Array[BlsFr],
) -> Unit raise ZkError {
  self.check_witness_header(witness)
  for i, con in self.constraints {
    let lhs = con.a.eval(witness).mul(con.b.eval(witness))
    con.check_evaluation(i, lhs, con.c.eval(witness))
  }
}

///|
fn BlsR1cs::check_witness_header(
  self : BlsR1cs,
  witness : Array[BlsFr],
) -> Unit raise ZkError {
  self.check_shape()
  if witness.length() != self.num_wires {
    raise ZkError::InvalidR1cs(
      "witness length \{witness.length()} != num_wires \{self.num_wires}",
    )
  }
  if witness[0] != BlsFr::one() {
    raise ZkError::UnsatisfiedConstraint("wire 0 must equal 1")
  }
}

///|
fn BlsConstraint::check_evaluation(
  self : BlsConstraint,
  index : Int32,
  lhs : BlsFr,
  rhs : BlsFr,
) -> Unit raise ZkError {
  if lhs != rhs {
    raise ZkError::UnsatisfiedConstraint(
      "constraint #\{index} (\{self.label}) failed: \{lhs} != \{rhs}",
    )
  }
}

///|
pub fn BlsR1cs::is_satisfied(self : BlsR1cs, witness : Array[BlsFr]) -> Bool {
  try {
    self.check_witness(witness)
    true
  } catch {
    _ => false
  }
}

///|
/// Fill a partial assignment in wire order. Repeatedly isolate a single
/// unknown in a linear row, including inverse gadgets. Never guess a root
/// or choose a value for an unconstrained wire. Always check the result.
pub fn BlsR1cs::solve_witness(
  self : BlsR1cs,
  partial : Array[BlsFr?],
) -> Array[BlsFr] raise ZkError {
  self.check_shape()
  if partial.length() != self.num_wires {
    raise ZkError::InvalidR1cs("expected one slot per wire")
  }
  let known = partial.map(x => x is Some(_))
  let values = partial.map(x => x.unwrap_or(BlsFr::zero()))
  if !known[0] {
    values[0] = BlsFr::one()
    known[0] = true
  }
  let mut progress = true
  while progress {
    progress = false
    for row in self.constraints {
      let mut unknown = -1
      let mut multiple = false
      let factors = [BlsFr::zero(), BlsFr::zero(), BlsFr::zero()]
      for i, lc in [row.a, row.b, row.c] {
        for (wire, coeff) in lc.terms {
          if !known[wire] && !coeff.is_zero() {
            if unknown != -1 && unknown != wire {
              multiple = true
            }
            unknown = wire
            factors[i] += coeff
          }
        }
      }
      if multiple ||
        unknown == -1 ||
        (!factors[0].is_zero() && !factors[1].is_zero()) {
        continue
      }
      let a = row.a.eval(values)
      let b = row.b.eval(values)
      let c = row.c.eval(values)
      let slope = a * factors[1] + b * factors[0] - factors[2]
      if slope.inv() is Some(inv) {
        values[unknown] = (c - a * b) * inv
        known[unknown] = true
        progress = true
      }
    }
  }
  if known.contains(false) {
    raise ZkError::InvalidR1cs("partial witness needs more assignments")
  }
  self.check_witness(values)
  values
}

///|
/// Extract public inputs (wires 1..=num_public) from a full witness.
pub fn BlsR1cs::public_inputs(
  self : BlsR1cs,
  witness : Array[BlsFr],
) -> Array[BlsFr] {
  let out : Array[BlsFr] = []
  for i = 1; i <= self.num_public; i = i + 1 {
    out.push(witness[i])
  }
  out
}

///|
/// Stateful R1CS builder with witness assignment tracking.
pub struct BlsR1csBuilder {
  name : String
  mut num_public : Int32
  mut has_private : Bool
  wire_names : Array[String]
  witness : Array[BlsFr]
  constraints : Array[BlsConstraint]
}

///|
pub fn BlsR1csBuilder::new(name : String) -> BlsR1csBuilder {
  {
    name,
    num_public: 0,
    has_private: false,
    wire_names: ["one"],
    witness: [BlsFr::one()],
    constraints: [],
  }
}

///|
/// Allocate a public signal wire (must be called before any private/intermediate wire).
pub fn BlsR1csBuilder::alloc_public(
  self : BlsR1csBuilder,
  name : String,
  value : BlsFr,
) -> Int32 raise ZkError {
  if self.has_private {
    raise ZkError::InvalidR1cs(
      "cannot allocate public wire after private wires",
    )
  }
  let idx = self.wire_names.length()
  self.wire_names.push(name)
  self.witness.push(value)
  self.num_public = self.num_public + 1
  idx
}

///|
/// Allocate a private or intermediate witness wire.
pub fn BlsR1csBuilder::alloc_private(
  self : BlsR1csBuilder,
  name : String,
  value : BlsFr,
) -> Int32 {
  self.has_private = true
  let idx = self.wire_names.length()
  self.wire_names.push(name)
  self.witness.push(value)
  idx
}

///|
/// Enforce a rank-1 constraint A * B = C.
pub fn BlsR1csBuilder::enforce(
  self : BlsR1csBuilder,
  a : BlsLinearCombination,
  b : BlsLinearCombination,
  c : BlsLinearCombination,
  label~ : String = "",
) -> Unit {
  let lbl = if label.length() == 0 {
    "c\{self.constraints.length()}"
  } else {
    label
  }
  self.constraints.push({ a, b, c, label: lbl, })
}

///|
/// Finalize the R1CS and witness pair.
pub fn BlsR1csBuilder::build(self : BlsR1csBuilder) -> (BlsR1cs, Array[BlsFr]) {
  let r1cs : BlsR1cs = {
    layout: [],
    name: self.name,
    num_public: self.num_public,
    num_wires: self.wire_names.length(),
    wire_names: self.wire_names.copy(),
    constraints: self.constraints.copy(),
  }
  (r1cs, self.witness.copy())
}

///|
/// Built-in Circuit 1: Vitalik's classic cubic equation x^3 + x + 5 = y.
/// Public: [y]. Private: x.
pub fn bls_circuit_cubic(x : BlsFr) -> (BlsR1cs, Array[BlsFr]) raise ZkError {
  let x2 = x.square()
  let x3 = x2.mul(x)
  let y = x3.add(x).add(BlsFr::from_u64(5UL))

  let b = BlsR1csBuilder::new("cubic")
  let y_w = b.alloc_public("y", y)
  let x_w = b.alloc_private("x", x)
  let x2_w = b.alloc_private("x2", x2)
  let x3_w = b.alloc_private("x3", x3)

  b.enforce(
    BlsLinearCombination::from_wire(x_w),
    BlsLinearCombination::from_wire(x_w),
    BlsLinearCombination::from_wire(x2_w),
    label="x_sq",
  )
  b.enforce(
    BlsLinearCombination::from_wire(x2_w),
    BlsLinearCombination::from_wire(x_w),
    BlsLinearCombination::from_wire(x3_w),
    label="x_cube",
  )
  b.enforce(
    BlsLinearCombination::from_wire(x3_w)
    .add_term(x_w, BlsFr::one())
    .add_term(0, BlsFr::from_u64(5UL)),
    BlsLinearCombination::from_const(BlsFr::one()),
    BlsLinearCombination::from_wire(y_w),
    label="cubic_eq",
  )
  b.build()
}

///|
/// Built-in Circuit 2: a * b = n in BLS12-381 BlsFr with a != 1 and b != 1.
/// Public: [n]. Private: a, b.
pub fn bls_circuit_factor(
  a : BlsFr,
  b_val : BlsFr,
) -> (BlsR1cs, Array[BlsFr]) raise ZkError {
  let n = a.mul(b_val)
  let a_m1 = a.sub(BlsFr::one())
  let b_m1 = b_val.sub(BlsFr::one())
  let a_inv = match a_m1.inv() {
    None => raise ZkError::InvalidInput("factor a must not equal 1")
    Some(v) => v
  }
  let b_inv = match b_m1.inv() {
    None => raise ZkError::InvalidInput("factor b must not equal 1")
    Some(v) => v
  }

  let builder = BlsR1csBuilder::new("factor")
  let n_w = builder.alloc_public("n", n)
  let a_w = builder.alloc_private("a", a)
  let b_w = builder.alloc_private("b", b_val)
  let a_inv_w = builder.alloc_private("a_m1_inv", a_inv)
  let b_inv_w = builder.alloc_private("b_m1_inv", b_inv)

  builder.enforce(
    BlsLinearCombination::from_wire(a_w),
    BlsLinearCombination::from_wire(b_w),
    BlsLinearCombination::from_wire(n_w),
    label="a_mul_b",
  )
  builder.enforce(
    BlsLinearCombination::from_wire(a_w).add_term(0, BlsFr::one().neg()),
    BlsLinearCombination::from_wire(a_inv_w),
    BlsLinearCombination::from_const(BlsFr::one()),
    label="a_neq_1",
  )
  builder.enforce(
    BlsLinearCombination::from_wire(b_w).add_term(0, BlsFr::one().neg()),
    BlsLinearCombination::from_wire(b_inv_w),
    BlsLinearCombination::from_const(BlsFr::one()),
    label="b_neq_1",
  )
  builder.build()
}

///|
/// Zero public signals. Prove knowledge of two field factors of 91.
pub fn bls_circuit_private_product(
  a : BlsFr,
  b : BlsFr,
) -> (BlsR1cs, Array[BlsFr]) {
  let builder = BlsR1csBuilder::new("private_product")
  let left = builder.alloc_private("a", a)
  let right = builder.alloc_private("b", b)
  builder.enforce(
    BlsLinearCombination::from_wire(left),
    BlsLinearCombination::from_wire(right),
    BlsLinearCombination::from_const(BlsFr::from_int(91)),
    label="a*b=91",
  )
  builder.build()
}

///|
/// Bind eight private boolean wires to a public unsigned byte.
pub fn bls_circuit_range8(
  value : Int32,
) -> (BlsR1cs, Array[BlsFr]) raise ZkError {
  if value < 0 || value > 255 {
    raise ZkError::InvalidInput("expected a byte")
  }
  let b = BlsR1csBuilder::new("range8")
  let output = b.alloc_public("value", BlsFr::from_int(value))
  let mut sum = BlsLinearCombination::zero()
  for i in 0..<8 {
    let bit = b.alloc_private("bit\{i}", BlsFr::from_int((value >> i) & 1))
    let x = BlsLinearCombination::from_wire(bit)
    b.enforce(x, x.add_term(0, -BlsFr::one()), BlsLinearCombination::zero())
    sum = sum.add_term(bit, BlsFr::from_int(1 << i))
  }
  b.enforce(
    sum,
    BlsLinearCombination::from_wire(0),
    BlsLinearCombination::from_wire(output),
  )
  b.build()
}
