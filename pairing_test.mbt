///|
fn hex_to_bytes(hex : String) -> Bytes {
  let clean = if hex.has_prefix("0x") { hex[2:].to_owned() } else { hex }
  let n = clean.length() / 2
  let arr : FixedArray[Byte] = FixedArray::make(n, b'\x00')
  fn nib(c : Int32) -> Int32 {
    if c >= 48 && c <= 57 {
      c - 48
    } else if c >= 97 && c <= 102 {
      c - 87
    } else {
      c - 55
    }
  }
  for i = 0; i < n; i = i + 1 {
    let hi = nib(clean[i * 2].to_int())
    let lo = nib(clean[i * 2 + 1].to_int())
    arr[i] = ((hi << 4) | lo).to_byte()
  }
  Bytes::from_array(arr)
}

///|
test "g1 and g2 group laws, subgroup check, and pippenger msm" {
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  assert_true(g1.is_on_curve())
  assert_true(g2.is_on_curve())
  assert_true(g2.is_in_subgroup())

  // [r]G1 == O and [r]G2 == O
  assert_true(
    g1.to_projective().scalar_mul_u256(@moon-zk.fr_modulus).is_identity(),
  )
  assert_true(
    g2.to_projective().scalar_mul_u256(@moon-zk.fr_modulus).is_identity(),
  )

  // Pippenger MSM vs naive sum on 12 bases
  let bases1 : Array[@moon-zk.G1Affine] = []
  let bases2 : Array[@moon-zk.G2Affine] = []
  let scalars : Array[@moon-zk.Fr] = []
  let mut naive1 = @moon-zk.G1Projective::identity()
  let mut naive2 = @moon-zk.G2Projective::identity()
  for i = 1; i <= 12; i = i + 1 {
    let b1 = g1
      .scalar_mul(@moon-zk.Fr::from_u64((i * 7 + 3).to_uint64()))
      .to_affine()
    let b2 = g2
      .scalar_mul(@moon-zk.Fr::from_u64((i * 5 + 1).to_uint64()))
      .to_affine()
    let s = @moon-zk.Fr::from_u64((i * 1000003 + 42).to_uint64())
    bases1.push(b1)
    bases2.push(b2)
    scalars.push(s)
    naive1 = naive1.add(b1.scalar_mul(s))
    naive2 = naive2.add(b2.scalar_mul(s))
  }
  assert_eq(@moon-zk.g1_msm(bases1, scalars).to_affine(), naive1.to_affine())
  assert_eq(@moon-zk.g2_msm(bases2, scalars).to_affine(), naive2.to_affine())
}

///|
test "optimal ate pairing bilinearity, non-degeneracy, and order r" {
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  let e_gg = @moon-zk.pairing(g1, g2)
  assert_true(!e_gg.is_one())

  // Bilinearity: e([a]G1, [b]G2) == e([b]G1, [a]G2) == e(G1, G2)^(a*b)
  let a = @moon-zk.Fr::from_u64(13UL)
  let b = @moon-zk.Fr::from_u64(29UL)
  let ab = a * b
  let ag1 = g1.scalar_mul(a).to_affine()
  let bg2 = g2.scalar_mul(b).to_affine()
  let bg1 = g1.scalar_mul(b).to_affine()
  let ag2 = g2.scalar_mul(a).to_affine()
  let abg1 = g1.scalar_mul(ab).to_affine()

  let lhs = @moon-zk.pairing(ag1, bg2)
  let rhs1 = @moon-zk.pairing(bg1, ag2)
  let rhs2 = @moon-zk.pairing(abg1, g2)
  let rhs3 = e_gg.pow(ab.to_u256())
  assert_eq(lhs, rhs1)
  assert_eq(lhs, rhs2)
  assert_eq(lhs, rhs3)

  // Multi-pairing check: e(aG1, bG2) * e(-abG1, G2) == 1
  assert_true(@moon-zk.multi_pairing_check([(ag1, bg2), (abg1.neg(), g2)]))
  assert_true(!@moon-zk.multi_pairing_check([(ag1, bg2), (abg1, g2)]))
}

///|
test "ethereum eip-196 ecadd and ecmul official vectors" {
  // G1 + G1 == 2*G1
  let g1_hex = "00000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000002"
  let add_in = hex_to_bytes(g1_hex + g1_hex)
  let add_out = @moon-zk.eip196_ecadd(add_in[:])
  let mul2_in = hex_to_bytes(
    g1_hex + "0000000000000000000000000000000000000000000000000000000000000002",
  )
  let mul2_out = @moon-zk.eip196_ecmul(mul2_in[:])
  assert_eq(add_out, mul2_out)

  // Verify exact known coordinates of 2*G1 on alt_bn128
  let p2 = @moon-zk.G1Affine::from_eip196_bytes(mul2_out[:])
  assert_eq(
    p2.x.to_decimal(),
    "1368015179489954701390400359078579693043519447331113978918064868415326638035",
  )
  assert_eq(
    p2.y.to_decimal(),
    "9918110051302171585080402603319702774565515993150576347155970296011118125764",
  )

  // G1 + (-G1) == O (all zeros)
  let neg_g1 = @moon-zk.G1Affine::generator().neg().to_eip196_bytes()
  let g1_b = @moon-zk.G1Affine::generator().to_eip196_bytes()
  let pair_arr : FixedArray[Byte] = FixedArray::make(128, b'\x00')
  for i = 0; i < 64; i = i + 1 {
    pair_arr[i] = g1_b[i]
    pair_arr[64 + i] = neg_g1[i]
  }
  let zero_out = @moon-zk.eip196_ecadd(Bytes::from_array(pair_arr)[:])
  assert_eq(zero_out, @moon-zk.G1Affine::identity().to_eip196_bytes())
}

