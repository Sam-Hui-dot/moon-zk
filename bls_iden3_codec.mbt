///|
/// Encode a `BlsR1cs` into the official `iden3/r1csfile` v1 binary format (`.r1cs`).
pub fn bls_encode_iden3_r1cs(r1cs : BlsR1cs) -> Bytes {
  // Build Section 2 (Constraints)
  let sec2 = Buffer()
  fn write_lc(lc : BlsLinearCombination) -> Unit {
    let coefficients : Map[Int32, BlsFr] = Map([])
    for (wire, coeff) in lc.terms {
      let sum = coefficients.get(wire).unwrap_or(BlsFr::zero()).add(coeff)
      if sum.is_zero() && r1cs.layout.is_empty() {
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

  if r1cs.layout.is_empty() {
    // Generate the header and identity label map for builder-produced circuits.
    let sec1_bytes = iden3_header(
      r1cs.num_wires,
      r1cs.num_public,
      r1cs.constraints.length(),
      bls_fr_modulus,
    )
    return iden3_r1cs_file(sec1_bytes, sec2_bytes, r1cs.num_wires)
  }
  let out = Buffer()
  out.write_bytesview(b"r1cs"[:])
  write_u32_le(out, 1U)
  write_u32_le(out, r1cs.layout.length().reinterpret_as_uint())
  for (kind, payload) in r1cs.layout {
    let section = match kind {
      1U => {
        let header = Buffer()
        header.write_bytesview(payload[:60])
        write_u32_le(header, r1cs.constraints.length().reinterpret_as_uint())
        header.to_bytes()
      }
      2U => sec2_bytes
      _ => payload
    }
    write_u32_le(out, kind)
    write_u64_le(out, section.length().to_uint64())
    out.write_bytesview(section[:])
  }
  out.to_bytes()
}

///|
/// Decode an official `iden3/r1csfile` v1 binary (`.r1cs`) into a `moon-zk` `BlsR1cs`.
pub fn bls_decode_iden3_r1cs(
  data : BytesView,
  name~ : String = "iden3_r1cs",
) -> BlsR1cs raise ZkError {
  let (body, num_wires, num_public, count, sections) = iden3_r1cs_sections(
    data, bls_fr_modulus, "BLS12-381",
  )
  let reader : Iden3Reader = { pos: 0, }
  fn read_lc() -> BlsLinearCombination raise ZkError {
    { terms: reader.terms(body, num_wires, BlsFr::from_u256), }
  }
  let constraints : Array[BlsConstraint] = []
  for i in 0..<count.to_int() {
    let a = read_lc()
    let b = read_lc()
    let c = read_lc()
    constraints.push({ a, b, c, label: "c\{i}", })
  }
  if reader.pos != body.length() {
    raise ZkError::InvalidR1cs("unexpected data after .r1cs constraints")
  }
  let wire_names : Array[String] = []
  for i = 0; i < num_wires; i = i + 1 {
    wire_names.push(if i == 0 { "1" } else { "w\{i}" })
  }
  // Retain input/output counts, nonidentity wire labels and section order.
  // Constraints are always re-encoded from the current terms.
  let layout : Array[(UInt32, Bytes)] = []
  for kind, payload in sections {
    layout.push((kind, if kind == 2U { b"" } else { payload.to_owned() }))
  }
  { name, num_public, num_wires, wire_names, constraints, layout, }
}

///|
/// Encode a witness array into the official `iden3/wtns` v2 binary format (`.wtns`).
pub fn bls_encode_iden3_wtns(witness : Array[BlsFr]) -> Bytes {
  iden3_wtns_file(witness, bls_fr_modulus, x => x.to_u256())
}

///|
/// Decode an official `iden3/wtns` v2 binary file (`.wtns`) into a `BlsFr` witness vector.
pub fn bls_decode_iden3_wtns(data : BytesView) -> Array[BlsFr] raise ZkError {
  iden3_read_wtns(
    data,
    bls_fr_modulus,
    "BLS12-381",
    BlsFr::from_u256,
    BlsFr::one(),
  )
}
