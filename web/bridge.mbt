///|
fn json_err(err : Error) -> String {
  let obj : Map[String, Json] = {
    "ok": Json::boolean(false),
    "error": Json::string(@moon-zk.error_message(err)),
  }
  Json::object(obj).stringify()
}

///|
fn parse_params_map(raw : String) -> Map[String, String] raise @moon-zk.ZkError {
  let m : Map[String, String] = Map([])
  if raw.trim().length() == 0 {
    return m
  }
  let parsed = @json.parse(raw) catch {
    err => raise @moon-zk.ZkError::InvalidJson("invalid params JSON: \{err}")
  }
  match parsed {
    Object(obj) =>
      obj.each(fn(k, v) {
        match v {
          String(s) => m.set(k, s)
          Number(n, ..) => m.set(k, n.to_int64().to_string())
          True => m.set(k, "1")
          False => m.set(k, "0")
          _ => ()
        }
      })
    _ => raise @moon-zk.ZkError::InvalidJson("params must be a JSON object")
  }
  m
}

///|
fn get_fr_param(
  params : Map[String, String],
  key : String,
  def : String,
) -> @moon-zk.Fr raise @moon-zk.ZkError {
  let raw = match params.get(key) {
    Some(v) => v
    None => def
  }
  @moon-zk.Fr::from_str(raw)
}

///|
fn get_int_param(
  params : Map[String, String],
  key : String,
  def : Int32,
) -> Int32 raise @moon-zk.ZkError {
  match params.get(key) {
    Some(v) =>
      @string.parse_int(v) catch {
        _ =>
          raise @moon-zk.ZkError::InvalidInput("invalid int for \{key}: \{v}")
      }
    None => def
  }
}

///|
let browser_plonk_srs : Ref[@moon-zk.KzgSrs?] = Ref(None)

