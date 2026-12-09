///|
test "u256 decimal hex and be_bytes roundtrip" {
  let p_dec = "21888242871839275222246405745257275088696311157297823662689037894645226208583"
  let p_hex = "0x30644e72e131a029b85045b68181585d97816a916871ca8d3c208c16d87cfd47"
  let from_d = @moon-zk.U256::from_decimal(p_dec)
  let from_h = @moon-zk.U256::from_hex(p_hex)
  assert_eq(from_d, @moon-zk.fp_modulus)
  assert_eq(from_h, @moon-zk.fp_modulus)
  assert_eq(@moon-zk.fp_modulus.to_decimal(), p_dec)
  assert_eq(@moon-zk.fp_modulus.to_hex(), p_hex)

  let be = @moon-zk.fp_modulus.to_be_bytes()
  assert_eq(be.length(), 32)
  let decoded = @moon-zk.U256::from_be_bytes(be[:])
  assert_eq(decoded, @moon-zk.fp_modulus)
}

///|
test "fp arithmetic, inversion, sqrt, and canonical rejection" {
  let a = @moon-zk.Fp::from_decimal("123456789012345678901234567890123456789")
  let b = @moon-zk.Fp::from_decimal("987654321098765432109876543210987654321")
  assert_eq(a + b - b, a)
  assert_eq(a - a, @moon-zk.Fp::zero())
  assert_eq(a * @moon-zk.Fp::one(), a)
  assert_eq(a * b, b * a)
  assert_eq(a.square(), a * a)

  let a_inv = a.inv().unwrap()
  assert_eq(a * a_inv, @moon-zk.Fp::one())
  assert_eq(@moon-zk.Fp::zero().inv(), None)

  let sq = a.square()
  let root = sq.sqrt().unwrap()
  assert_eq(root.square(), sq)

  let rejected = try {
    let _ = @moon-zk.Fp::from_u256(@moon-zk.fp_modulus)
    false
  } catch {
    @moon-zk.ZkError::InvalidFieldElement(_) => true
    _ => false
  }
  assert_true(rejected)
}

///|
test "fr arithmetic, inversion, roots of unity, and canonical rejection" {
  let a = @moon-zk.Fr::from_decimal("42424242424242424242424242424242")
  let b = @moon-zk.Fr::from_decimal("13371337133713371337133713371337")
  assert_eq(a + b - b, a)
  assert_eq(a * a.inv().unwrap(), @moon-zk.Fr::one())

  let w4 = @moon-zk.Fr::root_of_unity(4)
  assert_eq(w4.pow(@moon-zk.U256::from_u64(8UL)), @moon-zk.Fr::one().neg())
  assert_eq(w4.pow(@moon-zk.U256::from_u64(16UL)), @moon-zk.Fr::one())

  let w10 = @moon-zk.Fr::root_of_unity(10)
  assert_eq(w10.pow(@moon-zk.U256::from_u64(512UL)), @moon-zk.Fr::one().neg())
  assert_eq(w10.pow(@moon-zk.U256::from_u64(1024UL)), @moon-zk.Fr::one())

  let rejected = try {
    let _ = @moon-zk.Fr::from_u256(@moon-zk.fr_modulus)
    false
  } catch {
    @moon-zk.ZkError::InvalidFieldElement(_) => true
    _ => false
  }
  assert_true(rejected)
}

