///|
/// Validated snarkjs PLONK proving material for BN254.
pub struct PlonkZkey {
  priv tables : PlonkTables[Fr]
  priv srs : KzgSrs
  priv pk : PlonkProvingKey
}

///|
pub fn plonk_zkey_from_bytes(data : BytesView) -> PlonkZkey raise ZkError {
  let sections = plonk_sections(data)
  let info = plonk_dimensions(sections, 32, "bn128", fr_modulus)
  let h = zkey_section(sections, 2U)
  if read_u256_le(h, 4) != fp_modulus {
    raise ZkError::InvalidZkey("wrong bn128 base prime")
  }
  fn scalar(bytes : BytesView, off : Int32) -> Fr raise ZkError {
    plonk_lem(bytes, off, fr_modulus, v => Fr::{ v, })
  }
  let n = info.domain_size
  let (_, power) = next_power_of_two(n)
  let fixed_commitments = []
  for i in 0..<8 {
    fixed_commitments.push(zkey_g1(h, 156 + 64 * i))
  }
  let vk : PlonkVerificationKey = {
    power,
    num_public: info.num_public,
    k1: scalar(h, 92),
    k2: scalar(h, 124),
    fixed_commitments,
    tau_g2: zkey_g2(h, 668),
  }
  vk.check()
  let roots = fr_powers(Fr::root_of_unity(power), n)
  let twiddles = fr_powers(Fr::root_of_unity(power + 2), 2 * n)
  let tables = read_plonk_tables(
    sections,
    info,
    scalar,
    Fr::zero(),
    Fr::one(),
    roots,
    vk.k1,
    vk.k2,
    a => radix2_fft_in_place(a, twiddles),
  )
  let powers = zkey_points(sections, 14U, n + 6, 64, zkey_g1)
  let srs = kzg_owned_points(powers, vk.tau_g2)
  if !kzg_validate_srs(srs) {
    raise ZkError::InvalidZkey("inconsistent PLONK monomial powers")
  }
  let fixed_poly = tables.coefficients[:8].to_owned()
  let (folded, weights) = plonk_fold_fixed(
    sections,
    b"moon-zk/plonk-fixed/bn254/v1",
    fr_modulus,
    fixed_poly,
    Fr::from_u256,
  )
  let expected = g1_msm(fixed_commitments, weights)
  if !kzg_commit_projective(srs, folded).sub(expected).is_identity() {
    raise ZkError::InvalidZkey("inconsistent PLONK fixed commitments")
  }
  let q = tables.extended
  let circuit : PlonkCircuit = {
    num_wires: info.num_variables - info.num_additions,
    num_public: info.num_public,
    additions: tables.additions.map(t => {
      let (a, b, ka, kb) = t
      PlonkAddition::{ a, b, ka, kb, }
    }),
    rows: Array::makei(info.num_constraints, i => PlonkRow::{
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
      domain: plonk_domain(q, twiddles, Fr::from_int(n).inv().unwrap()),
    },
  }
}

///|
pub fn plonk_zkey_to_bytes(key : PlonkZkey) -> BytesView {
  let vk = key.pk.vk
  fn g1(out : Buffer, point : G1Affine) -> Unit {
    write_u256_le(out, point.x.v)
    write_u256_le(out, point.y.v)
  }
  fn g2(out : Buffer, point : G2Affine) -> Unit {
    for c in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
      write_u256_le(out, c.v)
    }
  }
  write_plonk_key(
    key.tables,
    32,
    out => write_u256_le(out, fp_modulus),
    fr_modulus,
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
pub fn plonk_zkey_info(key : PlonkZkey) -> PlonkZkeyInfo {
  key.tables.info
}

///|
pub fn plonk_zkey_verification_key(key : PlonkZkey) -> PlonkVerificationKey {
  key.pk.vk
}

///|
/// Supply the original iden3 witness and fresh OS CSPRNG entropy per proof.
pub fn plonk_prove_zkey(
  key : PlonkZkey,
  witness : Array[Fr],
  entropy : BytesView,
) -> PlonkProof raise ZkError {
  plonk_prove(key.srs, key.pk, witness, entropy)
}
