///|
fn bls_require_size(
  input : BytesView,
  length : Int32,
  context : String,
) -> Unit raise ZkError {
  if input.length() != length {
    raise ZkError::InvalidInput(
      "\{context} requires \{length} bytes, got \{input.length()}",
    )
  }
}

///|
fn bls_require_records(
  input : BytesView,
  stride : Int32,
  context : String,
) -> Int32 raise ZkError {
  if input.is_empty() || input.length() % stride != 0 {
    raise ZkError::InvalidInput(
      "\{context} requires a positive multiple of \{stride} bytes",
    )
  }
  input.length() / stride
}

///|
fn bls_all_zero(input : BytesView) -> Bool {
  for byte in input {
    if byte != b'\x00' {
      return false
    }
  }
  true
}

///|
pub fn BlsFp::from_eip2537_bytes(input : BytesView) -> BlsFp raise ZkError {
  bls_require_size(input, 64, "EIP-2537 Fp")
  if !bls_all_zero(input[:16]) {
    raise ZkError::InvalidFieldElement("nonzero EIP-2537 Fp padding")
  }
  BlsFp::from_be_bytes(input[16:])
}

///|
pub fn BlsFp::to_eip2537_bytes(self : BlsFp) -> Bytes {
  let raw = self.to_be_bytes()
  Bytes::makei(64, i => if i < 16 { b'\x00' } else { raw[i - 16] })
}

///|
pub fn BlsFp2::from_eip2537_bytes(input : BytesView) -> BlsFp2 raise ZkError {
  bls_require_size(input, 128, "EIP-2537 Fp2")
  BlsFp2::new(
    BlsFp::from_eip2537_bytes(input[:64]),
    BlsFp::from_eip2537_bytes(input[64:]),
  )
}

///|
pub fn BlsFp2::to_eip2537_bytes(self : BlsFp2) -> Bytes {
  let out = Buffer()
  out.write_bytesview(self.c0.to_eip2537_bytes()[:])
  out.write_bytesview(self.c1.to_eip2537_bytes()[:])
  out.to_bytes()
}

///|
fn bls_compression_flags(
  input : BytesView,
  length : Int32,
) -> (Bool, Bool) raise ZkError {
  bls_require_size(input, length, "BLS compressed point")
  let flags = input[0].to_int() >> 5
  if flags == 6 && (input[0].to_int() & 31) == 0 && bls_all_zero(input[1:]) {
    return (true, false)
  }
  if flags != 4 && flags != 5 {
    raise ZkError::InvalidCurvePoint("invalid BLS compressed point flags")
  }
  (false, flags == 5)
}

///|
fn bls_write_compressed_x(output : Buffer, x : BlsFp, sign : Bool) -> Unit {
  let bytes = x.to_be_bytes()
  let flags = if sign { 0xa0 } else { 0x80 }
  output.write_byte((bytes[0].to_int() | flags).to_byte())
  output.write_bytesview(bytes[1:])
}

///|
/// Decode a canonical point and check curve membership for the EIP-2537 ABI.
pub fn BlsG1::from_eip2537_bytes(input : BytesView) -> BlsG1 raise ZkError {
  bls_require_size(input, 128, "EIP-2537 G1")
  BlsG1::from_xy_or_zero(
    BlsFp::from_eip2537_bytes(input[:64]),
    BlsFp::from_eip2537_bytes(input[64:]),
  )
}

///|
pub fn BlsG1::to_eip2537_bytes(self : BlsG1) -> Bytes {
  if self.infinity {
    return Bytes::make(128, b'\x00')
  }
  let out = Buffer()
  out.write_bytesview(self.x.to_eip2537_bytes()[:])
  out.write_bytesview(self.y.to_eip2537_bytes()[:])
  out.to_bytes()
}

///|
fn BlsG1::require_subgroup(self : BlsG1) -> Unit raise ZkError {
  if !self.is_in_subgroup() {
    raise ZkError::InvalidSubgroup(
      "BLS12-381 G1 point is outside the prime-order subgroup",
    )
  }
}

