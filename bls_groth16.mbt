///|
/// Groth16 Verifying Key (snarkjs BLS12-381).
#derive(Debug, Eq)
pub struct BlsVerifyingKey {
  alpha_g1 : BlsG1
  beta_g2 : BlsG2
  gamma_g2 : BlsG2
  delta_g2 : BlsG2
  ic : Array[BlsG1]
}

///|
pub extend BlsVerifyingKey with @debug.Debug::{to_repr}

///|
pub extend BlsVerifyingKey with Eq::{not_equal, equal}

///|
/// Groth16 Proving Key.
#derive(Debug, Eq)
pub struct BlsProvingKey {
  priv vk : BlsVerifyingKey
  priv beta_g1 : BlsG1
  priv delta_g1 : BlsG1
  priv a_query : Array[BlsG1]
  priv b_g1_query : Array[BlsG1]
  priv b_g2_query : Array[BlsG2]
  priv l_query : Array[BlsG1]
  priv h_query : Array[BlsG1]
}

///|
pub extend BlsProvingKey with @debug.Debug::{to_repr}

///|
pub extend BlsProvingKey with Eq::{not_equal, equal}

///|
/// Groth16 proof (pi_a in G1, pi_b in G2, pi_c in G1).
#derive(Debug, Eq)
pub struct BlsProof {
  a : BlsG1
  b : BlsG2
  c : BlsG1
}

///|
pub fn BlsProof::new(a : BlsG1, b : BlsG2, c : BlsG1) -> BlsProof {
  { a, b, c, }
}

///|
pub extend BlsProof with @debug.Debug::{to_repr}

///|
pub extend BlsProof with Eq::{not_equal, equal}

///|
fn ScalarEntropy::next_nonzero_bls_fr(
  self : ScalarEntropy,
) -> BlsFr raise ZkError {
  while self.bytes.length() - self.offset >= 32 {
    let candidate = read_u256_le(self.bytes, self.offset)
    self.offset += 32
    // Rejection sampling on 255 random bits gives uniform nonzero BlsFr elements.
    let u = U256::new(
      candidate.l0,
      candidate.l1,
      candidate.l2,
      candidate.l3 & 0x7fffffffffffffffUL,
    )
    if u != U256::zero() && u.cmp(bls_fr_modulus) < 0 {
      return BlsFr::from_u256(u)
    }
  }
  raise ZkError::InvalidInput("insufficient CSPRNG entropy for scalars")
}

///|
/// Single-party Groth16 setup. Supply fresh secret CSPRNG bytes (2048 recommended).
/// Treat these bytes and the derived scalars as toxic waste. Persist only the keys.
pub fn bls_groth16_setup(
  r1cs : BlsR1cs,
  entropy : BytesView,
) -> (BlsProvingKey, BlsVerifyingKey) raise ZkError {
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  bls_setup_with_scalars(r1cs, () => source.next_nonzero_bls_fr())
}

///|
/// Reproducible setup for tests only. Anyone with the seed can reconstruct the toxic waste.
pub fn bls_groth16_setup_deterministic_for_test(
  r1cs : BlsR1cs,
  seed~ : UInt64,
) -> (BlsProvingKey, BlsVerifyingKey) raise ZkError {
  let rng = SeedRng::new(seed)
  bls_setup_with_scalars(r1cs, () => {
    BlsFr::from_u256_mod(rng.next_nonzero_fr().to_u256())
  })
}

