///|
/// snarkjs counts the internal addition results in num_variables, but
/// the external witness contains only num_variables - num_additions wires.
pub struct PlonkZkeyInfo {
  protocol : String
  curve : String
  num_variables : Int32
  num_public : Int32
  domain_size : Int32
  num_additions : Int32
  num_constraints : Int32
}

///|
priv struct PlonkTables[T] {
  info : PlonkZkeyInfo
  order : Array[UInt32]
  additions : Array[(Int32, Int32, T, T)]
  maps : Array[Array[Int32]]
  // Qm..Qc, S1..S3, then L1..Lmax(1,nPublic), each in writeP4 order.
  coefficients : Array[Array[T]]
  extended : Array[Array[T]]
}

///|
fn plonk_sections(data : BytesView) -> Map[UInt32, BytesView] raise ZkError {
  let sections = read_iden3_sections(data, b"zkey", 1U, 14U) catch {
    InvalidInput(message) => raise ZkError::InvalidZkey(message)
    error => raise error
  }
  let protocol = zkey_section(sections, 1U)
  if protocol.length() != 4 || read_u32_le(protocol, 0) != 2U {
    raise ZkError::InvalidZkey("expected PLONK protocol ID 2")
  }
  if read_u32_le(data, 8) != 14U || sections.length() != 14 {
    raise ZkError::InvalidZkey("expected PLONK sections 1 through 14")
  }
  sections
}

///|
fn plonk_dimensions(
  sections : Map[UInt32, BytesView],
  width : Int32,
  curve : String,
  prime : U256,
) -> PlonkZkeyInfo raise ZkError {
  let h = zkey_section(sections, 2U)
  let base = width + 40
  if h.length() != base + 84 + 20 * width ||
    read_u32_le(h, 0) != width.reinterpret_as_uint() ||
    read_u32_le(h, width + 4) != 32U ||
    read_u256_le(h, width + 8) != prime {
    raise ZkError::InvalidZkey("invalid \{curve} PLONK header")
  }
  let vars = read_u32_le(h, base)
  let public = read_u32_le(h, base + 4)
  let n = read_u32_le(h, base + 8)
  let adds = read_u32_le(h, base + 12)
  let gates = read_u32_le(h, base + 16)
  if vars > 0x7fffffffU ||
    adds >= vars ||
    public >= vars - adds ||
    n < 8U ||
    n > 1U << 26 ||
    (n & (n - 1U)) != 0U ||
    gates > n ||
    public > gates ||
    adds > gates - public ||
    (n > 8U && gates <= n / 2U) {
    raise ZkError::InvalidZkey("inconsistent PLONK dimensions")
  }
  // Bound all allocations and Int offsets by actual byte lengths first.
  fn size(id : UInt32, length : UInt64) -> Unit raise ZkError {
    if zkey_section(sections, id).length().to_uint64() != length {
      raise ZkError::InvalidZkey("incorrect PLONK section \{id} length")
    }
  }
  size(3U, adds.to_uint64() * 72UL)
  for id in 4..<7 {
    size(id.reinterpret_as_uint(), gates.to_uint64() * 4UL)
  }
  let p4 = n.to_uint64() * 160UL
  for id in 7..<12 {
    size(id.reinterpret_as_uint(), p4)
  }
  size(12U, p4 * 3UL)
  size(13U, p4 * public.max(1U).to_uint64())
  size(14U, (n.to_uint64() + 6UL) * 2UL * width.to_uint64())
  {
    protocol: "plonk",
    curve,
    num_variables: vars.reinterpret_as_int(),
    num_public: public.reinterpret_as_int(),
    domain_size: n.reinterpret_as_int(),
    num_additions: adds.reinterpret_as_int(),
    num_constraints: gates.reinterpret_as_int(),
  }
}

///|
// PLONK scalars are already Montgomery residues, unlike Groth16 coefficients.
fn[T] plonk_lem(
  data : BytesView,
  offset : Int32,
  prime : U256,
  decode : (U256) -> T,
) -> T raise ZkError {
  let x = read_u256_le(data, offset)
  if x.cmp(prime) >= 0 {
    raise ZkError::InvalidFieldElement("noncanonical PLONK scalar at \{offset}")
  }
  decode(x)
}

