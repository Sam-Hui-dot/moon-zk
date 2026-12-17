///|
/// Public verifier parameters, compatible with snarkjs PLONK v0.7.4 JSON.
pub struct BlsPlonkVerificationKey {
  power : Int32
  num_public : Int32
  k1 : BlsFr
  k2 : BlsFr
  tau_g2 : BlsG2
  priv fixed_commitments : Array[BlsG1]
}

///|
pub struct BlsPlonkProvingKey {
  vk : BlsPlonkVerificationKey
  priv circuit : BlsPlonkCircuit
  priv fixed_poly : Array[Array[BlsFr]]
  priv domain : PlonkDomain[BlsFr]
}

///|
/// Five-round PLONK proof.
#derive(Eq, Debug)
pub(all) struct BlsPlonkProof {
  a : BlsG1
  b : BlsG1
  c : BlsG1
  z : BlsG1
  t1 : BlsG1
  t2 : BlsG1
  t3 : BlsG1
  wxi : BlsG1
  wxiw : BlsG1
  eval_a : BlsFr
  eval_b : BlsFr
  eval_c : BlsFr
  eval_s1 : BlsFr
  eval_s2 : BlsFr
  eval_zw : BlsFr
}

///|
fn BlsPlonkProof::commitments(self : BlsPlonkProof) -> Array[BlsG1] {
  [
    self.a,
    self.b,
    self.c,
    self.z,
    self.t1,
    self.t2,
    self.t3,
    self.wxi,
    self.wxiw,
  ]
}

///|
fn BlsPlonkProof::evaluations(self : BlsPlonkProof) -> Array[BlsFr] {
  [
    self.eval_a,
    self.eval_b,
    self.eval_c,
    self.eval_s1,
    self.eval_s2,
    self.eval_zw,
  ]
}

///|
/// Circuit preprocessing using monomial powers from a reusable SRS. The
/// three quotient pieces and opening polynomials require degree n + 5.
pub fn bls_plonk_preprocess(
  srs : BlsKzgSrs,
  circuit : BlsPlonkCircuit,
) -> BlsPlonkProvingKey raise ZkError {
  let (n, power) = next_power_of_two(circuit.gate_count().max(8))
  if srs.max_degree() < n + 5 {
    raise ZkError::InvalidInput(
      "PLONK domain \{n} requires SRS degree \{n + 5}",
    )
  }
  let omega = bls_snarkjs_root(power)
  let k1 = BlsFr::multiplicative_generator()
  let k2 = k1.square()
  let columns = circuit.fixed_columns(bls_fr_powers(omega, n), k1, k2)
  let fixed_poly = []
  let fixed_commitments = []
  for evaluations in columns {
    let poly = evaluations.copy()
    bls_ifft_in_place(poly, omega)
    fixed_commitments.push(bls_kzg_commit(srs, poly))
    fixed_poly.push(poly)
  }
  let vk : BlsPlonkVerificationKey = {
    power,
    num_public: circuit.num_public,
    k1,
    k2,
    tau_g2: srs.tau_g2,
    fixed_commitments,
  }
  let forward = bls_fr_powers(bls_snarkjs_root(power + 2), 2 * n)
  let scale = BlsFr::from_int(n).inv().unwrap()
  let extended = fixed_poly.map(poly => {
    plonk_extend(poly, BlsFr::zero(), forward, bls_radix2_fft_in_place)
  })
  extended.push(
    plonk_extend(
      Array::make(n, scale),
      BlsFr::zero(),
      forward,
      bls_radix2_fft_in_place,
    ),
  )
  { vk, circuit, fixed_poly, domain: plonk_domain(extended, forward, scale), }
}

///|
// ffjavascript G1.toRprUncompressed uses two 48-byte big-endian
// coordinates. The canonical affine infinity has two zero limbs.
fn bls_plonk_write_point(t : Buffer, p : BlsG1) -> Unit {
  t.write_bytesview(p.x.to_be_bytes()[:])
  t.write_bytesview(p.y.to_be_bytes()[:])
}

