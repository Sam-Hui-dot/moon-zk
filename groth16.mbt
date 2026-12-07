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
priv struct ScalarEntropy {
  bytes : BytesView
  mut offset : Int32
}

///|
fn ScalarEntropy::next_nonzero_fr(self : ScalarEntropy) -> Fr raise ZkError {
  while self.bytes.length() - self.offset >= 32 {
    let candidate = read_u256_le(self.bytes, self.offset)
    self.offset += 32
    // Rejection sampling on 254 random bits gives uniform nonzero Fr elements.
    let u = U256::new(
      candidate.l0,
      candidate.l1,
      candidate.l2,
      candidate.l3 & 0x3fffffffffffffffUL,
    )
    if u != U256::zero() && u.cmp(fr_modulus) < 0 {
      return Fr::from_u256(u)
    }
  }
  raise ZkError::InvalidInput("insufficient CSPRNG entropy for Groth16 scalars")
}

///|
/// Single-party Groth16 setup. Supply fresh secret CSPRNG bytes (2048 recommended).
/// Treat these bytes and the derived scalars as toxic waste. Persist only the keys.
pub fn groth16_setup(
  r1cs : R1cs,
  entropy : BytesView,
) -> (ProvingKey, VerifyingKey) raise ZkError {
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  setup_with_scalars(r1cs, () => source.next_nonzero_fr())
}

///|
/// Reproducible setup for tests only. Anyone with the seed can reconstruct the toxic waste.
pub fn groth16_setup_deterministic_for_test(
  r1cs : R1cs,
  seed~ : UInt64,
) -> (ProvingKey, VerifyingKey) raise ZkError {
  let rng = SeedRng::new(seed)
  setup_with_scalars(r1cs, () => rng.next_nonzero_fr())
}

///|
// A Groth16 setup multiplies the same two generators by many scalars. Share
// tables of [digit * 16^window]G across all of the queries in that setup.
fn[P] fixed_generator_mul(
  generator : P,
  identity : P,
  add : (P, P) -> P,
  double : (P) -> P,
) -> (Fr) -> P {
  let mut base = generator
  let windows = Array::makei(64, _ => {
    let digits = FixedArray::make(16, identity)
    digits[1] = base
    for digit in 2..<16 {
      digits[digit] = add(digits[digit - 1], base)
    }
    base = double(double(double(double(base))))
    digits
  })
  scalar => {
    let raw = scalar.to_u256()
    let limbs = [raw.l0, raw.l1, raw.l2, raw.l3]
    let mut result = identity
    for i, limb in limbs {
      for window in 0..<16 {
        let digit = ((limb >> (window * 4)) & 0xfUL).to_int()
        if digit != 0 {
          result = add(result, windows[i * 16 + window][digit])
        }
      }
    }
    result
  }
}

