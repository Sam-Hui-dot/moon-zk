///|
/// Monomial BLS12-381 SRS: [1, tau, ..., tau^d] in G1 and [tau] in G2.
pub struct BlsKzgSrs {
  priv powers : Array[BlsG1]
  priv bases : KzgBases[BlsG1]
  priv tau_g2 : BlsG2
}

///|
pub fn BlsKzgSrs::max_degree(self : BlsKzgSrs) -> Int32 {
  self.powers.length() - 1
}

///|
pub fn BlsKzgSrs::verifier_point(self : BlsKzgSrs) -> BlsG2 {
  self.tau_g2
}

///|
fn BlsFr::canonical(self : BlsFr) -> Bool {
  self.v.cmp(bls_fr_modulus) < 0
}

///|
// Zero polynomials (including unused selectors) commit to canonical infinity.
fn BlsG1::valid_commitment(self : BlsG1) -> Bool {
  self == BlsG1::identity() || self.valid_groth16()
}

///|
fn BlsG2::valid_tau(self : BlsG2) -> Bool {
  self.valid_groth16() &&
  self != BlsG2::generator() &&
  self != BlsG2::generator().neg()
}

///|
/// Validate all supplied powers and check the recurrence before allowing
/// subgroup-only MSMs. Authenticate the ceremony transcript independently.
pub fn BlsKzgSrs::from_points(
  powers : Array[BlsG1],
  tau_g2 : BlsG2,
) -> BlsKzgSrs raise ZkError {
  for point in powers {
    if !point.valid_groth16() {
      raise ZkError::InvalidCurvePoint("invalid monomial G1 point")
    }
  }
  bls_checked_powers(powers.copy(), tau_g2)
}

///|
// Called only with decoded, nonzero subgroup points.
fn bls_checked_powers(
  powers : Array[BlsG1],
  tau_g2 : BlsG2,
) -> BlsKzgSrs raise ZkError {
  if powers.is_empty() || powers[0] != BlsG1::generator() || !tau_g2.valid_tau() {
    raise ZkError::InvalidInput("invalid BLS KZG generators")
  }
  let srs : BlsKzgSrs = {
    powers,
    bases: kzg_bases(powers, BlsG1::neg, BlsG1::phi),
    tau_g2,
  }
  if !bls_kzg_validate_srs(srs) {
    raise ZkError::InvalidInput("inconsistent BLS KZG monomial powers")
  }
  srs
}

///|
/// A public seed reveals tau. Never use these powers outside tests.
pub fn bls_kzg_setup_deterministic_for_test(
  max_degree : Int32,
  seed~ : UInt64,
) -> BlsKzgSrs raise ZkError {
  bls_kzg_setup_with_tau(
    max_degree,
    BlsFr::from_u256(SeedRng::new(seed).next_nonzero_fr().to_u256()),
  )
}

///|
/// Generate a local SRS. The entropy must be secret, random, and discarded.
pub fn bls_kzg_local_setup(
  max_degree : Int32,
  entropy : BytesView,
) -> BlsKzgSrs raise ZkError {
  bls_kzg_setup_with_tau(
    max_degree,
    ScalarEntropy::{ bytes: entropy, offset: 0, }.next_nonzero_bls_fr(),
  )
}

///|
fn bls_kzg_setup_with_tau(
  max_degree : Int32,
  tau : BlsFr,
) -> BlsKzgSrs raise ZkError {
  if max_degree < 0 ||
    max_degree > 1 << 28 ||
    tau.is_zero() ||
    tau == BlsFr::one() ||
    tau == -BlsFr::one() {
    raise ZkError::InvalidInput("invalid KZG setup parameters")
  }
  let g = BlsG1Projective::generator()
  let powers = bls_cell_g1_affine(
    bls_fr_powers(tau, max_degree + 1).map(s => g.mul_subgroup(s.to_u256())),
  )
  {
    powers,
    bases: kzg_bases(powers, BlsG1::neg, BlsG1::phi),
    tau_g2: BlsG2::generator().scalar_mul(tau).to_affine(),
  }
}

