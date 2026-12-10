# moon-zk Standards Conformance & Interoperability Matrix

| Standard / Ecosystem Target | Implemented Scope | Verification Oracle |
| --- | --- | --- |
| **BN254 (`alt_bn128`) Arithmetic** | 4-limb `UInt64` Montgomery fields, extension tower, G1/G2 Jacobian group arithmetic, and signed Pippenger MSM | `demo/verify_arith_fuzz.py`, field and group unit tests, EIP-197, and `snarkjs` |
| **Ethereum EIP-196 & EIP-197** | `ecAdd (0x06)`, `ecMul (0x07)`, `ecPairing (0x08)`, strict canonical `< p`, on-curve, and $G_2$ prime-order subgroup checks | `pairing_test.mbt` + `demo/verify_zk.py` (7/7 vectors) |
| **Groth16 zk-SNARK & Batch Verify** | `groth16_setup`, `groth16_prove` (signed Pippenger MSM + Coset FFT), `groth16_verify`, Fiat-Shamir randomized `groth16_verify_batch` | `groth16_test.mbt`, `v020_test.mbt`, bidirectional `snarkjs@0.7.4` |
| **`iden3` Binary `.r1cs` (v1) & `.wtns` (v2)** | BN254 rank-1 constraints with no custom gate definitions or uses (`encode_iden3_r1cs`, `decode_iden3_r1cs`, `encode_iden3_wtns`, `decode_iden3_wtns`) | `v020_test.mbt` round-trip, `correctness_test.mbt` malformed formats, and `demo/verify_zk.py` (1-, 96-, and 132-constraint fixtures) |
| **snarkjs Groth16 `.zkey` v1** | Ten-section BN254 decoder with lossless round-trip, canonical field and subgroup checks, and direct Groth16 proving with external `.wtns` v2 | `zkey_test.mbt` and `demo/verify_zk.py` with contributed keys at 96, 132 and 989 constraints |
| **BN254 Poseidon Sponge & Merkle Gadgets** | Grain-LFSR `t=3, R_F=8, R_P=57, alpha=5`, Cauchy MDS, `CircuitBuilder::poseidon2`, arbitrary-depth `circuit_merkle_poseidon` | `v020_test.mbt` + CLI `prove poseidon_merkle` |
| **EVM Solidity Verifier Export** | `export_solidity_verifier` (`Solidity ^0.8.20` using `0x06`/`0x07`/`0x08`) & `export_solidity_calldata` (EIP-197 `G2 [c1, c0]` order) | `v020_test.mbt` and `demo/verify_zk.py` (8 local deployments) |

## Sprint Z3 multi-party zkey interoperability

`demo/verify_zk.py` uses snarkjs 0.7.4 to create a power-10 accumulator, make two contributions, prepare and verify Phase 2, and make and verify two circuit-specific contributions for each of three circuits. The prover uses the `.zkey` and `.wtns` directly. The VK comparison includes all source-group coordinates, IC points and the Fp¹² alpha/beta precomputation. The native CLI, snarkjs and the Solidity verifier accept two independently blinded proofs per key and reject changes to each public signal and each proof point.

The format check follows the locally installed snarkjs 0.7.4 `zkey_utils.js`, `zkey_new.js` and `groth16_prove.js`, and `@iden3/binfileutils` 0.0.12. The file starts with ASCII `zkey`, u32 version 1 and u32 section count 10. Section headers are little-endian `u32 id` and `u64 byteLength`. Sections may appear out of order. BN254 point coordinates use one Montgomery factor, Fq2 uses c0 then c1, and A/B coefficients use two Montgomery factors. An all-zero affine point encodes infinity. Witness scalars are canonical little-endian Fr values. The H table is in the shifted Lagrange basis. The prover passes `A·B−C` evaluations on that coset to the H MSM.