///|
fn bls_setup_with_scalars(
  r1cs : BlsR1cs,
  sample : () -> BlsFr raise ZkError,
) -> (BlsProvingKey, BlsVerifyingKey) raise ZkError {
  let m_con = r1cs.constraints.length() + r1cs.num_public + 1
  r1cs.check_shape()
  let (n, log_n) = r1cs.qap_size()
  let omega = BlsFr::root_of_unity(log_n)

  // Sample toxic waste tau, alpha, beta, gamma, delta (ensure tau^n != 1)
  let mut tau = sample()
  let mut z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(BlsFr::one())
  while z_tau.is_zero() {
    tau = sample()
    z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(BlsFr::one())
  }
  let alpha = sample()
  let beta_fr = sample()
  let gamma = sample()
  let delta = sample()

  let gamma_inv = gamma.inv().unwrap()
  let delta_inv = delta.inv().unwrap()
  let n_inv = BlsFr::from_u64(n.to_uint64()).inv().unwrap()

  // Evaluate Lagrange basis L_k(tau) = omega^k * (tau^n - 1) / (n * (tau - omega^k))
  let powers = bls_fr_powers(omega, m_con)
  let lagrange = powers.map(w => tau.sub(w))
  batch_invert(lagrange, BlsFr::one(), w => w.is_zero(), (a, b) => a.mul(b), w => {
    w.inv()
  })
  let z_over_n = z_tau.mul(n_inv)
  for k in 0..<m_con {
    lagrange[k] = powers[k].mul(z_over_n).mul(lagrange[k])
  }

  // Evaluate wire polynomials u_j(tau), v_j(tau), w_j(tau)
  let num_wires = r1cs.num_wires
  let u_eval : Array[BlsFr] = Array::make(num_wires, BlsFr::zero())
  let v_eval : Array[BlsFr] = Array::make(num_wires, BlsFr::zero())
  let w_eval : Array[BlsFr] = Array::make(num_wires, BlsFr::zero())

  for k in 0..<r1cs.constraints.length() {
    let lk = lagrange[k]
    let con = r1cs.constraints[k]
    for t in con.a.terms {
      u_eval[t.0] = u_eval[t.0].add(t.1.mul(lk))
    }
    for t in con.b.terms {
      v_eval[t.0] = v_eval[t.0].add(t.1.mul(lk))
    }
    for t in con.c.terms {
      w_eval[t.0] = w_eval[t.0].add(t.1.mul(lk))
    }
  }

  for i in 0..<(r1cs.num_public + 1) {
    u_eval[i] += lagrange[r1cs.constraints.length() + i]
  }
  let g1 = BlsG1::generator()
  let g2 = BlsG2::generator()
  let v_scalars = v_eval.map(v => v.to_u256())
  let nonzero_b = v_scalars.iter().filter(v => !v.is_zero()).count()
  let g1_work = 2 * num_wires + nonzero_b + n
  let mul_g1 : (U256) -> BlsG1Projective = if g1_work >= 96 {
    let width = if g1_work >= 4096 {
      8
    } else if g1_work >= 1024 {
      6
    } else {
      4
    }
    fixed_generator_mul(
      g1.to_projective(),
      BlsG1Projective::identity(),
      p => p.double(),
      (a, b) => a.add_mixed(b),
      bls_cell_g1_affine,
      width,
    )
  } else {
    scalar => g1.to_projective().mul_subgroup(scalar)
  }
  let mul_g2 : (U256) -> BlsG2Projective = if nonzero_b >= 32 {
    let width = if nonzero_b >= 2048 {
      7
    } else if nonzero_b >= 512 {
      6
    } else {
      4
    }
    fixed_generator_mul(
      g2.to_projective(),
      BlsG2Projective::identity(),
      p => p.double(),
      (a, b) => a.add_mixed(b),
      bls_g2_batch_to_affine,
      width,
    )
  } else {
    scalar => g2.to_projective().mul_subgroup(scalar)
  }

  let alpha_g1 = mul_g1(alpha.to_u256()).to_affine()
  let beta = beta_fr.to_u256()
  let beta_g1 = mul_g1(beta).to_affine()
  let beta_g2 = mul_g2(beta).to_affine()
  let gamma_g2 = mul_g2(gamma.to_u256()).to_affine()
  let delta = delta.to_u256()
  let delta_g1 = mul_g1(delta).to_affine()
  let delta_g2 = mul_g2(delta).to_affine()

  let a_query = bls_cell_g1_affine(u_eval.map(u => mul_g1(u.to_u256())))
  let b_g1_query = bls_cell_g1_affine(v_scalars.map(mul_g1))
  let b_g2_query = bls_g2_batch_to_affine(v_scalars.map(mul_g2))
  let ic_points : Array[BlsG1Projective] = []
  let l_points : Array[BlsG1Projective] = []
  for j in 0..<num_wires {
    let comb = beta_fr.mul(u_eval[j]).add(alpha.mul(v_eval[j])).add(w_eval[j])
    if j <= r1cs.num_public {
      ic_points.push(mul_g1(comb.mul(gamma_inv).to_u256()))
    } else {
      l_points.push(mul_g1(comb.mul(delta_inv).to_u256()))
    }
  }
  let ic = bls_cell_g1_affine(ic_points)
  let l_query = bls_cell_g1_affine(l_points)

  // H query: [tau^i * Z(tau) / delta] G1 for i = 0 .. n-2
  let mut tau_pow = z_tau.mul(delta_inv)
  let h_points = Array::makei(n - 1, _ => {
    let point = mul_g1(tau_pow.to_u256())
    tau_pow = tau_pow.mul(tau)
    point
  })
  let h_query = bls_cell_g1_affine(h_points)

  let vk : BlsVerifyingKey = { alpha_g1, beta_g2, gamma_g2, delta_g2, ic, }
  let pk : BlsProvingKey = {
    vk,
    beta_g1,
    delta_g1,
    a_query,
    b_g1_query,
    b_g2_query,
    l_query,
    h_query,
  }
  (pk, { ..vk, ic: vk.ic.copy(), })
}

