# moon-zk Standards Conformance & Interoperability Matrix

| Standard / Ecosystem Target | Implemented Scope | Verification Oracle |
| --- | --- | --- |
| **BN254 (`alt_bn128`) Arithmetic** | 4-limb `UInt64` Montgomery fields, extension tower, G1/G2 Jacobian group arithmetic, and signed Pippenger MSM | `demo/verify_arith_fuzz.py`, field and group unit tests, EIP-197, and `snarkjs` |
| **Ethereum EIP-196 & EIP-197** | `ecAdd (0x06)`, `ecMul (0x07)`, `ecPairing (0x08)`, strict canonical `< p`, on-curve, and $G_2$ prime-order subgroup checks | `pairing_test.mbt` + `demo/verify_zk.py` (7/7 vectors) |
| **Groth16 zk-SNARK & Batch Verify** | `groth16_setup`, `groth16_prove` (signed Pippenger MSM + Coset FFT), `groth16_verify`, Fiat-Shamir randomized `groth16_verify_batch` | `groth16_test.mbt`, `v020_test.mbt`, bidirectional `snarkjs@0.7.4` |
| **`iden3` Binary `.r1cs` (v1) & `.wtns` (v2)** | BN254 rank-1 constraints with no custom gate definitions or uses (`encode_iden3_r1cs`, `decode_iden3_r1cs`, `encode_iden3_wtns`, `decode_iden3_wtns`) | `v020_test.mbt` round-trip, `correctness_test.mbt` malformed formats, and `demo/verify_zk.py` (1-, 96-, and 132-constraint fixtures) |
| **BN254 Poseidon Sponge & Merkle Gadgets** | Grain-LFSR `t=3, R_F=8, R_P=57, alpha=5`, Cauchy MDS, `CircuitBuilder::poseidon2`, arbitrary-depth `circuit_merkle_poseidon` | `v020_test.mbt` + CLI `prove poseidon_merkle` |
| **EVM Solidity Verifier Export** | `export_solidity_verifier` (`Solidity ^0.8.20` using `0x06`/`0x07`/`0x08`) & `export_solidity_calldata` (EIP-197 `G2 [c1, c0]` order) | `v020_test.mbt` and `demo/verify_zk.py` (5 local deployments) |

## Sprint Z2 regression checks

`python3 -u demo/verify_arith_fuzz.py` passed all 112,992 native release comparisons with seed `0x5a32424e323534` (112,168 distinct vectors). The oracle uses Python integers, schoolbook polynomial arithmetic over Fp, and affine double-and-add. The input pool includes modulus neighbors, all four-limb masks made of zero and all-ones words, Montgomery radix residues, and deterministic random inputs.

| Family | Cases | Operations |
| --- | ---: | --- |
| U256 | 4,096 | Full 512-bit products |
| Fp | 48,848 | 5,600 each for add, subtract, multiply, square, encode and decode. 2,400 each for inverse and power. 4,096 each for raw Montgomery multiply and reduction. 2,000 canonical input checks and 256 signed conversions. |
| Fr | 50,896 | Same matrix as Fp plus 2,048 full-width scalar reductions. |
| Fq2, Fq6, Fq12 | 2,048 per field | 512 each for multiply, square, inverse and Frobenius. |
| G1, G2 | 1,344 per group | 192 each for affine round-trip, doubling from affine and Jacobian inputs, mixed and Jacobian addition, and affine and Jacobian scalar multiplication. |
| G1/G2 MSM | 160 per group | Naïve per-point double-and-add followed by affine summation, including every signed-window width transition. |

The initial run exposed two defects. `Fp::from_int(-2147483648)` overflowed before widening. For either BN254 modulus `m`, raw Montgomery reduction of `2m · 2^256` and raw Montgomery multiplication of `2m` by `3m` have a residue of zero. Both APIs returned `m`. The raw APIs now normalize the high half before reduction when needed. Field arithmetic keeps the fast path for canonical operands. Both fixes have independent unit tests in `correctness_test.mbt`.

On 2026-12-10, `node demo/studio_browser.js` passed against the locally served GitHub Pages bundle in headless Edge 158.0.4370.61. The run checked real Web Crypto setup and proof requests, seven successful circuit proofs, the independent snarkjs fixture, rejection after changing public inputs, and 28 Solidity, calldata and SVG downloads. Both SVGs rendered for all seven circuits. The browser recorded zero console errors, warnings, page errors, and external requests.

## Known Scope Boundaries
- Currently targets **BN254 (`alt_bn128`)** scalar/base fields (BLS12-381 is planned for a future release).
- `groth16_setup` and `groth16_prove` require fresh, independently drawn CSPRNG bytes. Deterministic seed APIs are explicitly named for testing.
- Local setup assumes a trusted operator who protects and discards the trapdoor. Deployments that distribute trust need a verified multi-party ceremony with a circuit-specific phase. This release uses moon-zk JSON for proving keys and standard snarkjs JSON for verification keys and proofs. See the [membership example](../README.md#independent-poseidon-membership-example).
