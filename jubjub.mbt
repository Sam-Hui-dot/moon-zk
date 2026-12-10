///|
let babyjub_a : Fr = Fr::from_int(168700)

///|
let babyjub_d : Fr = Fr::from_int(168696)

///|
/// Prime subgroup order from ERC-2494.
pub let babyjub_suborder : U256 = try! U256::from_decimal(
  "2736030358979909402780800718157159386076813972158567259200215660948447373041",
)

///|
/// Baby Jubjub affine point over the BN254 scalar field.
#derive(Eq, Debug)
pub struct BabyJubPoint {
  x : Fr
  y : Fr
}

///|
pub fn BabyJubPoint::identity() -> BabyJubPoint {
  { x: Fr::zero(), y: Fr::one(), }
}

///|
/// ERC-2494 prime-subgroup generator (Base8).
pub fn BabyJubPoint::base8() -> BabyJubPoint {
  {
    x: try! Fr::from_decimal(
      "5299619240641551281634865583518297030282874472190772894086521144482721001553",
    ),
    y: try! Fr::from_decimal(
      "16950150798460657717958625567821834550301663161624707787222815936182638968203",
    ),
  }
}

///|
pub fn BabyJubPoint::is_on_curve(self : BabyJubPoint) -> Bool {
  let xx = self.x.square()
  let yy = self.y.square()
  babyjub_a * xx + yy == Fr::one() + babyjub_d * xx * yy
}

///|
pub fn BabyJubPoint::from_xy(x : Fr, y : Fr) -> BabyJubPoint raise ZkError {
  let point : BabyJubPoint = { x, y, }
  if !point.is_on_curve() {
    raise ZkError::InvalidCurvePoint("point is outside Baby Jubjub")
  }
  point
}

///|
pub fn BabyJubPoint::add(
  self : BabyJubPoint,
  other : BabyJubPoint,
) -> BabyJubPoint {
  let xx = self.x * other.x
  let yy = self.y * other.y
  let dxy = babyjub_d * xx * yy
  // The ERC-2494 Edwards addition law is complete over Fr.
  {
    x: (self.x * other.y + self.y * other.x) * (Fr::one() + dxy).inv().unwrap(),
    y: (yy - babyjub_a * xx) * (Fr::one() - dxy).inv().unwrap(),
  }
}

///|
pub fn BabyJubPoint::double(self : BabyJubPoint) -> BabyJubPoint {
  self.add(self)
}

///|
pub fn BabyJubPoint::scalar_mul(
  self : BabyJubPoint,
  scalar : U256,
) -> BabyJubPoint {
  let mut acc = BabyJubPoint::identity()
  for i = scalar.bit_length() - 1; i >= 0; i = i - 1 {
    acc = acc.double()
    if scalar.bit(i) {
      acc = acc.add(self)
    }
  }
  acc
}

///|
pub fn BabyJubPoint::is_in_subgroup(self : BabyJubPoint) -> Bool {
  self.scalar_mul(babyjub_suborder) == BabyJubPoint::identity()
}

///|
/// Wire pair for Baby Jubjub affine coordinates.
pub(all) struct BabyJubWires {
  x : Wire
  y : Wire
}

///|
fn CircuitBuilder::jubjub_value(
  self : CircuitBuilder,
  p : BabyJubWires,
) -> BabyJubPoint {
  { x: self.val(p.x), y: self.val(p.y), }
}

///|
fn CircuitBuilder::jubjub_private(
  self : CircuitBuilder,
  p : BabyJubPoint,
  label : String,
) -> BabyJubWires {
  {
    x: self.alloc_private("\{label}_x", p.x),
    y: self.alloc_private("\{label}_y", p.y),
  }
}

///|
pub fn CircuitBuilder::jubjub_assert_on_curve(
  self : CircuitBuilder,
  p : BabyJubWires,
  label : String,
) -> Unit {
  let xx = self.mul(p.x, p.x, "\{label}_xx")
  let yy = self.mul(p.y, p.y, "\{label}_yy")
  self.enforce(
    [(xx, babyjub_d)],
    [(yy, Fr::one())],
    [(xx, babyjub_a), (yy, Fr::one()), (self.one(), -Fr::one())],
    label,
  )
}

