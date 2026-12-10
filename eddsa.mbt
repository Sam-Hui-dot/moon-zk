///|
/// Signature for the moon-zk Baby Jubjub/Poseidon transcript.
pub(all) struct EddsaPoseidonSignature {
  r : BabyJubPoint
  s : Fr
}

///|
// Domain word for "moon-zk/eddsa/v1".
let eddsa_domain : Fr = try! Fr::from_hex("6d6f6f6e2d7a6b2f65646473612f7631")

///|
fn eddsa_challenge(key : BabyJubPoint, r : BabyJubPoint, message : Fr) -> Fr {
  let mut state = eddsa_domain
  for word in [r.x, r.y, key.x, key.y, message] {
    state = poseidon2(state, word)
  }
  state
}

///|
/// Verify [S]Base8 = R + [H(R,A,M)]A for canonical, nonzero subgroup points.
pub fn eddsa_poseidon_verify(
  key : BabyJubPoint,
  message : Fr,
  signature : EddsaPoseidonSignature,
) -> Bool {
  let s = signature.s.to_u256()
  if s.cmp(babyjub_suborder) >= 0 ||
    key.x.is_zero() ||
    signature.r.x.is_zero() ||
    !key.is_in_subgroup() {
    return false
  }
  let h = eddsa_challenge(key, signature.r, message).to_u256()
  BabyJubPoint::base8().scalar_mul(s) == signature.r.add(key.scalar_mul(h))
}

///|
fn CircuitBuilder::eddsa_canonical_bits(
  self : CircuitBuilder,
  input : Wire,
  bound : U256,
  label : String,
) -> Array[Wire] {
  let value = self.val(input).to_u256()
  let zero = self.jubjub_identity(label).x
  let one = Fr::one()
  let bits = []
  let terms = []
  let mut less = zero
  let mut pow = one
  for i in 0..<bound.bit_length() {
    let bit = self.alloc_private(
      "\{label}_bit_\{i}",
      if value.bit(i) {
        one
      } else {
        Fr::zero()
      },
    )
    self.assert_bool(bit, "\{label}_bool_\{i}")
    bits.push(bit)
    terms.push((bit, pow))
    pow = pow.double()
    // Compare the prefixes through this bit, starting at the least significant.
    less = if bound.bit(i) {
      self.mux(bit, self.one(), less, "\{label}_lt_\{i}")
    } else {
      self.mux(bit, less, zero, "\{label}_lt_\{i}")
    }
  }
  self.assert_const(less, one, "\{label}_canonical")
  self.enforce(terms, [(self.one(), one)], [(input, one)], "\{label}_sum")
  bits
}