///|
/// Decode the canonical Zcash/IETF compressed form and check prime-order membership.
pub fn BlsG1::from_compressed(input : BytesView) -> BlsG1 raise ZkError {
  let (infinity, sign) = bls_compression_flags(input, 48)
  if infinity {
    return BlsG1::identity()
  }
  let x = bls_fp_decode(input, true)
  guard x.square().mul(x).add(bls_g1_b).sqrt() is Some(root) else {
    raise ZkError::InvalidCurvePoint(
      "compressed BLS12-381 G1 x has no corresponding y",
    )
  }
  let y = if root.lexicographically_largest() == sign {
    root
  } else {
    root.neg()
  }
  if y.lexicographically_largest() != sign {
    raise ZkError::InvalidCurvePoint("noncanonical sign for BLS12-381 G1 point")
  }
  let point : BlsG1 = { x, y, infinity: false, }
  point.require_subgroup()
  point
}

///|
pub fn BlsG1::to_compressed(self : BlsG1) -> Bytes {
  if self.infinity {
    return Bytes::makei(48, i => if i == 0 { b'\xc0' } else { b'\x00' })
  }
  let out = Buffer()
  bls_write_compressed_x(out, self.x, self.y.lexicographically_largest())

  out.to_bytes()
}

///|
pub fn eip2537_g1_add(input : BytesView) -> Bytes raise ZkError {
  bls_require_size(input, 256, "EIP-2537 G1ADD")
  let left = BlsG1::from_eip2537_bytes(input[:128])
  let right = BlsG1::from_eip2537_bytes(input[128:])
  left.to_projective().add_mixed(right).to_affine().to_eip2537_bytes()
}

///|
pub fn eip2537_g1_msm(input : BytesView) -> Bytes raise ZkError {
  let records = bls_require_records(input, 160, "EIP-2537 G1MSM")
  let points : Array[BlsG1] = Array(capacity=records)
  let scalars : Array[BlsFr] = Array(capacity=records)
  for i in 0..<records {
    let offset = i * 160
    let point = BlsG1::from_eip2537_bytes(input[offset:offset + 128])
    point.require_subgroup()
    points.push(point)
    scalars.push(
      BlsFr::from_u256_mod(
        U256::from_be_bytes(input[offset + 128:offset + 160]),
      ),
    )
  }
  bls_g1_msm_raw(points, scalars, subgroup=true).to_affine().to_eip2537_bytes()
}

///|
/// Decode a canonical point and check curve membership for the EIP-2537 ABI.
pub fn BlsG2::from_eip2537_bytes(input : BytesView) -> BlsG2 raise ZkError {
  bls_require_size(input, 256, "EIP-2537 G2")
  BlsG2::from_xy_or_zero(
    BlsFp2::from_eip2537_bytes(input[:128]),
    BlsFp2::from_eip2537_bytes(input[128:]),
  )
}

///|
pub fn BlsG2::to_eip2537_bytes(self : BlsG2) -> Bytes {
  if self.infinity {
    return Bytes::make(256, b'\x00')
  }
  let out = Buffer()
  out.write_bytesview(self.x.to_eip2537_bytes()[:])
  out.write_bytesview(self.y.to_eip2537_bytes()[:])
  out.to_bytes()
}

///|
fn BlsG2::require_subgroup(self : BlsG2) -> Unit raise ZkError {
  if !self.is_in_subgroup() {
    raise ZkError::InvalidSubgroup(
      "BLS12-381 G2 point is outside the prime-order subgroup",
    )
  }
}

