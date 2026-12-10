///|
fn jstr(s : String) -> Json {
  Json::string(s)
}

///|
fn jarr(items : Array[Json]) -> Json {
  Json::array(items)
}

///|
fn fq2_to_snarkjs_json(v : Fq2) -> Json {
  jarr([jstr(v.c0.to_decimal()), jstr(v.c1.to_decimal())])
}

///|
fn fq6_to_snarkjs_json(v : Fq6) -> Json {
  jarr([
    fq2_to_snarkjs_json(v.c0),
    fq2_to_snarkjs_json(v.c1),
    fq2_to_snarkjs_json(v.c2),
  ])
}

///|
fn fq12_to_snarkjs_json(v : Fq12) -> Json {
  jarr([fq6_to_snarkjs_json(v.c0), fq6_to_snarkjs_json(v.c1)])
}

///|
/// Encode a G1Affine point in snarkjs projective JSON format: ["x", "y", "1"] (or ["0", "1", "0"] for identity).
pub fn g1_to_snarkjs_json(p : G1Affine) -> Json {
  if p.infinity {
    jarr([jstr("0"), jstr("1"), jstr("0")])
  } else {
    jarr([jstr(p.x.to_decimal()), jstr(p.y.to_decimal()), jstr("1")])
  }
}

///|
/// Encode a G2Affine point in snarkjs projective JSON format:
/// [["x.c0", "x.c1"], ["y.c0", "y.c1"], ["1", "0"]].
pub fn g2_to_snarkjs_json(q : G2Affine) -> Json {
  if q.infinity {
    jarr([
      jarr([jstr("0"), jstr("0")]),
      jarr([jstr("1"), jstr("0")]),
      jarr([jstr("0"), jstr("0")]),
    ])
  } else {
    jarr([
      fq2_to_snarkjs_json(q.x),
      fq2_to_snarkjs_json(q.y),
      jarr([jstr("1"), jstr("0")]),
    ])
  }
}

///|
fn vk_json_fields(vk : VerifyingKey) -> Map[String, Json] {
  let ic_arr : Array[Json] = []
  for pt in vk.ic {
    ic_arr.push(g1_to_snarkjs_json(pt))
  }
  {
    "protocol": jstr("groth16"),
    "curve": jstr("bn128"),
    "nPublic": Json::number((vk.ic.length() - 1).to_double()),
    "vk_alpha_1": g1_to_snarkjs_json(vk.alpha_g1),
    "vk_beta_2": g2_to_snarkjs_json(vk.beta_g2),
    "vk_gamma_2": g2_to_snarkjs_json(vk.gamma_g2),
    "vk_delta_2": g2_to_snarkjs_json(vk.delta_g2),
    "IC": jarr(ic_arr),
  }
}

///|
/// Export a VerifyingKey to standard snarkjs verification_key.json.
pub fn vk_to_snarkjs_json(vk : VerifyingKey) -> Json {
  let fields = vk_json_fields(vk)
  // The optimized ffjavascript BN254 final exponent multiplies the exact
  // exponent by 12*x^3 + 6*x^2 + 2*x, for the BN parameter x. Match its GT
  // coordinates on export while keeping the library pairing convention.
  let snarkjs_gt_power = U256::new(
    0x2e5d4e223ddedaf4UL, 0x1ea96b02d9d9e38dUL, 0x3bec47df15e307c8UL, 0UL,
  )
  fields.set(
    "vk_alphabeta_12",
    fq12_to_snarkjs_json(pairing(vk.alpha_g1, vk.beta_g2).pow(snarkjs_gt_power)),
  )
  Json::object(fields)
}

