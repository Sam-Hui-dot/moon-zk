///|
test "BLS12-381 fast subgroup checks agree with full order" {
  let g1 = BlsG1::generator()
  let g2 = BlsG2::generator()
  let torsion_g1 = BlsG1::from_xy(BlsFp::zero(), BlsFp::from_u64(2UL))
  let mut torsion_g2 = None
  for i in 0..<16 {
    let x = BlsFp2::new(BlsFp::from_int(i), BlsFp::from_int(i + 1))
    if x.square().mul(x).add(bls_g2_b).sqrt() is Some(y) {
      let candidate = BlsG2::from_xy(x, y)
      if !candidate
        .to_projective()
        .scalar_mul_u256(bls_fr_modulus)
        .is_identity() {
        torsion_g2 = Some(candidate)
        break
      }
    }
  }
  guard torsion_g2 is Some(torsion_g2) else {
    fail("missing G2 torsion test point")
  }
  assert_false(torsion_g1.is_in_subgroup())
  assert_false(torsion_g2.is_in_subgroup())
  let large = BlsFr::one().neg()
  let want = perf_reference_g2(torsion_g2.to_projective(), large.to_u256())
  assert_true(torsion_g2.scalar_mul(large).same_point(want))
  assert_true(bls_g2_msm([torsion_g2], [large]).same_point(want))
  assert_true(
    (Ok(bls_pairing_checked(torsion_g1, g2)) catch { e => Err(e) })
    is Err(InvalidSubgroup(_)),
  )
  assert_true(
    (Ok(bls_multi_pairing_checked([(g1, torsion_g2)])) catch { e => Err(e) })
    is Err(InvalidSubgroup(_)),
  )
  assert_false(bls_pairing_check([(torsion_g1, BlsG2::identity())]))
  assert_false(bls_pairing_check([(BlsG1::identity(), torsion_g2)]))
  assert_eq(bls_pairing_checked(g1, g2), bls_pairing(g1, g2))
  assert_true(g1.is_in_subgroup())
  assert_true(g2.is_in_subgroup())
  let n = BlsFr::from_u64(17UL)
  for
    point in [
      BlsG1::identity(),
      g1,
      g1.scalar_mul(n).to_affine(),
      torsion_g1,
      torsion_g1.to_projective().add_mixed(g1).to_affine(),
    ] {
    assert_eq(
      point.is_in_subgroup(),
      point.to_projective().scalar_mul_u256(bls_fr_modulus).is_identity(),
    )
  }
  for
    point in [
      BlsG2::identity(),
      g2,
      g2.scalar_mul(n).to_affine(),
      torsion_g2,
      torsion_g2.to_projective().add_mixed(g2).to_affine(),
    ] {
    assert_eq(
      point.is_in_subgroup(),
      point.to_projective().scalar_mul_u256(bls_fr_modulus).is_identity(),
    )
  }
}

///|
test "BLS12-381 pairing is nondegenerate, bilinear and shares final exponent" {
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  let a = BlsFr::from_u64(3UL)
  let b = BlsFr::from_u64(7UL)
  let e = bls_pairing(p, q)
  assert_false(e.is_one())
  assert_true(e.pow(bls_fr_modulus).is_one())
  assert_true(
    bls_pairing(p.scalar_mul(a).to_affine(), q.scalar_mul(b).to_affine()) ==
    e.pow(a.mul(b).to_u256()),
  )
  assert_true(bls_pairing_check([(p, q), (p.neg(), q), (BlsG1::identity(), q)]))
  assert_false(bls_pairing_check([(p, q)]))
  let f = bls_miller_loop([(p, q)])
  let cyclo = f.conjugate().mul(f.inv().unwrap())
  let cyclo = cyclo.frobenius_map(2).mul(cyclo)
  assert_true(cyclo.cyclotomic_square() == cyclo.square())
}

///|
test "BLS12-381 Fr roots have exact order and FFT matches direct evaluation" {
  let omega = BlsFr::root_of_unity(32)
  assert_true(omega.pow(U256::from_u64(1UL << 31)) == BlsFr::one().neg())
  assert_true(omega.pow(U256::from_u64(1UL << 32)) == BlsFr::one())
  let input = Array::makei(16, i => BlsFr::from_int(i * i + 3))
  let transformed = input.copy()
  let root = BlsFr::root_of_unity(4)
  bls_fft_in_place(transformed, root)
  for i, value in transformed {
    let x = root.pow(U256::from_u64(i.to_uint64()))
    let mut want = BlsFr::zero()
    for j = input.length() - 1; j >= 0; j = j - 1 {
      want = want.mul(x).add(input[j])
    }
    assert_eq(value, want)
  }
  bls_ifft_in_place(transformed, root)
  assert_eq(transformed, input)
}

