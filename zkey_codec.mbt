///|
/// An imported snarkjs Groth16 v1 key. The query tables stay private so their
/// validated dimensions cannot be changed after decoding.
pub struct Zkey {
  priv source : BytesView
  priv info : ZkeyInfo
  priv pk : ProvingKey
  priv coeffs : Array[ZkeyCoefficient[Fr]]
}

///|
/// Dimensions and Phase-2 contribution count stored in a Groth16 zkey.
pub struct ZkeyInfo {
  protocol : String
  curve : String
  num_variables : Int32
  num_public : Int32
  domain_size : Int32
  num_contributions : Int32
}

///|
priv struct ZkeyCoefficient[T] {
  matrix : Int32
  row : Int32
  wire : Int32
  value : T
}

///|
fn zkey_section(
  sections : Map[UInt32, BytesView],
  id : UInt32,
) -> BytesView raise ZkError {
  match sections.get(id) {
    Some(section) => section
    None => raise ZkError::InvalidZkey("missing section \{id}")
  }
}

///|
fn zkey_fp(data : BytesView, offset : Int32) -> Fp raise ZkError {
  let raw = read_u256_le(data, offset)
  if raw.cmp(fp_modulus) >= 0 {
    raise ZkError::InvalidFieldElement(
      "noncanonical zkey Fp coordinate at section offset \{offset}",
    )
  }
  // ffjavascript LEM and Fp use the same 2^256 Montgomery radix.
  Fp::from_raw(raw)
}

///|
fn zkey_g1(data : BytesView, offset : Int32) -> G1Affine raise ZkError {
  G1Affine::from_xy_or_zero(zkey_fp(data, offset), zkey_fp(data, offset + 32))
}

///|
fn zkey_g2(data : BytesView, offset : Int32) -> G2Affine raise ZkError {
  // Fq2 is c0 followed by c1 in LEM, including inside each affine coordinate.
  G2Affine::from_xy_or_zero(
    Fq2::new(zkey_fp(data, offset), zkey_fp(data, offset + 32)),
    Fq2::new(zkey_fp(data, offset + 64), zkey_fp(data, offset + 96)),
  )
}

///|
fn[T] zkey_points(
  sections : Map[UInt32, BytesView],
  id : UInt32,
  count : Int32,
  width : Int32,
  read_point : (BytesView, Int32) -> T raise ZkError,
) -> Array[T] raise ZkError {
  let data = zkey_section(sections, id)
  if data.length() % width != 0 || data.length() / width != count {
    raise ZkError::InvalidZkey("incorrect point table length in section \{id}")
  }
  let points = []
  for i in 0..<count {
    let point = read_point(data, i * width) catch {
      InvalidFieldElement(message) =>
        raise ZkError::InvalidFieldElement("zkey section \{id}: \{message}")
      InvalidCurvePoint(_) =>
        raise ZkError::InvalidCurvePoint(
          "zkey section \{id} point \{i} is off curve",
        )
      InvalidSubgroup(_) =>
        raise ZkError::InvalidSubgroup(
          "zkey section \{id} point \{i} is outside the prime-order subgroup",
        )
      error => raise error
    }
    points.push(point)
  }
  points
}

///|
fn[T] zkey_coefficients(
  data : BytesView,
  vars : UInt32,
  domain : UInt32,
  prime : U256,
  decode : (U256) -> T,
) -> Array[ZkeyCoefficient[T]] raise ZkError {
  if data.length() < 4 || (data.length() - 4) % 44 != 0 {
    raise ZkError::InvalidZkey("incorrect coefficient section length")
  }
  let count = (data.length() - 4) / 44
  if read_u32_le(data, 0) != count.reinterpret_as_uint() {
    raise ZkError::InvalidZkey("coefficient count does not match section 4")
  }
  let coeffs : Array[ZkeyCoefficient[T]] = []
  for i in 0..<count {
    let offset = 4 + 44 * i
    let matrix = read_u32_le(data, offset)
    let row = read_u32_le(data, offset + 4)
    let wire = read_u32_le(data, offset + 8)
    if matrix > 1U || row >= domain || wire >= vars {
      raise ZkError::InvalidZkey(
        "coefficient \{i} has out-of-range matrix \{matrix}, row \{row} or wire \{wire}",
      )
    }
    let raw = read_u256_le(data, offset + 12)
    if raw.cmp(prime) >= 0 {
      raise ZkError::InvalidFieldElement("noncanonical zkey coefficient \{i}")
    }
    // zkey stores c*R^2. Remove one R to obtain the library's Fr representation.
    let value = decode(raw)
    coeffs.push({
      matrix: matrix.reinterpret_as_int(),
      row: row.reinterpret_as_int(),
      wire: wire.reinterpret_as_int(),
      value,
    })
  }
  coeffs
}

