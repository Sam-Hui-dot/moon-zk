# `moon-zk@0.2.3` Standards Conformance & Interoperability Matrix

| Standard / Ecosystem Target | Scope Implemented in `moon-zk@0.2.3` | Verification Oracle |
| --- | --- | --- |
| **BN254 (`alt_bn128`) Fields & Tower** | 4-limb `UInt64` Montgomery $\mathbb{F}_p, \mathbb{F}_r$, $\mathbb{F}_{p^2} \to \mathbb{F}_{p^6} \to \mathbb{F}_{p^{12}}$ Karatsuba, Frobenius, Cyclotomic Square | `field_test.mbt` + EIP-197 + `snarkjs` |
| **Ethereum EIP-196 & EIP-197** | `ecAdd (0x06)`, `ecMul (0x07)`, `ecPairing (0x08)`, strict canonical `< p`, on-curve, and $G_2$ prime-order subgroup checks | `pairing_test.mbt` + `demo/verify_zk.py` (7/7 vectors) |
| **Groth16 zk-SNARK & Batch Verify** | `groth16_setup`, `groth16_prove` (signed Pippenger MSM + Coset FFT), `groth16_verify`, Fiat-Shamir randomized `groth16_verify_batch` | `groth16_test.mbt`, `v020_test.mbt`, bidirectional `snarkjs@0.7.4` |
| **`iden3` Binary `.r1cs` (v1) & `.wtns` (v2)** | BN254 rank-1 constraints with no custom gate definitions or uses (`encode_iden3_r1cs`, `decode_iden3_r1cs`, `encode_iden3_wtns`, `decode_iden3_wtns`) | `v020_test.mbt` round-trip, `correctness_test.mbt` malformed formats, and `demo/verify_zk.py` (1-, 96-, and 132-constraint fixtures) |
| **BN254 Poseidon Sponge & Merkle Gadgets** | Grain-LFSR `t=3, R_F=8, R_P=57, alpha=5`, Cauchy MDS, `CircuitBuilder::poseidon2`, arbitrary-depth `circuit_merkle_poseidon` | `v020_test.mbt` + CLI `prove poseidon_merkle` |
| **EVM Solidity Verifier Export** | `export_solidity_verifier` (`Solidity ^0.8.20` using `0x06`/`0x07`/`0x08`) & `export_solidity_calldata` (EIP-197 `G2 [c1, c0]` order) | `v020_test.mbt` and `demo/verify_zk.py` (5 local deployments) |

## Known Scope Boundaries
- Currently targets **BN254 (`alt_bn128`)** scalar/base fields (BLS12-381 is planned for a future release).
- `groth16_setup` and `groth16_prove` require fresh, independently drawn CSPRNG bytes. Deterministic seed APIs are explicitly named for testing.
- Local setup assumes a trusted operator who protects and discards the trapdoor. Deployments that distribute trust need a verified multi-party ceremony with a circuit-specific phase. This release uses moon-zk JSON for proving keys and standard snarkjs JSON for verification keys and proofs. See the [membership example](../README.md#independent-poseidon-membership-example).
