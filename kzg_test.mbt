///|
test "KZG serialization, opening, and commitment binding" {
  let entropy = Bytes::from_array(FixedArray::make(2048, b'\x11'))
  let tau = @moon-zk.Fr::from_be_bytes(entropy[:32])
  let original = @moon-zk.kzg_local_setup(9, entropy[:])
  let bytes = @moon-zk.kzg_srs_to_bytes(original)
  let srs = @moon-zk.kzg_srs_from_bytes(bytes[:])
  assert_eq(@moon-zk.kzg_srs_to_bytes(srs), bytes)
  assert_true(@moon-zk.kzg_validate_srs(srs))
  let mixed_powers = [
    @moon-zk.G1Affine::generator(),
    @moon-zk.G1Affine::generator().scalar_mul(tau).to_affine(),
    @moon-zk.G1Affine::generator()
    .scalar_mul(tau + @moon-zk.Fr::one())
    .to_affine(),
  ]
  let invalid = @moon-zk.KzgSrs::from_points(mixed_powers, srs.verifier_point())
  assert_false(@moon-zk.kzg_validate_srs(invalid))
  let poly = [
    @moon-zk.Fr::from_int(2),
    @moon-zk.Fr::from_int(3),
    @moon-zk.Fr::from_int(5),
  ]
  let other = [
    @moon-zk.Fr::from_int(2),
    @moon-zk.Fr::from_int(3),
    @moon-zk.Fr::from_int(6),
  ]
  let x = @moon-zk.Fr::from_int(7)
  let c = @moon-zk.kzg_commit(srs, poly)
  let o = @moon-zk.kzg_open(srs, poly, x)
  assert_eq(
    c,
    @moon-zk.G1Affine::generator()
    .scalar_mul(@moon-zk.polynomial_evaluate(poly, tau))
    .to_affine(),
  )
  assert_eq(o.value, @moon-zk.Fr::from_int(268))
  assert_true(@moon-zk.kzg_verify(srs.verifier_point(), c, x, o))
  assert_false(
    @moon-zk.kzg_verify(
      srs.verifier_point(),
      @moon-zk.kzg_commit(srs, other),
      x,
      o,
    ),
  )
  assert_false(
    @moon-zk.kzg_verify(srs.verifier_point(), c, x, {
      ..o,
      value: o.value + @moon-zk.Fr::one(),
    }),
  )
  assert_false(
    @moon-zk.kzg_verify(srs.verifier_point(), c, x, {
      ..o,
      proof: o.proof.neg(),
    }),
  )
  assert_false(
    @moon-zk.kzg_verify(srs.verifier_point(), c, x + @moon-zk.Fr::one(), o),
  )
  assert_true(
    @moon-zk.kzg_verify(
      srs.verifier_point(),
      @moon-zk.G1Affine::identity(),
      x,
      @moon-zk.kzg_open(srs, [], x),
    ),
  )
  assert_true(
    (Some(@moon-zk.kzg_srs_from_bytes(bytes[:bytes.length() - 1])) catch {
      _ => None
    })
    is None,
  )
}

///|
test "KZG degree 2048 and distinct-point batch" {
  let entropy = Bytes::from_array(FixedArray::make(2048, b'\x24'))
  let srs = @moon-zk.kzg_local_setup(2048, entropy[:])
  let polys = [
    Array::makei(2049, i => @moon-zk.Fr::from_int(i * i + 1)),
    [@moon-zk.Fr::one()],
  ]
  let points = [@moon-zk.Fr::from_int(70), @moon-zk.Fr::from_int(80)]
  let commits = []
  for poly in polys {
    commits.push(@moon-zk.kzg_commit(srs, poly))
  }
  let opens = @moon-zk.kzg_open_batch(srs, polys, points)
  assert_eq(opens[0].value, @moon-zk.polynomial_evaluate(polys[0], points[0]))
  assert_true(
    @moon-zk.kzg_verify_batch(srs.verifier_point(), commits, points, opens),
  )
  opens[1] = { ..opens[1], value: @moon-zk.Fr::zero(), }
  assert_false(
    @moon-zk.kzg_verify_batch(srs.verifier_point(), commits, points, opens),
  )
  assert_true(
    (Some(
      @moon-zk.kzg_open(srs, Array::make(2050, @moon-zk.Fr::one()), points[0]),
    ) catch {
      _ => None
    })
    is None,
  )
}