///|
/// Run local setup, proving and verification for a built-in circuit.
pub fn prove_circuit_json(
  circuit : String,
  params_json : String,
  tamper_pi_a : Int32,
  setup_entropy : Bytes,
  proof_entropy : Bytes,
  protocol : String,
  srs_bytes : Bytes,
) -> String {
  try {
    let params = parse_params_map(params_json)
    let (r1cs, witness) = match circuit {
      "cubic" => @moon-zk.circuit_cubic(get_fr_param(params, "x", "3"))
      "factor" =>
        @moon-zk.circuit_factor(
          get_fr_param(params, "a", "17"),
          get_fr_param(params, "b", "23"),
        )
      "mimc7" =>
        @moon-zk.circuit_mimc7(
          get_fr_param(params, "preimage", "12345"),
          get_fr_param(params, "key", "67890"),
        )
      "merkle_mimc" =>
        @moon-zk.circuit_merkle_mimc(
          get_fr_param(params, "leaf", "111"),
          get_fr_param(params, "sibling0", "222"),
          get_int_param(params, "dir0", 1) != 0,
          get_fr_param(params, "sibling1", "333"),
          get_int_param(params, "dir1", 0) != 0,
        )
      "range8" =>
        @moon-zk.circuit_range8(
          get_int_param(params, "value", 173),
          get_fr_param(params, "salt", "9999"),
        )
      "poseidon_merkle" =>
        @moon-zk.circuit_merkle_poseidon(
          get_fr_param(params, "leaf", "1234567"),
          [
            get_fr_param(params, "sibling0", "11"),
            get_fr_param(params, "sibling1", "22"),
            get_fr_param(params, "sibling2", "33"),
            get_fr_param(params, "sibling3", "44"),
          ],
          [
            get_int_param(params, "dir0", 1) != 0,
            get_int_param(params, "dir1", 0) != 0,
            get_int_param(params, "dir2", 1) != 0,
            get_int_param(params, "dir3", 0) != 0,
          ],
        )
      "eddsa_poseidon" =>
        if params.is_empty() {
          @moon-zk.circuit_eddsa_poseidon_demo()
        } else {
          fn input(k : String) -> @moon-zk.Fr raise @moon-zk.ZkError {
            get_fr_param(params, k, "")
          }
          let key = @moon-zk.BabyJubPoint::from_xy(input("ax"), input("ay"))
          let r = @moon-zk.BabyJubPoint::from_xy(input("rx"), input("ry"))
          @moon-zk.circuit_eddsa_poseidon(key, input("message"), {
            r,
            s: input("s"),
          })
        }
      "poseidon_commit" =>
        @moon-zk.circuit_poseidon_commit(
          get_fr_param(params, "preimage", "987654321"),
          get_fr_param(params, "key", "123456789"),
          get_int_param(params, "value", 2500),
          max_bits=16,
        )
      _ => raise @moon-zk.ZkError::InvalidInput("unknown circuit: \{circuit}")
    }
    if protocol == "plonk" {
      return prove_plonk_json(
        r1cs,
        witness,
        tamper_pi_a != 0,
        setup_entropy,
        proof_entropy,
        srs_bytes,
      )
    }
    let (pk, vk) = @moon-zk.groth16_setup(r1cs, setup_entropy[:])
    let raw_proof = @moon-zk.groth16_prove(pk, r1cs, witness, proof_entropy[:])
    let proof = if tamper_pi_a != 0 {
      @moon-zk.Proof::new(raw_proof.a.neg(), raw_proof.b, raw_proof.c)
    } else {
      raw_proof
    }
    let pub_in = r1cs.public_inputs(witness)
    let verified = @moon-zk.groth16_verify(vk, pub_in, proof)
    let summary = @moon-zk.build_run_summary(r1cs, witness, verified)
    let r1cs_svg = if circuit == "eddsa_poseidon" {
      @moon-zk.render_r1cs_svg(r1cs)
    } else {
      @moon-zk.render_r1cs_svg(r1cs, witness=Some(witness))
    }
    let pairing_svg = @moon-zk.render_pairing_svg(
      r1cs.name,
      r1cs.constraints.length(),
      r1cs.num_wires,
      r1cs.num_public,
      verified,
      proof,
    )
    let obj : Map[String, Json] = {
      "ok": Json::boolean(true),
      "verified": Json::boolean(verified),
      "tampered": Json::boolean(tamper_pi_a != 0),
      "vk": @moon-zk.vk_to_snarkjs_json(vk),
      "proof": @moon-zk.proof_to_snarkjs_json(proof),
      "public": @moon-zk.public_inputs_to_snarkjs_json(pub_in),
      "summary": @moon-zk.render_report_json(summary),
      "r1cs_svg": Json::string(r1cs_svg),
      "pairing_svg": Json::string(pairing_svg),
      "solidity": Json::string(@moon-zk.export_solidity_verifier(vk)),
      "calldata": Json::string(@moon-zk.export_solidity_calldata(proof, pub_in)),
      "text": Json::string(@moon-zk.render_report_text(summary)),
      "markdown": Json::string(@moon-zk.render_report_markdown(summary)),
    }
    Json::object(obj).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
fn prove_plonk_json(
  r1cs : @moon-zk.R1cs,
  witness : Array[@moon-zk.Fr],
  tamper : Bool,
  setup_entropy : Bytes,
  proof_entropy : Bytes,
  srs_bytes : Bytes,
) -> String raise @moon-zk.ZkError {
  let circuit = @moon-zk.plonk_compile(r1cs)
  let degree = circuit.domain_size() + 5
  let srs = if srs_bytes.length() > 0 {
    if srs_bytes.length() >= 4 && srs_bytes[:4] == b"ptau"[:] {
      @moon-zk.kzg_srs_from_ptau(srs_bytes[:], degree)
    } else {
      @moon-zk.kzg_srs_from_bytes(srs_bytes[:])
    }
  } else if browser_plonk_srs.val is Some(current) &&
    current.max_degree() >= degree {
    current
  } else {
    let fresh = @moon-zk.kzg_local_setup(degree, setup_entropy[:])
    browser_plonk_srs.val = Some(fresh)
    fresh
  }
  let pk = @moon-zk.plonk_setup(srs, circuit)
  let raw = @moon-zk.plonk_prove(srs, pk, witness, proof_entropy[:])
  let proof = if tamper { { ..raw, wxi: raw.wxi.neg(), } } else { raw }
  let public = r1cs.public_inputs(witness)
  let verified = @moon-zk.plonk_verify(pk.vk, public, proof)
  let summary = @moon-zk.build_run_summary(r1cs, witness, verified)
  Json::object({
    "ok": Json::boolean(true),
    "verified": Json::boolean(verified),
    "tampered": Json::boolean(tamper),
    "vk": @moon-zk.plonk_vk_to_snarkjs_json(pk.vk),
    "proof": @moon-zk.plonk_proof_to_snarkjs_json(proof),
    "public": @moon-zk.public_inputs_to_snarkjs_json(public),
    "summary": @moon-zk.render_report_json(summary),
    "r1cs_svg": Json::string(@moon-zk.render_r1cs_svg(r1cs)),
    "pairing_svg": Json::string(plonk_pairing_svg(verified)),
    "solidity": Json::string(@moon-zk.export_plonk_solidity_verifier(pk.vk)),
    "calldata": Json::string(
      @moon-zk.export_plonk_solidity_calldata(proof, public),
    ),
    "text": Json::string(@moon-zk.render_report_text(summary)),
    "markdown": Json::string(@moon-zk.render_report_markdown(summary)),
  }).stringify()
}

///|
fn plonk_pairing_svg(verified : Bool) -> String {
  let result = if verified { "VERIFIED (PASS)" } else { "REJECTED (FAIL)" }
  let color = if verified { "#86efac" } else { "#fca5a5" }
  let diagram =
    #|<svg class="moon-zk-pairing" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 820 170" width="820" height="170" role="img" aria-label="BN254 PLONK pairing verification">
    #|<rect width="820" height="170" rx="12" fill="#0f172a" stroke="#334155" stroke-width="2"/>
    #|<g font-family="ui-monospace, monospace">
    #|<text x="24" y="32" fill="#f8fafc" font-size="17" font-weight="700">BN254 PLONK Pairing Verification</text>
  diagram +
  "<text x=\"796\" y=\"32\" text-anchor=\"end\" fill=\"\{color}\" font-size=\"15\" font-weight=\"700\">\{result}</text>" +
  (
    #|<rect x="24" y="51" width="376" height="69" rx="8" fill="#1e293b" stroke="#38bdf8"/>
    #|<rect x="420" y="51" width="376" height="69" rx="8" fill="#1e293b" stroke="#a78bfa"/>
    #|<text x="40" y="77" fill="#7dd3fc" font-size="15">e(P, [1]₂)</text>
    #|<text x="436" y="77" fill="#c4b5fd" font-size="15">e(Q, [τ]₂)</text>
    #|<text x="40" y="101" fill="#e2e8f0" font-size="13">P: linearized commitments and openings</text>
    #|<text x="436" y="101" fill="#e2e8f0" font-size="13">Q = −Wxi − u · Wxiw</text>
    #|<text x="24" y="147" fill="#e2e8f0" font-size="14">Required: e(P, [1]₂) · e(Q, [τ]₂) = 1 in GT</text>
    #|</g></svg>
  )
}

///|
/// Verify an external snarkjs JSON bundle (verification_key.json, public.json, proof.json).
pub fn verify_snarkjs_bundle_json(
  vk_json : String,
  public_json : String,
  proof_json : String,
) -> String {
  try {
    if @json.parse(vk_json, reject_duplicate_keys=true) is Object(key) &&
      key.get("protocol") is Some(String("plonk")) {
      let vk = @moon-zk.plonk_vk_from_snarkjs_str(vk_json)
      let public = @moon-zk.public_inputs_from_snarkjs_str(public_json)
      let proof = @moon-zk.plonk_proof_from_snarkjs_str(proof_json)
      let verified = @moon-zk.plonk_verify(vk, public, proof)
      return Json::object({
        "ok": Json::boolean(true),
        "verified": Json::boolean(verified),
        "num_public": Json::number(public.length().to_double()),
        "protocol": Json::string("PLONK"),
        "pairing_svg": Json::string(plonk_pairing_svg(verified)),
      }).stringify()
    }
    let vk = @moon-zk.vk_from_snarkjs_str(vk_json)
    let pub_in = @moon-zk.public_inputs_from_snarkjs_str(public_json)
    let proof = @moon-zk.proof_from_snarkjs_str(proof_json)
    let verified = @moon-zk.groth16_verify(vk, pub_in, proof)
    let pairing_svg = @moon-zk.render_pairing_svg(
      "external-snarkjs",
      0,
      vk.ic.length(),
      pub_in.length(),
      verified,
      proof,
    )
    let obj : Map[String, Json] = {
      "ok": Json::boolean(true),
      "verified": Json::boolean(verified),
      "num_public": Json::number(pub_in.length().to_double()),
      "pairing_svg": Json::string(pairing_svg),
    }
    Json::object(obj).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
fn verify_eip2537_json(address : Int32, hex : String) -> String {
  try {
    let input = @moon-zk.bls_decode_hex(hex)
    let output = @moon-zk.eip2537_precompile(address, input[:])
    Json::object({
      "ok": Json::boolean(true),
      "hex": Json::string(@moon-zk.bls_encode_hex(output[:])),
    }).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
fn bls_signature_demo_json(message : String, signed_message : String) -> String {
  try {
    let to_sign = @moon-zk.bls_decode_hex(signed_message)
    let to_verify = @moon-zk.bls_decode_hex(message)
    let keys = [@moon-zk.BlsFr::from_u64(2UL), @moon-zk.BlsFr::from_u64(3UL)]
    let pks = keys.map(@moon-zk.bls_sk_to_pk)
    let signatures = keys.map(key => @moon-zk.bls_sign(key, to_sign[:]))
    let aggregate = @moon-zk.bls_aggregate(signatures)
    Json::object({
      "ok": Json::boolean(true),
      "verified": Json::boolean(
        @moon-zk.bls_fast_aggregate_verify(pks, to_verify[:], aggregate[:]),
      ),
      "publicKeys": Json::array(
        pks.map(pk => Json::string(@moon-zk.bls_encode_hex(pk[:]))),
      ),
      "signatures": Json::array(
        signatures.map(sig => Json::string(@moon-zk.bls_encode_hex(sig[:]))),
      ),
      "aggregate": Json::string(@moon-zk.bls_encode_hex(aggregate[:])),
    }).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
fn bls_groth_demo_json(setup : Bytes, entropy : Bytes) -> String {
  try {
    let (r, w) = @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3))
    let (pk, vk) = @moon-zk.bls_groth16_setup(r, setup[:])
    let proof = @moon-zk.bls_groth16_prove(pk, r, w, entropy[:])
    let changed = @moon-zk.BlsProof::new(proof.a.neg(), proof.b, proof.c)
    let inputs = r.public_inputs(w)
    Json::object({
      "ok": Json::boolean(true),
      "verified": Json::boolean(@moon-zk.bls_groth16_verify(vk, inputs, proof)),
      "tamperRejected": Json::boolean(
        !@moon-zk.bls_groth16_verify(vk, inputs, changed),
      ),
      "public": @moon-zk.bls_public_inputs_to_snarkjs_json(inputs),
      "proof": @moon-zk.bls_proof_to_snarkjs_json(proof),
      "solidity": Json::string(
        @moon-zk.bls_groth16_export_solidity_verifier(vk),
      ),
      "calldata": Json::string(
        @moon-zk.bls_groth16_export_solidity_calldata(proof, inputs),
      ),
    }).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
fn bls_plonk_demo_json(setup : Bytes, first : Bytes, second : Bytes) -> String {
  try {
    let examples = [
      @moon-zk.bls_circuit_cubic(@moon-zk.BlsFr::from_int(3)),
      @moon-zk.bls_circuit_factor(
        @moon-zk.BlsFr::from_int(7),
        @moon-zk.BlsFr::from_int(13),
      ),
    ]
    let entropy = [first, second]
    let srs = @moon-zk.bls_kzg_local_setup(13, setup[:])
    let rows = []
    for i, (r, w) in examples {
      let pk = @moon-zk.bls_plonk_preprocess(srs, @moon-zk.bls_plonk_compile(r))
      let p = @moon-zk.bls_plonk_prove(srs, pk, w, entropy[i][:])
      let inputs = r.public_inputs(w)
      let changed = { ..p, wxi: p.wxi.neg(), }
      rows.push(
        Json::object({
          "circuit": Json::string(r.name),
          "verified": Json::boolean(@moon-zk.bls_plonk_verify(pk.vk, inputs, p)),
          "tamperRejected": Json::boolean(
            !@moon-zk.bls_plonk_verify(pk.vk, inputs, changed),
          ),
          "public": @moon-zk.bls_public_inputs_to_snarkjs_json(inputs),
          "tauG2": Json::string(
            @moon-zk.bls_encode_hex(pk.vk.tau_g2.to_compressed()[:]),
          ),
          "proof": @moon-zk.bls_plonk_proof_to_snarkjs_json(p),
          "solidity": Json::string(
            @moon-zk.bls_plonk_export_solidity_verifier(pk.vk),
          ),
          "calldata": Json::string(
            @moon-zk.bls_plonk_export_solidity_calldata(p, inputs),
          ),
        }),
      )
    }
    Json::object({ "ok": Json::boolean(true), "circuits": Json::array(rows) }).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
// The sample blob contains field elements 1..4096. Cache only its public
// extension so resampling needs just recovery and a byte-for-byte comparison.
let demo_cells : Ref[Array[Bytes]?] = Ref(None)

///|
// Public monomial verifier points, commitment and cell proofs from prepare_studio.py.
extern "js" fn demo_cell_data() -> String =
  #|() => typeof globalThis.MOON_ZK_CELL_DATA === "string" ? globalThis.MOON_ZK_CELL_DATA : ""

///|
fn peerdas_demo_json(sample : Bytes) -> String {
  try {
    let cells = match demo_cells.val {
      Some(existing) => existing
      None => {
        let data = Buffer()
        for i in 1..<=4096 {
          data.write_bytesview(@moon-zk.BlsFr::from_int(i).to_be_bytes()[:])
        }
        let extended = @moon-zk.eip7594_extend_blob(data.to_bytes()[:])
        demo_cells.val = Some(extended)
        extended
      }
    }
    let indices = Array::makei(sample.length(), i => sample[i].to_uint64())
    let available = []
    for i in indices {
      guard i < 128UL else {
        raise @moon-zk.ZkError::InvalidInput("invalid sample index")
      }
      available.push(cells[i.to_int()])
    }
    if indices.length() < 64 {
      ignore(@moon-zk.eip7594_recover_cells(indices, available))
      raise @moon-zk.ZkError::InvalidInput("unexpected short recovery")
    }
    let raw = @moon-zk.bls_decode_hex(demo_cell_data())
    guard raw.length() == (64 + 2 + 1 + 128) * 48 else {
      raise @moon-zk.ZkError::InvalidInput("wrong PeerDAS fixture size")
    }
    fn point(i : Int32) -> Bytes {
      raw[48 * i:48 * (i + 1)].to_owned()
    }
    let bases = Array::makei(64, point)
    let tau = raw[3072:3168].to_owned()
    let expected = point(66)
    let proofs = indices.map(i => point(67 + i.to_int()))
    fn authenticate(
      batch : Array[Bytes],
      claims : Array[Bytes],
    ) -> Bool raise @moon-zk.ZkError {
      @moon-zk.eip7594_verify_cells_compact(
        bases, tau, expected, indices, batch, claims,
      )
    }
    let start = perf_now()
    guard authenticate(available, proofs) else {
      raise @moon-zk.ZkError::InvalidProof(
        "sample does not match the pinned commitment",
      )
    }
    let restored = @moon-zk.eip7594_recover_cells(indices, available)
    let recovered = perf_now()
    let payload = Buffer()
    for cell in restored[:64] {
      payload.write_bytesview(cell[:])
    }
    let digest = @moon-zk.sha256(payload.to_bytes()[:])
    let short_start = perf_now()
    let short_rejected = try {
      ignore(
        @moon-zk.eip7594_recover_cells(
          indices[:63].to_owned(),
          available[:63].to_owned(),
        ),
      )
      false
    } catch {
      @moon-zk.ZkError::InvalidInput(_) => true
      err => raise err
    }
    let short = perf_now()
    let damaged = available.copy()
    let bytes = available[0].to_array()
    bytes[31] = bytes[31] ^ b'\x01'
    damaged[0] = Bytes::from_array(bytes)
    let damaged_rejected = !authenticate(damaged, proofs)
    let wrong = proofs.copy()
    wrong[0] = proofs[1]
    let proof_rejected = !authenticate(available, wrong)
    Json::object({
      "ok": Json::boolean(true),
      "commitment": Json::string(@moon-zk.bls_encode_hex(expected[:])),
      "sha256": Json::string(@moon-zk.bls_encode_hex(digest[:])),
      "recoveryMs": Json::number(recovered - start),
      "shortMs": Json::number(short - short_start),
      "invalidMs": Json::number(perf_now() - short),
      "damagedRejected": Json::boolean(damaged_rejected),
      "proofRejected": Json::boolean(proof_rejected),
      "matched": Json::boolean(restored == cells),
      "total": Json::number(restored.length().to_double()),
      "sample": Json::array(
        indices.map(i => Json::number(i.to_int().to_double())),
      ),
      "shortRejected": Json::boolean(short_rejected),
    }).stringify()
  } catch {
    err => json_err(err)
  }
}

///|
extern "js" fn perf_now() -> Double =
  #|() => performance.now()

///|
fn prove_zkey_json(
  curve : String,
  protocol : String,
  zkey_bytes : Bytes,
  wtns_bytes : Bytes,
  entropy : Bytes,
) -> String {
  try {
    match (curve, protocol) {
      ("bn128", "groth16") => {
        let witness = @moon-zk.decode_iden3_wtns(wtns_bytes[:])
        let t0 = perf_now()
        let key = @moon-zk.zkey_from_bytes(zkey_bytes[:])
        let load_ms = perf_now() - t0
        let vk = @moon-zk.zkey_verification_key(key)
        guard witness.length() >= vk.ic.length() else {
          raise @moon-zk.ZkError::InvalidInput(
            "witness shorter than public inputs",
          )
        }
        let inputs = witness[1:vk.ic.length()].to_owned()
        let t1 = perf_now()
        let proof = @moon-zk.groth16_prove_zkey(key, witness, entropy[:])
        let prove_ms = perf_now() - t1
        let t2 = perf_now()
        let verified = @moon-zk.groth16_verify(vk, inputs, proof)
        let verify_ms = perf_now() - t2
        Json::object({
          "ok": Json::boolean(true),
          "curve": Json::string(curve),
          "protocol": Json::string(protocol),
          "verified": Json::boolean(verified),
          "loadMs": Json::number(load_ms),
          "proveMs": Json::number(prove_ms),
          "verifyMs": Json::number(verify_ms),
          "public": @moon-zk.public_inputs_to_snarkjs_json(inputs),
          "proof": @moon-zk.proof_to_snarkjs_json(proof),
          "solidity": Json::string(@moon-zk.export_solidity_verifier(vk)),
          "calldata": Json::string(
            @moon-zk.export_solidity_calldata(proof, inputs),
          ),
        }).stringify()
      }
      ("bn128", "plonk") => {
        let witness = @moon-zk.decode_iden3_wtns(wtns_bytes[:])
        let t0 = perf_now()
        let key = @moon-zk.plonk_zkey_from_bytes(zkey_bytes[:])
        let load_ms = perf_now() - t0
        let vk = @moon-zk.plonk_zkey_verification_key(key)
        guard witness.length() >= 1 + vk.num_public else {
          raise @moon-zk.ZkError::InvalidInput(
            "witness shorter than public inputs",
          )
        }
        let inputs = witness[1:1 + vk.num_public].to_owned()
        let t1 = perf_now()
        let proof = @moon-zk.plonk_prove_zkey(key, witness, entropy[:])
        let prove_ms = perf_now() - t1
        let t2 = perf_now()
        let verified = @moon-zk.plonk_verify(vk, inputs, proof)
        let verify_ms = perf_now() - t2
        Json::object({
          "ok": Json::boolean(true),
          "curve": Json::string(curve),
          "protocol": Json::string(protocol),
          "verified": Json::boolean(verified),
          "loadMs": Json::number(load_ms),
          "proveMs": Json::number(prove_ms),
          "verifyMs": Json::number(verify_ms),
          "public": @moon-zk.public_inputs_to_snarkjs_json(inputs),
          "proof": @moon-zk.plonk_proof_to_snarkjs_json(proof),
          "solidity": Json::string(@moon-zk.export_plonk_solidity_verifier(vk)),
          "calldata": Json::string(
            @moon-zk.export_plonk_solidity_calldata(proof, inputs),
          ),
        }).stringify()
      }
      ("bls12381", "groth16") => {
        let witness = @moon-zk.bls_decode_iden3_wtns(wtns_bytes[:])
        let t0 = perf_now()
        let key = @moon-zk.bls_zkey_from_bytes(zkey_bytes[:])
        let load_ms = perf_now() - t0
        let vk = @moon-zk.bls_zkey_verification_key(key)
        guard witness.length() >= vk.ic.length() else {
          raise @moon-zk.ZkError::InvalidInput(
            "witness shorter than public inputs",
          )
        }
        let inputs = witness[1:vk.ic.length()].to_owned()
        let t1 = perf_now()
        let proof = @moon-zk.bls_groth16_prove_zkey(key, witness, entropy[:])
        let prove_ms = perf_now() - t1
        let t2 = perf_now()
        let verified = @moon-zk.bls_groth16_verify(vk, inputs, proof)
        let verify_ms = perf_now() - t2
        Json::object({
          "ok": Json::boolean(true),
          "curve": Json::string(curve),
          "protocol": Json::string(protocol),
          "verified": Json::boolean(verified),
          "loadMs": Json::number(load_ms),
          "proveMs": Json::number(prove_ms),
          "verifyMs": Json::number(verify_ms),
          "public": @moon-zk.bls_public_inputs_to_snarkjs_json(inputs),
          "proof": @moon-zk.bls_proof_to_snarkjs_json(proof),
          "solidity": Json::string(
            @moon-zk.bls_groth16_export_solidity_verifier(vk),
          ),
          "calldata": Json::string(
            @moon-zk.bls_groth16_export_solidity_calldata(proof, inputs),
          ),
        }).stringify()
      }
      ("bls12381", "plonk") => {
        let witness = @moon-zk.bls_decode_iden3_wtns(wtns_bytes[:])
        let t0 = perf_now()
        let key = @moon-zk.bls_plonk_zkey_from_bytes(zkey_bytes[:])
        let load_ms = perf_now() - t0
        let vk = @moon-zk.bls_plonk_zkey_verification_key(key)
        guard witness.length() >= 1 + vk.num_public else {
          raise @moon-zk.ZkError::InvalidInput(
            "witness shorter than public inputs",
          )
        }
        let inputs = witness[1:1 + vk.num_public].to_owned()
        let t1 = perf_now()
        let proof = @moon-zk.bls_plonk_prove_zkey(key, witness, entropy[:])
        let prove_ms = perf_now() - t1
        let t2 = perf_now()
        let verified = @moon-zk.bls_plonk_verify(vk, inputs, proof)
        let verify_ms = perf_now() - t2
        Json::object({
          "ok": Json::boolean(true),
          "curve": Json::string(curve),
          "protocol": Json::string(protocol),
          "verified": Json::boolean(verified),
          "loadMs": Json::number(load_ms),
          "proveMs": Json::number(prove_ms),
          "verifyMs": Json::number(verify_ms),
          "public": @moon-zk.bls_public_inputs_to_snarkjs_json(inputs),
          "proof": @moon-zk.bls_plonk_proof_to_snarkjs_json(proof),
          "solidity": Json::string(
            @moon-zk.bls_plonk_export_solidity_verifier(vk),
          ),
          "calldata": Json::string(
            @moon-zk.bls_plonk_export_solidity_calldata(proof, inputs),
          ),
        }).stringify()
      }
      _ =>
        raise @moon-zk.ZkError::InvalidInput(
          "unsupported curve/protocol: \{curve}/\{protocol}",
        )
    }
  } catch {
    err => json_err(err)
  }
}

///|
extern "js" fn register_browser_api(
  prove_fn : (String, String, Int32, Bytes, Bytes, String, Bytes) -> String,
  verify_fn : (String, String, String) -> String,
  eip2537_fn : (Int32, String) -> String,
  bls_demo_fn : (String, String) -> String,
  groth_fn : (Bytes, Bytes) -> String,
  plonk_fn : (Bytes, Bytes, Bytes) -> String,
  cells_fn : (Bytes) -> String,
  prove_zkey_fn : (String, String, Bytes, Bytes, Bytes) -> String,
) -> Unit =
  #|(proveFn, verifyFn, eip2537Fn, blsDemoFn, grothFn, plonkFn, cellsFn, proveZkeyFn) => {
  #|  function withEntropy(count, run) {
  #|    const crypto = typeof window === "undefined" ? globalThis.crypto : window.crypto;
  #|    if (typeof crypto?.getRandomValues !== "function") {
  #|      return { ok: false, error: "Web Crypto getRandomValues is unavailable" };
  #|    }
  #|    const buffers = Array.from({ length: count }, () => new Uint8Array(2048));
  #|    try {
  #|      for (const bytes of buffers) crypto.getRandomValues(bytes);
  #|      return JSON.parse(run(...buffers));
  #|    } catch (err) {
  #|      return { ok: false, error: String(err) };
  #|    } finally {
  #|      for (const bytes of buffers) bytes.fill(0);
  #|    }
  #|  }
  #|  globalThis.MoonZk = {
  #|    proveCircuit: (circuit, params = {}, opts = {}) => withEntropy(2, (setup, proof) =>
  #|      proveFn(circuit, JSON.stringify(params || {}), opts.tamper ? 1 : 0, setup, proof, opts.protocol || 'groth16', opts.srs || new Uint8Array(0))),
  #|    proveZkey: (curve, protocol, zkeyBytes, wtnsBytes) => withEntropy(1, entropy =>
  #|      proveZkeyFn(curve, protocol, zkeyBytes, wtnsBytes, entropy)),
  #|    blsGroth16Demo: () => withEntropy(2, grothFn),
  #|    blsPlonkDemo: () => withEntropy(3, plonkFn),
  #|    peerDasDemo: (count = 65) => {
  #|      if (!Number.isInteger(count) || count < 0 || count > 128) return { ok: false, error: 'Invalid sample size' };
  #|      const indices = Uint8Array.from({length: 128}, (_, i) => i);
  #|      for (let i = 127; i > 0; i--) {
  #|        const j = Math.floor(Math.random() * (i + 1));
  #|        [indices[i], indices[j]] = [indices[j], indices[i]];
  #|      }
  #|      return JSON.parse(cellsFn(indices.slice(0, count).sort()));
  #|    },
  #|    blsSignatureDemo: (message, signedMessage = message) => JSON.parse(blsDemoFn(message, signedMessage)),
  #|    eip2537: (address, hex) => JSON.parse(eip2537Fn(address, hex)),
  #|    verifySnarkjs: (vkJson, publicJson, proofJson) => {
  #|      const vkStr = typeof vkJson === "string" ? vkJson : JSON.stringify(vkJson);
  #|      const pubStr = typeof publicJson === "string" ? publicJson : JSON.stringify(publicJson);
  #|      const proofStr = typeof proofJson === "string" ? proofJson : JSON.stringify(proofJson);
  #|      return JSON.parse(verifyFn(vkStr, pubStr, proofStr));
  #|    },
  #|  };
  #|}

///|
fn main {
  register_browser_api(
    prove_circuit_json, verify_snarkjs_bundle_json, verify_eip2537_json, bls_signature_demo_json,
    bls_groth_demo_json, bls_plonk_demo_json, peerdas_demo_json, prove_zkey_json,
  )
}