///|
/// Serialize a moon-zk proving key, including the corresponding verifier key.
/// This versioned format contains only group points and is distinct from snarkjs .zkey.
pub fn proving_key_to_json(pk : ProvingKey) -> Json {
  let obj : Map[String, Json] = {
    "format": jstr("moon-zk-groth16-bn254-pk-v1"),
    "vk": Json::object(vk_json_fields(pk.vk)),
    "beta_g1": g1_to_snarkjs_json(pk.beta_g1),
    "delta_g1": g1_to_snarkjs_json(pk.delta_g1),
    "a_query": jarr(pk.a_query.map(g1_to_snarkjs_json)),
    "b_g1_query": jarr(pk.b_g1_query.map(g1_to_snarkjs_json)),
    "b_g2_query": jarr(pk.b_g2_query.map(g2_to_snarkjs_json)),
    "l_query": jarr(pk.l_query.map(g1_to_snarkjs_json)),
    "h_query": jarr(pk.h_query.map(g1_to_snarkjs_json)),
  }
  Json::object(obj)
}

///|
/// Export a Proof to standard snarkjs `proof.json`.
pub fn proof_to_snarkjs_json(proof : Proof) -> Json {
  let obj : Map[String, Json] = {
    "pi_a": g1_to_snarkjs_json(proof.a),
    "pi_b": g2_to_snarkjs_json(proof.b),
    "pi_c": g1_to_snarkjs_json(proof.c),
    "protocol": jstr("groth16"),
    "curve": jstr("bn128"),
  }
  Json::object(obj)
}

///|
/// Export public inputs to standard snarkjs `public.json` (array of decimal strings).
pub fn public_inputs_to_snarkjs_json(inputs : Array[Fr]) -> Json {
  let arr : Array[Json] = []
  for x in inputs {
    arr.push(jstr(x.to_decimal()))
  }
  jarr(arr)
}

///|
fn expect_string(j : Json, ctx : String) -> String raise ZkError {
  match j {
    String(s) => s
    _ => raise ZkError::InvalidJson("expected string for \{ctx}")
  }
}

///|
fn expect_array(j : Json, ctx : String) -> Array[Json] raise ZkError {
  match j {
    Array(a) => a
    _ => raise ZkError::InvalidJson("expected array for \{ctx}")
  }
}

///|
fn expect_object(j : Json, ctx : String) -> Map[String, Json] raise ZkError {
  match j {
    Object(m) => m
    _ => raise ZkError::InvalidJson("expected object for \{ctx}")
  }
}

///|
fn get_field(
  m : Map[String, Json],
  key : String,
  ctx : String,
) -> Json raise ZkError {
  match m.get(key) {
    Some(v) => v
    None => raise ZkError::InvalidJson("missing field '\{key}' in \{ctx}")
  }
}

///|
fn snarkjs_decimal(j : Json, ctx : String) -> U256 raise ZkError {
  let text = expect_string(j, ctx)
  if text.length() == 0 || (text.length() > 1 && text[0] == '0') {
    raise ZkError::InvalidJson("expected canonical unsigned decimal for \{ctx}")
  }
  for digit in text {
    if digit < '0' || digit > '9' {
      raise ZkError::InvalidJson(
        "expected canonical unsigned decimal for \{ctx}",
      )
    }
  }
  U256::from_decimal(text) catch {
    _ => raise ZkError::InvalidFieldElement("\{ctx} exceeds 256 bits")
  }
}

///|
fn snarkjs_fp(j : Json, ctx : String) -> Fp raise ZkError {
  let value = snarkjs_decimal(j, ctx)
  Fp::from_u256(value) catch {
    _ => raise ZkError::InvalidFieldElement("\{ctx} is outside BN254 Fp")
  }
}

///|
fn parse_fq2_json(j : Json, ctx : String) -> Fq2 raise ZkError {
  let a = expect_array(j, ctx)
  if a.length() != 2 {
    raise ZkError::InvalidJson("expected 2 elements for Fq2 in \{ctx}")
  }
  let c0 = snarkjs_fp(a[0], "\{ctx}[0]")
  let c1 = snarkjs_fp(a[1], "\{ctx}[1]")
  Fq2::new(c0, c1)
}

