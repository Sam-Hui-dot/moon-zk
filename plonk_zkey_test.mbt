///|
// Independent size-eight key for (2x + 3y)x = 371, x=7, y=13.
// Use a direct inverse DFT and evaluate commitments at known test tau=5.
// Section order deliberately differs from both numeric order and snarkjs.
fn[T : Add + Mul + Neg] plonk_fixture(
  public : Bool,
  field : (Int32) -> T,
  tau : T,
  root32 : T,
  inv8 : T,
  header : Buffer,
  scalar : (Buffer, T) -> Unit,
  g1 : (Buffer, T) -> Unit,
  g2 : (Buffer, T) -> Unit,
) -> (Bytes, Array[Int32]) {
  let zero = field(0)
  let one = field(1)
  let x = if public { 2 } else { 1 }
  let wires = if public { [[1, 0, 0]] } else { [] }
  wires.push([x, x + 1, x + 2])
  wires.push([x + 2, x, if public { 1 } else { 0 }])
  let gates = wires.length()
  let sections = Array::makei(15, _ => Buffer())
  sections[2] = header
  fn word(out : Buffer, v : Int32) -> Unit {
    zkey_test_uint(out, v.to_uint64(), 4)
  }
  word(sections[1], 2)
  for v in [x + 3, x - 1, 8, 1, gates] {
    word(header, v)
  }
  scalar(header, field(2))
  scalar(header, field(3))
  word(sections[3], x)
  word(sections[3], x + 1)
  scalar(sections[3], field(2))
  scalar(sections[3], field(3))
  for row in wires {
    for col, w in row {
      word(sections[4 + col], w)
    }
  }
  let roots = [one]
  for i in 1..<32 {
    roots.push(roots[i - 1] * root32)
  }
  let cols = Array::makei(9, _ => Array::make(8, zero))
  if public {
    cols[1][0] = one
  }
  cols[1][x - 1] = -field(2)
  cols[2][x - 1] = -field(3)
  cols[3][x - 1] = one
  cols[0][x] = one
  if public {
    cols[3][x] = -one
  } else {
    cols[4][x] = -field(371)
  }
  cols[8][0] = one
  let cycles = Array::makei(x + 3, _ => [])
  for i in 0..<8 {
    for j in 0..<3 {
      let w = if i < gates { wires[i][j] } else { 0 }
      cycles[w].push((i, j))
    }
  }
  for cycle in cycles {
    for k, (i, j) in cycle {
      let (row, col) = cycle[(k + cycle.length() - 1) % cycle.length()]
      cols[5 + j][i] = roots[4 * row] * field(col + 1)
    }
  }
  for index, col in cols {
    let out = sections[if index < 5 {
        index + 7
      } else if index < 8 {
        12
      } else {
        13
      }]
    let poly = []
    for i in 0..<8 {
      let mut coeff = zero
      for j, y in col {
        coeff += y * roots[(32 - 4 * i * j % 32) % 32]
      }
      poly.push(coeff * inv8)
      scalar(out, coeff * inv8)
    }
    fn eval_at(z : T) -> T {
      let mut result = zero
      for k in 0..<8 {
        result = result * z + poly[7 - k]
      }
      result
    }
    for z in roots {
      scalar(out, eval_at(z))
    }
    if index < 8 {
      g1(header, eval_at(tau))
    }
  }
  g2(header, tau)
  let mut power = one
  for _ in 0..<14 {
    g1(sections[14], power)
    power *= tau
  }
  let out = Buffer()
  out.write_bytesview(b"zkey"[:])
  word(out, 1)
  word(out, 14)
  let at = Array::make(15, 0)
  let mut offset = 12
  for id in [14, 2, 1, 3, 5, 4, 6, 7, 8, 9, 10, 11, 12, 13] {
    let bytes = sections[id].to_bytes()
    word(out, id)
    zkey_test_uint(out, bytes.length().to_uint64(), 8)
    at[id] = offset + 12
    offset += 12 + bytes.length()
    out.write_bytesview(bytes[:])
  }
  (out.to_bytes(), at)
}