///|
fn setup_with_scalars(
  r1cs : R1cs,
  sample : () -> Fr raise ZkError,
) -> (ProvingKey, VerifyingKey) raise ZkError {
  let m_con = r1cs.constraints.length()
  r1cs.check_shape()
  let (n, log_n) = qap_domain_size(m_con)
  let omega = Fr::root_of_unity(log_n)

  // Sample toxic waste tau, alpha, beta, gamma, delta (ensure tau^n != 1)
  let mut tau = sample()
  let mut z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(Fr::one())
  while z_tau.is_zero() {
    tau = sample()
    z_tau = tau.pow(U256::from_u64(n.to_uint64())).sub(Fr::one())
  }
  let alpha = sample()
  let beta = sample()
  let gamma = sample()
  let delta = sample()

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
  let mul_g1 = if num_wires >= 32 || n >= 64 {
    fixed_generator_mul(
      g1.to_projective(),
      G1Projective::identity(),
      (a, b) => a.add(b),
      p => p.double(),
    )
  } else {
    scalar => g1.scalar_mul(scalar)
  }
  let mul_g2 = if num_wires >= 32 {
    fixed_generator_mul(
      g2.to_projective(),
      G2Projective::identity(),
      (a, b) => a.add(b),
      p => p.double(),
    )
  } else {
    scalar => g2.scalar_mul(scalar)
  }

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
    a_query.push(mul_g1(u_eval[j]).to_affine())
    b_g1_query.push(mul_g1(v_eval[j]).to_affine())
    b_g2_query.push(mul_g2(v_eval[j]).to_affine())
    let comb = beta.mul(u_eval[j]).add(alpha.mul(v_eval[j])).add(w_eval[j])
    if j <= r1cs.num_public {
      ic.push(mul_g1(comb.mul(gamma_inv)).to_affine())
    } else {
      l_query.push(mul_g1(comb.mul(delta_inv)).to_affine())
    }
  }

  // H query: [tau^i * Z(tau) / delta] G1 for i = 0 .. n-2
  let h_query : Array[G1Affine] = []
  let mut tau_pow = z_tau.mul(delta_inv)
  for _i = 0; _i < n - 1; _i = _i + 1 {
    h_query.push(mul_g1(tau_pow).to_affine())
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
/// Generate a Groth16 proof using fresh secret CSPRNG bytes (2048 recommended).
/// Draw new entropy for each proof. Setup entropy is unnecessary.
pub fn groth16_prove(
  pk : ProvingKey,
  r1cs : R1cs,
  witness : Array[Fr],
  entropy : BytesView,
) -> Proof raise ZkError {
  let source : ScalarEntropy = { bytes: entropy, offset: 0, }
  let r = source.next_nonzero_fr()
  let s = source.next_nonzero_fr()
  prove_with_blinding(pk, r1cs, witness, r, s)
}

///|
/// Reproducible proof for tests only. Public or reused blinding can expose witness information.
pub fn groth16_prove_deterministic_for_test(
  pk : ProvingKey,
  r1cs : R1cs,
  witness : Array[Fr],
  blinding_seed~ : UInt64,
) -> Proof raise ZkError {
  let rng = SeedRng::new(blinding_seed)
  let r = rng.next_nonzero_fr()
  let s = rng.next_nonzero_fr()
  prove_with_blinding(pk, r1cs, witness, r, s)
}

///|
fn prove_with_blinding(
  pk : ProvingKey,
  r1cs : R1cs,
  witness : Array[Fr],
  blind_r : Fr,
  blind_s : Fr,
) -> Proof raise ZkError {
  r1cs.check_witness(witness)
  let (n, _) = qap_domain_size(r1cs.constraints.length())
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

  let h_coeffs = compute_qap_h_satisfied(r1cs, witness)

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
fn append_fp_to_transcript(transcript : Array[Fr], coordinate : Fp) -> Unit {
  // Two 128-bit chunks encode Fp injectively in Fr; reduction modulo r does not.
  let u = coordinate.to_u256()
  transcript.push(Fr::from_u256_mod(U256::new(u.l0, u.l1, 0UL, 0UL)))
  transcript.push(Fr::from_u256_mod(U256::new(u.l2, u.l3, 0UL, 0UL)))
}

///|
fn append_g1_to_transcript(transcript : Array[Fr], point : G1Affine) -> Unit {
  append_fp_to_transcript(transcript, point.x)
  append_fp_to_transcript(transcript, point.y)
}

///|
fn append_g2_to_transcript(transcript : Array[Fr], point : G2Affine) -> Unit {
  append_fp_to_transcript(transcript, point.x.c0)
  append_fp_to_transcript(transcript, point.x.c1)
  append_fp_to_transcript(transcript, point.y.c0)
  append_fp_to_transcript(transcript, point.y.c1)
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
  let transcript : Array[Fr] = [
    Fr::from_u64(0x47524f5448313642UL), // "GROTH16B" domain separator
    Fr::from_u64(k.to_uint64()),
    Fr::from_u64(vk.ic.length().to_uint64()),
  ]
  append_g1_to_transcript(transcript, vk.alpha_g1)
  append_g2_to_transcript(transcript, vk.beta_g2)
  append_g2_to_transcript(transcript, vk.gamma_g2)
  append_g2_to_transcript(transcript, vk.delta_g2)
  for point in vk.ic {
    append_g1_to_transcript(transcript, point)
  }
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
    append_g1_to_transcript(transcript, prf.a)
    append_g2_to_transcript(transcript, prf.b)
    append_g1_to_transcript(transcript, prf.c)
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