///|
test "BLS12-381 compressed standard generators round trip" {
  let p = BlsG1::generator()
  let q = BlsG2::generator()
  assert_eq(BlsG1::from_compressed(p.to_compressed()[:]), p)
  assert_eq(BlsG2::from_compressed(q.to_compressed()[:]), q)
  assert_eq(BlsG2::from_compressed(q.neg().to_compressed()[:]), q.neg())
  assert_eq(
    BlsG2::from_compressed(BlsG2::identity().to_compressed()[:]),
    BlsG2::identity(),
  )
  assert_eq(
    bls_encode_hex(p.to_compressed()[:]),
    "97f1d3a73197d7942695638c4fa9ac0fc3688c4f9774b905a14e3a3f171bac586c55e83ff97a1aeffb3af00adb22c6bb",
  )
  assert_eq(
    bls_encode_hex(q.to_compressed()[:]),
    "93e02b6052719f607dacd3a088274f65596bd0d09920b61ab5da61bbdc7f5049334cf11213945d57e5ac7d055d042b7e024aa2b2f08f0a91260805272dc51051c6e47ad4fa403b02b4510b647ae3d1770bac0326a805bbefd48056c8c121bdb8",
  )
}

///|
test "all EIP-2537 precompile addresses execute valid inputs" {
  let cases = [
    (0x0b, 256, 128),
    (0x0c, 160, 128),
    (0x0d, 512, 256),
    (0x0e, 288, 256),
    (0x0f, 384, 32),
    (0x10, 64, 128),
    (0x11, 128, 256),
  ]
  for (address, input_length, output_length) in cases {
    let output = eip2537_precompile(
      address,
      Bytes::make(input_length, b'\x00')[:],
    )
    assert_eq(output.length(), output_length)
    match address {
      0x0f =>
        assert_eq(
          output,
          Bytes::makei(32, i => if i == 31 { b'\x01' } else { b'\x00' }),
        )
      0x10 => {
        let point = BlsG1::from_eip2537_bytes(output[:])
        assert_false(point.is_identity())
        assert_true(point.is_in_subgroup())
      }
      0x11 => {
        let point = BlsG2::from_eip2537_bytes(output[:])
        assert_false(point.is_identity())
        assert_true(point.is_in_subgroup())
      }
      _ => assert_eq(output, Bytes::make(output_length, b'\x00'))
    }
  }
}

///|
test "compressed BLS points reject noncanonical flag combinations" {
  for (flag, tail) in [(0, 0), (0x40, 0), (0xe0, 0), (0xc0, 1)] {
    let g1 = Bytes::makei(48, i => {
      if i == 0 {
        flag.to_byte()
      } else if i == 47 {
        tail.to_byte()
      } else {
        b'\x00'
      }
    })
    let g2 = Bytes::makei(96, i => {
      if i == 0 {
        flag.to_byte()
      } else if i == 95 {
        tail.to_byte()
      } else {
        b'\x00'
      }
    })
    assert_true(
      (Ok(BlsG1::from_compressed(g1[:])) catch { e => Err(e) })
      is Err(InvalidCurvePoint(_)),
    )
    assert_true(
      (Ok(BlsG2::from_compressed(g2[:])) catch { e => Err(e) })
      is Err(InvalidCurvePoint(_)),
    )
  }
}