///|
test "fq2, fq6, fq12 tower arithmetic, frobenius, sparse mul, and cyclotomic square" {
  let x2 = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_u64(17UL),
    @moon-zk.Fp::from_u64(29UL),
  )
  let y2 = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_u64(41UL),
    @moon-zk.Fp::from_u64(53UL),
  )
  assert_eq(x2 * y2, y2 * x2)
  assert_eq(x2.square(), x2 * x2)
  assert_eq(x2 * x2.inv().unwrap(), @moon-zk.Fq2::one())

  let x6 = @moon-zk.Fq6::new(
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(3UL), @moon-zk.Fp::from_u64(5UL)),
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(7UL), @moon-zk.Fp::from_u64(11UL)),
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(13UL), @moon-zk.Fp::from_u64(17UL)),
  )
  let y6 = @moon-zk.Fq6::new(
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(19UL), @moon-zk.Fp::from_u64(23UL)),
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(29UL), @moon-zk.Fp::from_u64(31UL)),
    @moon-zk.Fq2::new(@moon-zk.Fp::from_u64(37UL), @moon-zk.Fp::from_u64(41UL)),
  )
  assert_eq(x6 * y6, y6 * x6)
  assert_eq(x6.square(), x6 * x6)
  assert_eq(x6 * x6.inv().unwrap(), @moon-zk.Fq6::one())
  assert_eq(x6.frobenius_map(6), x6)

  let x12 = @moon-zk.Fq12::new(x6, y6)
  let y12 = @moon-zk.Fq12::new(y6, x6 + @moon-zk.Fq6::one())
  assert_eq(x12 * y12, y12 * x12)
  assert_eq(x12.square(), x12 * x12)
  assert_eq(x12 * x12.inv().unwrap(), @moon-zk.Fq12::one())

  // Verify Frobenius map matches actual p-th power
  assert_eq(x12.frobenius_map(1), x12.pow(@moon-zk.fp_modulus))
  assert_eq(x12.frobenius_map(2), x12.frobenius_map(1).frobenius_map(1))
  assert_eq(x12.frobenius_map(3), x12.frobenius_map(2).frobenius_map(1))
  assert_eq(x12.frobenius_map(6), x12.conjugate())

  // Verify sparse mul_by_034 against dense Fq12::mul
  let c0 = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_u64(101UL),
    @moon-zk.Fp::from_u64(103UL),
  )
  let c3 = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_u64(107UL),
    @moon-zk.Fp::from_u64(109UL),
  )
  let c4 = @moon-zk.Fq2::new(
    @moon-zk.Fp::from_u64(113UL),
    @moon-zk.Fp::from_u64(127UL),
  )
  let dense = @moon-zk.Fq12::new(
    @moon-zk.Fq6::new(c0, @moon-zk.Fq2::zero(), @moon-zk.Fq2::zero()),
    @moon-zk.Fq6::new(c3, c4, @moon-zk.Fq2::zero()),
  )
  assert_eq(x12.mul_by_034(c0, c3, c4), x12 * dense)

  // Verify Granger-Scott cyclotomic_square on a cyclotomic element f^((p^6 - 1)(p^2 + 1))
  let f1 = x12.conjugate() * x12.inv().unwrap()
  let cyc = f1.frobenius_map(2) * f1
  assert_eq(cyc.cyclotomic_square(), cyc.square())
  assert_eq(cyc * cyc.conjugate(), @moon-zk.Fq12::one())
}

///|
test "wide products and Montgomery squares retain carries at limb boundaries" {
  let all = 0xffffffffffffffffUL
  let full = @moon-zk.U256::new(all, all, all, all)
  assert_eq(full.mul_wide(full), [1UL, 0UL, 0UL, 0UL, all - 1UL, all, all, all])
  let fp = @moon-zk.Fp::from_u256(
    @moon-zk.U256::new(all, all, all, 0x2fffffffffffffffUL),
  )
  let fr = @moon-zk.Fr::from_u256(
    @moon-zk.U256::new(all, all, all, 0x2fffffffffffffffUL),
  )
  assert_eq(
    fp.square().to_decimal(),
    "19017023575450508639333622417539260764887938181579652308872348016459345809423",
  )
  assert_eq(fp.square(), fp.mul(fp))
  assert_eq(
    fr.square().to_decimal(),
    "3209204017579660591723990424295326090942800671839099827535755283811770772702",
  )
  assert_eq(fr.square(), fr.mul(fr))
}
