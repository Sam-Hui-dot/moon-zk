///|
fn zkey_test_uint(out : Buffer, value : UInt64, width : Int32) -> Unit {
  for i in 0..<width {
    out.write_byte((value >> (8 * i)).to_byte())
  }
}

///|
fn zkey_test_word(out : Buffer, word : @moon-zk.U256) -> Unit {
  let bytes = word.to_be_bytes()
  for i in 0..<32 {
    out.write_byte(bytes[31 - i])
  }
}

///|
fn zkey_test_fp(out : Buffer, n : @moon-zk.Fp) -> Unit {
  let radix = @moon-zk.Fp::from_u64(2UL).pow(@moon-zk.U256::from_u64(256UL))
  zkey_test_word(out, (n * radix).to_u256())
}

///|
fn zkey_test_g1(out : Buffer, scalar : @moon-zk.Fr) -> Unit {
  let point = @moon-zk.G1Affine::generator().scalar_mul(scalar).to_affine()
  zkey_test_fp(out, point.x)
  zkey_test_fp(out, point.y)
}

///|
fn zkey_test_g2(out : Buffer, scalar : @moon-zk.Fr) -> Unit {
  let point = @moon-zk.G2Affine::generator().scalar_mul(scalar).to_affine()
  for coord in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
    zkey_test_fp(out, coord)
  }
}

///|
// A single constraint x*x=4 plus snarkjs's A-only row for wire 0.
// Construct the Lagrange queries independently for a size-two domain.
fn zkey_test_fixture() -> (Bytes, Array[Int32]) raise @moon-zk.ZkError {
  let one = @moon-zk.Fr::one()
  let two = one + one
  let tau = @moon-zk.Fr::from_u64(3UL)
  let alpha = @moon-zk.Fr::from_u64(5UL)
  let beta = @moon-zk.Fr::from_u64(7UL)
  let gamma = @moon-zk.Fr::from_u64(11UL)
  let delta = @moon-zk.Fr::from_u64(13UL)
  let two_inv = two.inv().unwrap()
  let delta_inv = delta.inv().unwrap()
  let l0 = (one + tau) * two_inv
  let l1 = (one - tau) * two_inv

  let sections = Array::makei(10, _ => Buffer())
  zkey_test_uint(sections[0], 1UL, 4)
  let header = sections[1]
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.fp_modulus)
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.fr_modulus)
  for value in [2UL, 0UL, 2UL] {
    zkey_test_uint(header, value, 4)
  }
  zkey_test_g1(header, alpha)
  zkey_test_g1(header, beta)
  zkey_test_g2(header, beta)
  zkey_test_g2(header, gamma)
  zkey_test_g1(header, delta)
  zkey_test_g2(header, delta)

  zkey_test_g1(
    sections[2],
    (beta * l1 + two.square() * l0) * gamma.inv().unwrap(),
  )
  let coeffs = sections[3]
  zkey_test_uint(coeffs, 3UL, 4)
  // All three coefficients equal one in canonical form.
  let radix_square = two.pow(@moon-zk.U256::from_u64(512UL)).to_u256()
  for entry in [[0UL, 0UL, 1UL], [1UL, 0UL, 1UL], [0UL, 1UL, 0UL]] {
    for word in entry {
      zkey_test_uint(coeffs, word, 4)
    }
    zkey_test_word(coeffs, radix_square)
  }
  zkey_test_g1(sections[4], l1)
  zkey_test_g1(sections[4], l0)
  zkey_test_g1(sections[5], @moon-zk.Fr::zero())
  zkey_test_g1(sections[5], l0)
  zkey_test_g2(sections[6], @moon-zk.Fr::zero())
  zkey_test_g2(sections[6], l0)
  zkey_test_g1(sections[7], (alpha + beta) * l0 * delta_inv)

  let shift = @moon-zk.Fr::root_of_unity(2)
  // Z(tau) / Z(shift) times the Lagrange basis on {shift, -shift}.
  let scale = (tau.square() - one) *
    (shift.square() - one).inv().unwrap() *
    delta_inv
  let t = tau * shift.inv().unwrap()
  zkey_test_g1(sections[8], scale * (one + t) * two_inv)
  zkey_test_g1(sections[8], scale * (one - t) * two_inv)

  // Exercise both point and beacon TLV decoding. The transcript is synthetic.
  let mpc = sections[9]
  mpc.write_bytesview(Bytes::make(64, b'\x11')[:])
  zkey_test_uint(mpc, 1UL, 4)
  for _ in 0..<3 {
    zkey_test_g1(mpc, one)
  }
  zkey_test_g2(mpc, one)
  mpc.write_bytesview(Bytes::make(64, b'\x22')[:])
  zkey_test_uint(mpc, 1UL, 4)
  let params = b"\x01\x01A\x02\x0a\x03\x01\xab"
  zkey_test_uint(mpc, params.length().to_uint64(), 4)
  mpc.write_bytesview(params[:])

  let file = Buffer()
  file.write_bytesview(b"zkey"[:])
  zkey_test_uint(file, 1UL, 4)
  zkey_test_uint(file, 10UL, 4)
  let offsets = Array::make(11, 0)
  let mut offset = 12
  // snarkjs setup and contribution writers do not promise numeric order.
  for id in [1, 2, 4, 3, 9, 8, 5, 6, 7, 10] {
    let payload = sections[id - 1].to_bytes()
    zkey_test_uint(file, id.to_uint64(), 4)
    zkey_test_uint(file, payload.length().to_uint64(), 8)
    offsets[id] = offset + 12
    offset += 12 + payload.length()
    file.write_bytesview(payload[:])
  }
  (file.to_bytes(), offsets)
}

