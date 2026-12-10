///|
// One space-delimited vector per line, one canonical hex result per line.
// "-" encodes a missing inverse or a point at infinity.
async fn main {
  let args = @env.args()
  guard args.length() == 2 else { abort("usage: arith_fuzz VECTORS") }
  let source = @fs.read_file(args[1]).text()
  for raw in source.split("\n") {
    let line = raw.trim()
    if !line.is_empty() {
      let row = line.split(" ").map(s => s.to_owned()).collect()
      let result = run_vector(row) catch { e => @zk.error_message(e) }
      println(result)
    }
  }
}

///|
fn run_vector(row : Array[String]) -> String raise @zk.ZkError {
  match row[0] {
    "fp" => fp_result(row)
    "fr" => fr_result(row)
    "fq2" => fq2_result(row)
    "fq6" => fq6_result(row)
    "fq12" => fq12_result(row)
    "g1" => g1_result(row)
    "g2" => g2_result(row)
    "u256" => wide_product_hex(u(row[2]).mul_wide(u(row[3])))
    _ => raise @zk.ZkError::InvalidInput("unknown vector family")
  }
}

///|
fn u(s : String) -> @zk.U256 raise @zk.ZkError {
  @zk.U256::from_hex(s)
}

///|
fn int_arg(s : String) -> Int32 raise @zk.ZkError {
  @string.parse_int(s) catch {
    _ => raise @zk.ZkError::InvalidInput("invalid signed integer: \{s}")
  }
}

///|
fn wide_product_hex(words : FixedArray[UInt64]) -> String {
  let lo = @zk.U256::new(words[0], words[1], words[2], words[3])
  let hi = @zk.U256::new(words[4], words[5], words[6], words[7])
  hi.to_hex() + " " + lo.to_hex()
}

///|
fn raw_reduce(
  lo : @zk.U256,
  hi : @zk.U256,
  m : @zk.U256,
  n0 : UInt64,
) -> @zk.U256 {
  @zk.mont_reduce(
    [lo.l0, lo.l1, lo.l2, lo.l3, hi.l0, hi.l1, hi.l2, hi.l3],
    m,
    n0,
  )
}

///|
fn fp_result(row : Array[String]) -> String raise @zk.ZkError {
  let op = row[1]
  if op == "from_int" {
    return @zk.Fp::from_int(int_arg(row[2])).to_hex()
  }
  let x = u(row[2])
  let m = @zk.fp_modulus
  let n0 = 0x87d20782e4866389UL
  match op {
    "decode" => raw_reduce(x, @zk.U256::zero(), m, n0).to_hex()
    "redc" => raw_reduce(x, u(row[3]), m, n0).to_hex()
    "mont_mul" => @zk.mont_mul(x, u(row[3]), m, n0).to_hex()
    "canonical" =>
      @zk.Fp::from_u256(x).to_hex() catch {
        @zk.ZkError::InvalidFieldElement(_) => "-"
        e => raise e
      }
    _ => {
      let a = @zk.Fp::from_u256(x)
      match op {
        "encode" => a.v.to_hex()
        "add" => a.add(@zk.Fp::from_hex(row[3])).to_hex()
        "sub" => a.sub(@zk.Fp::from_hex(row[3])).to_hex()
        "mul" => a.mul(@zk.Fp::from_hex(row[3])).to_hex()
        "square" => a.square().to_hex()
        "inv" => a.inv().map(v => v.to_hex()).unwrap_or("-")
        "pow" => a.pow(u(row[3])).to_hex()
        _ => raise @zk.ZkError::InvalidInput("unknown field operation")
      }
    }
  }
}

