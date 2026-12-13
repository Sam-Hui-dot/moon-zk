///|
/// Application framing, independent of EIP-7594. Each scalar is at most
/// 2^248 - 1, so its big-endian encoding is canonical without reduction.
fn encode(input : Bytes) -> Bytes {
  guard input.length() <= 31 * @zk.eip4844_field_elements_per_blob - 4 else {
    abort("sample exceeds one blob")
  }
  let frame = Buffer()
  frame.write_uint_be(input.length().reinterpret_as_uint())
  frame.write_bytesview(input[:])
  let data = frame.to_bytes()
  Bytes::makei(@zk.eip4844_bytes_per_blob, i => {
    let offset = i / 32 * 31 + i % 32 - 1
    if i % 32 == 0 || offset >= data.length() {
      b'\x00'
    } else {
      data[offset]
    }
  })
}

///|
/// The first 64 recovered cells are the original blob in byte order.
fn decode(cells : Array[Bytes]) -> Bytes {
  let frame = Buffer()
  for cell in cells[:64] {
    for i in 0..<@zk.eip7594_field_elements_per_cell {
      let start = 32 * i
      guard cell[start] == b'\x00' else { abort("invalid field prefix") }
      frame.write_bytesview(cell[start + 1:start + 32])
    }
  }
  guard frame.to_bytes() is [u32be(size), .. payload] &&
    size <= payload.length().reinterpret_as_uint() else {
    abort("invalid frame length")
  }
  for byte in payload[size.reinterpret_as_int():] {
    guard byte == b'\x00' else { abort("nonzero frame padding") }
  }
  payload[:size.reinterpret_as_int()].to_owned()
}
