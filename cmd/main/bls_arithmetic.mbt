///|
fn bls_oracle_encode_parts(parts : Array[Bytes]) -> Json {
  let out = Buffer()
  for part in parts {
    out.write_bytesview(part[:])
  }
  bls_hex_json(out.to_bytes())
}

///|
fn bls_oracle_fp2(input : BytesView) -> @moon-zk.BlsFp2 raise @moon-zk.ZkError {
  @moon-zk.BlsFp2::new(
    @moon-zk.BlsFp::from_be_bytes(input[:48]),
    @moon-zk.BlsFp::from_be_bytes(input[48:]),
  )
}

///|
fn bls_oracle_fp6(input : BytesView) -> @moon-zk.BlsFp6 raise @moon-zk.ZkError {
  @moon-zk.BlsFp6::new(
    bls_oracle_fp2(input[:96]),
    bls_oracle_fp2(input[96:192]),
    bls_oracle_fp2(input[192:]),
  )
}

///|
fn bls_oracle_fp12(
  input : BytesView,
) -> @moon-zk.BlsFp12 raise @moon-zk.ZkError {
  @moon-zk.BlsFp12::new(
    bls_oracle_fp6(input[:288]),
    bls_oracle_fp6(input[288:]),
  )
}

///|
fn bls_oracle_fp2_parts(value : @moon-zk.BlsFp2) -> Array[Bytes] {
  [value.c0.to_be_bytes(), value.c1.to_be_bytes()]
}

///|
fn bls_oracle_fp6_parts(value : @moon-zk.BlsFp6) -> Array[Bytes] {
  [
    ..bls_oracle_fp2_parts(value.c0),
    ..bls_oracle_fp2_parts(value.c1),
    ..bls_oracle_fp2_parts(value.c2),
  ]
}

///|
fn[T : Add + Sub + Mul] bls_oracle_result(
  a : T,
  b : T,
  square : T,
  inverse : T?,
  encode : (T) -> Json,
  extras : Array[Json],
) -> Json {
  Json::array(
    [
      encode(a + b),
      encode(a - b),
      encode(a * b),
      encode(square),
      match inverse {
        Some(value) => encode(value)
        None => Json::null()
      },
      ..extras,
    ],
  )
}

///|
fn bls_oracle_field(
  field : String,
  a : BytesView,
  b : BytesView,
  power : Int32,
) -> Json raise @moon-zk.ZkError {
  let size = match field {
    "fp" => 48
    "fr" => 32
    "fp2" => 96
    "fp6" => 288
    "fp12" => 576
    _ => raise @moon-zk.ZkError::InvalidInput("unknown oracle field")
  }
  if a.length() != size || b.length() != size {
    raise @moon-zk.ZkError::InvalidInput("invalid oracle field length")
  }
  match field {
    "fp" => {
      let a = @moon-zk.BlsFp::from_be_bytes(a)
      let b = @moon-zk.BlsFp::from_be_bytes(b)
      bls_oracle_result(
        a,
        b,
        a.square(),
        a.inv(),
        x => bls_hex_json(x.to_be_bytes()),
        [],
      )
    }
    "fr" => {
      let a = @moon-zk.BlsFr::from_be_bytes(a)
      let b = @moon-zk.BlsFr::from_be_bytes(b)
      bls_oracle_result(
        a,
        b,
        a.square(),
        a.inv(),
        x => bls_hex_json(x.to_be_bytes()),
        [],
      )
    }
    "fp2" => {
      let a = bls_oracle_fp2(a)
      let b = bls_oracle_fp2(b)
      let encode = x => bls_oracle_encode_parts(bls_oracle_fp2_parts(x))
      bls_oracle_result(a, b, a.square(), a.inv(), encode, [
        encode(a.frobenius_map(power)),
      ])
    }
    "fp6" => {
      let a = bls_oracle_fp6(a)
      let b = bls_oracle_fp6(b)
      let encode = x => bls_oracle_encode_parts(bls_oracle_fp6_parts(x))
      bls_oracle_result(a, b, a.square(), a.inv(), encode, [
        encode(a.frobenius_map(power)),
      ])
    }
    _ => {
      let a = bls_oracle_fp12(a)
      let b = bls_oracle_fp12(b)
      let encode = (x : @moon-zk.BlsFp12) => {
        bls_oracle_encode_parts(
          [..bls_oracle_fp6_parts(x.c0), ..bls_oracle_fp6_parts(x.c1)],
        )
      }
      let sparse = a.mul_by_014(b.c0.c0, b.c0.c1, b.c1.c1)
      bls_oracle_result(a, b, a.square(), a.inv(), encode, [
        encode(a.frobenius_map(power)),
        encode(sparse),
      ])
    }
  }
}
