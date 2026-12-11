///|
/// Decode hexadecimal bytes, with an optional 0x prefix.
pub fn bls_decode_hex(raw : String) -> Bytes raise ZkError {
  let raw = raw.trim()
  let body = if raw.has_prefix("0x") || raw.has_prefix("0X") {
    raw[2:]
  } else {
    raw
  }
  if body.length() % 2 != 0 {
    raise ZkError::InvalidInput("hex input must have even length")
  }
  let out = FixedArray::make(body.length() / 2, b'\x00')
  for i in 0..<out.length() {
    let high = bls_hex_nibble(body[i * 2].to_int())
    let low = bls_hex_nibble(body[i * 2 + 1].to_int())
    out[i] = ((high << 4) | low).to_byte()
  }
  Bytes::from_array(out)
}

///|
fn bls_hex_nibble(code : Int32) -> Int32 raise ZkError {
  if code >= 48 && code <= 57 {
    return code - 48
  }
  if code >= 97 && code <= 102 {
    return code - 87
  }
  if code >= 65 && code <= 70 {
    return code - 55
  }
  raise ZkError::InvalidInput("invalid hex character")
}

///|
/// Encode bytes in lowercase hexadecimal without a prefix.
pub fn bls_encode_hex(input : BytesView) -> String {
  let digits = "0123456789abcdef"
  let builder = StringBuilder()
  for byte in input {
    let value = byte.to_int()
    builder.write_char(digits[value >> 4].to_int().unsafe_to_char())
    builder.write_char(digits[value & 15].to_int().unsafe_to_char())
  }
  builder.to_string()
}