///|
fn bls_plonk_hash(scalars : Array[BlsFr], points : Array[BlsG1]) -> BlsFr {
  let t = Buffer()
  for scalar in scalars {
    t.write_bytesview(scalar.to_be_bytes()[:])
  }
  for point in points {
    bls_plonk_write_point(t, point)
  }
  BlsFr::from_u256_mod(try! U256::from_be_bytes(keccak256(t.to_bytes()[:])[:]))
}

///|
fn bls_plonk_beta(
  vk : BlsPlonkVerificationKey,
  public : Array[BlsFr],
  wires : Array[BlsG1],
) -> BlsFr {
  let t = Buffer()
  for point in vk.fixed_commitments {
    bls_plonk_write_point(t, point)
  }
  for scalar in public {
    t.write_bytesview(scalar.to_be_bytes()[:])
  }
  for point in wires {
    bls_plonk_write_point(t, point)
  }
  BlsFr::from_u256_mod(try! U256::from_be_bytes(keccak256(t.to_bytes()[:])[:]))
}

///|
fn bls_plonk_blind(
  poly : Array[BlsFr],
  masks : ArrayView[BlsFr],
) -> Array[BlsFr] {
  let result = poly.copy()
  for i, mask in masks {
    result[i] -= mask
    result.push(mask)
  }
  result
}

///|
fn bls_plonk_grand_product(
  pk : BlsPlonkProvingKey,
  wires : Array[Array[BlsFr]],
  omega : BlsFr,
  beta : BlsFr,
  gamma : BlsFr,
) -> Array[BlsFr] raise ZkError {
  let n = wires[0].length()
  let numerator = Array::make(n, BlsFr::one())
  let denominator = Array::make(n, BlsFr::one())
  let shifts = [BlsFr::one(), pk.vk.k1, pk.vk.k2]
  let mut beta_x = beta
  for row in 0..<n {
    for col in 0..<3 {
      let val = wires[col][row] + gamma
      numerator[row] *= val + beta_x * shifts[col]
      denominator[row] *= val + beta * pk.domain.extended[5 + col][4 * row]
    }
    if denominator[row].is_zero() {
      raise ZkError::InvalidProof("degenerate permutation challenge; reblind")
    }
    beta_x *= omega
  }
  batch_invert(
    denominator,
    BlsFr::one(),
    BlsFr::is_zero,
    BlsFr::mul,
    BlsFr::inv,
  )
  let z = Array::make(n, BlsFr::one())
  let mut acc = BlsFr::one()
  for row in 0..<n {
    z[row] = acc
    acc *= numerator[row] * denominator[row]
  }
  if acc != BlsFr::one() {
    raise ZkError::UnsatisfiedConstraint("PLONK permutation product")
  }
  z
}

///|
priv struct BlsPlonkQuotient {
  n : Int32
  domain : PlonkDomain[BlsFr]
  vk : BlsPlonkVerificationKey
  fixed_poly : Array[Array[BlsFr]]
  wires : Array[Array[BlsFr]]
  z : Array[BlsFr]
  public : Array[BlsFr]
  beta : BlsFr
  gamma : BlsFr
  alpha : BlsFr
}

