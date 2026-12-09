///|
/// Standard `iden3` binary `.r1cs` (v1) and `.wtns` (v2) encoder & decoder
/// compatible with Circom and snarkjs BN254 scalar field F_r.
fn write_u32_le(buf : Buffer, v : UInt32) -> Unit {
  buf.write_byte((v & 0xffU).to_byte())
  buf.write_byte(((v >> 8) & 0xffU).to_byte())
  buf.write_byte(((v >> 16) & 0xffU).to_byte())
  buf.write_byte(((v >> 24) & 0xffU).to_byte())
}

///|
fn write_u64_le(buf : Buffer, v : UInt64) -> Unit {
  for i = 0; i < 8; i = i + 1 {
    buf.write_byte(((v >> (i * 8)) & 0xffUL).to_byte())
  }
}

///|
fn write_u256_le(buf : Buffer, u : U256) -> Unit {
  write_u64_le(buf, u.l0)
  write_u64_le(buf, u.l1)
  write_u64_le(buf, u.l2)
  write_u64_le(buf, u.l3)
}

///|
fn read_u32_le(data : BytesView, off : Int32) -> UInt32 raise ZkError {
  if off < 0 || off > data.length() - 4 {
    raise ZkError::InvalidInput("unexpected EOF reading u32 at offset \{off}")
  }
  data[off].to_uint() |
  (data[off + 1].to_uint() << 8) |
  (data[off + 2].to_uint() << 16) |
  (data[off + 3].to_uint() << 24)
}

///|
fn read_u64_le(data : BytesView, off : Int32) -> UInt64 raise ZkError {
  if off < 0 || off > data.length() - 8 {
    raise ZkError::InvalidInput("unexpected EOF reading u64 at offset \{off}")
  }
  let mut acc = 0UL
  for i = 0; i < 8; i = i + 1 {
    acc = acc | (data[off + i].to_uint64() << (i * 8))
  }
  acc
}

///|
fn read_u256_le(data : BytesView, off : Int32) -> U256 raise ZkError {
  if off < 0 || off > data.length() - 32 {
    raise ZkError::InvalidInput("unexpected EOF reading u256 at offset \{off}")
  }
  U256::new(
    read_u64_le(data, off),
    read_u64_le(data, off + 8),
    read_u64_le(data, off + 16),
    read_u64_le(data, off + 24),
  )
}

///|
fn read_iden3_sections(
  data : BytesView,
  magic : Bytes,
  version : UInt32,
  max_known_type : UInt32,
) -> Map[UInt32, BytesView] raise ZkError {
  if data.length() < 12 {
    raise ZkError::InvalidInput(
      "truncated iden3 file header: expected 12 bytes",
    )
  }
  if data[:4] != magic[:] {
    raise ZkError::InvalidInput("invalid iden3 magic header")
  }
  let actual_version = read_u32_le(data, 4)
  if actual_version != version {
    raise ZkError::InvalidInput(
      "unsupported iden3 version \{actual_version} (expected \{version})",
    )
  }
  let count = read_u32_le(data, 8)
  if count.to_uint64() > ((data.length() - 12) / 12).to_uint64() {
    raise ZkError::InvalidInput("iden3 section count exceeds file length")
  }
  let sections : Map[UInt32, BytesView] = Map([])
  let mut off = 12
  for i in 0..<count.reinterpret_as_int() {
    if data.length() - off < 12 {
      raise ZkError::InvalidInput("truncated iden3 section header #\{i + 1}")
    }
    let kind = read_u32_le(data, off)
    let size = read_u64_le(data, off + 4)
    off += 12
    if size > (data.length() - off).to_uint64() {
      raise ZkError::InvalidInput(
        "iden3 section \{kind} exceeds file length at offset \{off}",
      )
    }
    let end = off + size.to_int()
    if kind >= 1U && kind <= max_known_type {
      if sections.get(kind) is Some(_) {
        raise ZkError::InvalidInput("duplicate iden3 section \{kind}")
      }
      sections.set(kind, data[off:end])
    }
    off = end
  }
  if off != data.length() {
    raise ZkError::InvalidInput("unexpected data after iden3 sections")
  }
  sections
}