///|
test "trusted setup parsers reject empty truncated wrong count and wrong generator" {
  for raw in ["", "4096\n65\n", "4095\n65\n"] {
    assert_true(
      (Ok(BlsKzgSetup::from_text(raw)) catch { e => Err(e) })
      is Err(InvalidInput(_)),
    )
  }
  for
    raw in ["", "{\"g1_lagrange\":[", "{\"g1_lagrange\":[],\"g2_monomial\":[]}"] {
    assert_true(
      (Ok(BlsKzgSetup::from_json(raw)) catch { e => Err(e) }) is Err(_),
    )
  }
  let g1 = bls_encode_hex(BlsG1::generator().to_compressed()[:])
  let g2 = bls_encode_hex(BlsG2::generator().neg().to_compressed()[:])
  let g1s = Array::make(4096, g1)
  let g2s = Array::make(65, g2)
  let body = g1s.join("\n") + "\n" + g2s.join("\n")
  assert_true(
    (Ok(BlsKzgSetup::from_text("4095\n65\n" + body)) catch { e => Err(e) })
    is Err(InvalidInput(_)),
  )
  let text = Ok(BlsKzgSetup::from_text("4096\n65\n" + body)) catch {
    e => Err(e)
  }
  assert_true(
    text
    is Err(
      InvalidCurvePoint("trusted setup G2[0] must be the canonical generator"),
    ),
  )
  let json = Json::object({
    "g1_lagrange": Json::array(g1s.map(Json::string)),
    "g2_monomial": Json::array(g2s.map(Json::string)),
  }).stringify()
  let result = Ok(BlsKzgSetup::from_json(json)) catch { e => Err(e) }
  assert_true(
    result
    is Err(
      InvalidCurvePoint("trusted setup G2[0] must be the canonical generator"),
    ),
  )
}

///|
fn test_fulu_setup() -> BlsKzgSetup {
  // With tau = 1 every monomial basis point is G1.
  {
    g1_lagrange: [],
    g1_monomial: Array::make(4096, BlsG1::generator()),
    g2_monomial: Array::make(65, BlsG2::generator()),
    cell_fk20_bases: None,
  }
}

///|
test "Fulu blob extension, cell round trip, and 64-cell recovery" {
  let setup = test_fulu_setup()
  // P(X) = X^64, so the quotient for every cell is 1.
  let blob = Buffer()
  for root in bls_blob_roots {
    blob.write_bytesview(root.pow(U256::from_u64(64UL)).to_be_bytes()[:])
  }
  let blob = blob.to_bytes()
  let (cells, proofs) = eip7594_compute_cells_and_kzg_proofs(setup, blob[:])
  assert_eq(eip7594_compute_cells(setup, blob[:]), cells)
  assert_eq(cells.length(), 128)
  for i in 0..<64 {
    assert_eq(cells[i].length(), 2048)
    assert_eq(cells[i], blob[i * 2048:(i + 1) * 2048].to_owned())
  }
  let commitment = BlsG1::generator().to_compressed()
  assert_eq(proofs, Array::make(128, commitment))
  let indices = Array::makei(64, i => (2 * i + 1).to_uint64())
  let half = Array::makei(64, i => cells[2 * i + 1])
  let (recovered, recovered_proofs) = eip7594_recover_cells_and_kzg_proofs(
    setup, indices, half,
  )
  assert_eq(recovered, cells)
  assert_eq(recovered_proofs, proofs)
  // An odd multiplier permutes 0..127. Select in index order so the
  // surviving cells span both halves without a uniform stride.
  for count in [65, 96, 127] {
    let subset = Array::makei(128, i => i).filter(i => {
      (73 * i + 19) % 128 < count
    })
    assert_eq(subset.length(), count)
    let (restored, regenerated) = eip7594_recover_cells_and_kzg_proofs(
      setup,
      subset.map(i => i.to_uint64()),
      subset.map(i => cells[i]),
    )
    assert_eq(restored, cells)
    assert_eq(regenerated, proofs)
  }
  assert_true(
    eip7594_verify_cell_kzg_proof_batch(
      setup,
      [commitment, commitment],
      [0UL, 1UL],
      [cells[0], cells[1]],
      [proofs[0], proofs[1]],
    ),
  )
  let corrupted = Bytes::makei(2048, i => {
    if i == 31 {
      b'\x00'
    } else {
      cells[0][i]
    }
  })
  assert_false(
    eip7594_verify_cell_kzg_proof_batch(
      setup,
      [commitment, commitment],
      [0UL, 1UL],
      [corrupted, cells[1]],
      [proofs[0], proofs[1]],
    ),
  )
}