///|
fn test_plonk_zkey(
  public : Bool,
  tau~ : @moon-zk.Fr = @moon-zk.Fr::from_int(5),
) -> (Bytes, Array[Int32]) raise @moon-zk.ZkError {
  let header = Buffer()
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.fp_modulus)
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.fr_modulus)
  let radix = @moon-zk.Fr::from_int(2).pow(@moon-zk.U256::from_u64(256UL))
  let root = @moon-zk.Fr::root_of_unity(5)
  plonk_fixture(
    public,
    @moon-zk.Fr::from_int,
    tau,
    root,
    @moon-zk.Fr::from_int(8).inv().unwrap(),
    header,
    (out, n) => zkey_test_word(out, (n * radix).to_u256()),
    zkey_test_g1,
    zkey_test_g2,
  )
}

///|
test "BN254 rejects tau = 1 and -1 in SRS, PLONK VK and complete zkey" {
  let g = @moon-zk.G1Affine::generator()
  for tau in [@moon-zk.Fr::one(), -@moon-zk.Fr::one()] {
    let tau_g2 = @moon-zk.G2Affine::generator().scalar_mul(tau).to_affine()
    let powers = [g, g.scalar_mul(tau).to_affine(), g]
    assert_true(
      (Ok(@moon-zk.KzgSrs::from_points(powers, tau_g2)) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidInput(_)),
    )
    // Recompute every commitment and power, so recurrence checks alone would pass.
    let (bad, _) = test_plonk_zkey(true, tau~)
    assert_true(
      (Ok(@moon-zk.plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidProof("invalid PLONK verification key")),
    )
  }
}

///|
test "bn128 PLONK binary import, additions, public and private proving" {
  let entropy = Bytes::makei(512, i => (1 + i / 32).to_byte())
  for public in [false, true] {
    let (data, _) = test_plonk_zkey(public)
    let key = @moon-zk.plonk_zkey_from_bytes(data[:])
    assert_eq(@moon-zk.plonk_zkey_to_bytes(key), data[:])
    let info = @moon-zk.plonk_zkey_info(key)
    assert_eq(info.curve, "bn128")
    assert_eq(info.num_additions, 1)
    assert_eq(info.num_public, if public { 1 } else { 0 })
    let vk = @moon-zk.plonk_zkey_verification_key(key)
    let w = (if public { [1, 371, 7, 13] } else { [1, 7, 13] }).map(
      @moon-zk.Fr::from_int,
    )
    let witness = @moon-zk.decode_iden3_wtns(@moon-zk.encode_iden3_wtns(w)[:])
    let proof = @moon-zk.plonk_prove_zkey(key, witness, entropy[:])
    let inputs = w[1:1 + info.num_public].to_owned()
    assert_true(@moon-zk.plonk_verify(vk, inputs, proof))
    assert_false(@moon-zk.plonk_verify(vk, [@moon-zk.Fr::one()], proof))
    assert_false(@moon-zk.plonk_verify(vk, inputs, { ..proof, wxi: proof.a, }))
    assert_true(
      (Some(@moon-zk.plonk_prove_zkey(key, w, entropy[:10])) catch {
        _ => None
      })
      is None,
    )
    let bad = w.copy()
    bad[bad.length() - 1] += @moon-zk.Fr::one()
    for wrong in [bad, w[1:].to_owned(), [@moon-zk.Fr::zero(), ..w[1:]]] {
      assert_true(
        (Some(@moon-zk.plonk_prove_zkey(key, wrong, entropy[:])) catch {
          _ => None
        })
        is None,
      )
    }
  }
}

///|
test "bn128 PLONK rejects malformed dimensions, sections, coordinates and scalar tables" {
  let (data, at) = test_plonk_zkey(true)
  let (groth, _) = zkey_test_fixture()
  let (other, _) = bls_test_plonk_zkey(true)
  let base = at[2] + 72
  let fixed = base + 84
  let tau = fixed + 512
  let invalid_fp = Buffer()
  zkey_test_word(invalid_fp, @moon-zk.fp_modulus)
  let invalid_fr = Buffer()
  zkey_test_word(invalid_fr, @moon-zk.fr_modulus)
  fn rejects(bytes : BytesView) -> Bool {
    (Some(@moon-zk.plonk_zkey_from_bytes(bytes)) catch { _ => None }) is None
  }
  for bad in [groth[:], other[:], data[:11], data[:data.length() - 1]] {
    assert_true(rejects(bad))
  }
  // Substitute a different valid subgroup point at each slot. The VK,
  // powers and all P4 tables still decode, so only the folded check fails.
  for i in 0..<8 {
    let off = fixed + 64 * i
    let g = at[14]
    let start = if data[off:off + 64] == data[g:g + 64] { g + 64 } else { g }
    let changed = zkey_test_replace(
      data,
      off,
      data[start:start + 64].to_owned(),
    )
    assert_true(
      (Ok(@moon-zk.plonk_zkey_from_bytes(changed[:])) catch { e => Err(e) })
      is Err(
        @moon-zk.ZkError::InvalidZkey("inconsistent PLONK fixed commitments"),
      ),
    )
  }
  let ff = b"\xff\xff\xff\xff"
  for
    (off, patch) in [
      (0, b"r1cs"),
      (4, b"\x02"),
      (8, b"\x0d"),
      (at[1], b"\x01"),
      (at[2], b"\x00"),
      (at[2] + 4, b"\x00"),
      (at[2] + 40, b"\x00"),
      (base, ff),
      (base + 4, ff),
      (base + 8, b"\x09"),
      (base + 8, ff),
      (base + 12, ff),
      (base + 16, ff),
      (at[4] - 12, b"\x05"),
      (at[12] - 8, ff),
      (at[3], b"\x04"),
      (at[3] + 4, ff),
      (at[4], ff),
      (at[5] + 4, b"\x02"),
      (at[6] + 4, b"\x00"),
      (base + 20, invalid_fr.to_bytes()),
      (base + 52, invalid_fr.to_bytes()),
      (at[3] + 8, invalid_fr.to_bytes()),
      (at[3] + 40, Bytes::make(32, b'\x00')),
      (fixed, invalid_fp.to_bytes()),
      (tau, invalid_fp.to_bytes()),
      (at[14] + 32, Bytes::make(32, b'\x00')),
      (fixed + 32, Bytes::make(32, b'\x00')),
      (tau + 64, Bytes::make(64, b'\x00')),
      (at[14] + 832, Bytes::make(64, b'\x00')),
      (tau, Bytes::make(128, b'\x00')),
      (at[14] + 832, data[at[14]:at[14] + 64].to_owned()),
      (fixed, data[fixed + 64:fixed + 128].to_owned()),
      (at[13], data[at[7]:at[7] + 1280].to_owned()),
    ] {
    assert_true(rejects(zkey_test_replace(data, off, patch)[:]))
  }
  for id in 7..<14 {
    for off in [at[id], at[id] + 32 * 8, at[id] + 32 * 39] {
      assert_true(
        rejects(zkey_test_replace(data, off, invalid_fr.to_bytes())[:]),
      )
    }
  }
  let twist = Buffer()
  for
    s in [
      "1", "0", "18278151005453108793778860132295291098363647455926340152056652516292830556603",
      "5912654199736721486680175016176231956195085055698687135131307249486702594212",
    ] {
    zkey_test_fp(twist, @moon-zk.Fp::from_decimal(s))
  }
  let bad = zkey_test_replace(data, tau, twist.to_bytes())
  assert_true(
    (Ok(@moon-zk.plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
  )
}

///|
fn bls_test_plonk_zkey(public : Bool) -> (Bytes, Array[Int32]) {
  let header = Buffer()
  zkey_test_uint(header, 48UL, 4)
  bls_test_limbs(header, @moon-zk.bls_fp_modulus)
  zkey_test_uint(header, 32UL, 4)
  zkey_test_word(header, @moon-zk.bls_fr_modulus)
  let radix = @moon-zk.BlsFr::from_int(2).pow(@moon-zk.U256::from_u64(256UL))
  let root = @moon-zk.BlsFr::from_int(5).pow(
    @moon-zk.bls_fr_modulus.shr1().shr1().shr1().shr1().shr1(),
  )
  plonk_fixture(
    public,
    @moon-zk.BlsFr::from_int,
    @moon-zk.BlsFr::from_int(5),
    root,
    @moon-zk.BlsFr::from_int(8).inv().unwrap(),
    header,
    (out, n) => zkey_test_word(out, (n * radix).to_u256()),
    bls_zkey_test_g1,
    bls_zkey_test_g2,
  )
}

///|
test "bls12381 PLONK binary import, additions, public and private proving" {
  let entropy = Bytes::makei(512, i => (1 + i / 32).to_byte())
  for public in [false, true] {
    let (data, _) = bls_test_plonk_zkey(public)
    let key = @moon-zk.bls_plonk_zkey_from_bytes(data[:])
    assert_eq(@moon-zk.bls_plonk_zkey_to_bytes(key), data[:])
    let info = @moon-zk.bls_plonk_zkey_info(key)
    assert_eq(info.curve, "bls12381")
    assert_eq(info.num_additions, 1)
    assert_eq(info.num_public, if public { 1 } else { 0 })
    let vk = @moon-zk.bls_plonk_zkey_verification_key(key)
    let w = (if public { [1, 371, 7, 13] } else { [1, 7, 13] }).map(
      @moon-zk.BlsFr::from_int,
    )
    let witness = @moon-zk.bls_decode_iden3_wtns(
      @moon-zk.bls_encode_iden3_wtns(w)[:],
    )
    let proof = @moon-zk.bls_plonk_prove_zkey(key, witness, entropy[:])
    let inputs = w[1:1 + info.num_public].to_owned()
    assert_true(@moon-zk.bls_plonk_verify(vk, inputs, proof))
    assert_false(@moon-zk.bls_plonk_verify(vk, [@moon-zk.BlsFr::one()], proof))
    assert_false(
      @moon-zk.bls_plonk_verify(vk, inputs, { ..proof, wxi: proof.a, }),
    )
    assert_true(
      (Some(@moon-zk.bls_plonk_prove_zkey(key, w, entropy[:10])) catch {
        _ => None
      })
      is None,
    )
    let bad = w.copy()
    bad[bad.length() - 1] += @moon-zk.BlsFr::one()
    for wrong in [bad, w[1:].to_owned(), [@moon-zk.BlsFr::zero(), ..w[1:]]] {
      assert_true(
        (Some(@moon-zk.bls_plonk_prove_zkey(key, wrong, entropy[:])) catch {
          _ => None
        })
        is None,
      )
    }
  }
}

///|
test "bls12381 PLONK rejects malformed dimensions, sections, coordinates and scalar tables" {
  let (data, at) = bls_test_plonk_zkey(true)
  let (groth, _) = bls_zkey_test_fixture()
  let (other, _) = test_plonk_zkey(true)
  let base = at[2] + 88
  let fixed = base + 84
  let tau = fixed + 768
  let invalid_fp = Buffer()
  bls_test_limbs(invalid_fp, @moon-zk.bls_fp_modulus)
  let invalid_fr = Buffer()
  zkey_test_word(invalid_fr, @moon-zk.bls_fr_modulus)
  fn rejects(bytes : BytesView) -> Bool {
    (Some(@moon-zk.bls_plonk_zkey_from_bytes(bytes)) catch { _ => None })
    is None
  }
  for bad in [groth[:], other[:], data[:11], data[:data.length() - 1]] {
    assert_true(rejects(bad))
  }
  // Substitute a different valid subgroup point at each slot. The VK,
  // powers and all P4 tables still decode, so only the folded check fails.
  for i in 0..<8 {
    let off = fixed + 96 * i
    let g = at[14]
    let start = if data[off:off + 96] == data[g:g + 96] { g + 96 } else { g }
    let changed = zkey_test_replace(
      data,
      off,
      data[start:start + 96].to_owned(),
    )
    assert_true(
      (Ok(@moon-zk.bls_plonk_zkey_from_bytes(changed[:])) catch { e => Err(e) })
      is Err(
        @moon-zk.ZkError::InvalidZkey("inconsistent PLONK fixed commitments"),
      ),
    )
  }
  let ff = b"\xff\xff\xff\xff"
  for
    (off, patch) in [
      (0, b"r1cs"),
      (4, b"\x02"),
      (8, b"\x0d"),
      (at[1], b"\x01"),
      (at[2], b"\x00"),
      (at[2] + 4, b"\x00"),
      (at[2] + 56, b"\x00"),
      (base, ff),
      (base + 4, ff),
      (base + 8, b"\x09"),
      (base + 8, ff),
      (base + 12, ff),
      (base + 16, ff),
      (at[4] - 12, b"\x05"),
      (at[12] - 8, ff),
      (at[3], b"\x04"),
      (at[3] + 4, ff),
      (at[4], ff),
      (at[5] + 4, b"\x02"),
      (at[6] + 4, b"\x00"),
      (base + 20, invalid_fr.to_bytes()),
      (base + 52, invalid_fr.to_bytes()),
      (at[3] + 8, invalid_fr.to_bytes()),
      (at[3] + 40, Bytes::make(32, b'\x00')),
      (fixed, invalid_fp.to_bytes()),
      (tau, invalid_fp.to_bytes()),
      (at[14] + 48, Bytes::make(48, b'\x00')),
      (fixed + 48, Bytes::make(48, b'\x00')),
      (tau + 96, Bytes::make(96, b'\x00')),
      (at[14] + 1248, Bytes::make(96, b'\x00')),
      (tau, Bytes::make(192, b'\x00')),
      (at[14] + 1248, data[at[14]:at[14] + 96].to_owned()),
      (fixed, data[fixed + 96:fixed + 192].to_owned()),
      (at[13], data[at[7]:at[7] + 1280].to_owned()),
    ] {
    assert_true(rejects(zkey_test_replace(data, off, patch)[:]))
  }
  for id in 7..<14 {
    for off in [at[id], at[id] + 32 * 8, at[id] + 32 * 39] {
      assert_true(
        rejects(zkey_test_replace(data, off, invalid_fr.to_bytes())[:]),
      )
    }
  }
  let twist = Buffer()
  let four = @moon-zk.BlsFp::from_int(4)
  for i in 0..<16 {
    let x = @moon-zk.BlsFp2::new(
      @moon-zk.BlsFp::from_int(i),
      @moon-zk.BlsFp::from_int(i + 1),
    )
    if x.square().mul(x).add(@moon-zk.BlsFp2::new(four, four)).sqrt() is Some(y) {
      for c in [x.c0, x.c1, y.c0, y.c1] {
        bls_zkey_test_fp(twist, c)
      }
      break
    }
  }
  let torsion = Buffer()
  bls_zkey_test_fp(torsion, @moon-zk.BlsFp::zero())
  bls_zkey_test_fp(torsion, @moon-zk.BlsFp::from_int(2))
  for off in [fixed, fixed + 7 * 96, at[14] + 13 * 96] {
    let bad = zkey_test_replace(data, off, torsion.to_bytes())
    assert_true(
      (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
    )
  }
  let bad = zkey_test_replace(data, tau, twist.to_bytes())
  assert_true(
    (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
  )
}
