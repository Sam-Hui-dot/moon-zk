///|
// Encode a table with correct coefficients and 4n samples even for the
// deliberately invalid permutations, padding and Lagrange basis below.
fn[T] test_plonk_p4(
  columns : Array[Array[T]],
  zero : T,
  ifft : (Array[T]) -> Unit raise ZkError,
  fft : (Array[T]) -> Unit,
  raw : (T) -> U256,
) -> BytesView raise ZkError {
  let out = Buffer()
  for column in columns {
    let poly = column.copy()
    ifft(poly)
    let samples = Array::make(4 * poly.length(), zero)
    for i, x in poly {
      write_u256_le(out, raw(x))
      samples[i] = x
    }
    fft(samples)
    for x in samples {
      write_u256_le(out, raw(x))
    }
  }
  out.to_bytes()[:]
}

///|
fn[T : Eq + Mul + Neg] test_plonk_copy_cycles(
  field : (Int32) -> T,
  roots : Array[T],
  ifft : (Array[T]) -> Unit raise ZkError,
  fft : (Array[T]) -> Unit,
  raw : (T) -> U256,
  scalar : (BytesView, Int32) -> T raise ZkError,
) -> Unit raise {
  let zero = field(0)
  let one = field(1)
  let info : PlonkZkeyInfo = {
    protocol: "plonk",
    curve: "test",
    num_variables: 1,
    num_public: 0,
    domain_size: 8,
    num_additions: 0,
    num_constraints: 1,
  }
  let sections : Map[UInt32, BytesView] = Map([])
  sections.set(3U, b""[:])
  for id in 4..<7 {
    sections.set(id.reinterpret_as_uint(), b"\x00\x00\x00\x00"[:])
  }
  let empty = Array::make(8, zero)
  for id in 7..<12 {
    sections.set(
      id.reinterpret_as_uint(),
      test_plonk_p4([empty], zero, ifft, fft, raw),
    )
  }
  // All 24 cells are dummy cells in a single reverse cycle.
  let sigma = [
    Array::makei(8, i => field(3) * roots[(i + 7) % 8]),
    roots,
    roots.map(w => field(2) * w),
  ]
  let l1 = empty.copy()
  l1[0] = one
  sections.set(12U, test_plonk_p4(sigma, zero, ifft, fft, raw))
  sections.set(13U, test_plonk_p4([l1], zero, ifft, fft, raw))
  fn read() -> PlonkTables[T] raise ZkError {
    read_plonk_tables(
      sections,
      info,
      scalar,
      zero,
      one,
      roots,
      field(2),
      field(3),
      fft,
    )
  }
  let tables = read()
  assert_eq(tables.wire(0, 0), -1)
  for col in 0..<3 {
    for i in 0..<8 {
      assert_true(tables.extended[5 + col][4 * i] == sigma[col][i])
    }
  }
  for (id, offset) in [(12U, 0), (12U, 7), (13U, 2), (7U, 1)] {
    let original = zkey_section(sections, id)
    let changed = if id == 12U {
      [sigma[0].copy(), sigma[1], sigma[2]]
    } else {
      [empty.copy()]
    }
    changed[0][offset] = one
    sections.set(id, test_plonk_p4(changed, zero, ifft, fft, raw))
    assert_true(
      (Ok(read()) catch { e => Err(e) }) is Err(ZkError::InvalidZkey(_)),
    )
    sections.set(id, original)
  }
  let samples = zkey_section(sections, 13U)
  let corrupt = Buffer()
  corrupt.write_bytesview(samples[:samples.length() - 32])
  write_u256_le(corrupt, raw(zero))
  sections.set(13U, corrupt.to_bytes()[:])
  assert_true(
    (Ok(read()) catch { e => Err(e) }) is Err(ZkError::InvalidZkey(_)),
  )
}

