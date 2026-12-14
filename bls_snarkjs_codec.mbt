///|
fn BlsFp::to_decimal(self : BlsFp) -> String {
  BigInt::from_octets(self.to_be_bytes()[:]).to_string()
}

///|
fn bls_snarkjs_fp(j : Json, ctx : String) -> BlsFp raise ZkError {
  let text = expect_string(j, ctx)
  if text.is_empty() ||
    text.length() > 115 ||
    (text.length() > 1 && text[0] == '0') {
    raise ZkError::InvalidJson("noncanonical Fp decimal for \{ctx}")
  }
  let mut value = 0N
  for digit in text {
    if digit < '0' || digit > '9' {
      raise ZkError::InvalidJson("invalid Fp decimal for \{ctx}")
    }
    value = value * 10N + BigInt::from_int(digit.to_int() - 48)
  }
  if value.bit_length() > 381 {
    raise ZkError::InvalidFieldElement("Fp overflow")
  }
  BlsFp::from_be_bytes(value.to_octets(length=48)[:])
}

///|
fn bls_fq2_to_snarkjs_json(v : BlsFp2) -> Json {
  jarr([jstr(v.c0.to_decimal()), jstr(v.c1.to_decimal())])
}

///|
fn bls_fq6_to_snarkjs_json(v : BlsFp6) -> Json {
  jarr([
    bls_fq2_to_snarkjs_json(v.c0),
    bls_fq2_to_snarkjs_json(v.c1),
    bls_fq2_to_snarkjs_json(v.c2),
  ])
}

///|
fn bls_fq12_to_snarkjs_json(v : BlsFp12) -> Json {
  jarr([bls_fq6_to_snarkjs_json(v.c0), bls_fq6_to_snarkjs_json(v.c1)])
}

///|
/// Encode a BlsG1 point in snarkjs projective JSON format: ["x", "y", "1"] (or ["0", "1", "0"] for identity).
pub fn bls_g1_to_snarkjs_json(p : BlsG1) -> Json {
  if p.infinity {
    jarr([jstr("0"), jstr("1"), jstr("0")])
  } else {
    jarr([jstr(p.x.to_decimal()), jstr(p.y.to_decimal()), jstr("1")])
  }
}

///|
/// Encode a BlsG2 point in snarkjs projective JSON format:
/// [["x.c0", "x.c1"], ["y.c0", "y.c1"], ["1", "0"]].
pub fn bls_g2_to_snarkjs_json(q : BlsG2) -> Json {
  if q.infinity {
    jarr([
      jarr([jstr("0"), jstr("0")]),
      jarr([jstr("1"), jstr("0")]),
      jarr([jstr("0"), jstr("0")]),
    ])
  } else {
    jarr([
      bls_fq2_to_snarkjs_json(q.x),
      bls_fq2_to_snarkjs_json(q.y),
      jarr([jstr("1"), jstr("0")]),
    ])
  }
}

///|
fn bls_vk_json_fields(vk : BlsVerifyingKey) -> Map[String, Json] {
  let ic_arr : Array[Json] = []
  for pt in vk.ic {
    ic_arr.push(bls_g1_to_snarkjs_json(pt))
  }
  {
    "protocol": jstr("groth16"),
    "curve": jstr("bls12381"),
    "nPublic": Json::number((vk.ic.length() - 1).to_double()),
    "vk_alpha_1": bls_g1_to_snarkjs_json(vk.alpha_g1),
    "vk_beta_2": bls_g2_to_snarkjs_json(vk.beta_g2),
    "vk_gamma_2": bls_g2_to_snarkjs_json(vk.gamma_g2),
    "vk_delta_2": bls_g2_to_snarkjs_json(vk.delta_g2),
    "IC": jarr(ic_arr),
  }
}

///|
fn bls_alpha_beta(vk : BlsVerifyingKey) -> Json {
  // ffjavascript's BLS12-381 final exponentiation uses 3*(p^12-1)/r.
  let e = bls_pairing(vk.alpha_g1, vk.beta_g2)
  bls_fq12_to_snarkjs_json(e.square().mul(e))
}

