///|
/// An imported snarkjs Groth16 v1 key. The query tables stay private so their
/// validated dimensions cannot be changed after decoding.
struct BlsZkey {
  order : Array[UInt32]
  contributions : BytesView
  info : ZkeyInfo
  pk : BlsProvingKey
  coeffs : Array[ZkeyCoefficient[BlsFr]]
}

///|
fn read_bls_limbs_le(
  data : BytesView,
  offset : Int32,
) -> BlsFpLimbs raise ZkError {
  BlsFpLimbs::new(
    read_u64_le(data, offset),
    read_u64_le(data, offset + 8),
    read_u64_le(data, offset + 16),
    read_u64_le(data, offset + 24),
    read_u64_le(data, offset + 32),
    read_u64_le(data, offset + 40),
  )
}

///|
// ffjavascript LEM uses the same R = 2^384 as BlsFp.
fn bls_zkey_fp(data : BytesView, offset : Int32) -> BlsFp raise ZkError {
  let raw = read_bls_limbs_le(data, offset)
  if raw.sub_borrow(bls_fp_modulus).borrow == 0UL {
    raise ZkError::InvalidFieldElement(
      "noncanonical BLS zkey coordinate at \{offset}",
    )
  }
  BlsFp::from_montgomery(raw)
}

///|
fn bls_zkey_g1(data : BytesView, offset : Int32) -> BlsG1 raise ZkError {
  let p = BlsG1::from_xy_or_zero(
    bls_zkey_fp(data, offset),
    bls_zkey_fp(data, offset + 48),
  )
  // from_xy_or_zero checked the curve equation above.
  if !p.has_prime_order() {
    raise ZkError::InvalidSubgroup("BLS G1 outside subgroup at \{offset}")
  }
  p
}

///|
fn bls_zkey_g2(data : BytesView, offset : Int32) -> BlsG2 raise ZkError {
  let p = BlsG2::from_xy_or_zero(
    BlsFp2::new(bls_zkey_fp(data, offset), bls_zkey_fp(data, offset + 48)),
    BlsFp2::new(bls_zkey_fp(data, offset + 96), bls_zkey_fp(data, offset + 144)),
  )
  // from_xy_or_zero checked the curve equation above.
  if !p.has_prime_order() {
    raise ZkError::InvalidSubgroup("BLS G2 outside subgroup at \{offset}")
  }
  p
}

///|
/// Parse a standard ten-section BLS12-381 Groth16 zkey v1. Validates the
/// serialization and group membership. Ceremony verification is separate.
pub fn bls_zkey_from_bytes(data : BytesView) -> BlsZkey raise ZkError {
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
  if header.length() != 964 ||
    read_u32_le(header, 0) != 48U ||
    read_bls_limbs_le(header, 4) != bls_fp_modulus ||
    read_u32_le(header, 52) != 32U ||
    read_u256_le(header, 56) != bls_fr_modulus {
    raise ZkError::InvalidZkey(
      "expected the 964-byte Groth16 header with BLS12-381 primes",
    )
  }
  let vars = read_u32_le(header, 88)
  let public_count = read_u32_le(header, 92)
  let domain = read_u32_le(header, 96)
  if vars > 0x7fffffffU ||
    public_count >= vars ||
    domain == 0U ||
    domain > 1U << 30 ||
    (domain & (domain - 1U)) != 0U ||
    public_count >= domain {
    raise ZkError::InvalidZkey(
      "invalid variable, public input or FFT domain dimensions",
    )
  }
  let num_variables = vars.reinterpret_as_int()
  let num_public = public_count.reinterpret_as_int()
  let domain_size = domain.reinterpret_as_int()
  let num_contributions = zkey_contributions(zkey_section(sections, 10U), 96, (
    data,
    off,
  ) => {
    for i in 0..<3 {
      if bls_zkey_g1(data, off + i * 96).is_identity() {
        raise ZkError::InvalidZkey("identity Phase-2 G1 point")
      }
    }
    if bls_zkey_g2(data, off + 288).is_identity() {
      raise ZkError::InvalidZkey("identity Phase-2 G2 point")
    }
  })
  let coeffs : Array[ZkeyCoefficient[BlsFr]] = zkey_coefficients(
    zkey_section(sections, 4U),
    vars,
    domain,
    bls_fr_modulus,
    raw => { v: bls_fr_mont(raw, U256::one()), },
  )
  let vk : BlsVerifyingKey = {
    alpha_g1: bls_zkey_g1(header, 100),
    beta_g2: bls_zkey_g2(header, 292),
    gamma_g2: bls_zkey_g2(header, 484),
    delta_g2: bls_zkey_g2(header, 772),
    ic: zkey_points(sections, 3U, num_public + 1, 96, bls_zkey_g1),
  }
  let beta_g1 = bls_zkey_g1(header, 196)
  let delta_g1 = bls_zkey_g1(header, 676)
  if vk.alpha_g1.is_identity() ||
    vk.beta_g2.is_identity() ||
    vk.gamma_g2.is_identity() ||
    vk.delta_g2.is_identity() ||
    beta_g1.is_identity() ||
    delta_g1.is_identity() {
    raise ZkError::InvalidZkey("Groth16 setup points must be non-identity")
  }
  let pk : BlsProvingKey = {
    vk,
    beta_g1,
    delta_g1,
    a_query: zkey_points(sections, 5U, num_variables, 96, bls_zkey_g1),
    b_g1_query: zkey_points(sections, 6U, num_variables, 96, bls_zkey_g1),
    b_g2_query: zkey_points(sections, 7U, num_variables, 192, bls_zkey_g2),
    l_query: zkey_points(
      sections,
      8U,
      num_variables - num_public - 1,
      96,
      bls_zkey_g1,
    ),
    h_query: zkey_points(sections, 9U, domain_size, 96, bls_zkey_g1),
  }
  let info : ZkeyInfo = {
    protocol: "groth16",
    curve: "bls12381",
    num_variables,
    num_public,
    domain_size,
    num_contributions,
  }
  {
    order: sections.keys().to_array(),
    contributions: zkey_section(sections, 10U),
    info,
    pk,
    coeffs,
  }
}

