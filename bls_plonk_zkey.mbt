///|
/// Validated snarkjs PLONK proving material for BLS12-381.
pub struct BlsPlonkZkey {
  priv tables : PlonkTables[BlsFr]
  priv srs : BlsKzgSrs
  priv pk : BlsPlonkProvingKey
}

///|
pub fn bls_plonk_zkey_from_bytes(
  data : BytesView,
) -> BlsPlonkZkey raise ZkError {
  let sections = plonk_sections(data)
  let info = plonk_dimensions(sections, 48, "bls12381", bls_fr_modulus)
  let h = zkey_section(sections, 2U)
  if read_bls_limbs_le(h, 4) != bls_fp_modulus {
    raise ZkError::InvalidZkey("wrong bls12381 base prime")
  }
  fn scalar(bytes : BytesView, off : Int32) -> BlsFr raise ZkError {
    plonk_lem(bytes, off, bls_fr_modulus, v => BlsFr::{ v, })
  }
  let n = info.domain_size
  let (_, power) = next_power_of_two(n)
  let fixed_commitments = []
  for i in 0..<8 {
    fixed_commitments.push(bls_zkey_g1(h, 172 + 96 * i))
  }
  let vk : BlsPlonkVerificationKey = {
    power,
    num_public: info.num_public,
    k1: scalar(h, 108),
    k2: scalar(h, 140),
    fixed_commitments,
    tau_g2: bls_zkey_g2(h, 940),
  }
  vk.check()
  let roots = bls_fr_powers(bls_snarkjs_root(power), n)
  let twiddles = bls_fr_powers(bls_snarkjs_root(power + 2), 2 * n)
  let tables = read_plonk_tables(
    sections,
    info,
    scalar,
    BlsFr::zero(),
    BlsFr::one(),
    roots,
    vk.k1,
    vk.k2,
    a => bls_radix2_fft_in_place(a, twiddles),
  )
  let powers = zkey_points(sections, 14U, n + 6, 96, bls_zkey_g1)
  for point in powers {
    if point.is_identity() {
      raise ZkError::InvalidZkey("identity BLS PLONK monomial point")
    }
  }
  let srs = bls_checked_powers(powers, vk.tau_g2)
  let fixed_poly = tables.coefficients[:8].to_owned()
  let (folded, weights) = plonk_fold_fixed(
    sections,
    b"moon-zk/plonk-fixed/bls12381/v1",
    bls_fr_modulus,
    fixed_poly,
    BlsFr::from_u256,
  )
  let expected = bls_g1_msm_raw(fixed_commitments, weights, subgroup=true)
  if !bls_kzg_commit_projective(srs, folded).sub(expected).is_identity() {
    raise ZkError::InvalidZkey("inconsistent PLONK fixed commitments")
  }
  let q = tables.extended
  let circuit : BlsPlonkCircuit = {
    num_wires: info.num_variables - info.num_additions,
    num_public: info.num_public,
    additions: tables.additions.map(t => {
      let (a, b, ka, kb) = t
      BlsPlonkAddition::{ a, b, ka, kb, }
    }),
    rows: Array::makei(info.num_constraints, i => BlsPlonkRow::{
      a: tables.wire(0, i),
      b: tables.wire(1, i),
      c: tables.wire(2, i),
      qm: q[0][4 * i],
      ql: q[1][4 * i],
      qr: q[2][4 * i],
      qo: q[3][4 * i],
      qc: q[4][4 * i],
    }),
  }
  {
    tables,
    srs,
    pk: {
      vk,
      circuit,
      fixed_poly,
      domain: plonk_domain(q, twiddles, BlsFr::from_int(n).inv().unwrap()),
    },
  }
}

///|
pub fn bls_plonk_zkey_to_bytes(key : BlsPlonkZkey) -> BytesView {
  let vk = key.pk.vk
  fn g1(out : Buffer, point : BlsG1) -> Unit {
    write_bls_limbs_le(out, point.x.v)
    write_bls_limbs_le(out, point.y.v)
  }
  fn g2(out : Buffer, point : BlsG2) -> Unit {
    for c in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
      write_bls_limbs_le(out, c.v)
    }
  }
  write_plonk_key(
    key.tables,
    48,
    out => write_bls_limbs_le(out, bls_fp_modulus),
    bls_fr_modulus,
    x => x.v,
    vk.k1,
    vk.k2,
    vk.fixed_commitments,
    vk.tau_g2,
    key.srs.powers,
    g1,
    g2,
  )
}

///|
pub fn bls_plonk_zkey_info(key : BlsPlonkZkey) -> PlonkZkeyInfo {
  key.tables.info
}

///|
pub fn bls_plonk_zkey_verification_key(
  key : BlsPlonkZkey,
) -> BlsPlonkVerificationKey {
  key.pk.vk
}

///|
/// Supply the original iden3 witness and fresh OS CSPRNG entropy per proof.
pub fn bls_plonk_prove_zkey(
  key : BlsPlonkZkey,
  witness : Array[BlsFr],
  entropy : BytesView,
) -> BlsPlonkProof raise ZkError {
  bls_plonk_prove(key.srs, key.pk, witness, entropy)
}