///|
test "Fulu rejects malformed recovery or batch input" {
  let setup = test_fulu_setup()
  let cells = Array::make(64, Bytes::make(2048, b'\x00'))
  let indices = Array::makei(64, i => i.to_uint64())
  assert_true(eip7594_verify_cell_kzg_proof_batch(setup, [], [], [], []))
  for
    bad in [
      [0UL],
      Array::make(64, 0UL),
      Array::makei(64, i => (i + 65).to_uint64()),
    ] {
    assert_true(
      (Ok(eip7594_recover_cells_and_kzg_proofs(setup, bad, cells)) catch {
        e => Err(e)
      })
      is Err(InvalidInput(_)),
    )
  }
  assert_true(
    (Ok(eip7594_recover_cells_and_kzg_proofs(setup, [0UL], [cells[0]])) catch {
      e => Err(e)
    })
    is Err(InvalidInput(_)),
  )
  cells[0] = Bytes::make(2048, b'\xff')
  assert_true(
    (Ok(eip7594_recover_cells_and_kzg_proofs(setup, indices, cells)) catch {
      e => Err(e)
    })
    is Err(InvalidFieldElement(_)),
  )
  let g1 = BlsG1::generator().to_compressed()
  let non_subgroup = Bytes::makei(48, i => {
    if i == 0 {
      b'\x80'
    } else {
      b'\x00'
    }
  })
  assert_true(
    (Ok(
      eip7594_verify_cell_kzg_proof_batch(setup, [g1], [128UL], [cells[1]], [g1]),
    ) catch {
      e => Err(e)
    })
    is Err(InvalidInput(_)),
  )
  assert_true(
    (Ok(
      eip7594_verify_cell_kzg_proof_batch(setup, [g1], [0UL], [cells[1]], [
        non_subgroup,
      ]),
    ) catch {
      e => Err(e)
    })
    is Err(InvalidSubgroup(_)),
  )
}

///|
test "Fulu Fiat-Shamir transcript matches c-kzg challenge vectors" {
  let empty = cell_batch_challenge([], [], [], [], [])
  assert_eq(
    bls_encode_hex(empty.to_be_bytes()[:]),
    "16689b8c7255c093a96a891e5f71da9b08f7865fc0c3aeb56d9a4851f5ec11c2",
  )
  let identity = BlsG1::identity().to_compressed()
  let single = cell_batch_challenge(
    [identity],
    [0],
    [0UL],
    [Bytes::make(2048, b'\x00')],
    [identity],
  )
  assert_eq(
    bls_encode_hex(single.to_be_bytes()[:]),
    "1000523788309eef9e3f63be097bcae5a4ba5ae6c035d5fc57eab11028749a59",
  )
}

///|
test "RFC 9380 SHA256 XMD checks lengths and expands the empty message" {
  let dst = b"QUUX-V01-CS02-with-expander-SHA256-128"
  assert_eq(sha256_expand_message_xmd(b""[:], dst[:], 0), b"")
  assert_eq(
    bls_encode_hex(sha256_expand_message_xmd(b""[:], dst[:], 32)[:]),
    "68a985b87eb6b46952128911f2a4412bbc302a9d759667f87f7a21d803f07235",
  )
  assert_eq(sha256_expand_message_xmd(b""[:], dst[:], 8160).length(), 8160)
  for length in [-1, 8161, 65536] {
    assert_true(
      (Ok(sha256_expand_message_xmd(b""[:], dst[:], length)) catch {
        e => Err(e)
      })
      is Err(InvalidInput(_)),
    )
  }
}