///|
fn BlsPlonkQuotient::compute(
  self : BlsPlonkQuotient,
  omega : BlsFr,
) -> Array[BlsFr] raise ZkError {
  let n = self.n
  let size = 4 * n
  let d = self.domain
  let fixed = d.extended
  fn evaluate4(poly : Array[BlsFr]) -> Array[BlsFr] {
    plonk_extend(poly, BlsFr::zero(), d.forward, bls_radix2_fft_in_place)
  }
  let wires = self.wires.map(evaluate4)
  let zs = evaluate4(self.z)
  let alpha2 = self.alpha.square()
  // L_j(X) = L_0(omega^(-j) X). For many signals use one FFT
  // instead of a quadratic sum of rotations.
  let sparse = self.public.length() <= 8
  let pi = if sparse {
    []
  } else {
    let coeff = Array::make(n, BlsFr::zero())
    for i, value in self.public {
      coeff[i] = -value
    }
    bls_radix2_fft_in_place(coeff, d.inverse)
    for i in 0..<n {
      coeff[i] *= d.scale
    }
    evaluate4(coeff)
  }
  let result = Array::make(size, BlsFr::zero())
  for i in 0..<size {
    // The numerator vanishes on H by the checked gate, permutation
    // and boundary identities. Only evaluate on the other three cosets.
    if i % 4 == 0 {
      continue
    }
    let x = if i < 2 * n { d.forward[i] } else { -d.forward[i - 2 * n] }
    let mut public_term = BlsFr::zero()
    if sparse {
      for j, value in self.public {
        public_term -= value * fixed[8][(i + size - 4 * j) % size]
      }
    } else {
      public_term = pi[i]
    }
    let a = wires[0][i]
    let b = wires[1][i]
    let c = wires[2][i]
    let z = zs[i]
    let z_omega = zs[(i + 4) % size]
    let gate = fixed[0][i] * a * b +
      fixed[1][i] * a +
      fixed[2][i] * b +
      fixed[3][i] * c +
      fixed[4][i] +
      public_term
    let ax = a + self.gamma
    let bx = b + self.gamma
    let cx = c + self.gamma
    let beta_x = self.beta * x
    let identity = (ax + beta_x) *
      (bx + beta_x * self.vk.k1) *
      (cx + beta_x * self.vk.k2)
    let perm = (ax + self.beta * fixed[5][i]) *
      (bx + self.beta * fixed[6][i]) *
      (cx + self.beta * fixed[7][i])
    let boundary = alpha2 * fixed[8][i] * (z - BlsFr::one())
    result[i] = gate + self.alpha * (identity * z - perm * z_omega) + boundary
  }
  let high = plonk_high_terms(
    self.wires,
    self.z,
    self.fixed_poly,
    omega,
    d.inverse[1],
    self.beta,
    self.alpha,
    BlsFr::zero(),
  )
  // Reverse frequencies to reuse the forward twiddles for interpolation.
  for i in 1..<(2 * n) {
    let tmp = result[i]
    result[i] = result[size - i]
    result[size - i] = tmp
  }
  bls_radix2_fft_in_place(result, d.forward)
  plonk_divide_vanishing(
    result,
    high,
    BlsFr::from_int(size).inv().unwrap(),
    BlsFr::zero(),
  )
}

///|
priv struct BlsPlonkLinearization {
  weights : Array[BlsFr]
  r0 : BlsFr
}

///|
fn bls_plonk_linearize(
  vk : BlsPlonkVerificationKey,
  public : Array[BlsFr],
  omega : BlsFr,
  beta : BlsFr,
  gamma : BlsFr,
  alpha : BlsFr,
  xi : BlsFr,
  evals : Array[BlsFr],
) -> BlsPlonkLinearization raise ZkError {
  let n = 1 << vk.power
  let xin = xi.pow(U256::from_u64(n.to_uint64()))
  let zh = xin - BlsFr::one()
  if xi.is_zero() || zh.is_zero() {
    raise ZkError::InvalidProof("degenerate PLONK evaluation challenge")
  }
  let roots = bls_fr_powers(omega, public.length().max(1))
  let lagrange = roots.map(w => xi - w)
  batch_invert(lagrange, BlsFr::one(), BlsFr::is_zero, BlsFr::mul, BlsFr::inv)
  let zh_over_n = zh * BlsFr::from_int(n).inv().unwrap()
  let mut pi = BlsFr::zero()
  for i, p in public {
    pi -= p * roots[i] * lagrange[i] * zh_over_n
  }
  let l1_alpha2 = lagrange[0] * zh_over_n * alpha.square()
  let a = evals[0]
  let b = evals[1]
  let c = evals[2]
  let beta_xi = beta * xi
  let identity = (a + beta_xi + gamma) *
    (b + beta_xi * vk.k1 + gamma) *
    (c + beta_xi * vk.k2 + gamma)
  let shifted = alpha *
    evals[5] *
    (a + beta * evals[3] + gamma) *
    (b + beta * evals[4] + gamma)
  {
    weights: [
      a * b,
      a,
      b,
      c,
      BlsFr::one(),
      alpha * identity + l1_alpha2,
      -beta * shifted,
      -zh,
      -zh * xin,
      -zh * xin.square(),
    ],
    r0: pi - shifted * (c + gamma) - l1_alpha2,
  }
}