///|
/// Import monomial points from a BLS12-381 snarkjs .ptau (with or without Phase-2
/// preparation). max_degree selects the prefix to retain.
pub fn bls_kzg_srs_from_ptau(
  data : BytesView,
  max_degree : Int32,
) -> BlsKzgSrs raise ZkError {
  let sections = read_iden3_sections(data, b"ptau", 1U, 15U)
  guard sections.get(1U) is Some(header) &&
    sections.get(2U) is Some(g1) &&
    sections.get(3U) is Some(g2) else {
    raise ZkError::InvalidInput(
      "missing Powers of Tau header or monomial section",
    )
  }
  if header.length() != 60 ||
    read_u32_le(header, 0) != 48U ||
    read_bls_limbs_le(header, 4) != bls_fp_modulus {
    raise ZkError::InvalidInput("expected BLS12-381 Powers of Tau")
  }
  let power = read_u32_le(header, 52)
  if power < 1U ||
    power > 32U ||
    read_u32_le(header, 56) < power ||
    read_u32_le(header, 56) > 32U {
    raise ZkError::InvalidInput("invalid Powers of Tau power")
  }
  let size = 1UL << power.reinterpret_as_int()
  if g1.length().to_uint64() != (2UL * size - 1UL) * 96UL ||
    g2.length().to_uint64() != size * 192UL ||
    max_degree < 0 ||
    max_degree.to_uint64() >= 2UL * size - 1UL {
    raise ZkError::InvalidInput(
      "invalid Powers of Tau size or requested degree",
    )
  }
  if bls_zkey_g2(g2, 0) != BlsG2::generator() {
    raise ZkError::InvalidInput("unexpected Powers of Tau G2 generator")
  }
  let tau = bls_zkey_g2(g2, 192)
  for i in 2..<(g2.length() / 192) {
    if bls_zkey_g2(g2, i * 192).is_identity() {
      raise ZkError::InvalidCurvePoint("infinite G2 power")
    }
  }
  let powers = []
  for i in 0..<(g1.length() / 96) {
    let p = bls_zkey_g1(g1, i * 96)
    if p.is_identity() {
      raise ZkError::InvalidCurvePoint("infinite G1 power")
    }
    if i <= max_degree {
      powers.push(p)
    }
  }
  bls_checked_powers(powers, tau)
}

///|
/// Use the authenticated Ethereum ceremony. Older Lagrange-only files
/// need a forward group FFT: [tau^j] = sum_i omega^(ij) [L_i(tau)].
/// bls_setup_build already stored the bases in bit-reversed order.
pub fn bls_kzg_srs_from_setup(
  setup : BlsKzgSetup,
  max_degree : Int32,
) -> BlsKzgSrs raise ZkError {
  let n = eip4844_field_elements_per_blob
  if max_degree < 0 || max_degree >= n {
    raise ZkError::InvalidInput(
      "Ethereum setup supports degrees 0 through 4095",
    )
  }
  let tau = setup.g2_monomial[1]
  if !setup.g1_monomial.is_empty() {
    return bls_checked_powers(
      setup.g1_monomial[:max_degree + 1].to_owned(),
      tau,
    )
  }
  let points = setup.g1_lagrange.map(p => p.to_projective())
  let roots = bls_fr_powers(BlsFr::root_of_unity(12), n / 2)
  for width = 2; width <= n; width = width * 2 {
    let half = width / 2
    for start = 0; start < n; start = start + width {
      for j in 0..<half.min(max_degree + 1) {
        let lo = start + j
        let hi = lo + half
        let u = points[lo]
        let v = if j == 0 {
          points[hi]
        } else {
          points[hi].mul_subgroup(roots[j * (n / width)].to_u256())
        }
        points[lo] = u.add(v)
        points[hi] = u.sub(v)
      }
    }
  }
  BlsKzgSrs::from_points(
    bls_cell_g1_affine(points[:max_degree + 1].to_owned()),
    tau,
  )
}