///|
pub fn bls_vk_to_snarkjs_json(vk : BlsVerifyingKey) -> Json raise ZkError {
  if !vk.is_valid() {
    raise ZkError::InvalidJson("invalid BLS verification key")
  }
  let fields = bls_vk_json_fields(vk)
  fields.set("vk_alphabeta_12", bls_alpha_beta(vk))
  Json::object(fields)
}

///|
/// Export a BlsProof to standard snarkjs `proof.json`.
pub fn bls_proof_to_snarkjs_json(proof : BlsProof) -> Json {
  let obj : Map[String, Json] = {
    "pi_a": bls_g1_to_snarkjs_json(proof.a),
    "pi_b": bls_g2_to_snarkjs_json(proof.b),
    "pi_c": bls_g1_to_snarkjs_json(proof.c),
    "protocol": jstr("groth16"),
    "curve": jstr("bls12381"),
  }
  Json::object(obj)
}

///|
/// Export public inputs to standard snarkjs `public.json` (array of decimal strings).
pub fn bls_public_inputs_to_snarkjs_json(inputs : Array[BlsFr]) -> Json {
  let arr : Array[Json] = []
  for x in inputs {
    arr.push(jstr(x.to_decimal()))
  }
  jarr(arr)
}

///|
fn bls_parse_fq2_json(j : Json, ctx : String) -> BlsFp2 raise ZkError {
  let a = expect_array(j, ctx)
  if a.length() != 2 {
    raise ZkError::InvalidJson("expected 2 elements for BlsFp2 in \{ctx}")
  }
  let c0 = bls_snarkjs_fp(a[0], "\{ctx}[0]")
  let c1 = bls_snarkjs_fp(a[1], "\{ctx}[1]")
  BlsFp2::new(c0, c1)
}

///|
// snarkjs exports normalized triples. Only IC may contain the canonical infinity.
fn bls_g1_from_snarkjs_json(j : Json, ctx~ : String) -> BlsG1 raise ZkError {
  guard expect_array(j, ctx) is [a, b, z] else {
    raise ZkError::InvalidJson("invalid \{ctx} triple")
  }
  let x = bls_snarkjs_fp(a, ctx)
  let y = bls_snarkjs_fp(b, ctx)
  if z == jstr("0") && x.is_zero() && y == BlsFp::one() {
    return BlsG1::identity()
  }
  if z != jstr("1") {
    raise ZkError::InvalidJson("noncanonical \{ctx} projective coordinate")
  }
  let p = BlsG1::from_xy(x, y)
  p.require_subgroup()
  p
}

///|
fn bls_g2_from_snarkjs_json(j : Json, ctx~ : String) -> BlsG2 raise ZkError {
  guard expect_array(j, ctx) is [a, b, z] && z == jarr([jstr("1"), jstr("0")]) else {
    raise ZkError::InvalidJson("invalid or noncanonical \{ctx} triple")
  }
  let p = BlsG2::from_xy(bls_parse_fq2_json(a, ctx), bls_parse_fq2_json(b, ctx))
  p.require_subgroup()
  p
}

///|
fn bls_check_snarkjs_metadata(m : Map[String, Json]) -> Unit raise ZkError {
  if m.get("protocol") != Some(jstr("groth16")) ||
    m.get("curve") != Some(jstr("bls12381")) {
    raise ZkError::InvalidJson("expected Groth16 on bls12381")
  }
}

///|
/// Parse a snarkjs `verification_key.json` string into a validated BlsVerifyingKey.
pub fn bls_vk_from_snarkjs_str(raw : String) -> BlsVerifyingKey raise ZkError {
  bls_vk_from_json(parse_json_str(raw))
}