///|
/// Generate a Groth16 proof using fresh secret CSPRNG bytes (2048 recommended).
/// Draw new entropy for each proof. Setup entropy is unnecessary.
pub fn bls_groth16_prove(
  pk : BlsProvingKey,
  r1cs : BlsR1cs,
  witness : Array[BlsFr],
  entropy : BytesView,
) -> BlsProof raise ZkError {
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  let r = source.next_nonzero_bls_fr()
  let s = source.next_nonzero_bls_fr()
  bls_prove_with_blinding(pk, r1cs, witness, r, s)
}

///|
/// Reproducible proof for tests only. Public or reused blinding can expose witness information.
pub fn bls_groth16_prove_deterministic_for_test(
  pk : BlsProvingKey,
  r1cs : BlsR1cs,
  witness : Array[BlsFr],
  blinding_seed~ : UInt64,
) -> BlsProof raise ZkError {
  let rng = SeedRng::new(blinding_seed)
  let r = BlsFr::from_u256_mod(rng.next_nonzero_fr().to_u256())
  let s = BlsFr::from_u256_mod(rng.next_nonzero_fr().to_u256())
  bls_prove_with_blinding(pk, r1cs, witness, r, s)
}

///|
fn bls_prove_with_blinding(
  pk : BlsProvingKey,
  r1cs : BlsR1cs,
  witness : Array[BlsFr],
  blind_r : BlsFr,
  blind_s : BlsFr,
) -> BlsProof raise ZkError {
  let (a_poly, b_poly, c_poly, log_n) = bls_qap_evaluations(r1cs, witness)
  let n = a_poly.length()
  if pk.vk.ic.length() != r1cs.num_public + 1 ||
    pk.a_query.length() != r1cs.num_wires ||
    pk.b_g1_query.length() != r1cs.num_wires ||
    pk.b_g2_query.length() != r1cs.num_wires ||
    pk.l_query.length() != r1cs.num_wires - r1cs.num_public - 1 ||
    pk.h_query.length() != n - 1 {
    raise ZkError::InvalidInput(
      "proving key dimensions do not match the circuit",
    )
  }

  let h_coeffs = bls_qap_quotient(a_poly, b_poly, c_poly, log_n)
  bls_prove_from_queries(pk, witness, h_coeffs, blind_r, blind_s)
}