///|
fn bls_plonk_add_scaled(
  target : Array[BlsFr],
  source : Array[BlsFr],
  scale : BlsFr,
) -> Unit {
  for i, coeff in source {
    target[i] += coeff * scale
  }
}

///|
/// Produce a blinded proof from an R1CS witness. Supply fresh OS CSPRNG
/// entropy (2048 bytes recommended) for every invocation.
pub fn bls_plonk_prove(
  srs : BlsKzgSrs,
  pk : BlsPlonkProvingKey,
  witness : Array[BlsFr],
  entropy : BytesView,
) -> BlsPlonkProof raise ZkError {
  let random : ScalarEntropy = { bytes: entropy, offset: 0, }
  let masks : Array[BlsFr] = []
  for _ in 0..<11 {
    masks.push(random.next_nonzero_bls_fr())
  }
  let vk = pk.vk
  let power = vk.power
  let n = 1 << power
  if srs.max_degree() < n + 5 || srs.tau_g2 != vk.tau_g2 {
    raise ZkError::InvalidInput("SRS does not match the PLONK proving key")
  }
  let omega = bls_snarkjs_root(power)
  let (wires_eval, public) = pk.circuit.fill_wires(witness, n)
  // 1. Commit to the three blinded witness polynomials.
  let wires = []
  let wire_points = []
  fn interpolate(a : Array[BlsFr]) -> Unit {
    bls_radix2_fft_in_place(a, pk.domain.inverse)
    for i in 0..<n {
      a[i] *= pk.domain.scale
    }
  }
  for i, table in wires_eval {
    let poly = table.copy()
    interpolate(poly)
    let blinded = bls_plonk_blind(poly, masks[2 * i:2 * i + 2])
    wires.push(blinded)
    wire_points.push(bls_kzg_commit_projective(srs, blinded))
  }
  let wire_commitments = bls_cell_g1_affine(wire_points)
  // 2. Commit to the blinded permutation grand product.
  let beta = bls_plonk_beta(vk, public, wire_commitments)
  let gamma = bls_plonk_hash([beta], [])
  let z_eval = bls_plonk_grand_product(pk, wires_eval, omega, beta, gamma)
  interpolate(z_eval)
  let z = bls_plonk_blind(z_eval, masks[6:9])
  // Z must be affine before alpha, long before either opening exists.
  let z_commit = bls_kzg_commit(srs, z)
  // 3. Split and blind the quotient with cancellation across boundaries.
  let alpha = bls_plonk_hash([beta, gamma], [z_commit])
  let q : BlsPlonkQuotient = {
    n,
    domain: pk.domain,
    vk,
    fixed_poly: pk.fixed_poly,
    wires,
    z,
    public,
    beta,
    gamma,
    alpha,
  }
  let quotient = q.compute(omega)
  let t1 = quotient[:n].to_owned()
  let t2 = quotient[n:2 * n].to_owned()
  let t3 = quotient[2 * n:3 * n + 6].to_owned()
  t1.push(masks[9])
  t2[0] -= masks[9]
  t2.push(masks[10])
  t3[0] -= masks[10]
  let ts = bls_cell_g1_affine(
    [t1, t2, t3].map(poly => bls_kzg_commit_projective(srs, poly)),
  )
  // 4. Evaluate the five same-point queries and the shifted grand product.
  let xi = bls_plonk_hash([alpha], ts)
  let queries = [
    wires[0],
    wires[1],
    wires[2],
    pk.fixed_poly[5],
    pk.fixed_poly[6],
  ]
  let evals = queries.map(poly => bls_polynomial_evaluate(poly, xi))
  let (shifted, zw) = bls_kzg_open_projective(srs, z, xi * omega)
  evals.push(zw)
  // 5. Open the linearization and five queries in one same-point batch.
  let linear = bls_plonk_linearize(
    vk, public, omega, beta, gamma, alpha, xi, evals,
  )
  let r = Array::make(n + 6, BlsFr::zero())
  r[0] = linear.r0
  let parts = [
    pk.fixed_poly[0],
    pk.fixed_poly[1],
    pk.fixed_poly[2],
    pk.fixed_poly[3],
    pk.fixed_poly[4],
    z,
    pk.fixed_poly[7],
    t1,
    t2,
    t3,
  ]
  for i, poly in parts {
    bls_plonk_add_scaled(r, poly, linear.weights[i])
  }
  let v = bls_plonk_hash([xi, ..evals], [])
  let mut weight = v
  for i, query in queries {
    bls_plonk_add_scaled(r, query, weight)
    r[0] -= weight * evals[i]
    weight *= v
  }
  let (open, value) = bls_kzg_open_projective(srs, r, xi)
  if !value.is_zero() {
    raise ZkError::InvalidProof(
      "nonzero PLONK linearization at evaluation challenge",
    )
  }
  let openings = bls_cell_g1_affine([open, shifted])
  {
    a: wire_commitments[0],
    b: wire_commitments[1],
    c: wire_commitments[2],
    z: z_commit,
    t1: ts[0],
    t2: ts[1],
    t3: ts[2],
    wxi: openings[0],
    wxiw: openings[1],
    eval_a: evals[0],
    eval_b: evals[1],
    eval_c: evals[2],
    eval_s1: evals[3],
    eval_s2: evals[4],
    eval_zw: evals[5],
  }
}

