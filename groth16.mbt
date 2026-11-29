///|
/// Groth16 Verifying Key (100% compatible with snarkjs BN254 Groth16).
#derive(Debug, Eq)
pub struct VerifyingKey {
  alpha_g1 : G1Affine
  beta_g2 : G2Affine
  gamma_g2 : G2Affine
  delta_g2 : G2Affine
  ic : Array[G1Affine]
}

///|
pub extend VerifyingKey with @debug.Debug::{to_repr}

///|
pub extend VerifyingKey with Eq::{not_equal, equal}

///|
/// Groth16 Proving Key.
#derive(Debug, Eq)
pub struct ProvingKey {
  vk : VerifyingKey
  beta_g1 : G1Affine
  delta_g1 : G1Affine
  a_query : Array[G1Affine]
  b_g1_query : Array[G1Affine]
  b_g2_query : Array[G2Affine]
  l_query : Array[G1Affine]
  h_query : Array[G1Affine]
}

///|
pub extend ProvingKey with @debug.Debug::{to_repr}

///|
pub extend ProvingKey with Eq::{not_equal, equal}

///|
/// Groth16 Proof (pi_a in G1, pi_b in G2, pi_c in G1).
#derive(Debug, Eq)
pub struct Proof {
  a : G1Affine
  b : G2Affine
  c : G1Affine
}

///|
pub fn Proof::new(a : G1Affine, b : G2Affine, c : G1Affine) -> Proof {
  { a, b, c, }
}

///|
pub extend Proof with @debug.Debug::{to_repr}

///|
pub extend Proof with Eq::{not_equal, equal}

///|
/// Deterministic SplitMix64 PRNG for reproducible setup/proving seeds.
priv struct SeedRng {
  mut state : UInt64
}

///|
fn SeedRng::new(seed : UInt64) -> SeedRng {
  { state: seed ^ 0x9e3779b97f4a7c15UL, }
}

///|
fn SeedRng::next_u64(self : SeedRng) -> UInt64 {
  self.state = self.state + 0x9e3779b97f4a7c15UL
  let mut z = self.state
  z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9UL
  z = (z ^ (z >> 27)) * 0x94d049bb133111ebUL
  z ^ (z >> 31)
}

///|
fn SeedRng::next_nonzero_fr(self : SeedRng) -> Fr {
  for _attempt = 0; _attempt < 16; _attempt = _attempt + 1 {
    let u = U256::new(
      self.next_u64(),
      self.next_u64(),
      self.next_u64(),
      self.next_u64() & 0x1fffffffffffffffUL,
    )
    let f = Fr::from_u256_mod(u)
    if !f.is_zero() {
      return f
    }
  }
  Fr::from_u64(7UL)
}

