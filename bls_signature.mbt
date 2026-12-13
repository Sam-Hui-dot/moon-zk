///|
let bls_signature_dst : Bytes = b"BLS_SIG_BLS12381G2_XMD:SHA-256_SSWU_RO_POP_"

///|
let bls_pop_dst : Bytes = b"BLS_POP_BLS12381G2_XMD:SHA-256_SSWU_RO_POP_"

///|
fn bls_hmac_sha256(key : BytesView, input : BytesView) -> Bytes {
  let key = if key.length() > 64 { sha256(key) } else { key.to_owned() }
  let inner = Buffer()
  let outer = Buffer()
  for i in 0..<64 {
    let value = if i < key.length() { key[i].to_int() } else { 0 }
    inner.write_byte((value ^ 0x36).to_byte())
    outer.write_byte((value ^ 0x5c).to_byte())
  }
  inner.write_bytesview(input)
  outer.write_bytesview(sha256(inner.to_bytes()[:])[:])
  sha256(outer.to_bytes()[:])
}

///|
/// RFC 5869 HKDF-Expand specialized to the 48-byte draft-04 KeyGen output.
fn bls_hkdf_expand_48(prk : BytesView, info : BytesView) -> Bytes {
  let first = Buffer()
  first.write_bytesview(info)
  first.write_byte(b'\x01')
  let t1 = bls_hmac_sha256(prk, first.to_bytes()[:])
  let second = Buffer()
  second.write_bytesview(t1[:])
  second.write_bytesview(info)
  second.write_byte(b'\x02')
  let t2 = bls_hmac_sha256(prk, second.to_bytes()[:])
  let okm = Buffer()
  okm.write_bytesview(t1[:])
  okm.write_bytesview(t2[:16])
  okm.to_bytes()
}

///|
/// BLS draft-04 KeyGen. Supply at least 32 bytes of secret,
/// unpredictable key material. Key generation uses variable-time arithmetic.
pub fn bls_key_gen(
  ikm : BytesView,
  key_info~ : BytesView = b""[:],
) -> BlsFr raise ZkError {
  if ikm.length() < 32 {
    raise ZkError::InvalidInput("BLS KeyGen requires at least 32 bytes of IKM")
  }
  let input_key = Buffer()
  input_key.write_bytesview(ikm)
  input_key.write_byte(b'\x00')
  let input_key = input_key.to_bytes()
  let info = Buffer()
  info.write_bytesview(key_info)
  info.write_bytesview(b"\x00\x30"[:])
  let info = info.to_bytes()
  let radix = BlsFr::from_u64(256UL)
  let mut salt = b"BLS-SIG-KEYGEN-SALT-"
  while true {
    salt = sha256(salt[:])
    // HKDF-Extract is HMAC with the current salt as its key.
    let prk = bls_hmac_sha256(salt[:], input_key[:])
    let okm = bls_hkdf_expand_48(prk[:], info[:])
    let mut sk = BlsFr::zero()
    for byte in okm[:] {
      sk = sk.mul(radix).add(BlsFr::from_u64(byte.to_uint64()))
    }
    if !sk.is_zero() {
      return sk
    }
  } nobreak {
    abort("unreachable BLS KeyGen")
  }
}

///|
fn bls_require_secret_key(sk : BlsFr) -> Unit raise ZkError {
  if sk.is_zero() {
    raise ZkError::InvalidInput("BLS secret key must be nonzero")
  }
}

///|
/// Derive the canonical 48-byte G1 public key using variable-time arithmetic.
pub fn bls_sk_to_pk(sk : BlsFr) -> Bytes raise ZkError {
  bls_require_secret_key(sk)
  BlsG1::generator()
  .to_projective()
  .mul_subgroup(sk.to_u256())
  .to_affine()
  .to_compressed()
}

///|
fn bls_decode_public_key(pk : BytesView) -> BlsG1 raise ZkError {
  let point = BlsG1::from_compressed(pk)
  if point.is_identity() {
    raise ZkError::InvalidCurvePoint("BLS public key is infinity")
  }
  point
}

///|
/// Check canonical encoding, non-identity and prime-order subgroup membership.
pub fn bls_key_validate(pk : BytesView) -> Bool {
  let _ = bls_decode_public_key(pk) catch { _ => return false }
  true
}