///|
fn[T : Eq + Mul + Neg] read_plonk_tables(
  sections : Map[UInt32, BytesView],
  info : PlonkZkeyInfo,
  scalar : (BytesView, Int32) -> T raise ZkError,
  zero : T,
  one : T,
  roots : Array[T],
  k1 : T,
  k2 : T,
  fft4 : (Array[T]) -> Unit,
) -> PlonkTables[T] raise ZkError {
  let n = info.domain_size
  let external = info.num_variables - info.num_additions
  let adds = zkey_section(sections, 3U)
  let additions = []
  for i in 0..<info.num_additions {
    let off = 72 * i
    let a = read_u32_le(adds, off).reinterpret_as_int()
    let b = read_u32_le(adds, off + 4).reinterpret_as_int()
    if a <= 0 || b <= 0 || a >= external + i || b >= external + i {
      raise ZkError::InvalidZkey("invalid PLONK addition operands at \{i}")
    }
    additions.push((a, b, scalar(adds, off + 8), scalar(adds, off + 40)))
  }
  let maps = []
  for id in 4..<7 {
    let data = zkey_section(sections, id.reinterpret_as_uint())
    let wires = []
    for i in 0..<info.num_constraints {
      let wire = read_u32_le(data, 4 * i).reinterpret_as_int()
      if wire < 0 || wire >= info.num_variables {
        raise ZkError::InvalidZkey("invalid PLONK wire in section \{id}")
      }
      wires.push(wire)
    }
    maps.push(wires)
  }
  let coefficients = []
  let extended = []
  for id in 7..<14 {
    let data = zkey_section(sections, id.reinterpret_as_uint())
    for j in 0..<(data.length() / (160 * n)) {
      let base = j * 160 * n
      let poly = []
      let table = Array::make(4 * n, zero)
      for i in 0..<n {
        let x = scalar(data, base + 32 * i)
        poly.push(x)
        table[i] = x
      }
      fft4(table)
      for i in 0..<(4 * n) {
        if scalar(data, base + 32 * (n + i)) != table[i] {
          raise ZkError::InvalidZkey("inconsistent PLONK FFT table \{id}/\{j}")
        }
      }
      if id == 13 {
        for i in 0..<n {
          if table[4 * i] != (if i == j { one } else { zero }) {
            raise ZkError::InvalidZkey("invalid Lagrange polynomial \{j}")
          }
        }
      }
      coefficients.push(poly)
      extended.push(table)
    }
  }
  // snarkjs visits A,B,C in row order, linking each occurrence to its
  // predecessor. Padded cells participate in the wire-zero cycle too.
  let shifts = [one, k1, k2]
  let first : Map[Int32, T] = Map([])
  let last : Map[Int32, T] = Map([])
  let mut next_add = 0
  for i in 0..<n {
    let row = 4 * i
    let padded = i >= info.num_constraints
    let a = if padded { 0 } else { maps[0][i] }
    let b = if padded { 0 } else { maps[1][i] }
    let c = if padded { 0 } else { maps[2][i] }
    for col, wire in [a, b, c] {
      let sigma = extended[5 + col][row]
      match last.get(wire) {
        None => first.set(wire, sigma)
        Some(prev) =>
          if sigma != prev {
            raise ZkError::InvalidZkey("invalid PLONK copy permutation")
          }
      }
      last.set(wire, roots[i] * shifts[col])
    }
    if padded || i < info.num_public {
      let public_gate = !padded
      if (public_gate && (a != i + 1 || b != 0 || c != 0)) ||
        extended[0][row] != zero ||
        extended[1][row] != (if public_gate { one } else { zero }) ||
        extended[2][row] != zero ||
        extended[3][row] != zero ||
        extended[4][row] != zero {
        raise ZkError::InvalidZkey("invalid public or padding row \{i}")
      }
    } else if next_add < additions.length() && c == external + next_add {
      let (left, right, ka, kb) = additions[next_add]
      if a != left ||
        b != right ||
        extended[0][row] != zero ||
        extended[1][row] != -ka ||
        extended[2][row] != -kb ||
        extended[3][row] != one ||
        extended[4][row] != zero {
        raise ZkError::InvalidZkey("inconsistent addition gate \{i}")
      }
      next_add += 1
    } else if a >= external + next_add ||
      b >= external + next_add ||
      c >= external + next_add {
      raise ZkError::InvalidZkey("forward PLONK wire reference")
    }
  }
  if next_add != additions.length() || first != last {
    raise ZkError::InvalidZkey("incomplete PLONK additions or copy cycles")
  }
  {
    info,
    order: sections.keys().to_array(),
    additions,
    maps,
    coefficients,
    extended,
  }
}