///|
/// Decode a G1Affine point from snarkjs JSON (accepts 2-element affine or 3-element projective).
/// Enforces canonical F_p and curve membership.
pub fn g1_from_snarkjs_json(
  j : Json,
  ctx~ : String = "G1",
) -> G1Affine raise ZkError {
  let a = expect_array(j, ctx)
  if a.length() != 2 && a.length() != 3 {
    raise ZkError::InvalidJson(
      "expected 2 or 3 coordinates for \{ctx}, got \{a.length()}",
    )
  }
  let x = snarkjs_fp(a[0], "\{ctx}[0]")
  let y = snarkjs_fp(a[1], "\{ctx}[1]")
  if a.length() == 3 {
    let z = snarkjs_fp(a[2], "\{ctx}[2]")
    if z.is_zero() {
      return G1Affine::identity()
    }
    if z == Fp::one() {
      return G1Affine::from_xy(x, y)
    }
    let z_inv = z.inv().unwrap()
    let z_inv2 = z_inv.square()
    let z_inv3 = z_inv2.mul(z_inv)
    return G1Affine::from_xy(x.mul(z_inv2), y.mul(z_inv3))
  }
  G1Affine::from_xy_or_zero(x, y)
}

///|
/// Decode a G2Affine point from snarkjs JSON (accepts 2-element affine or 3-element projective).
/// Enforces canonical F_p, twist curve membership, and prime-order subgroup membership.
pub fn g2_from_snarkjs_json(
  j : Json,
  ctx~ : String = "G2",
) -> G2Affine raise ZkError {
  let a = expect_array(j, ctx)
  if a.length() != 2 && a.length() != 3 {
    raise ZkError::InvalidJson(
      "expected 2 or 3 coordinates for \{ctx}, got \{a.length()}",
    )
  }
  let x = parse_fq2_json(a[0], "\{ctx}[0]")
  let y = parse_fq2_json(a[1], "\{ctx}[1]")
  if a.length() == 3 {
    let z = parse_fq2_json(a[2], "\{ctx}[2]")
    if z.is_zero() {
      return G2Affine::identity()
    }
    if z == Fq2::one() {
      return G2Affine::from_xy(x, y)
    }
    let z_inv = z.inv().unwrap()
    let z_inv2 = z_inv.square()
    let z_inv3 = z_inv2.mul(z_inv)
    return G2Affine::from_xy(x.mul(z_inv2), y.mul(z_inv3))
  }
  G2Affine::from_xy_or_zero(x, y)
}

///|
fn parse_json_str(raw : String) -> Json raise ZkError {
  @json.parse(raw, reject_duplicate_keys=true) catch {
    err => raise ZkError::InvalidJson("JSON parse error: \{err}")
  }
}

///|
fn check_snarkjs_metadata(m : Map[String, Json]) -> Unit raise ZkError {
  if m.get("protocol") is Some(value) && value != jstr("groth16") {
    raise ZkError::InvalidJson("expected Groth16 protocol")
  }
  if m.get("curve") is Some(value) && value != jstr("bn128") {
    raise ZkError::InvalidJson("expected snarkjs bn128 curve")
  }
}

///|
/// Parse a snarkjs `verification_key.json` string into a validated VerifyingKey.
pub fn vk_from_snarkjs_str(raw : String) -> VerifyingKey raise ZkError {
  vk_from_json(parse_json_str(raw))
}