///|
fn zkey_contribution_params(
  data : BytesView,
  kind : UInt32,
) -> Unit raise ZkError {
  let mut offset = 0
  let mut last = 0
  let mut beacon = false
  let mut exponent = false
  while offset < data.length() {
    let tag = data[offset].to_int()
    offset += 1
    if tag <= last || tag > 3 || offset == data.length() {
      raise ZkError::InvalidZkey(
        "invalid Phase-2 contribution parameter tag or length",
      )
    }
    last = tag
    let value = data[offset].to_int()
    offset += 1
    if tag == 2 {
      if value < 10 || value > 63 {
        raise ZkError::InvalidZkey("invalid Phase-2 beacon iteration exponent")
      }
      exponent = true
    } else {
      if value > data.length() - offset || (tag == 3 && value == 0) {
        raise ZkError::InvalidZkey(
          "invalid Phase-2 contribution parameter length",
        )
      }
      offset += value
      beacon = tag == 3
    }
  }
  if exponent != (kind == 1U) || beacon != (kind == 1U) {
    raise ZkError::InvalidZkey(
      "invalid Phase-2 beacon parameters for contribution type",
    )
  }
}

///|
fn zkey_contributions(
  data : BytesView,
  g1_size : Int32,
  check_points : (BytesView, Int32) -> Unit raise ZkError,
) -> Int32 raise ZkError {
  // Section 10 begins with the 64-byte circuit hash and a uint32 count.
  if data.length() < 68 {
    raise ZkError::InvalidZkey("truncated Phase-2 contribution header")
  }
  let fixed = 5 * g1_size + 72
  let count = read_u32_le(data, 64)
  if count > ((data.length() - 68) / fixed).reinterpret_as_uint() {
    raise ZkError::InvalidZkey(
      "Phase-2 contribution count exceeds section length",
    )
  }
  let mut offset = 68
  for i in 0..<count.reinterpret_as_int() {
    if data.length() - offset < fixed {
      raise ZkError::InvalidZkey("truncated Phase-2 contribution \{i}")
    }
    // deltaAfter, g1_s, g1_sx, g2_spx, 64-byte transcript, type and TLV length.
    let kind = read_u32_le(data, offset + fixed - 8)
    let length = read_u32_le(data, offset + fixed - 4)
    if kind > 1U ||
      length > (data.length() - offset - fixed).reinterpret_as_uint() {
      raise ZkError::InvalidZkey(
        "invalid Phase-2 contribution \{i} type or length",
      )
    }
    check_points(data, offset)
    let start = offset + fixed
    offset = start + length.reinterpret_as_int()
    zkey_contribution_params(data[start:offset], kind)
  }
  if offset != data.length() {
    raise ZkError::InvalidZkey("trailing data in Phase-2 contributions section")
  }
  count.reinterpret_as_int()
}