///|
// The iden3 witness has ONE at index 0. PLONK maps use index 0 for a
// dummy zero cell, represented by -1 in the native gate evaluator.
fn[T] PlonkTables::wire(self : PlonkTables[T], col : Int32, i : Int32) -> Int32 {
  let w = self.maps[col][i]
  if w == 0 {
    -1
  } else {
    w
  }
}

///|
// Bind exactly the statements being batched. Header includes dimensions,
// curve primes, K1/K2, all eight commitments and tau G2. Hash the checked
// monomial section and each fixed-width coefficient slice in canonical
// order, independent of the physical order of the zkey sections.
fn[T : Mul + Add] plonk_fold_fixed(
  sections : Map[UInt32, BytesView],
  domain : Bytes,
  modulus : U256,
  polys : Array[Array[T]],
  from_scalar : (U256) -> T raise ZkError,
) -> (Array[T], Array[T]) raise ZkError {
  let n = polys[0].length()
  let transcript = Buffer()
  transcript.write_bytesview(domain[:])
  transcript.write_bytesview(zkey_section(sections, 2U))
  transcript.write_bytesview(sha256(zkey_section(sections, 14U))[:])
  for i in 0..<8 {
    let id = (7 + i.min(5)).reinterpret_as_uint()
    let offset = (i - 5).max(0) * 160 * n
    let section = zkey_section(sections, id)
    transcript.write_bytesview(sha256(section[offset:offset + 32 * n])[:])
  }
  let seed = keccak256(transcript.to_bytes()[:])
  let weights = []
  for i in 0..<8 {
    weights.push(from_scalar(plonk_batch_weight(seed, i, modulus)))
  }
  let folded = Array::makei(n, j => polys[0][j] * weights[0])
  for i in 1..<8 {
    for j, x in polys[i] {
      folded[j] += x * weights[i]
    }
  }
  (folded, weights)
}

///|
fn[T, P, Q] write_plonk_key(
  tables : PlonkTables[T],
  width : Int32,
  write_prime : (Buffer) -> Unit,
  r : U256,
  raw : (T) -> U256,
  k1 : T,
  k2 : T,
  fixed : Array[P],
  tau : Q,
  powers : Array[P],
  g1 : (Buffer, P) -> Unit,
  g2 : (Buffer, Q) -> Unit,
) -> BytesView {
  let out = Buffer()
  let info = tables.info
  fn word(x : Int32) -> Unit {
    write_u32_le(out, x.reinterpret_as_uint())
  }
  fn scalar(x : T) -> Unit {
    write_u256_le(out, raw(x))
  }
  out.write_bytesview(b"zkey"[:])
  word(1)
  word(14)
  for id in tables.order {
    write_u32_le(out, id)
    match id {
      1U => {
        write_u64_le(out, 4UL)
        word(2)
      }
      2U => {
        write_u64_le(out, (124 + 21 * width).to_uint64())
        word(width)
        write_prime(out)
        word(32)
        write_u256_le(out, r)
        word(info.num_variables)
        word(info.num_public)
        word(info.domain_size)
        word(info.num_additions)
        word(info.num_constraints)
        scalar(k1)
        scalar(k2)
        for p in fixed {
          g1(out, p)
        }
        g2(out, tau)
      }
      3U => {
        write_u64_le(out, 72UL * info.num_additions.to_uint64())
        for (a, b, ka, kb) in tables.additions {
          word(a)
          word(b)
          scalar(ka)
          scalar(kb)
        }
      }
      4U | 5U | 6U => {
        write_u64_le(out, 4UL * info.num_constraints.to_uint64())
        for w in tables.maps[id.reinterpret_as_int() - 4] {
          word(w)
        }
      }
      14U => {
        write_u64_le(out, (2 * width * powers.length()).to_uint64())
        for p in powers {
          g1(out, p)
        }
      }
      _ => {
        let start = if id == 13U { 8 } else { id.reinterpret_as_int() - 7 }
        let count = if id == 13U {
          info.num_public.max(1)
        } else if id == 12U {
          3
        } else {
          1
        }
        write_u64_le(out, (count * 160 * info.domain_size).to_uint64())
        for i in start..<(start + count) {
          for x in tables.coefficients[i] {
            scalar(x)
          }
          for x in tables.extended[i] {
            scalar(x)
          }
        }
      }
    }
  }
  out.to_bytes()[:]
}
