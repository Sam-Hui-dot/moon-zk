///|
fn bls_test_limbs(out : Buffer, x : @moon-zk.BlsFpLimbs) -> Unit {
  for v in [x.l0, x.l1, x.l2, x.l3, x.l4, x.l5] {
    zkey_test_uint(out, v, 8)
  }
}

///|
fn bls_zkey_test_fp(out : Buffer, x : @moon-zk.BlsFp) -> Unit {
  let radix = @moon-zk.BlsFp::from_int(2).pow(
    @moon-zk.BlsFpLimbs::new(384UL, 0UL, 0UL, 0UL, 0UL, 0UL),
  )
  bls_test_limbs(out, (x * radix).to_limbs())
}

///|
fn bls_zkey_test_g1(out : Buffer, scalar : @moon-zk.BlsFr) -> Unit {
  let point = @moon-zk.BlsG1::generator().scalar_mul(scalar).to_affine()
  bls_zkey_test_fp(out, point.x)
  bls_zkey_test_fp(out, point.y)
}

///|
fn bls_zkey_test_g2(out : Buffer, scalar : @moon-zk.BlsFr) -> Unit {
  let point = @moon-zk.BlsG2::generator().scalar_mul(scalar).to_affine()
  for coord in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
    bls_zkey_test_fp(out, coord)
  }
}