///|
fn bls_vk_from_json(json : Json) -> BlsVerifyingKey raise ZkError {
  let m = expect_object(json, "verification_key")
  bls_check_snarkjs_metadata(m)
  let alpha_g1 = bls_g1_from_snarkjs_json(
    get_field(m, "vk_alpha_1", "verification_key"),
    ctx="vk_alpha_1",
  )
  let beta_g2 = bls_g2_from_snarkjs_json(
    get_field(m, "vk_beta_2", "verification_key"),
    ctx="vk_beta_2",
  )
  let gamma_g2 = bls_g2_from_snarkjs_json(
    get_field(m, "vk_gamma_2", "verification_key"),
    ctx="vk_gamma_2",
  )
  let delta_g2 = bls_g2_from_snarkjs_json(
    get_field(m, "vk_delta_2", "verification_key"),
    ctx="vk_delta_2",
  )
  let ic_json = expect_array(
    get_field(m, "IC", "verification_key"),
    "verification_key.IC",
  )
  let ic : Array[BlsG1] = []
  for i = 0; i < ic_json.length(); i = i + 1 {
    ic.push(bls_g1_from_snarkjs_json(ic_json[i], ctx="IC[\{i}]"))
  }
  if ic.length() == 0 {
    raise ZkError::InvalidJson("verification_key.IC cannot be empty")
  }
  if m.get("nPublic") is Some(value) &&
    !(value is Number(n, ..) && n == (ic.length() - 1).to_double()) {
    raise ZkError::InvalidJson(
      "nPublic must match verification_key.IC length minus one",
    )
  }
  if alpha_g1.is_identity() ||
    beta_g2.is_identity() ||
    gamma_g2.is_identity() ||
    delta_g2.is_identity() {
    raise ZkError::InvalidJson(
      "verification key setup points must be non-identity",
    )
  }
  let vk : BlsVerifyingKey = { alpha_g1, beta_g2, gamma_g2, delta_g2, ic, }
  if m.get("vk_alphabeta_12") is Some(gt) && gt != bls_alpha_beta(vk) {
    raise ZkError::InvalidJson("inconsistent vk_alphabeta_12")
  }
  vk
}

///|
/// Parse a snarkjs `proof.json` string into a validated BlsProof.
pub fn bls_proof_from_snarkjs_str(raw : String) -> BlsProof raise ZkError {
  let m = expect_object(parse_json_str(raw), "proof")
  bls_check_snarkjs_metadata(m)
  let a = bls_g1_from_snarkjs_json(get_field(m, "pi_a", "proof"), ctx="pi_a")
  let b = bls_g2_from_snarkjs_json(get_field(m, "pi_b", "proof"), ctx="pi_b")
  let c = bls_g1_from_snarkjs_json(get_field(m, "pi_c", "proof"), ctx="pi_c")
  if a.is_identity() || c.is_identity() {
    raise ZkError::InvalidProof("identity proof point")
  }
  { a, b, c, }
}

///|
/// Parse a snarkjs `public.json` string (array of decimal strings) into Array[BlsFr].
pub fn bls_public_inputs_from_snarkjs_str(
  raw : String,
) -> Array[BlsFr] raise ZkError {
  let arr = expect_array(parse_json_str(raw), "public")
  let out : Array[BlsFr] = []
  for i = 0; i < arr.length(); i = i + 1 {
    let ctx = "public[\{i}]"
    let value = snarkjs_decimal(arr[i], ctx)
    let scalar = BlsFr::from_u256(value) catch {
      _ =>
        raise ZkError::InvalidFieldElement("\{ctx} is outside BLS12-381 BlsFr")
    }
    out.push(scalar)
  }
  out
}

///|
/// Convenience one-shot snarkjs JSON verification: returns true iff the proof is valid.
pub fn bls_verify_snarkjs_json(
  vk_json : String,
  public_json : String,
  proof_json : String,
) -> Bool raise ZkError {
  let vk = bls_vk_from_snarkjs_str(vk_json)
  let pub_in = bls_public_inputs_from_snarkjs_str(public_json)
  let proof = bls_proof_from_snarkjs_str(proof_json)
  bls_groth16_verify(vk, pub_in, proof)
}