///|
/// Encode an `R1cs` into the official `iden3/r1csfile` v1 binary format (`.r1cs`).
pub fn encode_iden3_r1cs(r1cs : R1cs) -> Bytes {
  // Build Section 1 (Header): 4 + 32 + 5*4 + 8 = 64 bytes
  let sec1 = Buffer()
  write_u32_le(sec1, 32U) // field_size = 32 bytes (BN254 Fr)
  write_u256_le(sec1, fr_modulus)
  write_u32_le(sec1, r1cs.num_wires.reinterpret_as_uint())
  write_u32_le(sec1, r1cs.num_public.reinterpret_as_uint()) // nPubOut
  write_u32_le(sec1, 0U) // nPubIn (public signals total = nPubOut + nPubIn)
  let n_prv = if r1cs.num_wires > 1 + r1cs.num_public {
    r1cs.num_wires - 1 - r1cs.num_public
  } else {
    0
  }
  write_u32_le(sec1, n_prv.reinterpret_as_uint())
  write_u64_le(sec1, r1cs.num_wires.to_uint64()) // nLabels
  write_u32_le(sec1, r1cs.constraints.length().reinterpret_as_uint())
  let sec1_bytes = sec1.to_bytes()

  // Build Section 2 (Constraints)
  let sec2 = Buffer()
  fn write_lc(lc : LinearCombination) -> Unit {
    let coefficients : Map[Int32, Fr] = Map([])
    for (wire, coeff) in lc.terms {
      let sum = coefficients.get(wire).unwrap_or(Fr::zero()).add(coeff)
      if sum.is_zero() {
        coefficients.remove(wire)
      } else {
        coefficients.set(wire, sum)
      }
    }
    write_u32_le(sec2, coefficients.length().reinterpret_as_uint())
    for wire, coeff in coefficients {
      write_u32_le(sec2, wire.reinterpret_as_uint())
      write_u256_le(sec2, coeff.to_u256())
    }
  }
  for con in r1cs.constraints {
    write_lc(con.a)
    write_lc(con.b)
    write_lc(con.c)
  }
  let sec2_bytes = sec2.to_bytes()

  // Build Section 3 (Wire2Label identity map)
  let sec3 = Buffer()
  for i = 0; i < r1cs.num_wires; i = i + 1 {
    write_u64_le(sec3, i.to_uint64())
  }
  let sec3_bytes = sec3.to_bytes()

  // Assemble file
  let out = Buffer()
  out.write_bytesview(b"r1cs"[:])
  write_u32_le(out, 1U) // version = 1
  write_u32_le(out, 3U) // 3 sections
  write_u32_le(out, 1U)
  write_u64_le(out, sec1_bytes.length().to_uint64())
  out.write_bytesview(sec1_bytes[:])
  write_u32_le(out, 2U)
  write_u64_le(out, sec2_bytes.length().to_uint64())
  out.write_bytesview(sec2_bytes[:])
  write_u32_le(out, 3U)
  write_u64_le(out, sec3_bytes.length().to_uint64())
  out.write_bytesview(sec3_bytes[:])
  out.to_bytes()
}

