///|
pub fn bls_plonk_vk_to_snarkjs_json(vk : BlsPlonkVerificationKey) -> Json {
  let omega = bls_snarkjs_root(vk.power)
  let fields = {
    "protocol": jstr("plonk"),
    "curve": jstr("bls12381"),
    "power": Json::number(vk.power.to_double()),
    "nPublic": Json::number(vk.num_public.to_double()),
    "k1": jstr(vk.k1.to_decimal()),
    "k2": jstr(vk.k2.to_decimal()),
    "w": jstr(omega.to_decimal()),
    "X_2": bls_g2_to_snarkjs_json(vk.tau_g2),
  }
  for i, key in plonk_fixed_names {
    fields.set(key, bls_g1_to_snarkjs_json(vk.fixed_commitments[i]))
  }
  Json::object(fields)
}

///|
pub fn bls_plonk_proof_to_snarkjs_json(proof : BlsPlonkProof) -> Json {
  let fields = { "protocol": jstr("plonk"), "curve": jstr("bls12381") }
  for i, p in proof.commitments() {
    fields.set(plonk_point_names[i], bls_g1_to_snarkjs_json(p))
  }
  for i, scalar in proof.evaluations() {
    fields.set(plonk_eval_names[i], jstr(scalar.to_decimal()))
  }
  Json::object(fields)
}

///|
fn bls_plonk_json_metadata(j : Json) -> Map[String, Json] raise ZkError {
  let m = expect_object(j, "PLONK")
  if m.get("protocol") != Some(jstr("plonk")) ||
    m.get("curve") != Some(jstr("bls12381")) {
    raise ZkError::InvalidJson("expected snarkjs PLONK bls12381 metadata")
  }
  m
}

///|
fn bls_plonk_json_scalar(
  m : Map[String, Json],
  name : String,
) -> BlsFr raise ZkError {
  BlsFr::from_u256(snarkjs_decimal(get_field(m, name, "PLONK"), name))
}

///|
pub fn bls_plonk_vk_from_snarkjs_str(
  raw : String,
) -> BlsPlonkVerificationKey raise ZkError {
  let fields = bls_plonk_json_metadata(parse_json_str(raw))
  let power = plonk_json_integer(fields, "power")
  let fixed_commitments = []
  for name in plonk_fixed_names {
    fixed_commitments.push(
      bls_g1_from_snarkjs_json(get_field(fields, name, "PLONK vk"), ctx=name),
    )
  }
  let vk : BlsPlonkVerificationKey = {
    power,
    num_public: plonk_json_integer(fields, "nPublic"),
    k1: bls_plonk_json_scalar(fields, "k1"),
    k2: bls_plonk_json_scalar(fields, "k2"),
    tau_g2: bls_g2_from_snarkjs_json(
      get_field(fields, "X_2", "PLONK vk"),
      ctx="X_2",
    ),
    fixed_commitments,
  }
  vk.check()
  if fields.get("w") is Some(w) &&
    BlsFr::from_u256(snarkjs_decimal(w, "w")) != bls_snarkjs_root(power) {
    raise ZkError::InvalidJson("unexpected PLONK root of unity")
  }
  vk
}

///|
pub fn bls_plonk_proof_from_snarkjs_str(
  raw : String,
) -> BlsPlonkProof raise ZkError {
  let fields = bls_plonk_json_metadata(parse_json_str(raw))
  let points = []
  for name in plonk_point_names {
    points.push(
      bls_g1_from_snarkjs_json(get_field(fields, name, "PLONK proof"), ctx=name),
    )
  }
  let evals = []
  for name in plonk_eval_names {
    evals.push(bls_plonk_json_scalar(fields, name))
  }
  {
    a: points[0],
    b: points[1],
    c: points[2],
    z: points[3],
    t1: points[4],
    t2: points[5],
    t3: points[6],
    wxi: points[7],
    wxiw: points[8],
    eval_a: evals[0],
    eval_b: evals[1],
    eval_c: evals[2],
    eval_s1: evals[3],
    eval_s2: evals[4],
    eval_zw: evals[5],
  }
}