///|
test "PLONK tables check cycle closure, padding, L1 and off-domain samples on both curves" {
  let w = Fr::root_of_unity(3)
  let w4 = Fr::root_of_unity(5)
  test_plonk_copy_cycles(
    Fr::from_int,
    fr_powers(w, 8),
    a => ifft_in_place(a, w),
    a => fft_in_place(a, w4),
    x => x.v,
    (d, i) => plonk_lem(d, i, fr_modulus, v => Fr::{ v, }),
  )
  let root = bls_snarkjs_root(3)
  let powers = bls_fr_powers(bls_snarkjs_root(5), 16)
  test_plonk_copy_cycles(
    BlsFr::from_int,
    bls_fr_powers(root, 8),
    a => bls_ifft_in_place(a, root),
    a => bls_radix2_fft_in_place(a, powers),
    x => x.v,
    (d, i) => plonk_lem(d, i, bls_fr_modulus, v => BlsFr::{ v, }),
  )
}

///|
test "PLONK rejects both degenerate BN254 verification keys before pairing" {
  let (r1cs, wires) = circuit_cubic(Fr::from_int(3))
  let srs = kzg_setup_with_tau(13, Fr::from_int(5))
  let pk = plonk_setup(srs, plonk_compile(r1cs))
  let proof = plonk_prove(srs, pk, wires, Bytes::make(2048, b'\x24')[:])
  let inputs = r1cs.public_inputs(wires)
  assert_true(plonk_verify(pk.vk, inputs, proof))
  for tau_g2 in [G2Affine::generator(), G2Affine::generator().neg()] {
    let vk = { ..pk.vk, tau_g2, }
    assert_true(
      (Ok(vk.check()) catch { e => Err(e) }) is Err(ZkError::InvalidProof(_)),
    )
    assert_false(plonk_verify(vk, inputs, proof))
  }
}

///|
test "BN PLONK reuses the domain for dense public inputs and independent blindings" {
  let builder = R1csBuilder::new("nine public signals")
  for i in 1..<=9 {
    let x = Fr::from_int(i)
    let wire = builder.alloc_public("p\{i}", x)
    builder.enforce(
      LinearCombination::from_wire(wire),
      LinearCombination::from_wire(0),
      LinearCombination::from_const(x),
    )
  }
  let (r, w) = builder.build()
  let srs = kzg_setup_with_tau(37, Fr::from_int(5))
  let pk = plonk_setup(srs, plonk_compile(r))
  let seed = Bytes::makei(512, i => (1 + i / 32).to_byte())
  let a = plonk_prove(srs, pk, w, seed[:])
  let b = plonk_prove(srs, pk, w, Bytes::make(512, b'\x17')[:])
  assert_true(a != b)
  assert_true(plonk_verify(pk.vk, r.public_inputs(w), a))
  assert_true(plonk_verify(pk.vk, r.public_inputs(w), b))
  assert_eq(plonk_prove(srs, pk, w, seed[:]), a)
}

///|
test "Bls PLONK reuses the domain for dense public inputs and independent blindings" {
  let builder = BlsR1csBuilder::new("nine public signals")
  for i in 1..<=9 {
    let x = BlsFr::from_int(i)
    let wire = builder.alloc_public("p\{i}", x)
    builder.enforce(
      BlsLinearCombination::from_wire(wire),
      BlsLinearCombination::from_wire(0),
      BlsLinearCombination::from_const(x),
    )
  }
  let (r, w) = builder.build()
  let srs = bls_kzg_setup_with_tau(37, BlsFr::from_int(5))
  let pk = bls_plonk_preprocess(srs, bls_plonk_compile(r))
  let seed = Bytes::makei(512, i => (1 + i / 32).to_byte())
  let a = bls_plonk_prove(srs, pk, w, seed[:])
  let b = bls_plonk_prove(srs, pk, w, Bytes::make(512, b'\x17')[:])
  assert_true(a != b)
  assert_true(bls_plonk_verify(pk.vk, r.public_inputs(w), a))
  assert_true(bls_plonk_verify(pk.vk, r.public_inputs(w), b))
  assert_eq(bls_plonk_prove(srs, pk, w, seed[:]), a)
}
