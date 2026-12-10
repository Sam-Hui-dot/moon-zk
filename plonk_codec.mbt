///|
let plonk_fixed_names : FixedArray[String] = [
  "Qm", "Ql", "Qr", "Qo", "Qc", "S1", "S2", "S3",
]

///|
let plonk_point_names : FixedArray[String] = [
  "A", "B", "C", "Z", "T1", "T2", "T3", "Wxi", "Wxiw",
]

///|
let plonk_eval_names : FixedArray[String] = [
  "eval_a", "eval_b", "eval_c", "eval_s1", "eval_s2", "eval_zw",
]

///|
pub fn plonk_vk_to_snarkjs_json(vk : PlonkVerificationKey) -> Json {
  let omega = try! Fr::root_of_unity(vk.power)
  let fields = {
    "protocol": jstr("plonk"),
    "curve": jstr("bn128"),
    "power": Json::number(vk.power.to_double()),
    "nPublic": Json::number(vk.num_public.to_double()),
    "k1": jstr(vk.k1.to_decimal()),
    "k2": jstr(vk.k2.to_decimal()),
    "w": jstr(omega.to_decimal()),
    "X_2": g2_to_snarkjs_json(vk.tau_g2),
  }
  for i, key in plonk_fixed_names {
    fields.set(key, g1_to_snarkjs_json(vk.fixed_commitments[i]))
  }
  Json::object(fields)
}

///|
pub fn plonk_proof_to_snarkjs_json(proof : PlonkProof) -> Json {
  let fields = { "protocol": jstr("plonk"), "curve": jstr("bn128") }
  for i, p in proof.commitments() {
    fields.set(plonk_point_names[i], g1_to_snarkjs_json(p))
  }
  for i, scalar in proof.evaluations() {
    fields.set(plonk_eval_names[i], jstr(scalar.to_decimal()))
  }
  Json::object(fields)
}

///|
fn plonk_json_metadata(j : Json) -> Map[String, Json] raise ZkError {
  let m = expect_object(j, "PLONK")
  if m.get("protocol") != Some(jstr("plonk")) ||
    m.get("curve") != Some(jstr("bn128")) {
    raise ZkError::InvalidJson("expected snarkjs PLONK bn128 metadata")
  }
  m
}

///|
fn plonk_json_integer(
  m : Map[String, Json],
  name : String,
) -> Int32 raise ZkError {
  let field = get_field(m, name, "PLONK")
  if field is Number(n, ..) &&
    n >= 0.0 &&
    n <= 67108864.0 &&
    n.to_int().to_double() == n {
    return n.to_int()
  }
  raise ZkError::InvalidJson("invalid PLONK integer \{name}")
}

///|
fn plonk_json_scalar(m : Map[String, Json], name : String) -> Fr raise ZkError {
  Fr::from_u256(snarkjs_decimal(get_field(m, name, "PLONK"), name))
}

///|
pub fn plonk_vk_from_snarkjs_str(
  raw : String,
) -> PlonkVerificationKey raise ZkError {
  let fields = plonk_json_metadata(parse_json_str(raw))
  let power = plonk_json_integer(fields, "power")
  let fixed_commitments = []
  for name in plonk_fixed_names {
    fixed_commitments.push(
      g1_from_snarkjs_json(get_field(fields, name, "PLONK vk"), ctx=name),
    )
  }
  let vk : PlonkVerificationKey = {
    power,
    num_public: plonk_json_integer(fields, "nPublic"),
    k1: plonk_json_scalar(fields, "k1"),
    k2: plonk_json_scalar(fields, "k2"),
    tau_g2: g2_from_snarkjs_json(
      get_field(fields, "X_2", "PLONK vk"),
      ctx="X_2",
    ),
    fixed_commitments,
  }
  vk.check()
  if fields.get("w") is Some(w) &&
    Fr::from_u256(snarkjs_decimal(w, "w")) != Fr::root_of_unity(power) {
    raise ZkError::InvalidJson("unexpected PLONK root of unity")
  }
  vk
}

///|
pub fn plonk_proof_from_snarkjs_str(raw : String) -> PlonkProof raise ZkError {
  let fields = plonk_json_metadata(parse_json_str(raw))
  let points = []
  for name in plonk_point_names {
    points.push(
      g1_from_snarkjs_json(get_field(fields, name, "PLONK proof"), ctx=name),
    )
  }
  let evals = []
  for name in plonk_eval_names {
    evals.push(plonk_json_scalar(fields, name))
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