///|
/// Check the full monomial recurrence with one Fiat–Shamir batched pairing.
pub fn bls_kzg_validate_srs(srs : BlsKzgSrs) -> Bool {
  let count = srs.max_degree()
  if count == 0 {
    return true
  }
  let transcript = Buffer()
  transcript.write_bytesview(b"moon-zk/bls-srs-check/v1"[:])
  transcript.write_bytesview(srs.tau_g2.to_compressed()[:])
  for point in srs.powers {
    transcript.write_bytesview(point.to_compressed()[:])
  }
  let challenge = bls_hash_to_scalar(transcript.to_bytes()[:])
  if challenge.is_zero() {
    return false
  }
  let weights = bls_fr_powers(challenge, count)
  // R = P0 + c L - c^count Pcount for the same transcript and weights.
  let sum = try! bls_g1_msm_raw(
    srs.powers,
    weights,
    subgroup=true,
    cache=srs.bases,
    start=1,
  )
  let last = weights[count - 1] * challenge
  let right = sum
    .mul_subgroup(challenge.to_u256())
    .add_mixed(srs.powers[0])
    .sub(srs.powers[count].to_projective().mul_subgroup(last.to_u256()))
  let pair = bls_cell_g1_affine([sum, right.neg()])
  bls_multi_pairing([(pair[0], BlsG2::generator()), (pair[1], srs.tau_g2)]).is_one()
}

///|
/// Evaluate coefficients in ascending monomial order by Horner's rule.
pub fn bls_polynomial_evaluate(poly : Array[BlsFr], point : BlsFr) -> BlsFr {
  let mut result = BlsFr::zero()
  for i = poly.length() - 1; i >= 0; i = i - 1 {
    result = result * point + poly[i]
  }
  result
}

///|
fn bls_polynomial_divide_linear(
  poly : Array[BlsFr],
  point : BlsFr,
) -> (Array[BlsFr], BlsFr) {
  if poly.is_empty() {
    return ([], BlsFr::zero())
  }
  let quotient = Array::make(poly.length() - 1, BlsFr::zero())
  let mut remainder = poly[poly.length() - 1]
  for i = quotient.length() - 1; i >= 0; i = i - 1 {
    quotient[i] = remainder
    remainder = remainder * point + poly[i]
  }
  (quotient, remainder)
}

///|
pub fn bls_kzg_commit(
  srs : BlsKzgSrs,
  poly : Array[BlsFr],
) -> BlsG1 raise ZkError {
  bls_kzg_commit_projective(srs, poly).to_affine()
}

///|
fn bls_kzg_commit_projective(
  srs : BlsKzgSrs,
  poly : Array[BlsFr],
) -> BlsG1Projective raise ZkError {
  if poly.length() > srs.powers.length() {
    raise ZkError::InvalidInput("polynomial exceeds KZG SRS degree")
  }
  for x in poly {
    if !x.canonical() {
      raise ZkError::InvalidFieldElement("invalid KZG coefficient")
    }
  }
  bls_g1_msm_raw(srs.powers, poly, subgroup=true, cache=srs.bases)
}

///|
#derive(Eq, Debug)
pub(all) struct BlsKzgOpening {
  value : BlsFr
  proof : BlsG1
}

///|
pub fn bls_kzg_open(
  srs : BlsKzgSrs,
  poly : Array[BlsFr],
  point : BlsFr,
) -> BlsKzgOpening raise ZkError {
  let (proof, value) = bls_kzg_open_projective(srs, poly, point)
  { value, proof: proof.to_affine(), }
}

///|
fn bls_kzg_open_projective(
  srs : BlsKzgSrs,
  poly : Array[BlsFr],
  point : BlsFr,
) -> (BlsG1Projective, BlsFr) raise ZkError {
  if poly.length() > srs.powers.length() {
    raise ZkError::InvalidInput("polynomial exceeds KZG SRS degree")
  }
  if !point.canonical() || poly.iter().any(x => !x.canonical()) {
    raise ZkError::InvalidFieldElement("invalid KZG scalar")
  }
  let (quotient, value) = bls_polynomial_divide_linear(poly, point)
  (bls_kzg_commit_projective(srs, quotient), value)
}

///|
pub fn bls_kzg_verify(
  tau_g2 : BlsG2,
  commitment : BlsG1,
  point : BlsFr,
  opening : BlsKzgOpening,
) -> Bool {
  if !tau_g2.valid_tau() ||
    !commitment.valid_commitment() ||
    !opening.proof.valid_commitment() ||
    !point.canonical() ||
    !opening.value.canonical() {
    return false
  }
  let lhs = commitment.to_projective() +
    opening.proof.to_projective().mul_subgroup(point.to_u256()) -
    BlsG1Projective::generator().mul_subgroup(opening.value.to_u256())
  bls_multi_pairing([
    (lhs.to_affine(), BlsG2::generator()),
    (opening.proof.neg(), tau_g2),
  ]).is_one()
}
