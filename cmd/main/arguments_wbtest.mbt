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
