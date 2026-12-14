///|
test "BLS Groth16 native circuits, iden3 and snarkjs round trips, zero public inputs" {
  let seven = @moon-zk.BlsFr::from_int(7)
  let thirteen = @moon-zk.BlsFr::from_int(13)
  for
    (c, w) in [
      @moon-zk.bls_circuit_cubic(seven),
      @moon-zk.bls_circuit_factor(seven, thirteen),
      @moon-zk.bls_circuit_private_product(seven, thirteen),
    ] {
    c.check_witness(w)
    let r = @moon-zk.bls_encode_iden3_r1cs(c)
    let b = @moon-zk.bls_encode_iden3_wtns(w)
    let c = @moon-zk.bls_decode_iden3_r1cs(r[:])
    let w = @moon-zk.bls_decode_iden3_wtns(b[:])
    assert_eq(@moon-zk.bls_encode_iden3_r1cs(c), r)
    assert_eq(@moon-zk.bls_encode_iden3_wtns(w), b)
    let (pk, vk) = @moon-zk.bls_groth16_setup_deterministic_for_test(
      c,
      seed=11UL,
    )
    let inputs = c.public_inputs(w)
    let p = @moon-zk.bls_groth16_prove_deterministic_for_test(
      pk,
      c,
      w,
      blinding_seed=12UL,
    )
    assert_true(@moon-zk.bls_groth16_verify(vk, inputs, p))
    let vk_json = @moon-zk.bls_vk_to_snarkjs_json(vk).stringify()
    let proof_json = @moon-zk.bls_proof_to_snarkjs_json(p).stringify()
    let public_json = @moon-zk.bls_public_inputs_to_snarkjs_json(inputs).stringify()
    assert_true(
      @moon-zk.bls_verify_snarkjs_json(vk_json, public_json, proof_json),
    )
    let bad = w.copy()
    bad[bad.length() - 1] += seven
    assert_false(c.is_satisfied(bad))
    assert_true(
      (Ok(@moon-zk.bls_groth16_prove(pk, c, bad, Bytes::make(64, b'\x23')[:])) catch {
        e => Err(e)
      })
      is Err(@moon-zk.ZkError::UnsatisfiedConstraint(_)),
    )
  }
}

///|
test "BLS batch verifies distinct statements and rejects paired cancelling errors" {
  let (c, w) = @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3))
  let (_, w2) = @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(4))
  let (pk, vk) = @moon-zk.bls_groth16_setup(
    c,
    Bytes::makei(512, i => (1 + i / 32).to_byte())[:],
  )
  let p = @moon-zk.bls_groth16_prove(pk, c, w, Bytes::make(64, b'\x21')[:])
  let q = @moon-zk.bls_groth16_prove(pk, c, w2, Bytes::make(64, b'\x33')[:])
  let inputs = [c.public_inputs(w), c.public_inputs(w2)]
  assert_true(@moon-zk.bls_groth16_verify_batch(vk, inputs, [p, q]))
  assert_false(@moon-zk.bls_groth16_verify_batch(vk, inputs, [q, p]))
  assert_false(@moon-zk.bls_groth16_verify(vk, inputs[1], p))
  let g = @moon-zk.BlsG1::generator()
  let a = @moon-zk.BlsProof::new(
    p.a,
    p.b,
    p.c.to_projective().add_mixed(g).to_affine(),
  )
  let b = @moon-zk.BlsProof::new(
    q.a,
    q.b,
    q.c.to_projective().add_mixed(g.neg()).to_affine(),
  )
  assert_false(@moon-zk.bls_groth16_verify_batch(vk, inputs, [a, b]))
  assert_false(@moon-zk.bls_groth16_verify_batch(vk, [], []))
  assert_true(
    (Ok(@moon-zk.bls_groth16_verify_batch(vk, inputs, [p])) catch {
      e => Err(e)
    })
    is Err(_),
  )
  assert_true(
    (Ok(@moon-zk.bls_groth16_verify(vk, [], p)) catch { e => Err(e) }) is Err(_),
  )
  for
    bad in [
      b"",
      Bytes::make(32, b'\x01'),
      Bytes::make(256, b'\x00'),
      Bytes::make(512, b'\xff'),
    ] {
    assert_true(
      (Ok(@moon-zk.bls_groth16_setup(c, bad[:])) catch { e => Err(e) })
      is Err(_),
    )
    assert_true(
      (Ok(@moon-zk.bls_groth16_prove(pk, c, w, bad[:])) catch { e => Err(e) })
      is Err(_),
    )
  }
}

///|
test "BLS iden3 rejects opposite curve, noncanonical scalars, malformed wires and EOF" {
  let (c, w) = @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3))
  let (bn, bw) = @moon-zk.circuit_cubic(@moon-zk.Fr::from_int(3))
  let r = @moon-zk.bls_encode_iden3_r1cs(c)
  let b = @moon-zk.bls_encode_iden3_wtns(w)
  assert_true(
    (Ok(@moon-zk.decode_iden3_r1cs(r[:])) catch { e => Err(e) }) is Err(_),
  )
  assert_true(
    (Ok(@moon-zk.decode_iden3_wtns(b[:])) catch { e => Err(e) }) is Err(_),
  )
  let prime = Buffer()
  zkey_test_word(prime, @moon-zk.bls_fr_modulus)
  for
    bad in [
      @moon-zk.encode_iden3_r1cs(bn)[:],
      r[:r.length() - 1],
      zkey_test_replace(r, 108, prime.to_bytes())[:],
      zkey_test_replace(r, 104, b"\xff")[:],
    ] {
    assert_true(
      (Ok(@moon-zk.bls_decode_iden3_r1cs(bad)) catch { e => Err(e) }) is Err(_),
    )
  }
  for
    bad in [
      @moon-zk.encode_iden3_wtns(bw)[:],
      b[:b.length() - 1],
      zkey_test_replace(b, 108, prime.to_bytes())[:],
      zkey_test_replace(b, 76, b"\x02")[:],
    ] {
    assert_true(
      (Ok(@moon-zk.bls_decode_iden3_wtns(bad)) catch { e => Err(e) }) is Err(_),
    )
  }
}

///|
test "BLS witness propagation solves internal, output and inverse wires without guessing" {
  let x = @moon-zk.BlsFr::from_int(3)
  let y = @moon-zk.BlsFr::from_int(7)
  let (c, w) = @moon-zk.bls_circuit_cubic(x)
  assert_eq(c.solve_witness([None, None, Some(x), None, None]), w)
  assert_true(
    (Ok(c.solve_witness(Array::make(5, None))) catch { e => Err(e) }) is Err(_),
  )
  assert_true(
    (Ok(c.solve_witness([None, Some(y), Some(x), None, None])) catch {
      e => Err(e)
    })
    is Err(_),
  )
  let (c, w) = @moon-zk.bls_circuit_factor(x, y)
  assert_eq(c.solve_witness([None, None, Some(x), Some(y), None, None]), w)
  let raw = @moon-zk.bls_encode_iden3_r1cs(c)
  let split = zkey_test_replace(
    raw, 64, b"\x00\x00\x00\x00\x01\x00\x00\x00\x02",
  )
  let external = @moon-zk.bls_decode_iden3_r1cs(split[:])
  assert_eq(@moon-zk.bls_encode_iden3_r1cs(external), split)
}