///|
fn bls_g2_batch_to_affine(points : Array[BlsG2Projective]) -> Array[BlsG2] {
  let inverses = points.map(point => point.z)
  batch_invert(inverses, BlsFp2::one(), z => z.is_zero(), (a, b) => a.mul(b), z => {
    z.inv()
  })
  Array::makei(points.length(), i => {
    let inverse = inverses[i]
    if inverse.is_zero() {
      BlsG2::identity()
    } else {
      let inverse2 = inverse.square()
      {
        x: points[i].x.mul(inverse2),
        y: points[i].y.mul(inverse2.mul(inverse)),
        infinity: false,
      }
    }
  })
}

///|
// Only setup and validated zkey import can construct these private query tables.
fn bls_prove_from_queries(
  pk : BlsProvingKey,
  witness : Array[BlsFr],
  h : Array[BlsFr],
  r : BlsFr,
  s : BlsFr,
) -> BlsProof raise ZkError {
  let a = bls_g1_msm_raw(pk.a_query, witness, subgroup=true)
    .add_mixed(pk.vk.alpha_g1)
    .add(pk.delta_g1.to_projective().mul_subgroup(r.to_u256()))
  let b = bls_g2_msm_raw(pk.b_g2_query, witness, subgroup=true)
    .add_mixed(pk.vk.beta_g2)
    .add(pk.vk.delta_g2.to_projective().mul_subgroup(s.to_u256()))
  // Using the unblinded B1 cancels the duplicate r*s*delta term in C.
  let b1 = bls_g1_msm_raw(pk.b_g1_query, witness, subgroup=true).add_mixed(
    pk.beta_g1,
  )
  let private_wires = witness[pk.vk.ic.length():].to_owned()
  let c = bls_g1_msm_raw(pk.l_query, private_wires, subgroup=true)
    .add(bls_g1_msm_raw(pk.h_query, h, subgroup=true))
    .add(a.mul_subgroup(s.to_u256()))
    .add(b1.mul_subgroup(r.to_u256()))
  { a: a.to_affine(), b: b.to_affine(), c: c.to_affine(), }
}

///|
fn BlsFp::canonical(self : BlsFp) -> Bool {
  self.v.sub_borrow(bls_fp_modulus).borrow != 0UL
}

///|
fn BlsFp2::canonical(self : BlsFp2) -> Bool {
  self.c0.canonical() && self.c1.canonical()
}

///|
fn BlsG1::valid_groth16(self : BlsG1) -> Bool {
  !self.infinity &&
  self.x.canonical() &&
  self.y.canonical() &&
  self.is_on_curve() &&
  self.is_in_subgroup()
}

///|
fn BlsG2::valid_groth16(self : BlsG2) -> Bool {
  !self.infinity &&
  self.x.canonical() &&
  self.y.canonical() &&
  self.is_on_curve() &&
  self.is_in_subgroup()
}

///|
fn BlsProof::is_valid(self : BlsProof) -> Bool {
  self.a.valid_groth16() && self.b.valid_groth16() && self.c.valid_groth16()
}

///|
fn BlsVerifyingKey::is_valid(self : BlsVerifyingKey) -> Bool {
  if self.ic.is_empty() ||
    !self.alpha_g1.valid_groth16() ||
    !self.beta_g2.valid_groth16() ||
    !self.gamma_g2.valid_groth16() ||
    !self.delta_g2.valid_groth16() {
    return false
  }
  for p in self.ic {
    if p != BlsG1::identity() && !p.valid_groth16() {
      return false
    }
  }
  true
}

