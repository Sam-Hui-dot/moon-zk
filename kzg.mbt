///|
// SRS points are nonzero and immutable after import. Cache the two
// signed pairs once, independently of witness-dependent GLV digits.
priv struct KzgBases[P] {
  negative : Array[P]
  phi : Array[P]
  phi_negative : Array[P]
}

///|
fn[P] kzg_bases(
  powers : Array[P],
  neg : (P) -> P,
  phi : (P) -> P,
) -> KzgBases[P] {
  let image = powers.map(phi)
  { negative: powers.map(neg), phi: image, phi_negative: image.map(neg), }
}

///|
/// Monomial BN254 SRS: [1, tau, ..., tau^d] in G1 and [tau] in G2.
pub struct KzgSrs {
  priv powers : Array[G1Affine]
  priv bases : KzgBases[G1Affine]
  priv tau_g2 : G2Affine
}

///|
pub fn KzgSrs::max_degree(self : KzgSrs) -> Int32 {
  self.powers.length() - 1
}

///|
pub fn KzgSrs::verifier_point(self : KzgSrs) -> G2Affine {
  self.tau_g2
}

///|
fn G2Affine::valid_tau(self : G2Affine) -> Bool {
  self.x.c0.v.cmp(fp_modulus) < 0 &&
  self.x.c1.v.cmp(fp_modulus) < 0 &&
  self.y.c0.v.cmp(fp_modulus) < 0 &&
  self.y.c1.v.cmp(fp_modulus) < 0 &&
  !self.is_identity() &&
  self != G2Affine::generator() &&
  self != G2Affine::generator().neg() &&
  self.is_in_subgroup()
}

///|
/// Construct an SRS from ceremony points. Use the ceremony's authenticated
/// digest and transcript to establish provenance.
pub fn KzgSrs::from_points(
  powers : Array[G1Affine],
  tau_g2 : G2Affine,
) -> KzgSrs raise ZkError {
  kzg_owned_points(powers.copy(), tau_g2)
}

///|
fn kzg_owned_points(
  powers : Array[G1Affine],
  tau_g2 : G2Affine,
) -> KzgSrs raise ZkError {
  if powers.is_empty() ||
    powers[0] != G1Affine::generator() ||
    !tau_g2.valid_tau() {
    raise ZkError::InvalidInput("invalid KZG SRS generators")
  }
  for point in powers {
    if point.is_identity() || !point.is_on_curve() {
      raise ZkError::InvalidInput("invalid KZG monomial point")
    }
  }
  { powers, bases: kzg_bases(powers, G1Affine::neg, G1Affine::phi), tau_g2, }
}

///|
/// Generate a local SRS. The entropy must be secret, random, and discarded.
pub fn kzg_local_setup(
  max_degree : Int32,
  entropy : BytesView,
) -> KzgSrs raise ZkError {
  kzg_setup_with_tau(
    max_degree,
    ScalarEntropy::{ bytes: entropy, offset: 0, }.next_nonzero_fr(),
  )
}

///|
fn kzg_setup_with_tau(max_degree : Int32, tau : Fr) -> KzgSrs raise ZkError {
  if max_degree < 0 ||
    max_degree > 1 << 28 ||
    tau.is_zero() ||
    tau == Fr::one() ||
    tau == -Fr::one() {
    raise ZkError::InvalidInput("invalid KZG setup parameters")
  }
  let mul = fixed_generator_mul(
    G1Projective::generator(),
    G1Projective::identity(),
    G1Projective::double,
    G1Projective::add_mixed,
    g1_batch_to_affine,
    6,
  )
  let powers = g1_batch_to_affine(
    fr_powers(tau, max_degree + 1).map(s => mul(s.to_u256())),
  )
  {
    powers,
    bases: kzg_bases(powers, G1Affine::neg, G1Affine::phi),
    tau_g2: G2Affine::generator().scalar_mul(tau).to_affine(),
  }
}

