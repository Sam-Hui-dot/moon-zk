///|
test "public BLS subgroup predicates reject off-curve affine points" {
  let p : BlsG1 = { x: BlsFp::one(), y: BlsFp::one(), infinity: false, }
  let q : BlsG2 = { x: BlsFp2::one(), y: BlsFp2::one(), infinity: false, }
  assert_false(p.is_on_curve())
  assert_false(q.is_on_curve())
  assert_false(p.is_in_subgroup())
  assert_false(q.is_in_subgroup())
}

///|
test "zkey G2 tables reject opposite torsion components separately and together" {
  let outside : G2Affine = {
    x: Fq2::one(),
    y: Fq2::new(
      Fp::from_decimal(
        "18278151005453108793778860132295291098363647455926340152056652516292830556603",
      ),
      Fp::from_decimal(
        "5912654199736721486680175016176231956195085055698687135131307249486702594212",
      ),
    ),
    infinity: false,
  }
  let t = outside.to_projective().scalar_mul_u256(fr_modulus)
  let p = G2Projective::generator()
  let q = p.double()
  let a = p.add(t).to_affine()
  let b = q.sub(t).to_affine()
  assert_true(a.is_on_curve() && b.is_on_curve())
  assert_eq(a.to_projective().add_mixed(b).to_affine(), p.add(q).to_affine())
  fn bn(point : G2Affine) -> Bytes {
    let buf = Buffer()
    for c in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
      write_u256_le(buf, c.v)
    }
    buf.to_bytes()
  }
  check_g2_table(bn(p.to_affine()), bn(a), bn(b), zkey_g2)
  let mut torsion = BlsG2Projective::identity()
  for i in 0..<16 {
    let x = BlsFp2::new(BlsFp::from_int(i), BlsFp::from_int(i + 1))
    if x.square().mul(x).add(bls_g2_b).sqrt() is Some(y) {
      torsion = BlsG2::from_xy(x, y)
        .to_projective()
        .scalar_mul_u256(bls_fr_modulus)
      if !torsion.is_identity() {
        break
      }
    }
  }
  let p = BlsG2Projective::generator()
  let q = p.double()
  let a = p.add(torsion).to_affine()
  let b = q.sub(torsion).to_affine()
  assert_true(a.is_on_curve() && b.is_on_curve())
  assert_true(a.to_projective().add_mixed(b).same_point(p.add(q)))
  fn bls(point : BlsG2) -> Bytes {
    let buf = Buffer()
    for c in [point.x.c0, point.x.c1, point.y.c0, point.y.c1] {
      write_bls_limbs_le(buf, c.v)
    }
    buf.to_bytes()
  }
  check_g2_table(bls(p.to_affine()), bls(a), bls(b), bls_zkey_g2)
}

///|
fn[T] check_g2_table(
  good : Bytes,
  a : Bytes,
  b : Bytes,
  decode : (BytesView, Int32) -> T raise ZkError,
) -> Unit raise {
  for
    (table, i) in [
      (a + good + good, 0),
      (good + b + good, 1),
      (good + good + b, 2),
      (a + good + b, 0),
    ] {
    let sections = Map([(7U, table[:])])
    guard (Ok(zkey_points(sections, 7U, 3, good.length(), decode)) catch {
        e => Err(e)
      })
      is Err(InvalidSubgroup(msg)) else {
      fail("missed G2 injection at \{i}")
    }
    assert_true(msg.contains("section 7 point \{i} "))
  }
}