///|
fn vk_from_json(json : Json) -> VerifyingKey raise ZkError {
  let m = expect_object(json, "verification_key")
  check_snarkjs_metadata(m)
  let alpha_g1 = g1_from_snarkjs_json(
    get_field(m, "vk_alpha_1", "verification_key"),
    ctx="vk_alpha_1",
  )
  let beta_g2 = g2_from_snarkjs_json(
    get_field(m, "vk_beta_2", "verification_key"),
    ctx="vk_beta_2",
  )
  let gamma_g2 = g2_from_snarkjs_json(
    get_field(m, "vk_gamma_2", "verification_key"),
    ctx="vk_gamma_2",
  )
  let delta_g2 = g2_from_snarkjs_json(
    get_field(m, "vk_delta_2", "verification_key"),
    ctx="vk_delta_2",
  )
  let ic_json = expect_array(
    get_field(m, "IC", "verification_key"),
    "verification_key.IC",
  )
  let ic : Array[G1Affine] = []
  for i = 0; i < ic_json.length(); i = i + 1 {
    ic.push(g1_from_snarkjs_json(ic_json[i], ctx="IC[\{i}]"))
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
  { alpha_g1, beta_g2, gamma_g2, delta_g2, ic, }
}

///|
fn pk_g1_query(
  m : Map[String, Json],
  name : String,
) -> Array[G1Affine] raise ZkError {
  let items = expect_array(get_field(m, name, "proving_key"), name)
  let points : Array[G1Affine] = []
  for i, item in items {
    points.push(g1_from_snarkjs_json(item, ctx="\{name}[\{i}]"))
  }
  points
}

///|
/// Parse a moon-zk proving key, checking the point encodings, subgroup and query lengths.
pub fn proving_key_from_str(raw : String) -> ProvingKey raise ZkError {
  let m = expect_object(parse_json_str(raw), "proving_key")
  let format = expect_string(get_field(m, "format", "proving_key"), "format")
  guard format == "moon-zk-groth16-bn254-pk-v1" else {
    raise ZkError::InvalidJson("unsupported proving key format")
  }
  let vk = vk_from_json(get_field(m, "vk", "proving_key"))
  let beta_g1 = g1_from_snarkjs_json(
    get_field(m, "beta_g1", "proving_key"),
    ctx="beta_g1",
  )
  let delta_g1 = g1_from_snarkjs_json(
    get_field(m, "delta_g1", "proving_key"),
    ctx="delta_g1",
  )
  if beta_g1.is_identity() || delta_g1.is_identity() {
    raise ZkError::InvalidJson("proving key setup points must be non-identity")
  }
  let a_query = pk_g1_query(m, "a_query")
  let b_g1_query = pk_g1_query(m, "b_g1_query")
  let b_g2_json = expect_array(
    get_field(m, "b_g2_query", "proving_key"),
    "b_g2_query",
  )
  let b_g2_query : Array[G2Affine] = []
  for i, item in b_g2_json {
    b_g2_query.push(g2_from_snarkjs_json(item, ctx="b_g2_query[\{i}]"))
  }
  let l_query = pk_g1_query(m, "l_query")
  let h_query = pk_g1_query(m, "h_query")
  let n = a_query.length()
  if b_g1_query.length() != n ||
    b_g2_query.length() != n ||
    vk.ic.length() > n ||
    l_query.length() != n - vk.ic.length() {
    raise ZkError::InvalidJson("inconsistent proving key query lengths")
  }
  { vk, beta_g1, delta_g1, a_query, b_g1_query, b_g2_query, l_query, h_query, }
}

///|
/// Parse a snarkjs `proof.json` string into a validated Proof.
pub fn proof_from_snarkjs_str(raw : String) -> Proof raise ZkError {
  let m = expect_object(parse_json_str(raw), "proof")
  check_snarkjs_metadata(m)
  let a = g1_from_snarkjs_json(get_field(m, "pi_a", "proof"), ctx="pi_a")
  let b = g2_from_snarkjs_json(get_field(m, "pi_b", "proof"), ctx="pi_b")
  let c = g1_from_snarkjs_json(get_field(m, "pi_c", "proof"), ctx="pi_c")
  { a, b, c, }
}

///|
/// Parse a snarkjs `public.json` string (array of decimal strings) into Array[Fr].
pub fn public_inputs_from_snarkjs_str(raw : String) -> Array[Fr] raise ZkError {
  let arr = expect_array(parse_json_str(raw), "public")
  let out : Array[Fr] = []
  for i = 0; i < arr.length(); i = i + 1 {
    let ctx = "public[\{i}]"
    let value = snarkjs_decimal(arr[i], ctx)
    let scalar = Fr::from_u256(value) catch {
      _ => raise ZkError::InvalidFieldElement("\{ctx} is outside BN254 Fr")
    }
    out.push(scalar)
  }
  out
}

///|
/// Convenience one-shot snarkjs JSON verification: returns true iff the proof is valid.
pub fn verify_snarkjs_json(
  vk_json : String,
  public_json : String,
  proof_json : String,
) -> Bool raise ZkError {
  let vk = vk_from_snarkjs_str(vk_json)
  let pub_in = public_inputs_from_snarkjs_str(public_json)
  let proof = proof_from_snarkjs_str(proof_json)
  groth16_verify(vk, pub_in, proof)
}