///|
fn BlsPlonkVerificationKey::check(
  self : BlsPlonkVerificationKey,
) -> Unit raise ZkError {
  if self.power < 3 ||
    self.power > 26 ||
    self.num_public < 0 ||
    self.num_public > 1 << self.power ||
    self.fixed_commitments.length() != 8 ||
    !self.k1.canonical() ||
    !self.k2.canonical() ||
    !self.tau_g2.valid_tau() {
    raise ZkError::InvalidProof("invalid PLONK verification key")
  }
  for point in self.fixed_commitments {
    if !point.valid_commitment() {
      raise ZkError::InvalidProof("invalid PLONK fixed commitment")
    }
  }
  let n = U256::from_u64(1UL << self.power)
  let k1n = self.k1.pow(n)
  let k2n = self.k2.pow(n)
  if k1n.is_zero() ||
    k2n.is_zero() ||
    k1n == k2n ||
    k1n == BlsFr::one() ||
    k2n == BlsFr::one() {
    raise ZkError::InvalidProof("overlapping PLONK permutation cosets")
  }
}

///|
/// Check a proof against a trusted, circuit-specific verification key.
pub fn bls_plonk_verify(
  vk : BlsPlonkVerificationKey,
  public : Array[BlsFr],
  proof : BlsPlonkProof,
) -> Bool {
  bls_plonk_verify_checked(vk, public, proof) catch {
    _ => false
  }
}

///|
fn bls_plonk_verify_checked(
  vk : BlsPlonkVerificationKey,
  public : Array[BlsFr],
  proof : BlsPlonkProof,
) -> Bool raise ZkError {
  let (points, weights, u) = bls_plonk_equation(vk, public, proof)
  let lhs = bls_g1_msm_raw(points, weights, subgroup=true)
  let rhs = proof.wxi.to_projective() +
    proof.wxiw.to_projective().mul_subgroup(u.to_u256())
  let pair = bls_cell_g1_affine([lhs, rhs.neg()])
  bls_multi_pairing([(pair[0], BlsG2::generator()), (pair[1], vk.tau_g2)]).is_one()
}

