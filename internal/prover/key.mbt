///|
/// Only load can construct this handle. Never retain a witness or blinding bytes.
pub enum Key {
  BnGroth(@moon-zk.Zkey)
  BnPlonk(@moon-zk.PlonkZkey)
  BlsGroth(@moon-zk.BlsZkey)
  BlsPlonk(@moon-zk.BlsPlonkZkey)
}

///|
pub fn load(
  curve : String,
  protocol : String,
  data : Bytes,
) -> Key raise @moon-zk.ZkError {
  match (curve, protocol) {
    ("bn128", "groth16") => BnGroth(@moon-zk.zkey_from_bytes(data[:]))
    ("bn128", "plonk") => BnPlonk(@moon-zk.plonk_zkey_from_bytes(data[:]))
    ("bls12381", "groth16") => BlsGroth(@moon-zk.bls_zkey_from_bytes(data[:]))
    ("bls12381", "plonk") =>
      BlsPlonk(@moon-zk.bls_plonk_zkey_from_bytes(data[:]))
    _ => raise @moon-zk.ZkError::InvalidInput("unsupported curve or protocol")
  }
}

///|
pub fn Key::verification_key(self : Key) -> Json raise @moon-zk.ZkError {
  match self {
    BnGroth(key) =>
      @moon-zk.vk_to_snarkjs_json(@moon-zk.zkey_verification_key(key))
    BnPlonk(key) =>
      @moon-zk.plonk_vk_to_snarkjs_json(
        @moon-zk.plonk_zkey_verification_key(key),
      )
    BlsGroth(key) =>
      @moon-zk.bls_vk_to_snarkjs_json(@moon-zk.bls_zkey_verification_key(key))
    BlsPlonk(key) =>
      @moon-zk.bls_plonk_vk_to_snarkjs_json(
        @moon-zk.bls_plonk_zkey_verification_key(key),
      )
  }
}

///|
fn[R] measure(
  f : () -> R raise @moon-zk.ZkError,
) -> (R, Double) raise @moon-zk.ZkError {
  let start = @bench.monotonic_clock_start()
  let result = f()
  (result, @bench.monotonic_clock_end(start) / 1000.0)
}

///|
/// Return only self-verified artifacts, with optional browser exports.
pub fn Key::prove(
  self : Key,
  data : Bytes,
  entropy : Bytes,
  contract~ : Bool = false,
) -> (Json, Json, Double, Double, String, String) raise @moon-zk.ZkError {
  match self {
    BnGroth(key) => {
      let wires = @moon-zk.decode_iden3_wtns(data[:])
      let vk = @moon-zk.zkey_verification_key(key)
      let (proof, p) = measure(() => {
        @moon-zk.groth16_prove_zkey(key, wires, entropy[:])
      })
      let signals = wires[1:vk.ic.length()].to_owned()
      let (valid, v) = measure(() => @moon-zk.groth16_verify(vk, signals, proof))
      guard valid else {
        raise @moon-zk.ZkError::InvalidProof("witness failed self-verification")
      }
      (
        @moon-zk.proof_to_snarkjs_json(proof),
        @moon-zk.public_inputs_to_snarkjs_json(signals),
        p,
        v,
        if contract {
          @moon-zk.export_solidity_verifier(vk)
        } else {
          ""
        },
        if contract {
          @moon-zk.export_solidity_calldata(proof, signals)
        } else {
          ""
        },
      )
    }
    BnPlonk(key) => {
      let wires = @moon-zk.decode_iden3_wtns(data[:])
      let vk = @moon-zk.plonk_zkey_verification_key(key)
      let (proof, p) = measure(() => {
        @moon-zk.plonk_prove_zkey(key, wires, entropy[:])
      })
      let signals = wires[1:1 + vk.num_public].to_owned()
      let (valid, v) = measure(() => @moon-zk.plonk_verify(vk, signals, proof))
      guard valid else {
        raise @moon-zk.ZkError::InvalidProof("witness failed self-verification")
      }
      (
        @moon-zk.plonk_proof_to_snarkjs_json(proof),
        @moon-zk.public_inputs_to_snarkjs_json(signals),
        p,
        v,
        if contract {
          @moon-zk.export_plonk_solidity_verifier(vk)
        } else {
          ""
        },
        if contract {
          @moon-zk.export_plonk_solidity_calldata(proof, signals)
        } else {
          ""
        },
      )
    }
    BlsGroth(key) => {
      let wires = @moon-zk.bls_decode_iden3_wtns(data[:])
      let vk = @moon-zk.bls_zkey_verification_key(key)
      let (proof, p) = measure(() => {
        @moon-zk.bls_groth16_prove_zkey(key, wires, entropy[:])
      })
      let signals = wires[1:vk.ic.length()].to_owned()
      let (valid, v) = measure(() => {
        @moon-zk.bls_groth16_verify(vk, signals, proof)
      })
      guard valid else {
        raise @moon-zk.ZkError::InvalidProof("witness failed self-verification")
      }
      (
        @moon-zk.bls_proof_to_snarkjs_json(proof),
        @moon-zk.bls_public_inputs_to_snarkjs_json(signals),
        p,
        v,
        if contract {
          @moon-zk.bls_groth16_export_solidity_verifier(vk)
        } else {
          ""
        },
        if contract {
          @moon-zk.bls_groth16_export_solidity_calldata(proof, signals)
        } else {
          ""
        },
      )
    }
    BlsPlonk(key) => {
      let wires = @moon-zk.bls_decode_iden3_wtns(data[:])
      let vk = @moon-zk.bls_plonk_zkey_verification_key(key)
      let (proof, p) = measure(() => {
        @moon-zk.bls_plonk_prove_zkey(key, wires, entropy[:])
      })
      let signals = wires[1:1 + vk.num_public].to_owned()
      let (valid, v) = measure(() => {
        @moon-zk.bls_plonk_verify(vk, signals, proof)
      })
      guard valid else {
        raise @moon-zk.ZkError::InvalidProof("witness failed self-verification")
      }
      (
        @moon-zk.bls_plonk_proof_to_snarkjs_json(proof),
        @moon-zk.bls_public_inputs_to_snarkjs_json(signals),
        p,
        v,
        if contract {
          @moon-zk.bls_plonk_export_solidity_verifier(vk)
        } else {
          ""
        },
        if contract {
          @moon-zk.bls_plonk_export_solidity_calldata(proof, signals)
        } else {
          ""
        },
      )
    }
  }
}