///|
/// Build a proof of a private EdDSA-Poseidon signature on a public message and
/// under a public Baby Jubjub key. Public inputs are Ax, Ay, message in order.
pub fn circuit_eddsa_poseidon(
  key : BabyJubPoint,
  message : Fr,
  signature : EddsaPoseidonSignature,
) -> (R1cs, Array[Fr]) raise ZkError {
  if !eddsa_poseidon_verify(key, message, signature) {
    raise ZkError::InvalidProof("invalid Baby Jubjub EdDSA-Poseidon signature")
  }
  let cb = CircuitBuilder::new("eddsa_poseidon")
  let a : BabyJubWires = {
    x: cb.alloc_public("Ax", key.x),
    y: cb.alloc_public("Ay", key.y),
  }
  let msg = cb.alloc_public("message", message)
  let r = cb.jubjub_private(signature.r, "R")
  let s = cb.alloc_private("S", signature.s)
  cb.jubjub_assert_on_curve(r, "R_on_curve")
  cb.assert_const(cb.is_zero(r.x, "R_x_zero"), Fr::zero(), "R_nonzero")

  // A=[8]Q for an on-curve Q proves that A lies in the prime subgroup.
  let inv8 = babyjub_suborder.mul_small_add(7UL, 1UL).0.shr1().shr1().shr1()
  let q = cb.jubjub_private(key.scalar_mul(inv8), "key_preimage")
  cb.jubjub_assert_on_curve(q, "key_preimage_on_curve")
  let mut recovered = q
  for i in 0..<3 {
    recovered = cb.jubjub_double(recovered, "key_cofactor_\{i}")
  }
  cb.assert_eq(recovered.x, a.x, "key_subgroup_x")
  cb.assert_eq(recovered.y, a.y, "key_subgroup_y")
  cb.assert_const(cb.is_zero(a.x, "key_x_zero"), Fr::zero(), "key_nonzero")

  let mut hash = cb.alloc_private("eddsa_domain", eddsa_domain)
  cb.assert_const(hash, eddsa_domain, "eddsa_domain")
  for i, word in [r.x, r.y, a.x, a.y, msg] {
    hash = cb.poseidon2(hash, word, "eddsa_hash_\{i}")
  }
  let hash_bits = cb.eddsa_canonical_bits(hash, fr_modulus, "hash")
  let s_bits = cb.eddsa_canonical_bits(s, babyjub_suborder, "S")
  let lhs = cb.jubjub_mul_base8(s_bits, "S_Base8")
  let ha = cb.jubjub_mul_bits(a, hash_bits, "hash_A")
  let rhs = cb.jubjub_add(r, ha, "R_plus_hash_A")
  cb.assert_eq(lhs.x, rhs.x, "signature_eq_x")
  cb.assert_eq(lhs.y, rhs.y, "signature_eq_y")
  let (r1cs, witness) = cb.finalize()
  r1cs.check_witness(witness)
  (r1cs, witness)
}

///|
fn eddsa_demo_signature() -> (BabyJubPoint, Fr, EddsaPoseidonSignature) raise ZkError {
  let base = BabyJubPoint::base8()
  let message = Fr::from_int(12345)
  let key = base.scalar_mul(U256::from_u64(17UL))
  let r = base.scalar_mul(U256::from_u64(29UL))
  let mut h = eddsa_challenge(key, r, message).to_u256()
  while h.cmp(babyjub_suborder) >= 0 {
    h = h.sub_borrow(babyjub_suborder).1
  }
  let mut s = h.mul_small_add(17UL, 29UL).0
  while s.cmp(babyjub_suborder) >= 0 {
    s = s.sub_borrow(babyjub_suborder).1
  }
  (key, message, { r, s: Fr::from_u256(s), })
}

///|
/// Build the preset using a fixed, publicly known demonstration signature.
pub fn circuit_eddsa_poseidon_demo() -> (R1cs, Array[Fr]) raise ZkError {
  let (key, message, signature) = eddsa_demo_signature()
  circuit_eddsa_poseidon(key, message, signature)
}

///|
test "Baby Jubjub Base8 and EdDSA reject invalid signatures and noncanonical scalars" {
  let base = BabyJubPoint::base8()
  assert_true(base.is_on_curve())
  assert_true(base.is_in_subgroup())
  assert_eq(base.add(base), base.scalar_mul(U256::from_u64(2UL)))
  let (key, message, signature) = eddsa_demo_signature()
  assert_true(eddsa_poseidon_verify(key, message, signature))
  assert_false(eddsa_poseidon_verify(key, message + Fr::one(), signature))
  assert_false(
    eddsa_poseidon_verify(key, message, {
      ..signature,
      s: signature.s + Fr::one(),
    }),
  )
  let wrapped = Fr::from_u256(
    signature.s.to_u256().add_carry(babyjub_suborder).0,
  )
  assert_false(
    eddsa_poseidon_verify(key, message, { ..signature, s: wrapped, }),
  )
  let torsion = BabyJubPoint::from_xy(Fr::zero(), -Fr::one())
  assert_false(torsion.is_in_subgroup())
  assert_false(eddsa_poseidon_verify(key.add(torsion), message, signature))
  let (r1cs, witness) = circuit_eddsa_poseidon(key, message, signature)
  assert_true(r1cs.is_satisfied(witness))
  witness[3] += Fr::one()
  assert_false(r1cs.is_satisfied(witness))
}
