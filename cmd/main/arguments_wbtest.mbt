///|
#cfg(any(target="wasm", target="native"))
async test "eip197 rejects trailing arguments" {
  let result = Ok(run(["eip197", "empty", "unexpected"])) catch {
    error => Err(error)
  }
  assert_true(
    result is Err(@moon-zk.ZkError::InvalidInput(message)) &&
    message.contains("eip197 <hex_input>"),
  )
}

///|
#cfg(any(target="wasm", target="native"))
async test "inspect rejects an unknown output format" {
  let result = Ok(run(["inspect", "cubic", "--format", "typo"])) catch {
    error => Err(error)
  }
  assert_true(
    result
    is Err(@moon-zk.ZkError::InvalidInput("unknown inspect format: typo")),
  )
}

///|
#cfg(any(target="wasm", target="native"))
async fn expect_invalid_option(args : Array[String], expected : String) -> Unit {
  let result = Ok(run(args)) catch { error => Err(error) }
  assert_true(
    result is Err(@moon-zk.ZkError::InvalidInput(message)) &&
    message == expected,
  )
}

///|
#cfg(any(target="wasm", target="native"))
async test "a following option cannot supply a missing value" {
  expect_invalid_option(
    ["bls-groth16-prove", "cubic", "--out-dir", "--solidity"],
    "--out-dir requires a value",
  )
  expect_invalid_option(
    ["prove", "cubic", "--proving-key", "--local-setup"],
    "--proving-key requires a value",
  )
  expect_invalid_option(
    ["eip7594-cells", "--blob", "--cells-only"],
    "--blob requires a value",
  )
  expect_invalid_option(["setup", "cubic", "--out-dir", "--solidity"], usage)
  assert_eq(next_flag(["--x", "-1"], 0), "-1")
}

///|
#cfg(any(target="wasm", target="native"))
async test "single-value options cannot be repeated" {
  expect_invalid_option(
    [
      "bls-groth16-prove", "cubic", "--out-dir", "a", "--solidity", "--out-dir",
      "b",
    ],
    "duplicate option --out-dir",
  )
  expect_invalid_option(
    ["bls-groth16-prove-zkey", "a.zkey", "--witness", "a", "--witness", "b"],
    "duplicate option --witness",
  )
  expect_invalid_option(
    ["prove", "cubic", "--x", "1", "--x", "2"],
    "duplicate option --x",
  )
  expect_invalid_option(
    ["plonk-prove", "cubic", "--srs", "a", "--srs", "b"],
    "duplicate option --srs",
  )
  expect_invalid_option(
    ["inspect", "cubic", "--format", "json", "--format", "json"],
    "duplicate option --format",
  )
  expect_invalid_option(
    ["bench", "--iters", "1", "--iters", "2"],
    "duplicate option --iters",
  )
}

///|
#cfg(any(target="wasm", target="native"))
async test "BLS Groth16 round trip is limited to file inputs" {
  expect_invalid_option(
    ["bls-groth16-prove", "cubic", "--out-dir", "out", "--check-roundtrip"],
    usage,
  )
  assert_true(
    usage.contains(
      "bls-groth16-prove <cubic|factor|range8|private_product> --out-dir NEW_DIR [--solidity]",
    ),
  )
  assert_true(
    usage.contains(
      "bls-groth16-prove CIRCUIT.r1cs --witness INPUT.wtns --out-dir NEW_DIR [--check-roundtrip]",
    ),
  )
}

///|
test "named circuits reject inputs for a different circuit" {
  let result = Ok(build_named_circuit("cubic", { "val": "173" })) catch {
    error => Err(error)
  }
  assert_true(
    result
    is Err(
      @moon-zk.ZkError::InvalidInput("unexpected input val for circuit cubic"),
    ),
  )
}

///|
test "PeerDAS object rejects rounded cell indices" {
  guard bls_parse_requests(
      "{\"cell_indices\":[127.000000000000001]}",
      reject_duplicate_keys=true,
    )
    is { "cell_indices": [index], .. } else {
    fail("invalid fixture")
  }
  assert_true(
    (Ok(bls_json_cell_index(index)) catch { err => Err(err) }) is Err(_),
  )
}

///|
test "PeerDAS vectors reject rounded cell indices" {
  guard bls_parse_requests(
      "[[\"recover_cells_and_kzg_proofs\",[127.000000000000001],[]]]",
      reject_duplicate_keys=false,
    )
    is [[_, [index], _]] else {
    fail("invalid fixture")
  }
  assert_true(
    (Ok(bls_json_cell_index(index)) catch { err => Err(err) }) is Err(_),
  )
}

///|
test "PeerDAS cell indices accept only integer tokens in 0..127" {
  for i in 0..<128 {
    let value = bls_parse_requests(i.to_string(), reject_duplicate_keys=true)
    assert_eq(bls_json_cell_index(value), i.to_uint64())
  }
  for
    token in [
      "-0", "-1", "128", "18446744073709551616", "0.0", "1e0", "1e-999", "0.1", "\"1\"",
      "true", "null",
    ] {
    let value = bls_parse_requests(token, reject_duplicate_keys=false)
    assert_true(
      (Ok(bls_json_cell_index(value)) catch { err => Err(err) }) is Err(_),
    )
  }
}