///|
// A single constraint x*x=4 plus snarkjs's A-only row for wire 0.
// Construct the Lagrange queries independently for a size-two domain.
fn bls_zkey_test_fixture() -> (Bytes, Array[Int32]) raise @moon-zk.ZkError {
  let one = @moon-zk.BlsFr::one()
  let two = one + one
  let tau = @moon-zk.BlsFr::from_u64(3UL)
  let alpha = @moon-zk.BlsFr::from_u64(5UL)
  let beta = @moon-zk.BlsFr::from_u64(7UL)
  let gamma = @moon-zk.BlsFr::from_u64(11UL)
  let delta = @moon-zk.BlsFr::from_u64(13UL)
  let two_inv = two.inv().unwrap()
  let delta_inv = delta.inv().unwrap()
  let l0 = (one + tau) * two_inv
  let l1 = (one - tau) * two_inv

  let sections = Array::makei(10, _ => Buffer())
  zkey_test_uint(sections[0], 1UL, 4)
  let header = sections[1]
  zkey_test_uint(header, 48UL, 4)
  bls_test_limbs(header, @moon-zk.bls_fp_modulus)
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.bls_fr_modulus)
  for value in [2UL, 0UL, 2UL] {
    zkey_test_uint(header, value, 4)
  }
  bls_zkey_test_g1(header, alpha)
  bls_zkey_test_g1(header, beta)
  bls_zkey_test_g2(header, beta)
  bls_zkey_test_g2(header, gamma)
  bls_zkey_test_g1(header, delta)
  bls_zkey_test_g2(header, delta)

  bls_zkey_test_g1(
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
  bls_zkey_test_g1(sections[4], l1)
  bls_zkey_test_g1(sections[4], l0)
  bls_zkey_test_g1(sections[5], @moon-zk.BlsFr::zero())
  bls_zkey_test_g1(sections[5], l0)
  bls_zkey_test_g2(sections[6], @moon-zk.BlsFr::zero())
  bls_zkey_test_g2(sections[6], l0)
  bls_zkey_test_g1(sections[7], (alpha + beta) * l0 * delta_inv)

  let shift = @moon-zk.BlsFr::from_decimal(
    "3465144826073652318776269530687742778270252468765361963008",
  )
  // Z(tau) / Z(shift) times the Lagrange basis on {shift, -shift}.
  let scale = (tau.square() - one) *
    (shift.square() - one).inv().unwrap() *
    delta_inv
  let t = tau * shift.inv().unwrap()
  bls_zkey_test_g1(sections[8], scale * (one + t) * two_inv)
  bls_zkey_test_g1(sections[8], scale * (one - t) * two_inv)

  // Exercise both point and beacon TLV decoding. The transcript is synthetic.
  let mpc = sections[9]
  mpc.write_bytesview(Bytes::make(64, b'\x11')[:])
  zkey_test_uint(mpc, 1UL, 4)
  for _ in 0..<3 {
    bls_zkey_test_g1(mpc, one)
  }
  bls_zkey_test_g2(mpc, one)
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
test "BLS zkey round trip and direct proof in the standard H basis" {
  let (bytes, _) = bls_zkey_test_fixture()
  let key = @moon-zk.bls_zkey_from_bytes(bytes[:])
  assert_eq(@moon-zk.bls_zkey_to_bytes(key), bytes[:])
  let info = @moon-zk.bls_zkey_info(key)
  assert_eq(info.protocol, "groth16")
  assert_eq(info.curve, "bls12381")
  assert_eq(info.num_variables, 2)
  assert_eq(info.num_public, 0)
  assert_eq(info.domain_size, 2)
  assert_eq(info.num_contributions, 1)

  let vk = @moon-zk.bls_zkey_verification_key(key)
  let witness = [@moon-zk.BlsFr::one(), @moon-zk.BlsFr::from_u64(2UL)]
  let restored = @moon-zk.bls_decode_iden3_wtns(
    @moon-zk.bls_encode_iden3_wtns(witness)[:],
  )
  let proof = @moon-zk.bls_groth16_prove_zkey(
    key,
    restored,
    Bytes::make(64, b'\x01')[:],
  )
  let repeat = @moon-zk.bls_groth16_prove_zkey(
    key,
    restored,
    Bytes::make(64, b'\x02')[:],
  )
  assert_true(proof != repeat)
  assert_true(@moon-zk.bls_groth16_verify(vk, [], proof))
  assert_true(@moon-zk.bls_groth16_verify(vk, [], repeat))
  let wrong = [@moon-zk.BlsFr::one(), @moon-zk.BlsFr::from_u64(3UL)]
  let bad = @moon-zk.bls_groth16_prove_zkey(
    key,
    wrong,
    Bytes::make(64, b'\x03')[:],
  )
  assert_false(@moon-zk.bls_groth16_verify(vk, [], bad))

  let _ = vk.ic.pop()
  assert_eq(@moon-zk.bls_zkey_verification_key(key).ic.length(), 1)
}

///|
test "BLS zkey rejects invalid header, section sizes and coefficient indices" {
  let (data, at) = bls_zkey_test_fixture()
  for
    bad in [
      data[:11],
      data[:data.length() - 1],
      zkey_test_replace(data, 0, b"wtns")[:],
      zkey_test_replace(data, 4, b"\x02")[:],
      zkey_test_replace(data, 8, b"\x09")[:],
      zkey_test_replace(data, at[1], b"\x02")[:],
      zkey_test_replace(data, at[2] + 4, b"\x00")[:],
      zkey_test_replace(data, at[2] + 56, b"\x00")[:],
      zkey_test_replace(data, at[2] + 96, b"\x03")[:],
      zkey_test_replace(data, at[3] - 12, b"\x04")[:],
      zkey_test_replace(data, at[4], b"\x04")[:],
      zkey_test_replace(data, at[4] + 4, b"\x02")[:],
      zkey_test_replace(data, at[4] + 8, b"\x02")[:],
      zkey_test_replace(data, at[4] + 12, b"\xff\xff\xff\xff")[:],
      zkey_test_replace(data, at[10] + 64, b"\xff")[:],
      zkey_test_replace(data, at[10] + 68 + 548, b"\xff")[:],
      zkey_test_replace(data, at[10] + 68 + 552 + 3, b"\x01")[:],
    ] {
    assert_true(
      (Ok(@moon-zk.bls_zkey_from_bytes(bad)) catch { error => Err(error) })
      is Err(@moon-zk.ZkError::InvalidZkey(_)),
    )
  }
}

///|
test "BLS zkey rejects BN254, noncanonical Fp/Fr, off-curve and torsion in tables and contributions" {
  let (data, at) = bls_zkey_test_fixture()
  let (bn, _) = zkey_test_fixture()
  assert_true(
    (Ok(@moon-zk.bls_zkey_from_bytes(bn[:])) catch { e => Err(e) }) is Err(_),
  )
  assert_true(
    (Ok(@moon-zk.zkey_from_bytes(data[:])) catch { e => Err(e) }) is Err(_),
  )
  let fp = Buffer()
  bls_test_limbs(fp, @moon-zk.bls_fp_modulus)
  let fr = Buffer()
  zkey_test_word(fr, @moon-zk.bls_fr_modulus)
  for (offset, bytes) in [(at[3], fp.to_bytes()), (at[4] + 16, fr.to_bytes())] {
    let bad = zkey_test_replace(data, offset, bytes)
    assert_true(
      (Ok(@moon-zk.bls_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
    )
  }
  let off = zkey_test_replace(data, at[5] + 48, Bytes::make(48, b'\x00'))
  assert_true(
    (Ok(@moon-zk.bls_zkey_from_bytes(off[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidCurvePoint(_)),
  )
  let g1 = Buffer()
  bls_zkey_test_fp(g1, @moon-zk.BlsFp::zero())
  bls_zkey_test_fp(g1, @moon-zk.BlsFp::from_int(2))
  let g2 = Buffer()
  let four = @moon-zk.BlsFp::from_int(4)
  for i in 0..<16 {
    let x = @moon-zk.BlsFp2::new(
      @moon-zk.BlsFp::from_int(i),
      @moon-zk.BlsFp::from_int(i + 1),
    )
    if x.square().mul(x).add(@moon-zk.BlsFp2::new(four, four)).sqrt() is Some(y) {
      for coord in [x.c0, x.c1, y.c0, y.c1] {
        bls_zkey_test_fp(g2, coord)
      }
      break
    }
  }
  assert_eq(g2.to_bytes().length(), 192)
  for
    (patch, offsets) in [
      (g1, [at[2] + 100, at[3], at[5], at[9], at[10] + 68]),
      (g2, [at[2] + 292, at[7], at[10] + 68 + 288]),
    ] {
    for offset in offsets {
      let bad = zkey_test_replace(data, offset, patch.to_bytes())
      assert_true(
        (Ok(@moon-zk.bls_zkey_from_bytes(bad[:])) catch { e => Err(e) })
        is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
      )
    }
  }
}