///|
fn BlsVerifyingKey::check_inputs(
  self : BlsVerifyingKey,
  inputs : Array[BlsFr],
) -> Unit raise ZkError {
  if inputs.length() != self.ic.length() - 1 {
    raise ZkError::InvalidProof("public input count does not match IC")
  }
  for x in inputs {
    if x.v.cmp(bls_fr_modulus) >= 0 {
      raise ZkError::InvalidFieldElement("invalid public scalar")
    }
  }
}

///|
/// Four Miller terms, one final exponentiation. Check membership before any MSM.
pub fn bls_groth16_verify(
  vk : BlsVerifyingKey,
  public_inputs : Array[BlsFr],
  proof : BlsProof,
) -> Bool raise ZkError {
  if !vk.is_valid() || !proof.is_valid() {
    return false
  }
  vk.check_inputs(public_inputs)
  let scalars = [BlsFr::one()]
  scalars.append(public_inputs)
  let x = bls_g1_msm_raw(vk.ic, scalars, subgroup=true).to_affine()
  bls_multi_pairing([
    (proof.a.neg(), proof.b),
    (vk.alpha_g1, vk.beta_g2),
    (x, vk.gamma_g2),
    (proof.c, vk.delta_g2),
  ]).is_one()
}

///|
/// Fiat-Shamir random linear combination for one shared VK. Bind the complete
/// ordered batch before deriving independent nonzero weights by rejection sampling.
pub fn bls_groth16_verify_batch(
  vk : BlsVerifyingKey,
  public_inputs_list : Array[Array[BlsFr]],
  proofs : Array[BlsProof],
) -> Bool raise ZkError {
  if proofs.length() != public_inputs_list.length() {
    raise ZkError::InvalidProof("batch size mismatch")
  }
  if proofs.is_empty() || !vk.is_valid() {
    return false
  }
  let transcript = Buffer()
  transcript.write_bytesview(b"moon-zk BLS12-381 Groth16 batch v1"[:])
  write_u32_le(transcript, proofs.length().reinterpret_as_uint())
  write_u32_le(transcript, vk.ic.length().reinterpret_as_uint())
  transcript.write_bytesview(vk.alpha_g1.to_compressed()[:])
  for q in [vk.beta_g2, vk.gamma_g2, vk.delta_g2] {
    transcript.write_bytesview(q.to_compressed()[:])
  }
  for p in vk.ic {
    transcript.write_bytesview(p.to_compressed()[:])
  }
  for i, proof in proofs {
    vk.check_inputs(public_inputs_list[i])
    if !proof.is_valid() {
      return false
    }
    transcript.write_bytesview(proof.a.to_compressed()[:])
    transcript.write_bytesview(proof.b.to_compressed()[:])
    transcript.write_bytesview(proof.c.to_compressed()[:])
    for x in public_inputs_list[i] {
      transcript.write_bytesview(x.to_be_bytes()[:])
    }
  }
  let seed = sha256(transcript.to_bytes()[:])
  let pairs : Array[(BlsG1, BlsG2)] = []
  let weights = []
  let sums = Array::make(vk.ic.length(), BlsFr::zero())
  for i, proof in proofs {
    let rho = bls_batch_coefficient(seed[:], i)
    weights.push(rho)
    sums[0] += rho
    for j, x in public_inputs_list[i] {
      sums[j + 1] += rho.mul(x)
    }
    pairs.push(
      (
        proof.a.neg().to_projective().mul_subgroup(rho.to_u256()).to_affine(),
        proof.b,
      ),
    )
  }
  pairs.push(
    (
      vk.alpha_g1.to_projective().mul_subgroup(sums[0].to_u256()).to_affine(),
      vk.beta_g2,
    ),
  )
  pairs.push(
    (bls_g1_msm_raw(vk.ic, sums, subgroup=true).to_affine(), vk.gamma_g2),
  )
  pairs.push(
    (
      bls_g1_msm_raw(proofs.map(p => p.c), weights, subgroup=true).to_affine(),
      vk.delta_g2,
    ),
  )
  bls_multi_pairing(pairs).is_one()
}