///|
/// Import monomial points from a BN254 snarkjs .ptau (with or without Phase-2
/// preparation). max_degree selects the prefix to retain.
pub fn kzg_srs_from_ptau(
  data : BytesView,
  max_degree : Int32,
) -> KzgSrs raise ZkError {
  let sections = read_iden3_sections(data, b"ptau", 1U, 15U)
  guard sections.get(1U) is Some(header) &&
    sections.get(2U) is Some(g1) &&
    sections.get(3U) is Some(g2) else {
    raise ZkError::InvalidInput(
      "missing Powers of Tau header or monomial section",
    )
  }
  if header.length() != 44 ||
    read_u32_le(header, 0) != 32U ||
    read_u256_le(header, 4) != fp_modulus {
    raise ZkError::InvalidInput("expected BN254 Powers of Tau")
  }
  let power = read_u32_le(header, 36)
  if power < 1U || power > 28U {
    raise ZkError::InvalidInput("invalid Powers of Tau power")
  }
  let size = 1UL << power.reinterpret_as_int()
  if g1.length().to_uint64() != (2UL * size - 1UL) * 64UL ||
    g2.length().to_uint64() != size * 128UL ||
    max_degree < 0 ||
    max_degree.to_uint64() >= 2UL * size - 1UL {
    raise ZkError::InvalidInput(
      "invalid Powers of Tau size or requested degree",
    )
  }
  if zkey_g2(g2, 0) != G2Affine::generator() {
    raise ZkError::InvalidInput("unexpected Powers of Tau G2 generator")
  }
  let powers = []
  for i in 0..<=max_degree {
    powers.push(zkey_g1(g1, i * 64))
  }
  kzg_owned_points(powers, zkey_g2(g2, 128))
}

///|
/// Encode MZKS v1, using EIP-196 G1 and EIP-197 G2 coordinates.
pub fn kzg_srs_to_bytes(srs : KzgSrs) -> Bytes {
  let out = Buffer()
  out.write_bytesview(b"MZKS"[:])
  write_u32_le(out, 1U)
  write_u32_le(out, srs.powers.length().reinterpret_as_uint())
  out.write_bytesview(srs.tau_g2.to_eip197_bytes()[:])
  for point in srs.powers {
    out.write_bytesview(point.to_eip196_bytes()[:])
  }
  out.to_bytes()
}

///|
pub fn kzg_srs_from_bytes(data : BytesView) -> KzgSrs raise ZkError {
  if data.length() < 204 || data[:4] != b"MZKS"[:] || read_u32_le(data, 4) != 1U {
    raise ZkError::InvalidInput("invalid MZKS v1 header")
  }
  let count = read_u32_le(data, 8)
  if count.to_uint64() * 64UL != (data.length() - 140).to_uint64() {
    raise ZkError::InvalidInput("invalid MZKS point count")
  }
  let powers = []
  for i in 0..<count.reinterpret_as_int() {
    let start = 140 + 64 * i
    powers.push(G1Affine::from_eip196_bytes(data[start:start + 64]))
  }
  kzg_owned_points(powers, G2Affine::from_eip197_bytes(data[12:140]))
}

///|
/// Check the full monomial recurrence with one Fiat–Shamir batched pairing.
pub fn kzg_validate_srs(srs : KzgSrs) -> Bool {
  let count = srs.max_degree()
  if count == 0 {
    return true
  }
  let transcript = Buffer()
  transcript.write_bytesview(b"moon-zk/srs-check/v1"[:])
  transcript.write_bytesview(kzg_srs_to_bytes(srs)[:])
  let challenge = keccak_scalar(transcript)
  if challenge.is_zero() {
    return false
  }
  // L = P1 + c P2 + ... + c^(n-1) Pn. The very same recurrence
  // check has R = P0 + c L - c^n Pn, saving a second full MSM.
  let weights = fr_powers(challenge, count)
  let last = weights[count - 1] * challenge
  let sum = g1_msm_raw(
    srs.powers,
    weights.map(Fr::to_u256)[:],
    cache=srs.bases,
    start=1,
  )
  let pair = g1_batch_to_affine([
    sum,
    sum
    .scalar_mul(challenge)
    .add_mixed(srs.powers[0])
    .sub(srs.powers[count].scalar_mul(last)),
  ])
  let left = pair[0]
  let right = pair[1]
  multi_pairing_check([(left, G2Affine::generator()), (right.neg(), srs.tau_g2)])
}

///|
/// Evaluate coefficients in ascending monomial order by Horner's rule.
pub fn polynomial_evaluate(poly : Array[Fr], point : Fr) -> Fr {
  let mut result = Fr::zero()
  for i = poly.length() - 1; i >= 0; i = i - 1 {
    result = result * point + poly[i]
  }
  result
}