///|
fn zkey_test_replace(data : Bytes, offset : Int32, patch : Bytes) -> Bytes {
  Bytes::makei(data.length(), i => {
    if i >= offset && i - offset < patch.length() {
      patch[i - offset]
    } else {
      data[i]
    }
  })
}

///|
test "zkey round trip and direct proof in the standard H basis" {
  let (bytes, _) = zkey_test_fixture()
  let key = @moon-zk.zkey_from_bytes(bytes[:])
  assert_eq(@moon-zk.zkey_to_bytes(key), bytes[:])
  let info = @moon-zk.zkey_info(key)
  assert_eq(info.protocol, "groth16")
  assert_eq(info.curve, "bn128")
  assert_eq(info.num_variables, 2)
  assert_eq(info.num_public, 0)
  assert_eq(info.domain_size, 2)
  assert_eq(info.num_contributions, 1)

  let vk = @moon-zk.zkey_verification_key(key)
  let witness = [@moon-zk.Fr::one(), @moon-zk.Fr::from_u64(2UL)]
  let restored = @moon-zk.decode_iden3_wtns(
    @moon-zk.encode_iden3_wtns(witness)[:],
  )
  let proof = @moon-zk.groth16_prove_zkey(
    key,
    restored,
    Bytes::make(64, b'\x01')[:],
  )
  let repeat = @moon-zk.groth16_prove_zkey(
    key,
    restored,
    Bytes::make(64, b'\x02')[:],
  )
  assert_true(proof != repeat)
  assert_true(@moon-zk.groth16_verify(vk, [], proof))
  assert_true(@moon-zk.groth16_verify(vk, [], repeat))
  let wrong = [@moon-zk.Fr::one(), @moon-zk.Fr::from_u64(3UL)]
  let bad = @moon-zk.groth16_prove_zkey(key, wrong, Bytes::make(64, b'\x03')[:])
  assert_false(@moon-zk.groth16_verify(vk, [], bad))

  let _ = vk.ic.pop()
  assert_eq(@moon-zk.zkey_verification_key(key).ic.length(), 1)
}