///|
test "ethereum eip-197 ecpairing official positive and negative vectors" {
  // Empty input => true (empty product is 1)
  assert_true(@moon-zk.eip197_ecpairing(Bytes::make(0, b'\x00')[:]))

  // Positive: e(G1, 2*G2) * e(-2*G1, G2) == 1
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  let two = @moon-zk.Fr::from_u64(2UL)
  let g1_2neg = g1.scalar_mul(two).to_affine().neg()
  let g2_2 = g2.scalar_mul(two).to_affine()

  let mut buf = Buffer()
  buf.write_bytesview(g1.to_eip196_bytes()[:])
  buf.write_bytesview(g2_2.to_eip197_bytes()[:])
  buf.write_bytesview(g1_2neg.to_eip196_bytes()[:])
  buf.write_bytesview(g2.to_eip197_bytes()[:])
  assert_true(@moon-zk.eip197_ecpairing(buf.to_bytes()[:]))

  // Negative 1: valid points, pairing != 1
  buf = Buffer()
  buf.write_bytesview(g1.to_eip196_bytes()[:])
  buf.write_bytesview(g2.to_eip197_bytes()[:])
  assert_true(!@moon-zk.eip197_ecpairing(buf.to_bytes()[:]))

  // Negative 2: G2 point on twist curve but NOT in prime-order subgroup (EIP-197 subgroup attack)
  let bad_sub_x = @moon-zk.Fq2::new(@moon-zk.Fp::one(), @moon-zk.Fp::zero())
  let bad_sub_y = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_decimal(
      "18278151005453108793778860132295291098363647455926340152056652516292830556603",
    ),
    @moon-zk.Fp::from_decimal(
      "5912654199736721486680175016176231956195085055698687135131307249486702594212",
    ),
  )
  let subgroup_rejected = try {
    let _ = @moon-zk.G2Affine::from_xy(bad_sub_x, bad_sub_y)
    false
  } catch {
    @moon-zk.ZkError::InvalidSubgroup(_) => true
    _ => false
  }
  assert_true(subgroup_rejected)

  // Negative 3: off-curve G1 point
  let bad_g1 = hex_to_bytes(
    "00000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000003",
  )
  let off_curve_rejected = try {
    let _ = @moon-zk.G1Affine::from_eip196_bytes(bad_g1[:])
    false
  } catch {
    @moon-zk.ZkError::InvalidCurvePoint(_) => true
    _ => false
  }
  assert_true(off_curve_rejected)

  // Non-multiple of 192 bytes must be rejected
  let bad_len_rejected = try {
    let _ = @moon-zk.eip197_ecpairing(Bytes::make(10, b'\x00')[:])
    false
  } catch {
    @moon-zk.ZkError::InvalidInput(_) => true
    _ => false
  }
  assert_true(bad_len_rejected)
}

///|
test "signed MSM agrees with generator multiplication across scalar limbs" {
  let g1 = @moon-zk.G1Affine::generator()
  let g2 = @moon-zk.G2Affine::generator()
  let top = @moon-zk.Fr::one().neg()
  let cross = @moon-zk.Fr::from_u256(
    @moon-zk.U256::new(0xffffffffffffffffUL, 0xf80000000000001fUL, 0x3fUL, 0UL),
  )
  let scalars = Array::makei(108, i => {
    match i % 4 {
      0 => top
      1 => cross
      2 => @moon-zk.Fr::from_int(i)
      _ => cross.neg()
    }
  })
  scalars[2] = @moon-zk.Fr::zero()
  let g1_bases = Array::makei(108, i => {
    match i % 3 {
      0 => @moon-zk.G1Affine::identity()
      1 => g1
      _ => g1.neg()
    }
  })
  let g2_bases = Array::makei(108, i => {
    match i % 3 {
      0 => @moon-zk.G2Affine::identity()
      1 => g2
      _ => g2.neg()
    }
  })
  let mut sum = @moon-zk.Fr::zero()
  for i, scalar in scalars {
    if i % 3 == 1 {
      sum = sum.add(scalar)
    } else if i % 3 == 2 {
      sum = sum.sub(scalar)
    }
  }
  assert_eq(
    @moon-zk.g1_msm(g1_bases, scalars).to_affine(),
    g1.scalar_mul(sum).to_affine(),
  )
  assert_eq(
    @moon-zk.g2_msm(g2_bases, scalars).to_affine(),
    g2.scalar_mul(sum).to_affine(),
  )
}