///|
fn polynomial_divide_linear(poly : Array[Fr], point : Fr) -> (Array[Fr], Fr) {
  if poly.is_empty() {
    return ([], Fr::zero())
  }
  let quotient = Array::make(poly.length() - 1, Fr::zero())
  let mut remainder = poly[poly.length() - 1]
  for i = quotient.length() - 1; i >= 0; i = i - 1 {
    quotient[i] = remainder
    remainder = remainder * point + poly[i]
  }
  (quotient, remainder)
}

///|
pub fn kzg_commit(srs : KzgSrs, poly : Array[Fr]) -> G1Affine raise ZkError {
  kzg_commit_projective(srs, poly).to_affine()
}

///|
fn kzg_commit_projective(
  srs : KzgSrs,
  poly : Array[Fr],
) -> G1Projective raise ZkError {
  if poly.length() > srs.powers.length() {
    raise ZkError::InvalidInput("polynomial exceeds KZG SRS degree")
  }
  let raw = poly.map(Fr::to_u256)
  g1_msm_raw(srs.powers, raw[:], cache=srs.bases)
}

///|
#derive(Eq, Debug)
pub(all) struct KzgOpening {
  value : Fr
  proof : G1Affine
}

///|
pub fn kzg_open(
  srs : KzgSrs,
  poly : Array[Fr],
  point : Fr,
) -> KzgOpening raise ZkError {
  let (proof, value) = kzg_open_projective(srs, poly, point)
  { value, proof: proof.to_affine(), }
}

///|
fn kzg_open_projective(
  srs : KzgSrs,
  poly : Array[Fr],
  point : Fr,
) -> (G1Projective, Fr) raise ZkError {
  if poly.length() > srs.powers.length() {
    raise ZkError::InvalidInput("polynomial exceeds KZG SRS degree")
  }
  let (quotient, value) = polynomial_divide_linear(poly, point)
  (kzg_commit_projective(srs, quotient), value)
}

///|
pub fn kzg_verify(
  tau_g2 : G2Affine,
  commitment : G1Affine,
  point : Fr,
  opening : KzgOpening,
) -> Bool {
  kzg_verify_batch(tau_g2, [commitment], [point], [opening])
}

///|
/// Open at one point per polynomial. The verifier batches arbitrary distinct
/// or repeated points into one pairing product. The proof carries one G1 per query.
pub fn kzg_open_batch(
  srs : KzgSrs,
  polys : Array[Array[Fr]],
  points : Array[Fr],
) -> Array[KzgOpening] raise ZkError {
  if polys.is_empty() || polys.length() != points.length() {
    raise ZkError::InvalidInput("KZG batch requires one point per polynomial")
  }
  let result = []
  for i, poly in polys {
    result.push(kzg_open(srs, poly, points[i]))
  }
  result
}

///|
pub fn kzg_verify_batch(
  tau_g2 : G2Affine,
  commitments : Array[G1Affine],
  points : Array[Fr],
  openings : Array[KzgOpening],
) -> Bool {
  let n = points.length()
  if n == 0 ||
    commitments.length() != n ||
    openings.length() != n ||
    !tau_g2.valid_tau() {
    return false
  }
  let transcript = Buffer()
  transcript.write_bytesview(b"moon-zk/kzg-batch/v1"[:])
  transcript.write_bytesview(tau_g2.to_eip197_bytes()[:])
  let proofs = []
  for i in 0..<n {
    let opening = openings[i]
    if !commitments[i].is_on_curve() || !opening.proof.is_on_curve() {
      return false
    }
    transcript.write_bytesview(commitments[i].to_eip196_bytes()[:])
    transcript.write_bytesview(points[i].to_be_bytes()[:])
    transcript.write_bytesview(opening.value.to_be_bytes()[:])
    transcript.write_bytesview(opening.proof.to_eip196_bytes()[:])
    proofs.push(opening.proof)
  }
  let challenge = keccak_scalar(transcript)
  if challenge.is_zero() {
    return false
  }
  let weights = fr_powers(challenge, n)
  let mut value = Fr::zero()
  let point_weights = Array::makei(n, i => {
    value += weights[i] * openings[i].value
    (weights[i] * points[i]).to_u256()
  })
  let raw = weights.map(Fr::to_u256)
  let lhs = g1_msm_raw(commitments, raw[:]) +
    g1_msm_raw(proofs, point_weights[:]) -
    G1Affine::generator().scalar_mul(value)
  let rhs = g1_msm_raw(proofs, raw[:])
  multi_pairing_check([
    (lhs.to_affine(), G2Affine::generator()),
    (rhs.neg().to_affine(), tau_g2),
  ])
}