///|
pub fn CircuitBuilder::jubjub_add(
  self : CircuitBuilder,
  p : BabyJubWires,
  q : BabyJubWires,
  label : String,
) -> BabyJubWires raise ZkError {
  let p_val = self.jubjub_value(p)
  let q_val = self.jubjub_value(q)
  if !p_val.is_on_curve() || !q_val.is_on_curve() {
    raise ZkError::InvalidCurvePoint("invalid witness for Baby Jubjub addition")
  }
  let one = Fr::one()
  let xx = self.mul(p.x, q.x, "\{label}_xx")
  let yy = self.mul(p.y, q.y, "\{label}_yy")
  let xy = self.mul(p.x, q.y, "\{label}_xy")
  let yx = self.mul(p.y, q.x, "\{label}_yx")
  let t = self.mul(xx, yy, "\{label}_t")
  let out = self.jubjub_private(p_val.add(q_val), label)
  self.enforce(
    [(out.x, one)],
    [(self.one(), one), (t, babyjub_d)],
    [(xy, one), (yx, one)],
    "\{label}_x",
  )
  self.enforce(
    [(out.y, one)],
    [(self.one(), one), (t, -babyjub_d)],
    [(yy, one), (xx, -babyjub_a)],
    "\{label}_y",
  )
  out
}

///|
pub fn CircuitBuilder::jubjub_double(
  self : CircuitBuilder,
  p : BabyJubWires,
  label : String,
) -> BabyJubWires raise ZkError {
  // Doubling shares the two cross terms.
  let p_val = self.jubjub_value(p)
  if !p_val.is_on_curve() {
    raise ZkError::InvalidCurvePoint("invalid witness for Baby Jubjub doubling")
  }
  let one = Fr::one()
  let xx = self.mul(p.x, p.x, "\{label}_xx")
  let yy = self.mul(p.y, p.y, "\{label}_yy")
  let xy = self.mul(p.x, p.y, "\{label}_xy")
  let t = self.mul(xx, yy, "\{label}_t")
  let out = self.jubjub_private(p_val.double(), label)
  self.enforce(
    [(out.x, one)],
    [(self.one(), one), (t, babyjub_d)],
    [(xy, Fr::from_int(2))],
    "\{label}_x",
  )
  self.enforce(
    [(out.y, one)],
    [(self.one(), one), (t, -babyjub_d)],
    [(yy, one), (xx, -babyjub_a)],
    "\{label}_y",
  )
  out
}

///|
fn CircuitBuilder::jubjub_identity(
  self : CircuitBuilder,
  label : String,
) -> BabyJubWires {
  let x = self.alloc_private(label, Fr::zero())
  self.assert_const(x, Fr::zero(), label)
  { x, y: self.one(), }
}

///|
/// Multiply Base8 by a little-endian boolean bit vector. The gadget constrains
/// each bit and uses two-bit fixed-base windows.
pub fn CircuitBuilder::jubjub_mul_base8(
  self : CircuitBuilder,
  bits : Array[Wire],
  label : String,
) -> BabyJubWires raise ZkError {
  let zero = self.jubjub_identity(label)
  let mut acc = zero
  let mut base = BabyJubPoint::base8()
  for i = 0; i < bits.length(); i = i + 2 {
    let tag = "\{label}_\{i}"
    let low = bits[i]
    let high = if i + 1 < bits.length() { bits[i + 1] } else { zero.x }
    self.assert_bool(low, "\{tag}_lo")
    self.assert_bool(high, "\{tag}_hi")
    let both = self.mul(low, high, "\{tag}_both")
    let two = base.double()
    let three = two.add(base)
    let one = Fr::one()
    fn lookup(a : Fr, b : Fr, c : Fr, d : Fr, suffix : String) -> Wire {
      let k1 = b - a
      let k2 = c - a
      let k3 = d - b - c + a
      let value = a +
        self.val(low) * k1 +
        self.val(high) * k2 +
        self.val(both) * k3
      let wire = self.alloc_private("\{tag}_\{suffix}", value)
      self.enforce(
        [(self.one(), a), (low, k1), (high, k2), (both, k3)],
        [(self.one(), one)],
        [(wire, one)],
        "\{tag}_\{suffix}",
      )
      wire
    }
    let selected : BabyJubWires = {
      x: lookup(Fr::zero(), base.x, two.x, three.x, "x"),
      y: lookup(one, base.y, two.y, three.y, "y"),
    }
    acc = self.jubjub_add(acc, selected, "\{tag}_add")
    base = two.double()
  }
  acc
}

///|
// The point must be constrained to the curve and the bits to be boolean.
fn CircuitBuilder::jubjub_mul_bits(
  self : CircuitBuilder,
  p : BabyJubWires,
  bits : Array[Wire],
  label : String,
) -> BabyJubWires raise ZkError {
  let mut acc = self.jubjub_identity(label)
  for i = bits.length() - 1; i >= 0; i = i - 1 {
    let doubled = self.jubjub_double(acc, "\{label}_double_\{i}")
    let added = self.jubjub_add(doubled, p, "\{label}_add_\{i}")
    acc = {
      x: self.mux(bits[i], doubled.x, added.x, "\{label}_sel_x_\{i}"),
      y: self.mux(bits[i], doubled.y, added.y, "\{label}_sel_y_\{i}"),
    }
  }
  acc
}