///|
// Return the unscaled MSM for P and the coefficient u for
// Q = -Wxi - u*Wxiw. Single and batch verification share all checks.
fn bls_plonk_equation(
  vk : BlsPlonkVerificationKey,
  public : Array[BlsFr],
  proof : BlsPlonkProof,
) -> (Array[BlsG1], Array[BlsFr], BlsFr) raise ZkError {
  vk.check()
  if public.length() != vk.num_public {
    raise ZkError::InvalidProof("invalid PLONK item")
  }
  for x in public {
    if !x.canonical() {
      raise ZkError::InvalidProof("invalid PLONK item")
    }
  }
  for x in proof.evaluations() {
    if !x.canonical() {
      raise ZkError::InvalidProof("invalid PLONK item")
    }
  }
  for point in proof.commitments() {
    if !point.valid_commitment() {
      raise ZkError::InvalidProof("invalid PLONK item")
    }
  }
  let omega = bls_snarkjs_root(vk.power)
  let beta = bls_plonk_beta(vk, public, [proof.a, proof.b, proof.c])
  let gamma = bls_plonk_hash([beta], [])
  let alpha = bls_plonk_hash([beta, gamma], [proof.z])
  let xi = bls_plonk_hash([alpha], [proof.t1, proof.t2, proof.t3])
  let evals = proof.evaluations()
  let linear = bls_plonk_linearize(
    vk, public, omega, beta, gamma, alpha, xi, evals,
  )
  let v = bls_plonk_hash([xi, ..evals], [])
  let u = bls_plonk_hash([], [proof.wxi, proof.wxiw])
  let fixed = vk.fixed_commitments
  let points = [
    fixed[0],
    fixed[1],
    fixed[2],
    fixed[3],
    fixed[4],
    proof.z,
    fixed[7],
    proof.t1,
    proof.t2,
    proof.t3,
    proof.a,
    proof.b,
    proof.c,
    fixed[5],
    fixed[6],
    proof.wxi,
    proof.wxiw,
    BlsG1::generator(),
  ]
  let weights = linear.weights
  weights[5] += u
  let mut value = -linear.r0 + u * proof.eval_zw
  let mut weight = v
  for i in 0..<5 {
    weights.push(weight)
    value += weight * evals[i]
    weight *= v
  }
  weights.push(xi)
  weights.push(xi * omega * u)
  weights.push(-value)
  (points, weights, u)
}

///|
/// Verify a nonempty ordered batch against trusted circuit keys.
/// Different circuits may share one tau_g2. Mixed tau_g2 is rejected.
pub fn bls_plonk_verify_batch(
  items : Array[(BlsPlonkVerificationKey, Array[BlsFr], BlsPlonkProof)],
) -> Bool {
  bls_plonk_batch_checked(items) catch {
    _ => false
  }
}

///|
fn bls_plonk_batch_checked(
  items : Array[(BlsPlonkVerificationKey, Array[BlsFr], BlsPlonkProof)],
) -> Bool raise ZkError {
  if items.is_empty() {
    return false
  }
  let tau = items[0].0.tau_g2
  let transcript = Buffer()
  transcript.write_bytesview(b"moon-zk/plonk-batch/bls12381/v1"[:])
  write_u32_le(transcript, items.length().reinterpret_as_uint())
  let equations = []
  for (vk, public, proof) in items {
    if vk.tau_g2 != tau {
      return false
    }
    equations.push(bls_plonk_equation(vk, public, proof))
    let key = Buffer()
    write_u32_le(key, vk.power.reinterpret_as_uint())
    write_u32_le(key, vk.num_public.reinterpret_as_uint())
    key.write_bytesview(vk.k1.to_be_bytes()[:])
    key.write_bytesview(vk.k2.to_be_bytes()[:])
    key.write_bytesview(vk.tau_g2.to_compressed()[:])
    for p in vk.fixed_commitments {
      key.write_bytesview(p.to_compressed()[:])
    }
    transcript.write_bytesview(keccak256(key.to_bytes()[:])[:])
    write_u32_le(transcript, public.length().reinterpret_as_uint())
    for x in public {
      transcript.write_bytesview(x.to_be_bytes()[:])
    }
    for p in proof.commitments() {
      transcript.write_bytesview(p.to_compressed()[:])
    }
    for x in proof.evaluations() {
      transcript.write_bytesview(x.to_be_bytes()[:])
    }
  }
  // Distribute rho over the two linear combinations before either MSM.
  let seed = keccak256(transcript.to_bytes()[:])
  let left = []
  let ls = []
  let right = []
  let rs = []
  for i, eq in equations {
    let (points, weights, u) = eq
    let rho = BlsFr::from_u256(plonk_batch_weight(seed, i, bls_fr_modulus))
    for j, p in points {
      left.push(p)
      ls.push(rho * weights[j])
    }
    right.push(items[i].2.wxi)
    right.push(items[i].2.wxiw)
    rs.push(-rho)
    rs.push(-rho * u)
  }
  let p = bls_g1_msm_raw(left, ls, subgroup=true).to_affine()
  let q = bls_g1_msm_raw(right, rs, subgroup=true).to_affine()
  bls_multi_pairing([(p, BlsG2::generator()), (q, tau)]).is_one()
}
