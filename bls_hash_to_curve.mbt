///|
/// RFC 9380 sections 5.3.1 and 5.3.3, with SHA-256. The maximum
/// output is 255 * 32 bytes. Application protocols choose the DST.
pub fn sha256_expand_message_xmd(
  msg : BytesView,
  dst : BytesView,
  len_in_bytes : Int32,
) -> Bytes raise ZkError {
  if len_in_bytes < 0 || len_in_bytes > 65535 {
    raise ZkError::InvalidInput("XMD output length must fit in two bytes")
  }
  let ell = (len_in_bytes + 31) / 32
  if ell > 255 {
    raise ZkError::InvalidInput("SHA-256 XMD supports at most 255 blocks")
  }
  if ell == 0 {
    return b""
  }
  let shortened = if dst.length() > 255 {
    let input = Buffer()
    input.write_bytesview(b"H2C-OVERSIZE-DST-"[:])
    input.write_bytesview(dst)
    sha256(input.to_bytes()[:])
  } else {
    dst.to_owned()
  }
  let dst_prime = Buffer()
  dst_prime.write_bytesview(shortened[:])
  dst_prime.write_byte(shortened.length().to_byte())
  let dst_prime = dst_prime.to_bytes()

  let input = Buffer()
  input.write_bytesview(Bytes::make(64, b'\x00')[:])
  input.write_bytesview(msg)
  input.write_byte((len_in_bytes >> 8).to_byte())
  input.write_byte(len_in_bytes.to_byte())
  input.write_byte(b'\x00')
  input.write_bytesview(dst_prime[:])
  let b0 = sha256(input.to_bytes()[:])

  let output = Buffer()
  let mut previous = Bytes::make(32, b'\x00')
  for i in 1..<=ell {
    let block = Buffer()
    for j in 0..<32 {
      block.write_byte((b0[j].to_int() ^ previous[j].to_int()).to_byte())
    }
    block.write_byte(i.to_byte())
    block.write_bytesview(dst_prime[:])
    previous = sha256(block.to_bytes()[:])
    output.write_bytesview(previous[:])
  }
  output.to_bytes()[:len_in_bytes].to_owned()
}

///|
fn bls_fp_reduce_be(bytes : BytesView) -> BlsFp {
  let radix = BlsFp::from_u64(256UL)
  let mut value = BlsFp::zero()
  for byte in bytes {
    value = value.mul(radix).add(BlsFp::from_u64(byte.to_uint64()))
  }
  value
}

///|
/// RFC 9380 BLS12381G2_XMD:SHA-256_SSWU_RO_, with an application DST.
/// Each component uses L=64; the constant term comes before the u term.
/// The isogeny and cofactor multiplication are group homomorphisms,
/// so adding the two cleared EIP-2537 maps gives the RFC result.
pub fn bls_hash_to_g2(msg : BytesView, dst : BytesView) -> BlsG2 raise ZkError {
  let uniform = sha256_expand_message_xmd(msg, dst, 256)
  let u0 = BlsFp2::new(
    bls_fp_reduce_be(uniform[:64]),
    bls_fp_reduce_be(uniform[64:128]),
  )
  let u1 = BlsFp2::new(
    bls_fp_reduce_be(uniform[128:192]),
    bls_fp_reduce_be(uniform[192:]),
  )
  bls_map_g2(u0).to_projective().add_mixed(bls_map_g2(u1)).to_affine()
}
