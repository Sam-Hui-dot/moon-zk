///|
struct Batch {
  indices : Array[UInt64]
  cells : Array[Bytes]
  proofs : Array[Bytes]
}

///|
/// Only the receiver supplies the expected commitment. Never take it from
/// individual packets, even if their proofs are valid for those commitments.
fn Batch::authenticate(
  self : Batch,
  setup : @zk.BlsKzgSetup,
  expected : Bytes,
) -> Bool raise @zk.ZkError {
  @zk.eip7594_verify_cell_kzg_proof_batch(
    setup,
    Array::make(self.indices.length(), expected),
    self.indices,
    self.cells,
    self.proofs,
  )
}

///|
fn expect_invalid_input(
  setup : @zk.BlsKzgSetup,
  indices : Array[UInt64],
  cells : Array[Bytes],
  label : String,
) -> Unit raise @zk.ZkError {
  ignore(@zk.eip7594_recover_cells_and_kzg_proofs(setup, indices, cells)) catch {
    @zk.ZkError::InvalidInput(reason) => {
      println("PASS \{label} -> InvalidInput (\{reason})")
      return
    }
    e => raise e
  }
  abort("unexpected recovery success for \{label}")
}

///|
fn check_rejections(
  setup : @zk.BlsKzgSetup,
  expected : Bytes,
  received : Batch,
) -> Unit raise @zk.ZkError {
  let { indices, cells, proofs, } = received
  expect_invalid_input(
    setup,
    indices[:63].to_owned(),
    cells[:63].to_owned(),
    "1. only 63 cells",
  )
  let repeated = indices.copy()
  let duplicate = cells.copy()
  repeated[1] = repeated[0]
  duplicate[1] = duplicate[0]
  expect_invalid_input(
    setup, repeated, duplicate, "2. duplicate index in 65 cells",
  )

  // Index 1 is a data cell. Flip a low bit while preserving the zero prefix.
  let changed = cells.copy()
  let bytes = cells[0].to_array()
  bytes[31] = bytes[31] ^ b'\x01'
  changed[0] = Bytes::from_array(bytes)
  let tampered = { ..received, cells: changed, }
  guard !tampered.authenticate(setup, expected) else {
    abort("accepted a modified cell")
  }
  println("PASS 3. one byte changed -> false before recovery")

  // Replace a parity cell and its proof at exactly the same index.
  let blob_b = encode(sample_b)
  let other = @zk.eip4844_blob_to_kzg_commitment(setup, blob_b[:])
  let (cells_b, proofs_b) = @zk.eip7594_compute_cells_and_kzg_proofs(
    setup,
    blob_b[:],
  )
  let last = indices.length() - 1
  let index = indices[last].to_int()
  guard other != expected &&
    cells_b[index] != cells[last] &&
    @zk.eip7594_verify_cell_kzg_proof_batch(
      setup,
      [other],
      [indices[last]],
      [cells_b[index]],
      [proofs_b[index]],
    ) else {
    abort("expected a distinct valid claim for B")
  }
  let mixed : Batch = { indices, cells: cells.copy(), proofs: proofs.copy(), }
  mixed.cells[last] = cells_b[index]
  mixed.proofs[last] = proofs_b[index]
  let claimed = Array::make(indices.length(), expected)
  claimed[last] = other
  guard @zk.eip7594_verify_cell_kzg_proof_batch(
    setup,
    claimed,
    indices,
    mixed.cells,
    mixed.proofs,
  ) else {
    abort("valid multi-commitment control failed")
  }
  guard !mixed.authenticate(setup, expected) else {
    abort("accepted a foreign cell under A")
  }
  println(
    "PASS 4. cell \{index} under B -> true, mixed A/B -> true, A only -> false before recovery",
  )
}

///|
fn main raise {
  let setup = @zk.BlsKzgSetup::from_text(ceremony)
  let start = @bench.monotonic_clock_start()
  let size = sample_a.length()
  let digest = @zk.sha256(sample_a[:])
  let blob = encode(sample_a)
  let expected = @zk.eip4844_blob_to_kzg_commitment(setup, blob[:])
  let (cells, proofs) = @zk.eip7594_compute_cells_and_kzg_proofs(setup, blob[:])
  guard cells.length() == 128 && proofs.length() == 128 else {
    abort("incomplete extended blob")
  }
  // Keep all odd indices plus 64, sorted. Even the length header is lost.
  let indices = Array::makei(64, i => (2 * i + 1).to_uint64())
  indices.insert(32, 64UL)
  let received : Batch = {
    indices,
    cells: indices.map(i => cells[i.to_int()]),
    proofs: indices.map(i => proofs[i.to_int()]),
  }
  guard received.authenticate(setup, expected) else {
    abort("failed authentication under A")
  }
  let recovery = @bench.monotonic_clock_start()
  let (restored, restored_proofs) = @zk.eip7594_recover_cells_and_kzg_proofs(
    setup,
    received.indices,
    received.cells,
  )
  let recovery_ms = @bench.monotonic_clock_end(recovery) / 1000.0
  guard restored == cells && restored_proofs == proofs else {
    abort("recovered cells or proofs differ")
  }
  let output = decode(restored)
  let recovered_digest = @zk.sha256(output[:])
  guard output.length() == size &&
    recovered_digest == digest &&
    output == sample_a else {
    abort("recovered payload differs")
  }
  let positive_ms = @bench.monotonic_clock_end(start) / 1000.0
  println("PASS 65/128 authenticated under A -> 128 identical cells and proofs")
  println(
    "Recovered \{output.length()} bytes SHA-256 \{@zk.bls_encode_hex(recovered_digest[:])}",
  )
  println(
    "Positive path \{positive_ms} ms (including recovery \{recovery_ms} ms, excluding setup load)",
  )
  check_rejections(setup, expected, received)
}