///|
/// Decode the canonical Zcash/IETF compressed form and check prime-order membership.
pub fn BlsG2::from_compressed(input : BytesView) -> BlsG2 raise ZkError {
  let (infinity, sign) = bls_compression_flags(input, 96)
  if infinity {
    return BlsG2::identity()
  }
  let x = BlsFp2::new(
    BlsFp::from_be_bytes(input[48:]),
    bls_fp_decode(input[:48], true),
  )
  guard x.square().mul(x).add(bls_g2_b).sqrt() is Some(root) else {
    raise ZkError::InvalidCurvePoint(
      "compressed BLS12-381 G2 x has no corresponding y",
    )
  }
  let y = if root.lexicographically_largest() == sign {
    root
  } else {
    root.neg()
  }
  if y.lexicographically_largest() != sign {
    raise ZkError::InvalidCurvePoint("noncanonical sign for BLS12-381 G2 point")
  }
  let point : BlsG2 = { x, y, infinity: false, }
  point.require_subgroup()
  point
}

///|
pub fn BlsG2::to_compressed(self : BlsG2) -> Bytes {
  if self.infinity {
    return Bytes::makei(96, i => if i == 0 { b'\xc0' } else { b'\x00' })
  }
  let out = Buffer()
  bls_write_compressed_x(out, self.x.c1, self.y.lexicographically_largest())
  out.write_bytesview(self.x.c0.to_be_bytes()[:])
  out.to_bytes()
}

///|
pub fn eip2537_g2_add(input : BytesView) -> Bytes raise ZkError {
  bls_require_size(input, 512, "EIP-2537 G2ADD")
  let left = BlsG2::from_eip2537_bytes(input[:256])
  let right = BlsG2::from_eip2537_bytes(input[256:])
  left.to_projective().add_mixed(right).to_affine().to_eip2537_bytes()
}

///|
pub fn eip2537_g2_msm(input : BytesView) -> Bytes raise ZkError {
  let records = bls_require_records(input, 288, "EIP-2537 G2MSM")
  let points : Array[BlsG2] = Array(capacity=records)
  let scalars : Array[BlsFr] = Array(capacity=records)
  for i in 0..<records {
    let offset = i * 288
    let point = BlsG2::from_eip2537_bytes(input[offset:offset + 256])
    point.require_subgroup()
    points.push(point)
    scalars.push(
      BlsFr::from_u256_mod(
        U256::from_be_bytes(input[offset + 256:offset + 288]),
      ),
    )
  }
  bls_g2_msm_raw(points, scalars, subgroup=true).to_affine().to_eip2537_bytes()
}

///|
pub fn eip2537_pairing_check(input : BytesView) -> Bytes raise ZkError {
  let records = bls_require_records(input, 384, "EIP-2537 pairing")
  let pairs : Array[(BlsG1, BlsG2)] = Array(capacity=records)
  for i in 0..<records {
    let offset = i * 384
    let p = BlsG1::from_eip2537_bytes(input[offset:offset + 128])
    let q = BlsG2::from_eip2537_bytes(input[offset + 128:offset + 384])
    p.require_subgroup()
    q.require_subgroup()
    pairs.push((p, q))
  }
  let valid = bls_multi_pairing(pairs).is_one()
  Bytes::makei(32, i => if i == 31 && valid { b'\x01' } else { b'\x00' })
}

///|
pub fn eip2537_map_fp_to_g1(input : BytesView) -> Bytes raise ZkError {
  bls_map_g1(BlsFp::from_eip2537_bytes(input)).to_eip2537_bytes()
}

///|
pub fn eip2537_map_fp2_to_g2(input : BytesView) -> Bytes raise ZkError {
  bls_map_g2(BlsFp2::from_eip2537_bytes(input)).to_eip2537_bytes()
}

///|
/// Run the byte ABI of an EIP-2537 precompile by its Pectra address.
pub fn eip2537_precompile(
  address : Int32,
  input : BytesView,
) -> Bytes raise ZkError {
  match address {
    0x0b => eip2537_g1_add(input)
    0x0c => eip2537_g1_msm(input)
    0x0d => eip2537_g2_add(input)
    0x0e => eip2537_g2_msm(input)
    0x0f => eip2537_pairing_check(input)
    0x10 => eip2537_map_fp_to_g1(input)
    0x11 => eip2537_map_fp2_to_g2(input)
    _ => raise ZkError::InvalidInput("unknown EIP-2537 precompile address")
  }
}