///|
fn bls_sign_with_dst(
  sk : BlsFr,
  message : BytesView,
  dst : BytesView,
) -> Bytes raise ZkError {
  bls_hash_to_g2(message, dst)
  .to_projective()
  .mul_subgroup(sk.to_u256())
  .to_affine()
  .to_compressed()
}

///|
/// Sign arbitrary message bytes with the Beacon Chain POP ciphersuite.
/// Signing uses variable-time arithmetic.
pub fn bls_sign(sk : BlsFr, message : BytesView) -> Bytes raise ZkError {
  bls_require_secret_key(sk)
  bls_sign_with_dst(sk, message, bls_signature_dst[:])
}

///|
fn bls_verify_with_dst(
  pk : BlsG1,
  message : BytesView,
  signature : BytesView,
  dst : BytesView,
) -> Bool raise ZkError {
  let sig = BlsG2::from_compressed(signature)
  let hash = bls_hash_to_g2(message, dst)
  bls_multi_pairing([(pk, hash), (BlsG1::generator().neg(), sig)]).is_one()
}

///|
/// Verify a single POP-ciphersuite signature. Callers using PoP
/// registration must separately verify possession of the key.
pub fn bls_verify(
  pk : BytesView,
  message : BytesView,
  signature : BytesView,
) -> Bool {
  bls_verify_with_dst(
    bls_decode_public_key(pk),
    message,
    signature,
    bls_signature_dst[:],
  ) catch {
    _ => false
  }
}

///|
/// Add canonical, subgroup-checked G2 signatures. The identity has a
/// canonical representation and is permitted in a nonempty aggregate.
pub fn bls_aggregate(signatures : Array[Bytes]) -> Bytes raise ZkError {
  if signatures.is_empty() {
    raise ZkError::InvalidInput(
      "BLS signature aggregation requires at least one signature",
    )
  }
  let mut sum = BlsG2Projective::identity()
  for signature in signatures {
    sum = sum.add_mixed(BlsG2::from_compressed(signature[:]))
  }
  sum.to_affine().to_compressed()
}

///|
fn bls_sum_public_keys(pks : Array[Bytes]) -> BlsG1 raise ZkError {
  if pks.is_empty() {
    raise ZkError::InvalidInput(
      "BLS public key aggregation requires at least one public key",
    )
  }
  let mut sum = BlsG1Projective::identity()
  for pk in pks {
    sum = sum.add_mixed(bls_decode_public_key(pk[:]))
  }
  sum.to_affine()
}

///|
/// Ethereum Altair's eth_aggregate_pubkeys, validating every input key.
pub fn bls_eth_aggregate_pubkeys(pks : Array[Bytes]) -> Bytes raise ZkError {
  bls_sum_public_keys(pks).to_compressed()
}

///|
/// Verify a same-message aggregate. Every key must already have a
/// verified proof of possession or equivalent protocol-level registration.
pub fn bls_fast_aggregate_verify(
  pks : Array[Bytes],
  message : BytesView,
  signature : BytesView,
) -> Bool {
  let pk = bls_sum_public_keys(pks) catch { _ => return false }
  if pk.is_identity() {
    return false
  }
  bls_verify_with_dst(pk, message, signature, bls_signature_dst[:]) catch {
    _ => false
  }
}

///|
/// Altair accepts the canonical infinity signature for an empty signer set.
/// Nonempty sets have the same possession requirement as FastAggregateVerify.
pub fn bls_eth_fast_aggregate_verify(
  pks : Array[Bytes],
  message : BytesView,
  signature : BytesView,
) -> Bool {
  if pks.is_empty() {
    signature == BlsG2::identity().to_compressed()[:]
  } else {
    bls_fast_aggregate_verify(pks, message, signature)
  }
}

///|
fn bls_aggregate_verify_inner(
  pks : Array[Bytes],
  messages : Array[Bytes],
  signature : BytesView,
) -> Bool raise ZkError {
  let sig = BlsG2::from_compressed(signature)
  let seen : Set[Bytes] = Set([])
  let pairs = Array(capacity=pks.length() + 1)
  for i, pk in pks {
    let message = messages[i]
    if seen.contains(message) {
      return false
    }
    seen.insert(message)
    let key = bls_decode_public_key(pk[:])
    pairs.push((key, bls_hash_to_g2(message[:], bls_signature_dst[:])))
  }
  pairs.push((BlsG1::generator().neg(), sig))
  bls_multi_pairing(pairs).is_one()
}