///|
fn fr_result(row : Array[String]) -> String raise @zk.ZkError {
  let op = row[1]
  if op == "from_int" {
    return @zk.Fr::from_int(int_arg(row[2])).to_hex()
  }
  let x = u(row[2])
  let m = @zk.fr_modulus
  let n0 = 0xc2e1f593efffffffUL
  match op {
    "decode" => raw_reduce(x, @zk.U256::zero(), m, n0).to_hex()
    "redc" => raw_reduce(x, u(row[3]), m, n0).to_hex()
    "mont_mul" => @zk.mont_mul(x, u(row[3]), m, n0).to_hex()
    "reduce" => @zk.Fr::from_u256_mod(x).to_hex()
    "canonical" =>
      @zk.Fr::from_u256(x).to_hex() catch {
        @zk.ZkError::InvalidFieldElement(_) => "-"
        e => raise e
      }
    _ => {
      let a = @zk.Fr::from_u256(x)
      match op {
        "encode" => a.v.to_hex()
        "add" => a.add(@zk.Fr::from_hex(row[3])).to_hex()
        "sub" => a.sub(@zk.Fr::from_hex(row[3])).to_hex()
        "mul" => a.mul(@zk.Fr::from_hex(row[3])).to_hex()
        "square" => a.square().to_hex()
        "inv" => a.inv().map(v => v.to_hex()).unwrap_or("-")
        "pow" => a.pow(u(row[3])).to_hex()
        _ => raise @zk.ZkError::InvalidInput("unknown field operation")
      }
    }
  }
}

///|
fn fq2_at(row : Array[String], at : Int32) -> @zk.Fq2 raise @zk.ZkError {
  @zk.Fq2::new(@zk.Fp::from_hex(row[at + 0]), @zk.Fp::from_hex(row[at + 1]))
}

///|
fn fq2_hex(x : @zk.Fq2) -> String {
  x.c0.to_hex() + " " + x.c1.to_hex()
}

///|
fn fq2_result(row : Array[String]) -> String raise @zk.ZkError {
  let a = fq2_at(row, 2)
  match row[1] {
    "mul" => fq2_hex(a.mul(fq2_at(row, 4)))
    "square" => fq2_hex(a.square())
    "inv" => a.inv().map(fq2_hex).unwrap_or("-")
    "frob" => fq2_hex(a.frobenius_map(int_arg(row[4])))
    _ => raise @zk.ZkError::InvalidInput("unknown tower operation")
  }
}

///|
fn fq6_at(row : Array[String], at : Int32) -> @zk.Fq6 raise @zk.ZkError {
  @zk.Fq6::new(fq2_at(row, at + 0), fq2_at(row, at + 2), fq2_at(row, at + 4))
}

///|
fn fq6_hex(x : @zk.Fq6) -> String {
  fq2_hex(x.c0) + " " + fq2_hex(x.c1) + " " + fq2_hex(x.c2)
}

///|
fn fq6_result(row : Array[String]) -> String raise @zk.ZkError {
  let a = fq6_at(row, 2)
  match row[1] {
    "mul" => fq6_hex(a.mul(fq6_at(row, 8)))
    "square" => fq6_hex(a.square())
    "inv" => a.inv().map(fq6_hex).unwrap_or("-")
    "frob" => fq6_hex(a.frobenius_map(int_arg(row[8])))
    _ => raise @zk.ZkError::InvalidInput("unknown tower operation")
  }
}

///|
fn fq12_at(row : Array[String], at : Int32) -> @zk.Fq12 raise @zk.ZkError {
  @zk.Fq12::new(fq6_at(row, at + 0), fq6_at(row, at + 6))
}

///|
fn fq12_hex(x : @zk.Fq12) -> String {
  fq6_hex(x.c0) + " " + fq6_hex(x.c1)
}

///|
fn fq12_result(row : Array[String]) -> String raise @zk.ZkError {
  let a = fq12_at(row, 2)
  match row[1] {
    "mul" => fq12_hex(a.mul(fq12_at(row, 14)))
    "square" => fq12_hex(a.square())
    "inv" => a.inv().map(fq12_hex).unwrap_or("-")
    "frob" => fq12_hex(a.frobenius_map(int_arg(row[14])))
    _ => raise @zk.ZkError::InvalidInput("unknown tower operation")
  }
}