| Section | Payload after the section header |
| --- | --- |
| 1 | Groth16 protocol ID `1` as u32 |
| 2 | u32 width and 32-byte prime for Fp, then the same for Fr. Three u32 values for variable count, public count and domain size. Affine points alpha G1, beta G1, beta G2, gamma G2, delta G1, delta G2. |
| 3 | Public count plus one G1 IC points |
| 4 | u32 record count. Each 44-byte record contains u32 matrix, domain row and wire indices, followed by a 32-byte Fr coefficient. |
| 5, 6, 7 | A in G1, B in G1 and B in G2, respectively, each with one point per wire |
| 8 | C in G1, one point per private or intermediate wire |
| 9 | H in G1, one point per shifted-domain row |
| 10 | 64-byte circuit hash and u32 contribution count. Each record has three G1 points, one G2 point, a 64-byte transcript hash, u32 type and u32 parameter length, followed by the ordered name and optional beacon parameters. |

Every decoded G2 point is checked for twist membership and prime-order subgroup membership. The subgroup check uses the deterministic BN254 Frobenius criterion with one scalar multiplication by the 63-bit BN seed. A unit test compares it with full multiplication by the group order on subgroup and non-subgroup points. [Dai et al., Sections 3 and 5.1](https://eprint.iacr.org/2022/348)

| Circuit | Constraints | Wires | Public | Domain | VK | Native / snarkjs / EVM | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: | ---: | :---: | :---: | ---: | ---: |
| `mul-chain-96` | 96 | 100 | 3 | 128 | Exact | Pass / Pass / Pass | 337,372 | 209,303 |
| `range-2x64` | 132 | 134 | 3 | 256 | Exact | Pass / Pass / Pass | 337,572 | 209,303 |
| `poseidon_merkle` | 989 | 995 | 1 | 1,024 | Exact | Pass / Pass / Pass | 263,104 | 196,283 |

Gas is execution gas from solc 0.8.30 and EthereumJS VM 8.1.1 targeting Shanghai. The table uses the first valid call and one sampled key per circuit. Deployment gas can vary with the generated key constants.

`moon-zk inspect-zkey circuit.zkey --format json` exports the VK with the key dimensions and contribution count. `moon-zk prove-zkey circuit.zkey --witness private.wtns --out-dir proof-public` writes the proof, signals, VK, Solidity source and calldata. See the [operator, prover and verifier workflow](../README.md#prove-with-a-multi-party-ceremony-key).

### Direct zkey proving benchmark

`demo/benchmark.py` uses the same `.zkey` and `.wtns` for both CLIs in each row. The median covers three CLI executions after a warm-up on Windows 11, Intel Core Ultra 9 275HX, Node.js 24.14.1 and MoonBit native release. The moon-zk times include local proof verification, verification-key export and Solidity/calldata output. Raw measurements go to `demo/out/benchmark.json`.

| Circuit | Constraints | `moon-zk prove-zkey` (ms) | snarkjs 0.7.4 `groth16 prove` (ms) |
| --- | ---: | ---: | ---: |
| `mul-chain-96` | 96 | 186.894 | 463.481 |
| `range-2x64` | 132 | 146.641 | 389.109 |
| `poseidon_merkle` | 989 | 710.363 | 452.258 |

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
- `groth16_setup`, `groth16_prove` and `groth16_prove_zkey` require fresh, independently drawn CSPRNG bytes. Deterministic seed APIs are explicitly named for testing.
- Local setup assumes a trusted operator who protects and discards the trapdoor. For distributed trust, use snarkjs to run and verify both ceremony phases and distribute the authenticated key. Import validates the binary format and points. The verifier pins the VK from the verified ceremony.
- Proving holds the key and working tables in memory. The largest interoperable case in the suite has a 1,024-point FFT domain. The library provides no constant-time side-channel or secret-memory erasure guarantee.
- snarkjs 0.7.4 verification of zero-public proofs hits an empty MSM error. Native unit tests cover zero-public direct proving and verification. The EVM suite exercises zero-public verification with the separate `prove-r1cs` flow.