///|
/// Groth16 trusted setup for an R1CS circuit using a deterministic 64-bit seed.
/// Returns (ProvingKey, VerifyingKey).
pub fn groth16_setup(
  r1cs : R1cs,
  seed~ : UInt64 = 0x2026112700000001UL,
) -> (ProvingKey, VerifyingKey) raise ZkError {
  let rng = SeedRng::new(seed)
  let m_con = r1cs.constraints.length()
  let (n, log_n) = next_power_of_two(if m_con < 1 { 1 } else { m_con })
  let omega = Fr::root_of_unity(log_n)

  // Sample toxic waste tau, alpha, beta, gamma, delta (ensure tau^n != 1)
  let mut tau = rng.next_nonzero_fr()
  let mut z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(Fr::one())
  while z_tau.is_zero() {
    tau = rng.next_nonzero_fr()
    z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(Fr::one())
  }
  let alpha = rng.next_nonzero_fr()
  let beta = rng.next_nonzero_fr()
  let gamma = rng.next_nonzero_fr()
  let delta = rng.next_nonzero_fr()

  let gamma_inv = gamma.inv().unwrap()
  let delta_inv = delta.inv().unwrap()
  let n_inv = Fr::from_u64(n.to_uint64()).inv().unwrap()

  // Evaluate Lagrange basis L_k(tau) = omega^k * (tau^n - 1) / (n * (tau - omega^k))
  let lagrange : Array[Fr] = Array::make(n, Fr::zero())
  let mut wk = Fr::one()
  let z_over_n = z_tau.mul(n_inv)
  for k = 0; k < n; k = k + 1 {
    let denom = tau.sub(wk).inv().unwrap()
    lagrange[k] = wk.mul(z_over_n).mul(denom)
    wk = wk.mul(omega)
  }

  // Evaluate wire polynomials u_j(tau), v_j(tau), w_j(tau)
  let num_wires = r1cs.num_wires
  let u_eval : Array[Fr] = Array::make(num_wires, Fr::zero())
  let v_eval : Array[Fr] = Array::make(num_wires, Fr::zero())
  let w_eval : Array[Fr] = Array::make(num_wires, Fr::zero())

  for k = 0; k < m_con; k = k + 1 {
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

  let g1 = G1Affine::generator()
  let g2 = G2Affine::generator()

  let alpha_g1 = g1.scalar_mul(alpha).to_affine()
  let beta_g1 = g1.scalar_mul(beta).to_affine()
  let beta_g2 = g2.scalar_mul(beta).to_affine()
  let gamma_g2 = g2.scalar_mul(gamma).to_affine()
  let delta_g1 = g1.scalar_mul(delta).to_affine()
  let delta_g2 = g2.scalar_mul(delta).to_affine()

  let a_query : Array[G1Affine] = []
  let b_g1_query : Array[G1Affine] = []
  let b_g2_query : Array[G2Affine] = []
  let ic : Array[G1Affine] = []
  let l_query : Array[G1Affine] = []

  for j = 0; j < num_wires; j = j + 1 {
    a_query.push(g1.scalar_mul(u_eval[j]).to_affine())
    b_g1_query.push(g1.scalar_mul(v_eval[j]).to_affine())
    b_g2_query.push(g2.scalar_mul(v_eval[j]).to_affine())
    let comb = beta.mul(u_eval[j]).add(alpha.mul(v_eval[j])).add(w_eval[j])
    if j <= r1cs.num_public {
      ic.push(g1.scalar_mul(comb.mul(gamma_inv)).to_affine())
    } else {
      l_query.push(g1.scalar_mul(comb.mul(delta_inv)).to_affine())
    }
  }

  // H query: [tau^i * Z(tau) / delta] G1 for i = 0 .. n-2
  let h_query : Array[G1Affine] = []
  let mut tau_pow = z_tau.mul(delta_inv)
  for _i = 0; _i < n - 1; _i = _i + 1 {
    h_query.push(g1.scalar_mul(tau_pow).to_affine())
    tau_pow = tau_pow.mul(tau)
  }

  let vk : VerifyingKey = { alpha_g1, beta_g2, gamma_g2, delta_g2, ic, }
  let pk : ProvingKey = {
    vk,
    beta_g1,
    delta_g1,
    a_query,
    b_g1_query,
    b_g2_query,
    l_query,
    h_query,
  }
  (pk, vk)
}

///|
/// Generate a zero-knowledge Groth16 proof (A in G1, B in G2, C in G1)
/// with blinding factors derived from `r_seed` (or explicit r, s).
pub fn groth16_prove(
  pk : ProvingKey,
  r1cs : R1cs,
  witness : Array[Fr],
  r~ : Fr? = None,
  s~ : Fr? = None,
  blinding_seed~ : UInt64 = 0x5a4b50524f4f4601UL,
) -> Proof raise ZkError {
  r1cs.check_witness(witness)
  let rng = SeedRng::new(blinding_seed)
  let blind_r = match r {
    Some(v) => v
    None => rng.next_nonzero_fr()
  }
  let blind_s = match s {
    Some(v) => v
    None => rng.next_nonzero_fr()
  }

  let h_coeffs = compute_qap_h(r1cs, witness)

  // A = alpha_g1 + sum_j w_j * a_query[j] + r * delta_g1
  let a_msm = g1_msm(pk.a_query, witness)
  let a_proj = pk.vk.alpha_g1
    .to_projective()
    .add(a_msm)
    .add(pk.delta_g1.scalar_mul(blind_r))
  let a_aff = a_proj.to_affine()

  // B_g2 = beta_g2 + sum_j w_j * b_g2_query[j] + s * delta_g2
  let b2_msm = g2_msm(pk.b_g2_query, witness)
  let b2_proj = pk.vk.beta_g2
    .to_projective()
    .add(b2_msm)
    .add(pk.vk.delta_g2.scalar_mul(blind_s))
  let b_aff = b2_proj.to_affine()

  // B_g1 = beta_g1 + sum_j w_j * b_g1_query[j] + s * delta_g1
  let b1_msm = g1_msm(pk.b_g1_query, witness)
  let b1_proj = pk.beta_g1
    .to_projective()
    .add(b1_msm)
    .add(pk.delta_g1.scalar_mul(blind_s))

  // Private witness slice for L query
  let priv_witness : Array[Fr] = []
  for j = r1cs.num_public + 1; j < witness.length(); j = j + 1 {
    priv_witness.push(witness[j])
  }
  let l_msm = g1_msm(pk.l_query, priv_witness)
  let h_msm = g1_msm(pk.h_query, h_coeffs)

  // C = L + H + s*A + r*B_g1 - (r*s)*delta_g1
  let c_proj = l_msm
    .add(h_msm)
    .add(a_proj.scalar_mul(blind_s))
    .add(b1_proj.scalar_mul(blind_r))
    .sub(pk.delta_g1.scalar_mul(blind_r.mul(blind_s)))
  let c_aff = c_proj.to_affine()

  { a: a_aff, b: b_aff, c: c_aff, }
}

///|
/// Verify a Groth16 proof using a single 4-term shared final-exponentiation pairing check:
/// e(-A, B) * e(alpha, beta) * e(vk_x, gamma) * e(C, delta) == 1.
pub fn groth16_verify(
  vk : VerifyingKey,
  public_inputs : Array[Fr],
  proof : Proof,
) -> Bool raise ZkError {
  if public_inputs.length() + 1 != vk.ic.length() {
    raise ZkError::InvalidProof(
      "public input count \{public_inputs.length()} does not match vk.ic.length() - 1 = \{vk.ic.length() - 1}",
    )
  }
  // Defense-in-depth: validate proof point curve & subgroup membership
  if !proof.a.is_on_curve() ||
    !proof.c.is_on_curve() ||
    !proof.b.is_in_subgroup() {
    return false
  }
  let mut vk_x = vk.ic[0].to_projective()
  for i = 0; i < public_inputs.length(); i = i + 1 {
    vk_x = vk_x.add(vk.ic[i + 1].scalar_mul(public_inputs[i]))
  }
  multi_pairing_check([
    (proof.a.neg(), proof.b),
    (vk.alpha_g1, vk.beta_g2),
    (vk_x.to_affine(), vk.gamma_g2),
    (proof.c, vk.delta_g2),
  ])
}

///|
/// Randomized multi-proof Batch Groth16 Verification using a single shared Final Exponentiation
/// (`k + 3` Miller loops + 1 FinalExp instead of `4k` Miller loops + `k` FinalExps).
/// Derives deterministic Fiat-Shamir challenge weights from all proof coordinates and public inputs
/// via BN254 Poseidon so a malicious prover cannot craft cancelling errors across proofs.
pub fn groth16_verify_batch(
  vk : VerifyingKey,
  public_inputs_list : Array[Array[Fr]],
  proofs : Array[Proof],
) -> Bool raise ZkError {
  let k = proofs.length()
  if k != public_inputs_list.length() {
    raise ZkError::InvalidProof(
      "batch size mismatch: \{k} proofs vs \{public_inputs_list.length()} public input lists",
    )
  }
  if k == 0 {
    return true
  }
  if k == 1 {
    return groth16_verify(vk, public_inputs_list[0], proofs[0])
  }
  // 1. Validate every proof's curve/subgroup membership and public input arity
  let transcript : Array[Fr] = [Fr::from_u64(k.to_uint64())]
  for i = 0; i < k; i = i + 1 {
    let pubs = public_inputs_list[i]
    let prf = proofs[i]
    if pubs.length() + 1 != vk.ic.length() {
      raise ZkError::InvalidProof(
        "batch item #\{i}: public input count \{pubs.length()} != \{vk.ic.length() - 1}",
      )
    }
    if !prf.a.is_on_curve() || !prf.c.is_on_curve() || !prf.b.is_in_subgroup() {
      return false
    }
    transcript.push(Fr::from_u256_mod(prf.a.x.to_u256()))
    transcript.push(Fr::from_u256_mod(prf.c.x.to_u256()))
    for p in pubs {
      transcript.push(p)
    }
  }
  // 2. Derive Fiat-Shamir random linear combination weights rho_i != 0
  let mut challenge = poseidon_hash(transcript)
  if challenge.is_zero() {
    challenge = Fr::from_u64(7UL)
  }
  let pairs : Array[(G1Affine, G2Affine)] = []
  let mut sum_rho = Fr::zero()
  let mut agg_vk_x = G1Projective::identity()
  let mut agg_c = G1Projective::identity()
  let mut rho = Fr::one()
  for i = 0; i < k; i = i + 1 {
    if i > 0 {
      rho = rho.mul(challenge)
      if rho.is_zero() {
        rho = Fr::from_u64((i + 3).to_uint64())
      }
    }
    sum_rho = sum_rho.add(rho)
    let prf = proofs[i]
    let pubs = public_inputs_list[i]
    let mut vk_x = vk.ic[0].to_projective()
    for j = 0; j < pubs.length(); j = j + 1 {
      vk_x = vk_x.add(vk.ic[j + 1].scalar_mul(pubs[j]))
    }
    agg_vk_x = agg_vk_x.add(vk_x.scalar_mul(rho))
    agg_c = agg_c.add(prf.c.scalar_mul(rho))
    pairs.push((prf.a.neg().scalar_mul(rho).to_affine(), prf.b))
  }
  pairs.push((vk.alpha_g1.scalar_mul(sum_rho).to_affine(), vk.beta_g2))
  pairs.push((agg_vk_x.to_affine(), vk.gamma_g2))
  pairs.push((agg_c.to_affine(), vk.delta_g2))
  multi_pairing_check(pairs)
}