///|
/// Decode an official `iden3/r1csfile` v1 binary (`.r1cs`) into a `moon-zk` `R1cs`.
pub fn decode_iden3_r1cs(
  data : BytesView,
  name~ : String = "iden3_r1cs",
) -> R1cs raise ZkError {
  let sections = read_iden3_sections(data, b"r1cs", 1U, 5U)
  for kind in [4U, 5U] {
    if sections.get(kind) is Some(section) {
      if section.length() < 4 {
        raise ZkError::InvalidR1cs(
          "custom gate section \{kind} lacks a 4-byte count",
        )
      }
      if read_u32_le(section, 0) != 0U {
        raise ZkError::InvalidR1cs(
          "nonempty custom gate section \{kind} is unsupported in Groth16",
        )
      }
      if section.length() != 4 {
        raise ZkError::InvalidR1cs(
          "unexpected data after empty custom gate section \{kind}",
        )
      }
    }
  }
  guard sections.get(1U) is Some(header) &&
    sections.get(2U) is Some(body) &&
    sections.get(3U) is Some(wire_map) else {
    raise ZkError::InvalidR1cs("missing .r1cs header, constraints or wire map")
  }
  if header.length() != 64 || read_u32_le(header, 0) != 32U {
    raise ZkError::InvalidR1cs("expected a 64-byte BN254 .r1cs header")
  }
  if read_u256_le(header, 4) != fr_modulus {
    raise ZkError::InvalidR1cs("prime modulus does not match BN254 Fr")
  }
  let wires = read_u32_le(header, 36).to_uint64()
  let public_count = read_u32_le(header, 40).to_uint64() +
    read_u32_le(header, 44).to_uint64()
  let private_inputs = read_u32_le(header, 48).to_uint64()
  if wires == 0UL ||
    public_count + private_inputs >= wires ||
    wire_map.length() % 8 != 0 ||
    wires != (wire_map.length() / 8).to_uint64() {
    raise ZkError::InvalidR1cs("invalid .r1cs wire counts or wire map length")
  }
  let num_wires = wires.to_int()
  let num_public = public_count.to_int()
  let labels = read_u64_le(header, 52)
  if read_u64_le(wire_map, 0) != 0UL {
    raise ZkError::InvalidR1cs("wire 0 must map to label 0")
  }
  for wire in 0..<num_wires {
    if read_u64_le(wire_map, 8 * wire) >= labels {
      raise ZkError::InvalidR1cs("wire label exceeds .r1cs label count")
    }
  }
  let count = read_u32_le(header, 60).to_uint64()
  if count > (body.length() / 12).to_uint64() {
    raise ZkError::InvalidR1cs("constraint count exceeds .r1cs section length")
  }

  let mut cur = 0
  fn read_lc() -> LinearCombination raise ZkError {
    let n_terms = read_u32_le(body, cur)
    cur += 4
    if n_terms.to_uint64() > ((body.length() - cur) / 36).to_uint64() {
      raise ZkError::InvalidR1cs(
        "linear combination exceeds constraints section",
      )
    }
    let terms : Array[(Int32, Fr)] = []
    let seen : Set[UInt32] = Set([])
    for _ in 0..<n_terms.reinterpret_as_int() {
      let wid = read_u32_le(body, cur)
      if wid.to_uint64() >= wires {
        raise ZkError::InvalidR1cs(
          "wire id \{wid} out of range 0..<\{num_wires}",
        )
      }
      if seen.contains(wid) {
        raise ZkError::InvalidR1cs(
          "duplicate wire id \{wid} in linear combination",
        )
      }
      seen.insert(wid)
      let coeff = Fr::from_u256(read_u256_le(body, cur + 4))
      cur += 36
      terms.push((wid.reinterpret_as_int(), coeff))
    }
    { terms, }
  }
  let constraints : Array[Constraint] = []
  for i in 0..<count.to_int() {
    let a = read_lc()
    let b = read_lc()
    let c = read_lc()
    constraints.push({ a, b, c, label: "c\{i}", })
  }
  if cur != body.length() {
    raise ZkError::InvalidR1cs("unexpected data after .r1cs constraints")
  }
  let wire_names : Array[String] = []
  for i = 0; i < num_wires; i = i + 1 {
    wire_names.push(if i == 0 { "1" } else { "w\{i}" })
  }
  { name, num_public, num_wires, wire_names, constraints, }
}

///|
/// Encode a witness array into the official `iden3/wtns` v2 binary format (`.wtns`).
pub fn encode_iden3_wtns(witness : Array[Fr]) -> Bytes {
  let sec1 = Buffer()
  write_u32_le(sec1, 32U)
  write_u256_le(sec1, fr_modulus)
  write_u32_le(sec1, witness.length().reinterpret_as_uint())
  let sec1_bytes = sec1.to_bytes()

  let sec2 = Buffer()
  for w in witness {
    write_u256_le(sec2, w.to_u256())
  }
  let sec2_bytes = sec2.to_bytes()

  let out = Buffer()
  out.write_bytesview(b"wtns"[:])
  write_u32_le(out, 2U)
  write_u32_le(out, 2U)
  write_u32_le(out, 1U)
  write_u64_le(out, sec1_bytes.length().to_uint64())
  out.write_bytesview(sec1_bytes[:])
  write_u32_le(out, 2U)
  write_u64_le(out, sec2_bytes.length().to_uint64())
  out.write_bytesview(sec2_bytes[:])
  out.to_bytes()
}

///|
/// Decode an official `iden3/wtns` v2 binary file (`.wtns`) into a `Fr` witness vector.
pub fn decode_iden3_wtns(data : BytesView) -> Array[Fr] raise ZkError {
  let sections = read_iden3_sections(data, b"wtns", 2U, 2U)
  guard sections.get(1U) is Some(header) && sections.get(2U) is Some(body) else {
    raise ZkError::InvalidInput("missing .wtns header or witness data")
  }
  if header.length() != 40 || read_u32_le(header, 0) != 32U {
    raise ZkError::InvalidInput("expected a 40-byte BN254 .wtns header")
  }
  if read_u256_le(header, 4) != fr_modulus {
    raise ZkError::InvalidInput("wtns prime does not match BN254 Fr")
  }
  let count = read_u32_le(header, 36).to_uint64()
  if count == 0UL ||
    body.length() % 32 != 0 ||
    count != (body.length() / 32).to_uint64() {
    raise ZkError::InvalidInput(
      "wtns section 2 length does not match witness count",
    )
  }
  let out : Array[Fr] = []
  for i in 0..<count.to_int() {
    out.push(Fr::from_u256(read_u256_le(body, i * 32)))
  }
  if out[0] != Fr::one() {
    raise ZkError::InvalidInput("wtns wire 0 must equal 1")
  }
  out
}
