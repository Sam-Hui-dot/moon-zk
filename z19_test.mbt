///|
test "BLS zkey checks each point even when opposite order-three components cancel" {
  let t = @moon-zk.BlsG1::from_xy(
    @moon-zk.BlsFp::zero(),
    @moon-zk.BlsFp::from_int(2),
  )
  let p = @moon-zk.BlsG1Projective::generator()
  let q = p.double()
  let left = p.add_mixed(t)
  let right = q.add_mixed(t.neg())
  assert_true(t.to_projective().double().add_mixed(t).is_identity())
  assert_true(left.add(right).same_point(p.add(q)))
  fn encode(a : @moon-zk.BlsG1) -> Bytes {
    let out = Buffer()
    bls_zkey_test_fp(out, a.x)
    bls_zkey_test_fp(out, a.y)
    out.to_bytes()
  }
  let l = encode(left.to_affine())
  let r = encode(right.to_affine())
  let single = encode(t)
  let (data, at) = bls_zkey_test_fixture()
  for id in [5, 6, 9] {
    for i in 0..<2 {
      let bad = zkey_test_replace(data, at[id] + i * 96, single)
      assert_true(
        (Ok(@moon-zk.bls_zkey_from_bytes(bad[:])) catch { e => Err(e) })
        is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
      )
    }
    let bad = zkey_test_replace(
      zkey_test_replace(data, at[id], l),
      at[id] + 96,
      r,
    )
    assert_true(
      (Ok(@moon-zk.bls_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
    )
  }
  let (data, at) = bls_test_plonk_zkey(true)
  let modulus = Buffer()
  bls_test_limbs(modulus, @moon-zk.bls_fp_modulus)
  let off = encode(p.to_affine())[:48].to_owned() + Bytes::make(48, b'\x00')
  for i in 0..<14 {
    let offset = at[14] + 96 * i
    let bad = zkey_test_replace(data, offset, single)
    guard (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidSubgroup(msg)) else {
      fail("accepted torsion at \{i}")
    }
    assert_true(msg.contains("section 14 point \{i} "))
    let bad = zkey_test_replace(data, offset, modulus.to_bytes())
    assert_true(
      (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidFieldElement(_)),
    )
    let bad = zkey_test_replace(data, offset, off)
    assert_true(
      (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
      is Err(@moon-zk.ZkError::InvalidCurvePoint(_)),
    )
  }
  let bad = zkey_test_replace(
    zkey_test_replace(data, at[14], l),
    at[14] + 13 * 96,
    r,
  )
  assert_true(
    (Ok(@moon-zk.bls_plonk_zkey_from_bytes(bad[:])) catch { e => Err(e) })
    is Err(@moon-zk.ZkError::InvalidSubgroup(_)),
  )
}
