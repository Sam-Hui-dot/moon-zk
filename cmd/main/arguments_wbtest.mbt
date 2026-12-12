///|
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