///|
test "Beacon BLS signatures verify with PoP and aggregate APIs" {
  let ikm = Bytes::makei(32, i => i.to_byte())
  let a = bls_key_gen(ikm[:])
  assert_eq(
    bls_encode_hex(a.to_be_bytes()[:]),
    "23360db7e337b0a32b264e06bc11c1b474d16f55665373de1ce93cf15ddb3456",
  )
  let derived = bls_key_gen(ikm[:], key_info=b"key info"[:])
  assert_eq(
    bls_encode_hex(derived.to_be_bytes()[:]),
    "51866d3c05ebeafd55cc0f1f2687f263edfca1a3a1d73487bbd7435ae9d14615",
  )
  assert_true(
    (Ok(bls_key_gen(ikm[:31])) catch { e => Err(e) }) is Err(InvalidInput(_)),
  )
  assert_true(
    (Ok(bls_sk_to_pk(BlsFr::zero())) catch { e => Err(e) })
    is Err(InvalidInput(_)),
  )
  let b = BlsFr::from_u64(2UL)
  let pka = bls_sk_to_pk(a)
  let pkb = bls_sk_to_pk(b)
  let msg = b"beacon"
  let other = b"other"
  let sig_a = bls_sign(a, msg[:])
  let sig_b = bls_sign(b, msg[:])
  let sig_other = bls_sign(b, other[:])
  assert_true(bls_key_validate(pka[:]))
  assert_false(bls_key_validate(BlsG1::identity().to_compressed()[:]))
  assert_true(bls_verify(pka[:], msg[:], sig_a[:]))
  assert_false(bls_verify(pka[:], other[:], sig_a[:]))
  let pop = bls_pop_prove(a)
  assert_true(bls_pop_verify(pka[:], pop[:]))
  assert_false(bls_pop_verify(pkb[:], pop[:]))
  let aggregate = bls_aggregate([sig_a, sig_b])
  assert_true(bls_fast_aggregate_verify([pka, pkb], msg[:], aggregate[:]))
  assert_true(
    bls_verify(bls_eth_aggregate_pubkeys([pka, pkb])[:], msg[:], aggregate[:]),
  )
  assert_false(bls_aggregate_verify([pka, pkb], [msg, msg], aggregate[:]))
  let distinct = bls_aggregate([sig_a, sig_other])
  assert_true(bls_aggregate_verify([pka, pkb], [msg, other], distinct[:]))
  let infinity = BlsG2::identity().to_compressed()
  assert_false(bls_fast_aggregate_verify([], msg[:], infinity[:]))
  assert_true(bls_eth_fast_aggregate_verify([], msg[:], infinity[:]))
  let seed = Bytes::make(32, b'\x42')
  assert_true(
    bls_batch_verify([pka, pkb], [msg, other], [sig_a, sig_other], seed[:]),
  )
  // Offset by opposite generator points. An unweighted sum passes.
  let left = BlsG2::from_compressed(sig_a[:])
    .to_projective()
    .add_mixed(BlsG2::generator())
    .to_affine()
    .to_compressed()
  let right = BlsG2::from_compressed(sig_other[:])
    .to_projective()
    .add_mixed(BlsG2::generator().neg())
    .to_affine()
    .to_compressed()
  assert_eq(bls_aggregate([left, right]), distinct)
  assert_false(
    bls_batch_verify([pka, pkb], [msg, other], [left, right], seed[:]),
  )
  assert_true(
    (Ok(bls_batch_verify([pka], [msg], [sig_a], seed[:31])) catch {
      e => Err(e)
    })
    is Err(InvalidInput(_)),
  )
}

///|
test "SHA-256 NIST abc digest" {
  assert_eq(
    bls_encode_hex(sha256(b"abc"[:])[:]),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
}

///|
test "Fulu FK20 proves X^128 on all 128 cosets" {
  let setup = test_fulu_setup()
  // At tau = 1 all 64 FK20 columns are identical. Transform one padded
  // column once to keep the JS test inexpensive. The native c-kzg vectors
  // exercise the full precomputation with distinct ceremony powers.
  let column = Array::makei(cell_count, i => {
    if i < cells_per_blob - 1 {
      BlsG1::generator().to_projective()
    } else {
      BlsG1Projective::identity()
    }
  })
  bls_cell_g1_fft(column, bls_fr_powers(cell_index_root, cell_count / 2))
  setup.cell_fk20_bases = Some(
    bls_cell_g1_affine(column).map(point => Array::make(cell_width, point)),
  )
  let blob = Buffer()
  for root in bls_blob_roots {
    blob.write_bytesview(root.pow(U256::from_u64(128UL)).to_be_bytes()[:])
  }
  let (_, proofs) = eip7594_compute_cells_and_kzg_proofs(
    setup,
    blob.to_bytes()[:],
  )
  // (X^128 - h^128) / (X^64 - h^64) = X^64 + h^64. Evaluate at tau = 1.
  assert_eq(proofs.length(), 128)
  for i in 0..<128 {
    let shift = extended_root.pow(
      U256::from_u64((64 * bls_reverse_bits(i, 7)).to_uint64()),
    )
    let expected = BlsG1::generator().scalar_mul(BlsFr::one().add(shift))
    assert_eq(proofs[i], expected.to_affine().to_compressed())
  }
}