///|
fn g1_at(row : Array[String], at : Int32) -> @zk.G1Affine raise @zk.ZkError {
  @zk.G1Affine::from_xy_or_zero(
    @zk.Fp::from_hex(row[at]),
    @zk.Fp::from_hex(row[at + 1]),
  )
}

///|
fn g1_hex(point : @zk.G1Affine) -> String {
  if point.is_identity() {
    "-"
  } else {
    point.x.to_hex() + " " + point.y.to_hex()
  }
}

///|
fn g1_result(row : Array[String]) -> String raise @zk.ZkError {
  if row[1] == "msm" {
    // A per-vector point table keeps large cases compact and avoids repeated
    // subgroup checks when the same base appears in more than one slot.
    let count = int_arg(row[2])
    let points = []
    for i in 0..<count {
      points.push(g1_at(row, 3 + 2 * i))
    }
    let bases = []
    let scalars = []
    for at = 3 + 2 * count; at < row.length(); at = at + 2 {
      bases.push(points[int_arg(row[at])])
      scalars.push(@zk.Fr::from_hex(row[at + 1]))
    }
    return g1_hex(@zk.g1_msm(bases, scalars).to_affine())
  }
  let p = g1_at(row, 2)
  let q_at = 4
  let result = match row[1] {
    "affine" => p.to_projective()
    "double_affine" => p.to_projective().double()
    "double_jacobian" => p.to_projective().double().double()
    "mixed" => p.to_projective().double().add_mixed(g1_at(row, q_at))
    "add" =>
      p.to_projective().double().add(g1_at(row, q_at).to_projective().double())
    "scalar_affine" => p.scalar_mul(@zk.Fr::from_hex(row[q_at]))
    "scalar_jacobian" =>
      p.to_projective().double().scalar_mul_u256(u(row[q_at]))
    _ => raise @zk.ZkError::InvalidInput("unknown curve operation")
  }
  g1_hex(result.to_affine())
}

///|
fn g2_at(row : Array[String], at : Int32) -> @zk.G2Affine raise @zk.ZkError {
  @zk.G2Affine::from_xy_or_zero(fq2_at(row, at), fq2_at(row, at + 2))
}

///|
fn g2_hex(point : @zk.G2Affine) -> String {
  if point.is_identity() {
    "-"
  } else {
    fq2_hex(point.x) + " " + fq2_hex(point.y)
  }
}

///|
fn g2_result(row : Array[String]) -> String raise @zk.ZkError {
  if row[1] == "msm" {
    // A per-vector point table keeps large cases compact and avoids repeated
    // subgroup checks when the same base appears in more than one slot.
    let count = int_arg(row[2])
    let points = []
    for i in 0..<count {
      points.push(g2_at(row, 3 + 4 * i))
    }
    let bases = []
    let scalars = []
    for at = 3 + 4 * count; at < row.length(); at = at + 2 {
      bases.push(points[int_arg(row[at])])
      scalars.push(@zk.Fr::from_hex(row[at + 1]))
    }
    return g2_hex(@zk.g2_msm(bases, scalars).to_affine())
  }
  let p = g2_at(row, 2)
  let q_at = 6
  let result = match row[1] {
    "affine" => p.to_projective()
    "double_affine" => p.to_projective().double()
    "double_jacobian" => p.to_projective().double().double()
    "mixed" => p.to_projective().double().add_mixed(g2_at(row, q_at))
    "add" =>
      p.to_projective().double().add(g2_at(row, q_at).to_projective().double())
    "scalar_affine" => p.scalar_mul(@zk.Fr::from_hex(row[q_at]))
    "scalar_jacobian" =>
      p.to_projective().double().scalar_mul_u256(u(row[q_at]))
    _ => raise @zk.ZkError::InvalidInput("unknown curve operation")
  }
  g2_hex(result.to_affine())
}
