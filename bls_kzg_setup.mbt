///|
/// Ethereum Deneb and Fulu trusted setup. Load the authenticated ceremony artifact
/// associated with the network. The Lagrange basis is stored in blob order.
pub struct BlsKzgSetup {
  priv g1_lagrange : Array[BlsG1]
  priv g1_monomial : Array[BlsG1]
  priv g2_monomial : Array[BlsG2]
  priv mut cell_fk20_bases : Array[Array[BlsG1]]?
}

///|
pub let eip4844_field_elements_per_blob : Int32 = 4096

///|
pub let eip4844_bytes_per_blob : Int32 = 131072

///|
fn bls_reverse_blob_index(index : Int32) -> Int32 {
  bls_reverse_bits(index, 12)
}

///|
fn bls_setup_hex(raw : StringView, length : Int32) -> Bytes raise ZkError {
  let bytes = bls_decode_hex(raw.to_owned())
  if bytes.length() != length {
    raise ZkError::InvalidInput("incorrect trusted setup point length")
  }
  bytes
}

///|
fn bls_setup_g1(raw : StringView) -> BlsG1 raise ZkError {
  let point = BlsG1::from_compressed(bls_setup_hex(raw, 48)[:])
  if point.is_identity() {
    raise ZkError::InvalidCurvePoint("trusted setup G1 point is infinity")
  }
  point
}

///|
fn bls_setup_g2(raw : StringView) -> BlsG2 raise ZkError {
  let point = BlsG2::from_compressed(bls_setup_hex(raw, 96)[:])
  if point.is_identity() {
    raise ZkError::InvalidCurvePoint("trusted setup G2 point is infinity")
  }
  point
}

///|
fn bls_setup_build(
  g1 : Array[StringView],
  g2 : Array[StringView],
  monomial : Array[StringView],
) -> BlsKzgSetup raise ZkError {
  let n = eip4844_field_elements_per_blob
  if g1.length() != n || g2.length() != 65 {
    raise ZkError::InvalidInput(
      "expected 4096 G1 Lagrange and 65 G2 monomial points",
    )
  }
  if !monomial.is_empty() && monomial.length() != n {
    raise ZkError::InvalidInput(
      "expected 4096 G1 monomial points when supplied",
    )
  }
  let generator = bls_setup_g2(g2[0])
  if generator != BlsG2::generator() {
    raise ZkError::InvalidCurvePoint(
      "trusted setup G2[0] must be the canonical generator",
    )
  }
  let g2_points : Array[BlsG2] = Array(capacity=g2.length())
  g2_points.push(generator)
  for i in 1..<g2.length() {
    g2_points.push(bls_setup_g2(g2[i]))
  }
  let lagrange = Array::make(n, BlsG1::identity())
  for i, raw in g1 {
    lagrange[bls_reverse_blob_index(i)] = bls_setup_g1(raw)
  }
  {
    g1_lagrange: lagrange,
    g1_monomial: monomial.map(bls_setup_g1),
    g2_monomial: g2_points,
    cell_fk20_bases: None,
  }
}

///|
/// Parse c-kzg's text format, including the optional trailing G1 monomial
/// section in current ceremony files. Counts refer to compressed points.
pub fn BlsKzgSetup::from_text(raw : String) -> BlsKzgSetup raise ZkError {
  let tokens : Array[StringView] = []
  let mut start = 0
  for i in 0..<raw.length() {
    let c = raw[i].to_int()
    if c == 32 || (c >= 9 && c <= 13) {
      if start < i {
        tokens.push(raw[start:i])
      }
      start = i + 1
    }
  }
  if start < raw.length() {
    tokens.push(raw[start:])
  }
  let n = eip4844_field_elements_per_blob
  let end = 2 + n + 65
  if (tokens.length() != end && tokens.length() != end + n) ||
    tokens[0] != "4096" ||
    tokens[1] != "65" {
    raise ZkError::InvalidInput("invalid c-kzg trusted setup counts")
  }
  bls_setup_build(
    tokens[2:2 + n].to_owned(),
    tokens[2 + n:end].to_owned(),
    tokens[end:].to_owned(),
  )
}

///|
fn bls_setup_json_points(
  fields : Map[String, Json],
  key : String,
  optional~ : Bool = false,
) -> Array[StringView] raise ZkError {
  let values = match fields.get(key) {
    Some(Array(values)) => values
    None if optional => return []
    _ => raise ZkError::InvalidJson("expected trusted setup array: \{key}")
  }
  let points : Array[StringView] = Array(capacity=values.length())
  for item in values {
    guard item is String(value) else {
      raise ZkError::InvalidJson("expected hex point in \{key}")
    }
    points.push(value[:])
  }
  points
}

///|
/// Parse the ceremony JSON arrays g1_lagrange and g2_monomial with an
/// optional g1_monomial array. Points may have a 0x prefix.
pub fn BlsKzgSetup::from_json(raw : String) -> BlsKzgSetup raise ZkError {
  let doc = @json.parse(raw, reject_duplicate_keys=true) catch {
    _ => raise ZkError::InvalidJson("invalid trusted setup JSON")
  }
  guard doc is Object(fields) else {
    raise ZkError::InvalidJson("trusted setup JSON must be an object")
  }
  bls_setup_build(
    bls_setup_json_points(fields, "g1_lagrange"),
    bls_setup_json_points(fields, "g2_monomial"),
    bls_setup_json_points(fields, "g1_monomial", optional=true),
  )
}