///|
test "zkey rejects invalid header, section sizes and coefficient indices" {
  let (data, at) = zkey_test_fixture()
  for
    bad in [
      data[:11],
      data[:data.length() - 1],
      zkey_test_replace(data, 0, b"wtns")[:],
      zkey_test_replace(data, 4, b"\x02")[:],
      zkey_test_replace(data, 8, b"\x09")[:],
      zkey_test_replace(data, at[1], b"\x02")[:],
      zkey_test_replace(data, at[2] + 4, b"\x00")[:],
      zkey_test_replace(data, at[2] + 40, b"\x00")[:],
      zkey_test_replace(data, at[2] + 80, b"\x03")[:],
      zkey_test_replace(data, at[3] - 12, b"\x04")[:],
      zkey_test_replace(data, at[4], b"\x04")[:],
      zkey_test_replace(data, at[4] + 4, b"\x02")[:],
      zkey_test_replace(data, at[4] + 8, b"\x02")[:],
      zkey_test_replace(data, at[4] + 12, b"\xff\xff\xff\xff")[:],
      zkey_test_replace(data, at[10] + 64, b"\xff")[:],
      zkey_test_replace(data, at[10] + 68 + 388, b"\xff")[:],
      zkey_test_replace(data, at[10] + 68 + 392 + 3, b"\x01")[:],
    ] {
    assert_true(
      (Ok(@moon-zk.zkey_from_bytes(bad)) catch { error => Err(error) })
      is Err(@moon-zk.ZkError::InvalidZkey(_)),
    )
  }
}

///|
test "zkey rejects noncanonical fields, off-curve points and non-subgroup G2" {
  let (data, at) = zkey_test_fixture()
  let bad_fp = Buffer()
  zkey_test_word(bad_fp, @moon-zk.fp_modulus)
  let invalid = zkey_test_replace(data, at[5], bad_fp.to_bytes())
  assert_true(
    (Ok(@moon-zk.zkey_from_bytes(invalid[:])) catch { error => Err(error) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
  let bad_fr = Buffer()
  zkey_test_word(bad_fr, @moon-zk.fr_modulus)
  let invalid = zkey_test_replace(data, at[4] + 16, bad_fr.to_bytes())
  assert_true(
    (Ok(@moon-zk.zkey_from_bytes(invalid[:])) catch { error => Err(error) })
    is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
  )
  let off_curve = zkey_test_replace(data, at[5] + 32, Bytes::make(32, b'\x00'))
  assert_true(
    (Ok(@moon-zk.zkey_from_bytes(off_curve[:])) catch { error => Err(error) })
    is Err(@moon-zk.ZkError::InvalidCurvePoint(_)),
  )
  let twist = Buffer()
  for
    decimal in [
      "1", "0", "18278151005453108793778860132295291098363647455926340152056652516292830556603",
      "5912654199736721486680175016176231956195085055698687135131307249486702594212",
    ] {
    zkey_test_fp(twist, @moon-zk.Fp::from_decimal(decimal))
  }
  for offset in [at[2] + 212, at[7], at[10] + 68 + 192] {
    let invalid = zkey_test_replace(data, offset, twist.to_bytes())
    assert_true(
      (Ok(@moon-zk.zkey_from_bytes(invalid[:])) catch { error => Err(error) })
      is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
    )
  }
}

///|
test "zkey proving rejects wrong witness header and exhausted entropy" {
  let (data, _) = zkey_test_fixture()
  let key = @moon-zk.zkey_from_bytes(data[:])
  let entropy = Bytes::make(64, b'\x01')
  let one = @moon-zk.Fr::one()
  let zero = @moon-zk.Fr::zero()
  for
    (witness, random) in [
      ([], entropy[:]),
      ([one], entropy[:]),
      ([one, one, one], entropy[:]),
      ([zero, one], entropy[:]),
      ([one, one], b""[:]),
      ([one, one], Bytes::make(64, b'\x00')[:]),
    ] {
    assert_true(
      (Ok(@moon-zk.groth16_prove_zkey(key, witness, random)) catch {
        error => Err(error)
      })
      is Err(@moon-zk.ZkError::InvalidInput(_)),
    )
  }
}

///|
test "zkey rejects every identity setup point" {
  let (data, at) = zkey_test_fixture()
  // Section 2 stores alpha, beta G1/G2, gamma G2, and delta G1/G2 in order.
  for
    (offset, width) in [
      (84, 64),
      (148, 64),
      (212, 128),
      (340, 128),
      (468, 64),
      (532, 128),
    ] {
    let bad = zkey_test_replace(
      data,
      at[2] + offset,
      Bytes::make(width, b'\x00'),
    )
    assert_true(
      (Ok(@moon-zk.zkey_from_bytes(bad[:])) catch { error => Err(error) })
      is Err(@moon-zk.ZkError::InvalidZkey(_)),
    )
  }
}