///|
/// Verify a POP-ciphersuite aggregate over distinct messages. Validate key
/// possession as required by the calling protocol.
pub fn bls_aggregate_verify(
  pks : Array[Bytes],
  messages : Array[Bytes],
  signature : BytesView,
) -> Bool {
  if pks.is_empty() || pks.length() != messages.length() {
    return false
  }
  bls_aggregate_verify_inner(pks, messages, signature) catch {
    _ => false
  }
}

///|
/// Prove possession by signing the compressed public key with the PoP DST.
pub fn bls_pop_prove(sk : BlsFr) -> Bytes raise ZkError {
  let pk = bls_sk_to_pk(sk)
  bls_sign_with_dst(sk, pk[:], bls_pop_dst[:])
}

///|
/// Validate a public key and its proof of possession.
pub fn bls_pop_verify(pk : BytesView, proof : BytesView) -> Bool {
  bls_verify_with_dst(bls_decode_public_key(pk), pk, proof, bls_pop_dst[:]) catch {
    _ => false
  }
}

///|
// Use a keyed PRF with disjoint inputs for every index and retry.
// Mask to 255 bits and reject zero and values outside Fr.
fn bls_batch_coefficient(seed : BytesView, index : Int32) -> BlsFr {
  for retry = 0UL; ; retry = retry + 1UL {
    let input = Buffer()
    input.write_bytesview(b"moon-zk BLS batch coefficient v1"[:])
    for byte = 3; byte >= 0; byte = byte - 1 {
      input.write_byte((index >> (byte * 8)).to_byte())
    }
    bls_write_uint64_be(input, retry)
    let hash = bls_hmac_sha256(seed, input.to_bytes()[:])
    let candidate = Bytes::makei(32, i => {
      if i == 0 {
        (hash[0].to_int() & 0x7f).to_byte()
      } else {
        hash[i]
      }
    })
    let scalar = Some(BlsFr::from_be_bytes(candidate[:])) catch { _ => None }
    if scalar is Some(scalar) && !scalar.is_zero() {
      return scalar
    }
  }
}

///|
fn bls_batch_verify_inner(
  pks : Array[Bytes],
  messages : Array[Bytes],
  signatures : Array[Bytes],
  seed : BytesView,
) -> Bool raise ZkError {
  let pairs = Array(capacity=pks.length() + 1)
  let mut sum = BlsG2Projective::identity()
  for i, pk in pks {
    let key = bls_decode_public_key(pk[:])
    let sig = BlsG2::from_compressed(signatures[i][:])
    let hash = bls_hash_to_g2(messages[i][:], bls_signature_dst[:])
    let scalar = bls_batch_coefficient(seed, i)
    pairs.push(
      (key.to_projective().mul_subgroup(scalar.to_u256()).to_affine(), hash),
    )
    sum = sum.add(sig.to_projective().mul_subgroup(scalar.to_u256()))
  }
  pairs.push((BlsG1::generator().neg(), sum.to_affine()))
  bls_multi_pairing(pairs).is_one()
}

///|
/// Verify independent signatures with a random linear combination. Supply
/// at least 32 fresh, secret CSPRNG bytes per call after fixing the batch.
/// Malformed entries and empty or mismatched batches return false.
pub fn bls_batch_verify(
  pks : Array[Bytes],
  messages : Array[Bytes],
  signatures : Array[Bytes],
  entropy : BytesView,
) -> Bool raise ZkError {
  if entropy.length() < 32 {
    raise ZkError::InvalidInput(
      "BLS batch verification requires at least 32 bytes of CSPRNG entropy",
    )
  }
  if pks.is_empty() ||
    pks.length() != messages.length() ||
    pks.length() != signatures.length() {
    return false
  }
  let seed = sha256(entropy)
  bls_batch_verify_inner(pks, messages, signatures, seed[:]) catch {
    _ => false
  }
}