///|
/// Parse a standard ten-section BN254 Groth16 zkey v1. Validates the
/// serialization and group membership. Ceremony verification is separate.
pub fn zkey_from_bytes(data : BytesView) -> Zkey raise ZkError {
  let sections = read_iden3_sections(data, b"zkey", 1U, 10U) catch {
    InvalidInput(message) => raise ZkError::InvalidZkey(message)
    error => raise error
  }
  let protocol = zkey_section(sections, 1U)
  if protocol.length() != 4 || read_u32_le(protocol, 0) != 1U {
    raise ZkError::InvalidZkey("expected Groth16 protocol ID 1")
  }
  if read_u32_le(data, 8) != 10U {
    raise ZkError::InvalidZkey("expected exactly ten Groth16 sections")
  }
  let header = zkey_section(sections, 2U)
  if header.length() != 660 ||
    read_u32_le(header, 0) != 32U ||
    read_u256_le(header, 4) != fp_modulus ||
    read_u32_le(header, 36) != 32U ||
    read_u256_le(header, 40) != fr_modulus {
    raise ZkError::InvalidZkey(
      "expected the 660-byte Groth16 header with BN254 primes",
    )
  }
  let vars = read_u32_le(header, 72)
  let public_count = read_u32_le(header, 76)
  let domain = read_u32_le(header, 80)
  if vars > 0x7fffffffU ||
    public_count >= vars ||
    domain == 0U ||
    domain > 1U << 28 ||
    (domain & (domain - 1U)) != 0U ||
    public_count >= domain {
    raise ZkError::InvalidZkey(
      "invalid variable, public input or FFT domain dimensions",
    )
  }
  let num_variables = vars.reinterpret_as_int()
  let num_public = public_count.reinterpret_as_int()
  let domain_size = domain.reinterpret_as_int()
  let num_contributions = zkey_contributions(zkey_section(sections, 10U), 64, (
    data,
    offset,
  ) => {
    let _ = zkey_g1(data, offset)
    let _ = zkey_g1(data, offset + 64)
    let _ = zkey_g1(data, offset + 128)
    let _ = zkey_g2(data, offset + 192)
  })
  let coeffs : Array[ZkeyCoefficient[Fr]] = zkey_coefficients(
    zkey_section(sections, 4U),
    vars,
    domain,
    fr_modulus,
    raw => { v: mont_to_canonical(raw, fr_modulus, fr_inv), },
  )
  let vk : VerifyingKey = {
    alpha_g1: zkey_g1(header, 84),
    beta_g2: zkey_g2(header, 212),
    gamma_g2: zkey_g2(header, 340),
    delta_g2: zkey_g2(header, 532),
    ic: zkey_points(sections, 3U, num_public + 1, 64, zkey_g1),
  }
  let beta_g1 = zkey_g1(header, 148)
  let delta_g1 = zkey_g1(header, 468)
  if vk.alpha_g1.is_identity() ||
    vk.beta_g2.is_identity() ||
    vk.gamma_g2.is_identity() ||
    vk.delta_g2.is_identity() ||
    beta_g1.is_identity() ||
    delta_g1.is_identity() {
    raise ZkError::InvalidZkey("Groth16 setup points must be non-identity")
  }
  let pk : ProvingKey = {
    vk,
    beta_g1,
    delta_g1,
    a_query: zkey_points(sections, 5U, num_variables, 64, zkey_g1),
    b_g1_query: zkey_points(sections, 6U, num_variables, 64, zkey_g1),
    b_g2_query: zkey_points(sections, 7U, num_variables, 128, zkey_g2),
    l_query: zkey_points(
      sections,
      8U,
      num_variables - num_public - 1,
      64,
      zkey_g1,
    ),
    h_query: zkey_points(sections, 9U, domain_size, 64, zkey_g1),
  }
  let info : ZkeyInfo = {
    protocol: "groth16",
    curve: "bn128",
    num_variables,
    num_public,
    domain_size,
    num_contributions,
  }
  { source: data, info, pk, coeffs, }
}

///|
/// Recover the original bytes, including section order and contribution data.
pub fn zkey_to_bytes(key : Zkey) -> BytesView {
  key.source
}

///|
pub fn zkey_info(key : Zkey) -> ZkeyInfo {
  key.info
}

///|
/// Extract the verification key for vk_to_snarkjs_json or groth16_verify.
pub fn zkey_verification_key(key : Zkey) -> VerifyingKey {
  { ..key.pk.vk, ic: key.pk.vk.ic.copy(), }
}

///|
/// Prove from a matching witness in iden3 wire order. Draw fresh secret
/// CSPRNG bytes for each call (2048 recommended). Verify the resulting
/// proof before using it to detect a wrong key or unsatisfied witness.
pub fn groth16_prove_zkey(
  key : Zkey,
  witness : Array[Fr],
  entropy : BytesView,
) -> Proof raise ZkError {
  let n = key.info.domain_size
  if witness.length() != key.info.num_variables {
    raise ZkError::InvalidInput(
      "zkey expects \{key.info.num_variables} witness wires, got \{witness.length()}",
    )
  }
  if witness[0] != Fr::one() {
    raise ZkError::InvalidInput("witness wire 0 must equal 1")
  }
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  let r = source.next_nonzero_fr()
  let s = source.next_nonzero_fr()
  let a = Array::make(n, Fr::zero())
  let b = Array::make(n, Fr::zero())
  let matrices = [a, b]
  for coeff in key.coeffs {
    let matrix = matrices[coeff.matrix]
    matrix[coeff.row] += coeff.value.mul(witness[coeff.wire])
  }
  let c = Array::makei(n, i => a[i].mul(b[i]))
  let (_, log_n) = next_power_of_two(n)
  let omega = Fr::root_of_unity(log_n)
  // snarkjs uses the odd half of the doubled domain, or its extended FFT
  // coset (the square of the least nonresidue) at full Fr two-adicity.
  let shift = if log_n < 28 {
    Fr::root_of_unity(log_n + 1)
  } else {
    Fr::multiplicative_generator().square()
  }
  // Section 9 contains the corresponding Lagrange-basis queries. They
  // already account for division by the vanishing polynomial. The MSM
  // consumes numerator evaluations in coset order.
  let _ = qap_coset_numerator(a, b, c, omega, shift)
  prove_from_queries(key.pk, witness, a, r, s)
}