///|
fn write_bls_limbs_le(out : Buffer, x : BlsFpLimbs) -> Unit {
  for w in [x.l0, x.l1, x.l2, x.l3, x.l4, x.l5] {
    write_u64_le(out, w)
  }
}

///|
/// Rebuild all query tables and coefficients. Preserve the writer's section
/// order and the checked Phase-2 transcript (including variable-length TLVs).
pub fn bls_zkey_to_bytes(key : BlsZkey) -> BytesView {
  let out = Buffer()
  let pk = key.pk
  let info = key.info
  out.write_bytesview(b"zkey"[:])
  write_u32_le(out, 1U)
  write_u32_le(out, 10U)
  fn g1(p : BlsG1) -> Unit {
    write_bls_limbs_le(out, p.x.v)
    write_bls_limbs_le(out, p.y.v)
  }
  fn g2(p : BlsG2) -> Unit {
    for c in [p.x.c0, p.x.c1, p.y.c0, p.y.c1] {
      write_bls_limbs_le(out, c.v)
    }
  }
  fn word(x : Int32) -> Unit {
    write_u32_le(out, x.reinterpret_as_uint())
  }
  fn size(x : Int32) -> Unit {
    write_u64_le(out, x.to_uint64())
  }
  for id in key.order {
    write_u32_le(out, id)
    match id {
      1U => {
        size(4)
        word(1)
      }
      2U => {
        size(964)
        word(48)
        write_bls_limbs_le(out, bls_fp_modulus)
        word(32)
        write_u256_le(out, bls_fr_modulus)
        word(info.num_variables)
        word(info.num_public)
        word(info.domain_size)
        g1(pk.vk.alpha_g1)
        g1(pk.beta_g1)
        g2(pk.vk.beta_g2)
        g2(pk.vk.gamma_g2)
        g1(pk.delta_g1)
        g2(pk.vk.delta_g2)
      }
      4U => {
        size(4 + 44 * key.coeffs.length())
        word(key.coeffs.length())
        for c in key.coeffs {
          word(c.matrix)
          word(c.row)
          word(c.wire)
          write_u256_le(out, bls_fr_mont(c.value.v, bls_fr_r2))
        }
      }
      7U => {
        size(192 * pk.b_g2_query.length())
        for q in pk.b_g2_query {
          g2(q)
        }
      }
      10U => {
        size(key.contributions.length())
        out.write_bytesview(key.contributions)
      }
      _ => {
        let points = match id {
          3U => pk.vk.ic
          5U => pk.a_query
          6U => pk.b_g1_query
          8U => pk.l_query
          _ => pk.h_query
        }
        size(96 * points.length())
        for p in points {
          g1(p)
        }
      }
    }
  }
  out.to_bytes()[:]
}

///|
pub fn bls_zkey_info(key : BlsZkey) -> ZkeyInfo {
  key.info
}

///|
/// Extract the verification key for bls_vk_to_snarkjs_json or bls_groth16_verify.
pub fn bls_zkey_verification_key(key : BlsZkey) -> BlsVerifyingKey {
  { ..key.pk.vk, ic: key.pk.vk.ic.copy(), }
}

///|
/// Prove from a matching witness in iden3 wire order. Draw fresh secret
/// CSPRNG bytes for each call (2048 recommended). Verify the resulting
/// proof before using it to detect a wrong key or unsatisfied witness.
pub fn bls_groth16_prove_zkey(
  key : BlsZkey,
  witness : Array[BlsFr],
  entropy : BytesView,
) -> BlsProof raise ZkError {
  let n = key.info.domain_size
  if witness.length() != key.info.num_variables {
    raise ZkError::InvalidInput(
      "zkey expects \{key.info.num_variables} witness wires, got \{witness.length()}",
    )
  }
  if witness[0] != BlsFr::one() {
    raise ZkError::InvalidInput("witness wire 0 must equal 1")
  }
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  let r = source.next_nonzero_bls_fr()
  let s = source.next_nonzero_bls_fr()
  let a = Array::make(n, BlsFr::zero())
  let b = Array::make(n, BlsFr::zero())
  let matrices = [a, b]
  for coeff in key.coeffs {
    let matrix = matrices[coeff.matrix]
    matrix[coeff.row] += coeff.value.mul(witness[coeff.wire])
  }
  let c = Array::makei(n, i => a[i].mul(b[i]))
  let (_, log_n) = next_power_of_two(n)
  // Section 9 is already in the odd coset's Lagrange basis, including
  // division by the vanishing polynomial. Use the numerator directly.
  let shift = bls_snarkjs_root(log_n + 1)
  let _ = bls_qap_coset_numerator(a, b, c, shift.square(), shift)
  bls_prove_from_queries(key.pk, witness, a, r, s)
}

///|
// ffjavascript uses the least non-square (5), whereas Deneb uses 7.
// Section 9 depends on the exact ordering of the odd 2n-th roots.
fn bls_snarkjs_root(log_n : Int32) -> BlsFr {
  let (_, exponent) = bls_fr_modulus.sub_borrow(U256::one())
  let mut e = exponent
  for _ in 0..<log_n {
    e = e.shr1()
  }
  BlsFr::from_int(5).pow(e)
}
