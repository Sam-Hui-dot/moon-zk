# moon-zk Standards Conformance & Interoperability Matrix

[Review guide](JUDGING.md) · Version **0.9.0** published on Mooncakes · [BLS12-381 totals](#bls12-381-oracle-totals) · [Scope boundaries](#known-scope-boundaries)

| Standard / Ecosystem Target | Implemented Scope | Verification Oracle |
| --- | --- | --- |
| **BN254 (`alt_bn128`) Arithmetic** | 4-limb `UInt64` Montgomery fields, extension tower, G1/G2 Jacobian arithmetic, BN254 G1 GLV and signed Pippenger MSM | `demo/verify_arith_fuzz.py`, field and group unit tests, EIP-197, and `snarkjs` |
| **Ethereum EIP-196 & EIP-197** | `ecAdd (0x06)`, `ecMul (0x07)`, `ecPairing (0x08)`, strict canonical `< p`, on-curve, and $G_2$ prime-order subgroup checks | `pairing_test.mbt` + `demo/verify_zk.py` (7/7 vectors) |
| **BLS12-381 arithmetic and pairing** | Six-limb Fp, four-limb Fr, extension tower, signed MSM, compressed points, quick subgroup checks and Optimal Ate | bls_wbtest.mbt and Python big integers |
| **Ethereum EIP-2537 (Pectra)** | All seven byte ABI operations including both RFC 9380 maps | 928 fixed Geth vectors |
| **Ethereum EIP-4844 blob KZG (Deneb)** | Commitment, point and blob openings, single and batch verification, and versioned hash | All 253 c-kzg core vectors, Python SHA-256, and a JSON-setup commitment check |
| **Ethereum EIP-7594 PeerDAS (Fusaka/Fulu)** | 128-cell Reed–Solomon extension, FK20 cell proofs, recovery and batch verification | All 72 official c-kzg vectors for the four public APIs |
| **RFC 9380 SHA-256 XMD and BLS12381G2 RO** | SHA-256 XMD with oversized DST handling, hash-to-field and two cofactor-cleared SWU maps | RFC 9380 Appendices J.10.1, K.1 and K.2 |
| **Ethereum consensus BLS12-381 POP** | Draft-04 key generation, G1 public keys, G2 signatures, proof of possession, Altair wrappers and randomized batch verification | Ethereum Phase 0 and Altair fixtures and BLS batch extension |
| **BLS12-381 universal PLONK/KZG** | snarkjs Powers of Tau, Ethereum monomial and Lagrange setups, KZG commitments and openings, R1CS compilation, proving and verification | [Z12](#sprint-z12-bls12-381-universal-plonk), `bls_plonk_wbtest.mbt` and `demo/verify_zk.py` |
| **BLS12-381 Groth16** | R1CS and witness propagation, FFT/QAP, subgroup MSM, setup, proving, single and batch verification, binary iden3 and snarkjs JSON | [Z11](#sprint-z11-bls12-381-groth16), `bls_groth16_test.mbt`, `bls_groth16_wbtest.mbt` and `bls_zkey_test.mbt` |
| **BN254 Groth16 zk-SNARK & Batch Verify** | `groth16_setup`, `groth16_prove` (signed Pippenger MSM + Coset FFT), `groth16_verify`, Fiat-Shamir randomized `groth16_verify_batch` | `groth16_test.mbt`, `v020_test.mbt`, bidirectional `snarkjs@0.7.4` |
| **`iden3` Binary `.r1cs` (v1) & `.wtns` (v2)** | BN254 rank-1 constraints with no custom gate definitions or uses (`encode_iden3_r1cs`, `decode_iden3_r1cs`, `encode_iden3_wtns`, `decode_iden3_wtns`) | `v020_test.mbt` round-trip, `correctness_test.mbt` malformed formats, and `demo/verify_zk.py` (1-, 96-, and 132-constraint fixtures) |
| **Dual-curve PLONK batches** | Heterogeneous circuit keys with one common verifier point, per-proof checks and one randomized pairing equation | [Z15](#sprint-z15-glv-and-plonk-batches), `plonk_batch_wbtest.mbt`, `demo/verify_zk.py` |
| **snarkjs PLONK `.zkey` v1** | BN254 and BLS12-381, full 14-section decoding and re-encoding, direct proving with an external witness and VK export | [Z13](#sprint-z13-binary-plonk-keys), `plonk_zkey_test.mbt`, `plonk_zkey_wbtest.mbt`, `demo/verify_zk.py` |
| **snarkjs Groth16 `.zkey` v1** | Ten-section BN254 decoder with lossless round-trip, canonical field and subgroup checks, and direct Groth16 proving with external `.wtns` v2 | `zkey_test.mbt` and `demo/verify_zk.py` with contributed keys at 96, 132 and 989 constraints |
| **Dual-curve application circuits** | Depth-8 Poseidon membership on both curves, BN254 EdDSA and BLS12-381 chained Poseidon, each in Groth16 and PLONK | [Z16](#sprint-z16-plonk-and-application-circuits), `demo/application_circuits.py` and `demo/verify_zk.py` |
| **BN254 Poseidon Sponge & Merkle Gadgets** | Grain-LFSR `t=3, R_F=8, R_P=57, alpha=5`, Cauchy MDS, `CircuitBuilder::poseidon2`, arbitrary-depth `circuit_merkle_poseidon` | `v020_test.mbt` + CLI `prove poseidon_merkle` |
| **EVM Solidity Verifier Export** | BN254 `export_solidity_verifier` / `export_plonk_solidity_verifier` (EIP-196/197 `0x06`/`0x07`/`0x08`) and BLS12-381 `bls_groth16_export_solidity_verifier` / `bls_plonk_export_solidity_verifier` (Pectra EIP-2537 `0x0b`/`0x0c`/`0x0f`) + calldata exporters | `v020_test.mbt`, `bls_solidity_wbtest.mbt`, `demo/verify_zk.py` (`demo/verify_evm.cjs` for BN254 + `demo/verify_bls_evm.cjs` for 11 BLS12-381 contracts) |

## BLS12-381 oracle totals

The native release [oracle](../demo/verify_bls.py) passed **2,048/2,048** cases. The 1,367 standards and compatibility checks comprise 1,359 upstream vectors and eight local checks. The other 681 use an independent Python reference. The Z11 Groth16 and Z12–Z16 PLONK interoperability checks run separately in `zk-oracle`.

| Source | Passed |
| --- | ---: |
| [Geth Pectra and c-kzg Deneb](#sprint-z5-bls12-381-and-ethereum-blob-kzg) | 928 + 253 |
| [c-kzg Fulu](#sprint-z7-fusaka-peerdas-cell-kzg) | 72 |
| [Ethereum consensus-spec-tests, bls12-381-tests and RFC 9380](#sprint-z6-beacon-chain-bls-signatures) | 80 + 1 + 25 |
| Local setup compatibility (JSON and legacy Deneb) and batch negatives | 4 + 4 |
| Python arithmetic and encoding | 681 |

The Z5–Z7 totals, timings and test counts below describe those individual runs. See Z10 for the earlier arithmetic benchmarks, Z16 for same-host Native/Wasm application measurements, and Z17 (included in `0.8.1`) for Pectra EIP-2537 BLS12-381 Solidity verification and Node.js 24 V8 JS bundle measurements.

## Sprint Z20 batch proving

The four commands accept a JSON array of nonempty witness paths. Paths are resolved from the calling process's working directory. Use a fresh output directory. A batch writes one shared verification key, then one-based directories containing only proof and public JSON. There is no witness export. One example using the existing public fixture follows.

```sh
printf '%s\n' '["demo/fixtures/studio/bn128.wtns","demo/fixtures/studio/bn128.wtns"]' > paths.json
moon-zk prove-zkey demo/fixtures/studio/bn128-groth16.zkey --batch paths.json --out-dir proofs
```

| Curve | Groth16 | PLONK |
| --- | --- | --- |
| BN254 | `prove-zkey` | `plonk-prove-zkey` |
| BLS12-381 | `bls-groth16-prove-zkey` | `bls-plonk-prove-zkey` |

The batch loads the full key once through the same strict decoder as a single proof. It draws fresh OS entropy, decodes each witness and verifies each proof. The ordinary verifier still checks verification key and proof points. Only the large proving tables avoid repeated decoding and subgroup checks. All public results stay in memory until every proof passes. A failing witness reports its one-based index and leaves the output untouched. A filesystem error during the subsequent exclusive writes can leave partial files. Memory for public results grows with batch size. Native and MoonRun commands retain their 120-second timeout.

Studio keeps one checked key per proving worker. The lookup uses curve, protocol and SHA-256 over a private snapshot of the supplied key. Each call reads the files and hashes the key. Replacement evicts the previous entry before decoding. A malformed replacement cannot fall back to an old key. The worker clears witness bytes after each request and the bridge draws fresh Web Crypto entropy. Closing the tab releases the worker. The cache provides no authentication of the key's origin. The UI shows the first full load time, subsequent hits, hashing, proving and verification separately.

Run `python demo/test_batch.py` for four native paths using two different public products and a repeated first witness. Checks include independent snarkjs verification, swapped public inputs, a malformed second witness, a well-formed unsatisfied witness and damaged keys. The BLS tests replace table entries with a noncanonical coordinate, an off-curve point, an order-three point and two points with cancelling torsion. The CI zk-oracle job runs these checks. The Node Studio harness exercises the real page handlers and worker dispatch with a simulated DOM. It does not measure rendering.

### Upstream include audit

The [fixed zk-kit tree](https://github.com/privacy-scaling-explorations/zk-kit.circom/tree/c322e17468dd601729a2c6544807c742939553ab) has 12 Circom files. The [inventory](../demo/circom/zk-kit-audit.json) records every file digest, package license, template and include edge. All 11 files defining templates resolve at least one direct dependency to circomlib under the upstream build configuration. The remaining file only defines constants. The upstream lockfile selects circomlib 2.0.5. Its package metadata declares GPL-3.0. The audit traverses 29 library files, including cycles between bit decomposition and comparison helpers.

| Excluded package or file | Reason under upstream resolution |
| --- | --- |
| binary-merkle-root, lean-imt-plus | Poseidon, mux and comparators |
| binary-merkle-root-sha256, lean-imt-plus-sha256 | SHA-256, comparators and bit decomposition |
| ecdh | Bit decomposition and scalar multiplication |
| lazytower | GPL-3.0 package metadata and explicit circomlib paths |
| poseidon-cipher | Local constants plus external poseidon_old, comparators and bit decomposition |
| poseidon-proof | External Poseidon |
| utils/float | Bit decomposition, comparators and mux |
| utils/safe-comparators, utils/unpack-element | Both require bitify, which includes comparators and aliascheck |

To reproduce the graph, run `python demo/audit_zkkit.py KIT.tar.gz circomlib-2.0.5.tgz` with the [upstream tarball](https://codeload.github.com/privacy-scaling-explorations/zk-kit.circom/tar.gz/c322e17468dd601729a2c6544807c742939553ab) and [dependency tarball](https://registry.npmjs.org/circomlib/-/circomlib-2.0.5.tgz) outside the checkout. This read-only comparison does not extract sources. The offline receipt and Circom gate check the pinned inventory digest. No template can use its original upstream dependencies under the MIT/Apache-2.0 filter.

The compiled examples use two unchanged MIT utility files with a different include resolution. Each clean build directory holds exactly one template, one local main and one independent Apache-2.0 `bitify.circom`. There is no library search path. The three interfaces build on this project's unsigned balance check, little-endian Horner evaluation and a most-significant-prefix bound. The two [MIT texts and source hashes](../THIRD_PARTY_NOTICES.md#3-zk-kitcircom-utility-templates) are pinned. Git disables text conversion for the upstream bytes. The receipt separates the original graph (`zk_kit`) and the compiled files (`circom.zk_kit`).

`SafeLessThan(64)` compares a private value to a public limit and exposes the result. On both curves the witness generator rejects 2^64. `UnpackElement(5)` outputs five big-endian 50-bit limbs of the low 250 bits of a canonical BN254 field element. The top four bits are discarded. This is not a commitment to a unique input. A separate witness harness drives the bound directly with binary digits and checks 0, p−1, p, p+1 and 2^254−1. Only the comparison is used on BLS12-381. The official calculator and the native prover are checked against Python integer results. The two-direction proofs and EVM negatives follow the same protocol as the Z19 cases.

The compiled MIT templates passed all six combinations. Each pair below lists Groth16 then PLONK. Gas is local execution only. The BN254 VM runs Shanghai and the BLS12-381 VM uses the Pectra EIP-2537 adapter.

| Template | Field | Constraints | PLONK gates | Domain | Gas | EVM negatives rejected |
| --- | --- | ---: | ---: | --- | --- | --- |
| SafeLessThan(64) | BN254 | 198 | 387 | 256 / 512 | 202835 / 288306 | 7 / 20 |
| UnpackElement(5) | BN254 | 514 | 1011 | 1024 / 1024 | 222468 / 296807 | 10 / 23 |
| SafeLessThan(64) | BLS12-381 | 198 | 387 | 256 / 512 | 193816 / 321193 | 19 / 27 |

### Measurement protocol

Run `python demo/verify_zk.py`, `python demo/prepare_original.py` and then `python demo/benchmark_z20.py` with other test jobs stopped. The benchmark uses the original 7,602-constraint EdDSA key, both depth-eight circuits and all six utility runs. Circom regenerates five witnesses per utility from independent integer inputs. Five distinct demo signatures vary nonce and message. Merkle paths use five different leaves. Each round rotates fresh native and Node processes across one and five witnesses. The first witness is shared. Every native batch proof also goes through snarkjs with its own and the next witness's signals outside the timed interval.

Milliseconds are medians of five observations per column. Total is one key load plus all proving and verification calls. CLI `per_proof_ms` divides this sum by the witness count. The receipt includes individual timings and parent wall time with startup and I/O. The snarkjs 0.7.4 public API exports the VK once and decodes additional key sections in every prove call. It uses in-memory files. Native writes proof files, while the Node timer includes writing only the public signal list. Wall time also includes curve initialization in Node. These are process-cold samples without filesystem cache eviction.

### Z20 five-round medians

Windows, Intel Core Ultra 9 275HX, MoonBit rc3 native release, Node v24.14.1. Other verification jobs had finished. The OS reported 7% CPU load just before measurement. G denotes Groth16 and P denotes PLONK. Time is in milliseconds. The N=5 load is per batch. Prove and verify are per item, and mean includes one fifth of the load.

| Circuit | Native N=1 | Load | Prove | Verify | N=5 total | Mean | snarkjs N=1 | VK export | N=5 total | Mean |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| BN EdDSA G | 1212.95 | 659.28 | 545.90 | 4.12 | 3413.70 | 682.74 | 237.56 | 4.65 | 1156.79 | 231.36 |
| BN Merkle d8 G | 436.66 | 180.26 | 250.60 | 4.00 | 1452.34 | 290.47 | 122.96 | 4.72 | 521.23 | 104.25 |
| BN Merkle d8 P | 1395.21 | 379.37 | 1069.47 | 3.84 | 5752.71 | 1150.54 | 2693.73 | 0.92 | 14169.89 | 2833.98 |
| BLS Merkle d8 G | 2024.21 | 1529.22 | 512.00 | 5.90 | 4116.54 | 823.31 | 184.60 | 5.55 | 857.22 | 171.44 |
| BLS Merkle d8 P | 3255.08 | 1420.66 | 2046.74 | 8.82 | 11698.47 | 2339.69 | 2979.97 | 0.96 | 16164.97 | 3232.99 |
| BN SafeLessThan G | 39.89 | 26.11 | 8.82 | 4.10 | 91.63 | 18.33 | 44.12 | 4.94 | 158.76 | 31.75 |
| BN SafeLessThan P | 157.09 | 37.34 | 119.51 | 3.64 | 653.87 | 130.77 | 284.60 | 1.00 | 1338.79 | 267.76 |
| BN UnpackElement G | 59.44 | 34.99 | 21.04 | 4.11 | 161.11 | 32.22 | 55.08 | 4.94 | 194.92 | 38.98 |
| BN UnpackElement P | 231.38 | 62.79 | 167.27 | 3.60 | 917.52 | 183.50 | 414.96 | 0.85 | 2066.69 | 413.34 |
| BLS SafeLessThan G | 141.06 | 118.17 | 16.12 | 5.30 | 225.27 | 45.05 | 43.47 | 5.25 | 161.07 | 32.21 |
| BLS SafeLessThan P | 343.45 | 115.27 | 218.25 | 7.00 | 1243.05 | 248.61 | 238.29 | 0.88 | 1045.48 | 209.10 |

All 11 native workloads reduced per-proof time. BLS Merkle Groth16 saved about 59% but snarkjs still had the lower mean. Both depth-eight PLONK runs favored the native prover. The smaller BLS comparison favored snarkjs in both systems. Across 55 native batches, snarkjs independently accepted 275 proofs and rejected all 275 rotations of public inputs.

For the six fixed-blinding regression hashes, run `python demo/verify_fixed.py --baseline-cli demo/out/z19/base.exe`. It uses separate fresh test ceremonies and requires equality with the frozen build on identical keys and witnesses. These deterministic test vectors are separate from the randomized proofs in the throughput series. For local receipt replay keep the Z19 measurements and baseline referenced below, the current oracle files and the Z20 measurements. Run `python demo/generate_verification_receipt.py --check --baseline-cli demo/out/z19/base.exe`. The offline check needs only the checkout and Git history.

## Sprint Z19 Circom and key loading

This development snapshot leaves the 0.9.0 release receipt unchanged. Run `python demo/verify_circom.py` with Node 24, npm, curl and the MoonBit toolchain. It downloads only the pinned official [Circom v2.2.3](https://github.com/iden3/circom/releases/tag/v2.2.3) compiler for Windows or Linux amd64, checks SHA-256 and version, and compiles the local Apache-2.0 sources with `--O1 --r1cs --wasm`. Generated JS, parameters and ceremonies stay outside Git. The CI zk-oracle job runs the same program. Local results below use Windows.

The width-three Poseidon permutation uses the repository's field-specific Grain constants, a Cauchy matrix, exponent five, eight full and 57 partial rounds. Capacity values 0, 1, 2 and 3 separate tree nodes, openings, scoped nullifiers and balances. The Python statement evaluator computes the expected public values separately from Circom wire assignment. These application examples make no claim of parameter compatibility with circomlib or a deployed Semaphore instance. Authenticate the root or commitment, select the scope and enforce nullifier uniqueness outside the proof. Test inputs and both local ceremony phases are public development fixtures.

| Circuit | Prime | Constraints / wires | PLONK gates | Domain G / P | EVM gas G / P | EVM negatives G / P |
|---|---|---:|---:|---:|---:|---:|
| member, depth 8 | bn128 | 5222 / 5234 | 7183 | 8192 / 8192 | 209303 / 291543 | 8 / 21 |
| balance, unsigned 64-bit | bn128 | 715 / 716 | 1098 | 1024 / 2048 | 202835 / 288526 | 7 / 20 |
| spend, scoped note | bls12381 | 1038 / 1042 | 1431 | 2048 / 2048 | 201684 / 324454 | 20 / 28 |

G and P denote Groth16 and PLONK. The official JS calculator rejected a non-Boolean direction and an amount below the minimum. Native setup/proving also read each R1CS and witness directly. The snarkjs 0.7.4 setup path independently checked VK equality, binary round trips, proofs in both directions, all public signal changes and one proof mutation per pair (22 rejections per verifier). Gas covers local execution under Shanghai or the Pectra EIP-2537 adapter. These six runs use public inputs and standard constraints. The earlier zero-public PLONK reverse-proving limit in snarkjs remains.

### Five cold launches per implementation and workload

| Case | Build | Load | Prove | Verify | Total | Wall |
|---|---|---:|---:|---:|---:|---:|
| BN EdDSA G | 34bd66a | 659.81 | 544.54 | 4.10 | 1221.83 | 1249.83 |
| BN EdDSA G | Z19 | 656.03 | 512.45 | 3.87 | 1178.42 | 1207.57 |
| BN EdDSA G | snarkjs 0.7.4 | 4.67 | 216.45 | 7.41 | 229.24 | 712.57 |
| BN d8 G | 34bd66a | 182.07 | 259.88 | 4.06 | 444.53 | 470.55 |
| BN d8 G | Z19 | 177.37 | 243.64 | 3.99 | 428.00 | 453.97 |
| BN d8 G | snarkjs 0.7.4 | 4.77 | 112.98 | 7.26 | 125.00 | 622.36 |
| BN d8 P | 34bd66a | 391.06 | 1030.02 | 3.58 | 1430.68 | 1461.51 |
| BN d8 P | Z19 | 377.34 | 984.86 | 3.44 | 1365.73 | 1399.71 |
| BN d8 P | snarkjs 0.7.4 | 0.93 | 2471.92 | 10.11 | 2482.97 | 2988.49 |
| BLS d8 G | 34bd66a | 1571.39 | 496.69 | 5.72 | 2073.11 | 2100.13 |
| BLS d8 G | Z19 | 1516.51 | 472.72 | 5.41 | 1988.26 | 2015.10 |
| BLS d8 G | snarkjs 0.7.4 | 5.22 | 167.70 | 7.79 | 180.57 | 750.42 |
| BLS d8 P | 34bd66a | 1480.34 | 1837.35 | 7.93 | 3306.16 | 3338.36 |
| BLS d8 P | Z19 | 1418.37 | 1785.04 | 8.72 | 3213.29 | 3246.10 |
| BLS d8 P | snarkjs 0.7.4 | 0.93 | 2672.83 | 16.76 | 2689.42 | 3281.89 |

All five median loads and wall times fell. BLS d8 PLONK verification rose from 7.93 to 8.72 ms. The 0.57% EdDSA loading change is small relative to run-to-run variation. These five-sample medians do not establish statistical significance.

The five workloads are the existing applications, separate from the three new Circom sources. Every round alternates the order of the two release builds then runs snarkjs on the same files. Each sample starts a fresh process, with no forced OS cache eviction. Load, prove and verify are measured after input reads. snarkjs load covers only VK export and proving decodes more key data. Total is the median of per-run sums. Wall uses a parent timer around process creation, I/O, execution, output parsing and exit. Proof hashes agree across both fixed-blinding native builds and both diagnostic runs. Never use fixed blinding in an application.

### Stage profile

One Windows QueryPerformanceCounter diagnostic per file and binary, in ms, baseline → candidate. Instrumentation wraps a copy of generated C and introduces overhead. Use the uninstrumented medians for comparisons. Parse includes byte decoding, Montgomery conversion and residual loader work such as pairing consistency checks. G2 includes the BN seed chain and Frobenius relation or the BLS seed chain and psi. BLS G1 includes both seed multiplications and phi. BN254 G1 has cofactor one. Check MSM and FFT belong to PLONK key validation. Proof encoding measures construction of the snarkjs JSON value separately from proving, excluding stringification and hashing.

| Case | Parse | Curve | G1 | G2 | Check MSM | Check FFT | Prove MSM | Prove FFT | Other prove | Encode |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| BN EdDSA G | 11.42 → 10.84 | 5.91 → 5.91 | — | 647.45 → 644.73 | — | — | 514.69 → 488.29 | 19.66 → 19.13 | 9.47 → 8.16 | 0.072 → 0.085 |
| BN d8 G | 3.29 → 3.19 | 2.15 → 2.14 | — | 172.86 → 165.92 | — | — | 244.01 → 235.19 | 9.66 → 8.74 | 3.69 → 3.33 | 0.070 → 0.073 |
| BN d8 P | 54.07 → 53.41 | 2.41 → 2.43 | — | 0.39 → 0.39 | 192.17 → 182.51 | 137.58 → 131.46 | 856.64 → 801.18 | 91.20 → 87.65 | 61.98 → 63.12 | 0.205 → 0.210 |
| BLS d8 G | 7.89 → 6.99 | 5.04 → 4.83 | 1271.35 → 1281.57 | 198.09 → 201.27 | — | — | 457.48 → 442.95 | 10.19 → 10.35 | 5.28 → 4.77 | 0.027 → 0.026 |
| BLS d8 P | 53.01 → 51.52 | 2.63 → 2.37 | 844.19 → 815.04 | 0.44 → 0.43 | 356.72 → 328.58 | 153.41 → 142.74 | 1592.62 → 1480.09 | 100.39 → 97.85 | 70.42 → 67.47 | 0.116 → 0.107 |

### Three-round ablations

Each cell gives median load / prove, reference → trial in ms. Groth16 uses the original BN EdDSA and BLS Merkle d8. PLONK uses both d8 keys. Each pair was measured separately, so compare only within a cell. The reference after the first row includes masked corrections. The seed trial combined a BLS mixed first seed multiplication with the padded FFT on PLONK. Its BN Groth16 arm is a control. The final FFT comparison excludes the seed experiment.

| Trial | BN254 | BLS12-381 | Decision |
|---|---:|---:|---|
| Mask sub / half | 653.3 / 532.9 → 654.6 / 510.1 | 1498.7 / 466.9 → 1443.2 / 451.4 | Keep |
| Fq2 sums / unrolled reduction | 647.4 / 517.3 → 660.1 / 526.8 | 1445.9 / 444.5 → 1448.0 / 441.4 | Drop |
| BN fixed odd multiples / group formulas | 659.2 / 535.1 → 653.2 / 541.7 | 1537.5 / 485.1 → 1552.6 / 478.5 | Drop |
| Fused 32-bit products | 656.5 / 525.2 → 676.5 / 541.8 | 1513.8 / 476.1 → 1566.7 / 492.5 | Drop |
| Mask addition and scalar corrections | 642.0 / 513.5 → 667.0 / 516.5 | 1442.5 / 462.5 → 1539.8 / 465.8 | Drop |
| Mixed seed | 637.2 / 504.8 → 627.3 / 499.3 | 1426.9 / 446.8 → 1420.9 / 454.2 | Drop |
| Mixed seed and FFT | 368.7 / 923.5 → 350.0 / 923.3 | 1352.7 / 1622.3 → 1324.1 / 1642.5 | Drop mixed seed |
| 4n FFT alone over mask | 380.7 / 961.2 → 366.5 / 977.4 | 1409.7 / 1742.7 → 1402.3 / 1733.9 | Keep |

Only base-field subtraction and halving use masked correction. The private PLONK table FFT receives an explicitly zero-padded 4n scratch array. Bit reversal puts each coefficient in a block [x,0,0,0], whose first two butterfly stages give [x,x,x,x]. All serialized evaluations are still decoded and compared. The public BLS predicates check curve membership before the order relation. The private decoder checks the curve during affine construction, then checks order individually. There is no probabilistic aggregation. Tests cover the modulus boundary, off-curve input, order-three torsion in every slot of a 14-point BLS PLONK table, opposite torsion in Groth16 and PLONK, and single and cancelling corruptions in both curves' G2 readers.

### Reproduction

1. Use a separate full-history checkout of `34bd66a` on Windows with rc3 and MSVC. Run `python demo/verify_zk.py` and `python demo/prepare_original.py` to create fresh application files. From that checkout run the Z19 copy of `demo/profile_zkey.py base` with Python. The script requires a fresh destination for `demo/out/z19/fixtures` and saves `base.exe` plus `profile-base.json`.
2. Copy those three ignored items to the same relative location in the Z19 checkout. Run `python demo/profile_zkey.py z19`. With other jobs stopped run `python demo/benchmark_z19.py --baseline-cli demo/out/z19/base.exe`. Fresh setups change key and proof hashes. Each measurement compares matching files within its own run.
3. Run `python demo/test_receipt.py` and `python demo/generate_verification_receipt.py --check` offline with Git history. The Z20 receipt pins the historical Z19 benchmark, profiles and ablations and preserves the Z18 benchmark from the frozen parent. Only documentation and release pins are excluded from the source fingerprint. Add `--baseline-cli demo/out/z19/base.exe` to the check to check the frozen baseline binary, current native binary, reports, fixtures, archives and ablation log. Those ignored inputs are required for exact replay. Rejected trial implementations are not shipped. The receipt is a drift check without a signature or trusted timestamp.
4. For the additional CLI hosts, build `cmd/main` separately with `--target js` and `--target wasm-gc`, then run `python demo/test_node_cli.py`. Node 24 runs `node _build/js/debug/build/cmd/main/main.js --help` or `node demo/run_wasm_gc.cjs _build/wasm-gc/debug/build/cmd/main/main.wasm --help`. The latter requires trusted local Wasm. Both use synchronous Node file operations without the native async timeout. The smoke test uses a real BN254 Groth16 key, system randomness, round trips, refusal to overwrite output and a changed public signal.

## Sprint Z18 checked proving and Studio

The core library uses only `moonbitlang/core`. The CLI uses official `moonbitlang/async`. The benchmark recorded `6e22614` as its measured commit. The Z19 receipt preserves those archived samples under `benchmark`. Performance was measured against `a1d27c1` in a clean checkout with no concurrent verification jobs. The [receipt](verification-receipt.json) keeps full precision and individual samples. Z18 is included in 0.9.0. The [release receipt](release-verification.json) records the package and consumer checks.

### Reading the comparison

Each entry is **load / prove / verify / total** in ms. Each median uses three fresh processes, alternating the starting target across Native, baseline, Wasm, Wasm GC and snarkjs. Total is the median of per-process sums. Δ compares Native totals. Startup and file I/O are excluded. snarkjs exports the VK first and reads additional sections inside prove. MoonBit validates and materializes the reusable key during load. Fixed blinding checks the same proof digest across the four MoonBit runs per round. snarkjs uses independent randomness. The 989 and 7,602 constraint rows use the original BN254 Groth16 exports. The shared depth-eight and normalized EdDSA inputs are described in [Z16](#what-the-proofs-bind).

| Circuit | R1CS | Protocol | a1d27c1 | Z18 | snarkjs 0.7.4 | Δ total |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| poseidon_merkle | 989 | Groth16 | 96.5 / 144.3 / 4.0 / 242.4 | 91.8 / 138.1 / 4.1 / 233.9 | 4.6 / 81.8 / 6.5 / 92.9 | -3.5% |
| eddsa_poseidon | 7,602 | Groth16 | 678.7 / 612.5 / 4.0 / 1,295.2 | 647.2 / 518.8 / 3.9 / 1,179.7 | 4.5 / 202.0 / 7.0 / 213.5 | -8.9% |
| poseidon_merkle_d8 | 2,601 | Groth16 | 185.3 / 281.7 / 3.9 / 470.9 | 177.8 / 253.0 / 4.0 / 434.8 | 4.4 / 100.2 / 6.8 / 111.4 | -7.7% |
| poseidon_merkle_d8 | 2,601 | PLONK | 427.8 / 1,168.0 / 3.5 / 1,591.9 | 382.9 / 1,001.6 / 3.5 / 1,383.1 | 0.9 / 2,148.3 / 9.9 / 2,159.1 | -13.1% |
| eddsa_poseidon | 7,992 | Groth16 | 695.3 / 606.9 / 4.0 / 1,306.4 | 661.1 / 547.9 / 3.9 / 1,210.1 | 4.5 / 183.9 / 7.2 / 195.9 | -7.4% |
| eddsa_poseidon | 7,992 | PLONK | 882.4 / 2,144.0 / 3.5 / 3,052.2 | 844.0 / 1,882.5 / 3.4 / 2,720.7 | 0.9 / 4,437.1 / 10.4 / 4,448.7 | -10.9% |
| bls_poseidon | 868 | Groth16 | 399.1 / 163.0 / 5.4 / 566.8 | 388.6 / 170.6 / 5.6 / 567.5 | 5.2 / 74.0 / 7.6 / 86.5 | +0.1% |
| bls_poseidon | 868 | PLONK | 384.0 / 529.1 / 6.8 / 933.8 | 373.9 / 548.4 / 6.9 / 944.0 | 0.8 / 615.6 / 14.1 / 630.6 | +1.1% |
| bls_poseidon_merkle_d8 | 3,497 | Groth16 | 1,559.9 / 456.7 / 5.4 / 2,021.8 | 1,560.4 / 481.6 / 5.8 / 2,047.8 | 5.1 / 158.2 / 8.2 / 171.3 | +1.3% |
| bls_poseidon_merkle_d8 | 3,497 | PLONK | 1,559.8 / 1,865.4 / 8.1 / 3,433.4 | 1,430.2 / 1,719.9 / 6.9 / 3,150.9 | 0.9 / 2,258.7 / 14.1 / 2,274.1 | -8.2% |

Both Native releases were built on Windows 11 with moon 0.1.20261218 and moonc v1.0.0-rc3+59b6157b9. Node 24.14.1 ran snarkjs and both Wasm targets. Seven of ten total medians fell. All six BN254 totals fell by 3.5% to 13.1%. On BLS12-381, depth-eight Merkle PLONK fell by 8.2% and Groth16 rose by 1.3%. Short Poseidon rose by 0.1% for Groth16 and 1.1% for PLONK. The three higher totals also had higher prove medians, up 5.5%, 4.6% and 3.6% respectively. Three samples per target on a single host cannot establish whether small changes will persist.

Both BN254 PLONK applications beat snarkjs on total time. Both BLS PLONK provers were faster in the proving phase but lost the advantage when key loading was included. Every Groth16 total trails snarkjs.

### Profile and ablations

The following profiling and window trials predate the rc3 comparison above.

A separate instrumented copy of the baseline Native release C output used QueryPerformanceCounter around the key readers, subgroup tests, radix-2 transforms, MSM and Montgomery routines. Inclusive timings overlap and carry probe overhead. For the original 989 / 7,602 Groth16 circuits, G2 prime-order tests took 124.8 / 957.4 ms out of 130.3 / 979.7 ms load. G1 decoding including the curve check took 1.5 / 9.7 ms. G1 plus G2 MSM took 206.9 / 819.7 ms against 216.6 / 862.0 ms proving, FFT 2.5 / 27.5 ms. The two runs made 3.16 / 16.67 million reduced Montgomery multiplications across the whole command.

BLS short / depth-eight Groth16 G1 subgroup checks accounted for 455.7 / 1,809.3 ms of 524.3 / 2,075.1 ms load, with G2 checks taking 66.3 / 253.4 ms. Whole-command MSM totaled 218.3 / 582.7 ms, FFT 2.0 / 9.6 ms. For normalized BN254 EdDSA PLONK, table reading and validation took 583.1 of 1,232.9 ms load. Across load, commitments and verification, MSM took 3,224.4 ms and FFT 806.6 ms. BLS Merkle PLONK spent 1,138.5 ms decoding G1 out of 1,790.3 ms load. The scaled doubling formulas can produce different raw Jacobian coordinates for the same point. Compare affine encodings or use point equivalence. The existing GLV, batch inversion, domain caches and strict input checks remain in use.

Before the new ceremonies, paired cold-process trials used the same cached keys and three rotated measurements per build. All paired proof digests matched. Each row compares with the preceding retained build.

| Change | Measured median ms, before → after | Decision |
| --- | --- | --- |
| BN254 affine and Jacobian points by value | Depth-eight Groth16 prove 283.01 → 263.63, EdDSA PLONK prove 2,160.39 → 1,916.49 | Retained |
| Equivalent scaled Jacobian doubling | BN254 depth-eight / EdDSA Groth16 load 188.65 → 175.05 / 698.17 → 675.96, BLS short / depth-eight 411.63 → 379.69 / 1,645.16 → 1,525.57 | Retained for load. BN depth-eight prove 255.33 → 262.41 in this pair |
| Smaller signed windows for large affine queues | BN / BLS depth-eight PLONK prove 1,070.02 → 1,007.49 / 1,801.71 → 1,671.32. EdDSA 1,943.18 → 1,947.87, BLS short 534.08 → 538.20 | Kept for larger inputs. Restored the original BLS window below 4,608 points |
| Deferred BN254 Fq2 sum reduction | EdDSA Groth16 prove 529.92 → 530.01, load 637.56 → 633.59 | Reverted as marginal |

The first full rotation at `8608e7d` showed a 0.6% increase in the short BLS PLONK prove median. In nine additional paired runs the narrower window was slower six times. Median prove time rose from 523.61 to 529.43 ms and median total time from 899.45 to 905.14 ms. The table above uses a fresh full rotation after restoring the small BLS window. Individual timing differences include process and host noise.

### Local verification and reproduction

The Node smoke test uses the local release-mode JS build and real Worker handler. Four public multiplication keys cover both curves and protocols, with changed signals and truncated files. `test_studio.cjs` runs the page script with DOM and clipboard test doubles. It also writes four public Groth16 and PLONK exports for optional replay in the VM. No browser was launched. `prepare_studio.py` regenerates demo files with fresh ceremonies and extracts the first 64 G1 monomial powers and G2[64] from the digest-pinned Fulu setup. `eip7594_verify_cells_compact` checks each compressed point and uses the same batch equation as the full verifier. The caller must authenticate those powers and the expected commitment. Studio checks proofs before recovery, compares all 128 cells with the known extension, and hashes the recovered blob. The independent Native and Wasm consumer also compares regenerated proofs and the recovered LICENSE payload.

The main EVM suite verified 22 BN254 contracts with 295 negative cases and 11 Pectra contracts with 240 negatives. The additional original inputs and page exports are excluded from those totals. Gas is execution only in the local [Z17 VM](#final-pectra-eip-2537-precompile-alignment). The BLS suite counts 1,359 upstream vectors, eight local checks and 681 independent Python checks. The two-worker downloader verifies all 18 Geth file hashes and the archives before atomic replacement. It retries transient HTTP and transport errors with jitter and caps Retry-After at 60 seconds. Offline mocks exercise failures even with a warm cache.

For this historical Z18 procedure use a separate checkout at `34bd66a` with Python 3.11+, Node 24, MoonBit and a Native compiler. Use a clean checkout with full Git history. The recorded branch and baseline identify the original run. Replay also works after a merge or with detached HEAD if the measured sources are unchanged. Build the baseline separately from an archive of `a1d27c1` with the same toolchain, using `moon build --release --target native cmd/main` with dependencies resolved, then save the executable outside the tracked tree. The example assumes a Windows executable in `demo/out/z18`. Use the corresponding executable path on Unix.

```sh
python3 demo/generate_verification_receipt.py --check
python3 demo/test_receipt.py
python3 demo/test_verify_bls.py
python3 demo/build_web.py
node demo/test_studio.cjs
python3 demo/verify_bls.py
python3 demo/verify_zk.py --baseline-cli demo/out/z18/a1d27c1-rc3.exe
node demo/verify_evm.cjs "$PWD/demo/.snarkjs-cache" demo/out/studio/bn128 demo/out/studio/bn128/plonk
node demo/verify_bls_evm.cjs "$PWD/demo/.snarkjs-cache" demo/out/studio/bls12381 demo/out/studio/bls12381/plonk
python3 demo/prepare_original.py
python3 demo/verify_peerdas_demo.py
python3 demo/verify_peerdas_demo.py --target wasm
python3 demo/benchmark_circuits.py --baseline-cli demo/out/z18/a1d27c1-rc3.exe --originals
python3 demo/generate_verification_receipt.py --baseline-cli demo/out/z18/a1d27c1-rc3.exe --output demo/out/replay.json
python3 demo/generate_verification_receipt.py --check --baseline-cli demo/out/z18/a1d27c1-rc3.exe --output demo/out/replay.json
```

Plain `--check` validates the payload digest, schema, counts, timings, safety limits and source ancestry offline with Git history. Supplying the baseline binary also rechecks local raw reports, fixtures, archives and executable digests. JSON digests use sorted keys, compact separators and Python ASCII escaping. The payload hash excludes its own field. This detects drift, provides no signature or trusted timestamp, and cannot establish binary provenance alone. A fresh run changes ceremony keys, proofs, timings and digests. The two consumer runs must use identical LICENSE bytes. The offline check accepts either LF or CRLF checkout conventions. Use the replay output to avoid overwriting historical evidence. Arithmetic is variable-time and unaudited, with no constant-time or side-channel protection guarantee. Authenticate ceremony parameters and verification keys independently.

## Sprint Z17 Pectra EIP-2537 BLS12-381 Solidity verifiers

### Final Pectra EIP-2537 precompile alignment

`bls_solidity.mbt` and `bls_plonk_solidity.mbt` target the final Ethereum Pectra EIP-2537 precompile table (7 precompiles at `0x0b`..`0x11`, matching `eip2537.mbt` and Geth's 928 Pectra test vectors):
- `0x0b` `BLS12_G1ADD`: 256-byte input (two 128-byte G1 points with 64-byte big-endian `Fp` coordinates having 16 leading zero bytes), 128-byte output, 375 gas.
- `0x0c` `BLS12_G1MSM`: `160 * k`-byte input (`(G1[128B], scalar[32B])` pairs), 128-byte output, `floor(12000 * k * discount[k] / 1000)` gas, enforces prime-order G1 subgroup membership.
- `0x0f` `BLS12_PAIRING_CHECK`: `384 * k`-byte input (`(G1[128B], G2[256B])` pairs with `Fp2` in `[c0, c1]` order), 32-byte big-endian boolean output, `37700 + 32600 * k` gas, enforces prime-order G1 and G2 subgroup membership.

During local EVM verification, inspection of the cached `@ethereumjs/vm@8.1.1` / `@ethereumjs/evm@3.1.1` revealed that it still implements the pre-Pectra draft 9-precompile layout (`0x0b` G1ADD, `0x0c` G1MUL, `0x0d` G1MSM, `0x0e` G2ADD, `0x0f` G2MUL, `0x10` G2MSM, `0x11` PAIRING, `0x12` MAP_FP_TO_G1, `0x13` MAP_FP2_TO_G2), draft gas costs (`500` / `12000*1200` / `65000+43000*k`), no subgroup checks in `NobleBLS`, and an early-return bug when any pairing entry contains infinity. Production Solidity contracts emitted by `moon-zk` strictly use the final Pectra addresses (`0x0b`, `0x0c`, `0x0f`) and check `returndatasize()` after every `staticcall` (in separate statements before `eq(returndatasize(), ...)` to avoid Yul right-to-left evaluation pitfalls). `demo/verify_bls_evm.cjs` mounts the final 7 Pectra EIP-2537 precompiles (`0x0b..0x11`) into `@ethereumjs/vm@8.1.1` via `customPrecompiles` backed by `@noble/curves/bls12-381` with full Pectra validation and gas accounting, and self-tests `0x0b`/`0x0c`/`0x0f` gas, non-subgroup rejection, and infinity-pair handling before running contract checks. The G1MSM self-test asserts 770,472 gas for `k = 123` (discount 522).

### Contract checks and local Pectra EVM gas

All 11 BLS12-381 contracts compiled with `solc 0.8.30` (`evmVersion: "cancun"`, optimizer enabled with 200 runs, without `--via-ir`) with zero errors and zero warnings. `BlsGroth16Verifier` encodes `_pA` (`uint256[4]`), `_pB` (`uint256[8]`, EIP-2537 `[c0, c1]` order), `_pC` (`uint256[4]`), and `_pubSignals`, rejects identity proof points, checks `< p` on `_pA` before computing `p - y`, checks `< r` on every public signal, folds `IC[1..n]` in a single `0x0c` G1MSM plus `0x0b` G1ADD (omitted when `nPublic == 0`), and performs the 4-pair `0x0f` check. `BlsPlonkVerifier` encodes 42 proof words (9 EIP-2537 G1 points x 4 words + 6 Fr evaluations), reconstructs the snarkjs 96-byte uncompressed G1 Keccak-256 Fiat-Shamir transcript, computes the 18-point LHS combination in a single `0x0c` G1MSM call, computes `Wxi + u * Wxiw` via `0x0c` + `0x0b`, and performs the 2-pair `0x0f` check.

All 11 contracts accepted their valid proofs (five also accepted a second independently reblinded proof via `--repeat` on `mul-public-1`, `mul-chain-120`, `plonk-cubic`, `plonk-private_product`, and `plonk-mul-chain-16`) and rejected all adversarial negative cases (**240/240** total): every mutated proof point, every mutated PLONK evaluation, every public signal `+1`, public signal `== r`, noncanonical `Fp == p`, nonzero 16-byte EIP-2537 top padding, off-curve G1 `(1, 1)`, non-subgroup G1 `(0, 2)`, non-subgroup G2 (Groth16), identity proof points (Groth16), unexpected public signals when `nPublic == 0`, truncated calldata (ABI revert), and execution on pre-Pectra Cancun without EIP-2537 precompiles (`returndatasize() == 0` -> `false`).

| BLS12-381 Circuit | Protocol | Public | Runtime B | CREATE gas | Verify gas | Negatives rejected |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `private_product` | Groth16 | 0 | 1,808 | 361,997 | 170,269 | 17 / 17 |
| `cubic` | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `mul-public-1` | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `mul-chain-120` | Groth16 | 3 | 2,351 | 470,703 | 201,684 | 20 / 20 |
| `bls_poseidon` (868 R1CS) | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `bls_poseidon_merkle_d8` (3,497 R1CS) | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `private_product` | PLONK | 0 | 7,470 | 1,495,559 | 316,863 | 25 / 25 |
| `cubic` | PLONK | 1 | 7,748 | 1,551,222 | 317,483 | 26 / 26 |
| `mul-chain-16` | PLONK | 3 | 7,657 | 1,533,001 | 323,903 | 28 / 28 |
| `bls_poseidon` (domain 2,048) | PLONK | 1 | 7,751 | 1,551,822 | 318,363 | 26 / 26 |
| `bls_poseidon_merkle_d8` (domain 8,192) | PLONK | 1 | 7,751 | 1,551,822 | 318,583 | 26 / 26 |

Verify gas is the execution cost of the first valid proof. Before each top-level `runCall`, the driver resets the access set and warms all active precompiles under [EIP-2929](https://eips.ethereum.org/EIPS/eip-2929), including `0x05` (MODEXP) and the Pectra addresses `0x0b..0x11` when active. Gas figures exclude transaction intrinsic and calldata costs. Fresh verification keys can change runtime size and gas usage.

### Node.js 24 V8 JS bundle (`docs/moon-zk.js`) large-circuit measurements

Measured on 2026-12-25 in Node.js `v24.14.1` V8 directly invoking the release JS bundle built by `demo/build_web.py` (`docs/moon-zk.js`, 1,919,125 bytes), using `webcrypto` entropy. These are single-run Node.js V8 JS bundle timings and are distinct from the Z4 headless Edge browser run (`108.5 s` for `eddsa_poseidon` in Edge 158) and the Z16 Native/Wasm/WasmGC benchmarks. Because MoonBit's JS backend emulates `UInt64` limbs in software while Wasm and Native use native 64-bit instructions, large-circuit proving in pure JS is ~17–22× slower than the Wasm target on the same Node.js 24 V8 runtime, whereas verification remains sub-second (228–833 ms).

| Case (`docs/moon-zk.js`, Node.js `v24.14.1`) | Curve / Protocol | Scale | Load (ms) | Prove (ms) | Verify (ms) | Verified |
| --- | --- | --- | ---: | ---: | ---: | :---: |
| `proveCircuit('eddsa_poseidon')` (local setup + prove + verify + SVG + Solidity) | BN254 Groth16 | 7,602 R1CS | — | 160,681.63 (total) | included | PASS |
| `proveZkey('poseidon_merkle_d8')` | BN254 Groth16 | 2,601 R1CS | 14,913.90 | 19,712.33 | 228.47 | PASS |
| `proveZkey('eddsa_poseidon')` | BN254 Groth16 | 7,992 R1CS | 49,023.57 | 44,348.33 | 256.55 | PASS |
| `proveZkey('bls_poseidon')` | BLS12-381 Groth16 | 868 R1CS | 38,172.62 | 17,240.50 | 488.28 | PASS |
| `proveZkey('bls_poseidon')` | BLS12-381 PLONK | 1,253 gates / 2,048 | 37,925.75 | 60,037.62 | 773.09 | PASS |
| `proveZkey('bls_poseidon_merkle_d8')` | BLS12-381 Groth16 | 3,497 R1CS | 173,158.03 | 49,674.02 | 552.85 | PASS |
| `proveZkey('bls_poseidon_merkle_d8')` | BLS12-381 PLONK | 5,090 gates / 8,192 | 150,206.27 | 192,018.39 | 833.49 | PASS |

## Sprint Z15 GLV and PLONK batches

### BN254 G1

With BN seed x = 4965661367192848881, let a = 2x + 1, b = 6x² + 2x and c = a + b. The scalar modulus r equals a² + bc. For λ = b/a mod r, both (a, c) and (b, −a) map to zero under (u, v) ↦ u + λv mod r. Their determinant is −r. Multiplying the generator (1, 2) by λ selects the matching β from its x coordinate. The [white-box tests](../glv_wbtest.mbt) check β³ = 1, β ≠ 1, λ² + λ + 1 = 0 and compare (βX, Y) with independent bitwise multiplication on the generator and sampled points.

[The split](../glv.mbt) subtracts round(ka/r) and round(kc/r) multiples of the two basis vectors from (k, 0). Both residual magnitudes are below 2¹²⁶. Integer reciprocal products give lower estimates. Exact remainders decide rounding. Tests reconstruct 8,192 deterministic random scalars plus boundary values including 0, 1, r−1, ±λ and both sides of the rounding thresholds. The raw U256 API also covers r and 2²⁵⁶−1. This is variable-time arithmetic.

Single multiplication shares an odd-multiple table across two signed wNAF streams. Signed Pippenger selects the window after splitting active terms. From 2,048 active terms it pairs affine bucket inputs using a reusable queue, with one inversion per group of independent sums. Equal x coordinates take the doubling or cancellation path. Tests compare bitwise sums through 2,048 inputs and a 32,768-input repetition of that reference.

Z15 checked the eight commitments separately after batch normalization. Z16 replaces that step with the transcript-bound check below. For monomial points P₀ through Pₙ and the existing SRS challenge c, the recurrence check computes L = P₁ + cP₂ + … + cⁿ⁻¹Pₙ. The second sum is exactly P₀ + cL − cⁿPₙ. This saves one full MSM with the same challenge, endpoints and pairing equation. Z15 shared inverse FFT twiddles across wires and the grand product and batch-normalized wire and quotient commitments.

### Verification contract

`plonk_verify_batch` and `bls_plonk_verify_batch` take ordered triples of a trusted VK, public inputs and a proof. An empty batch or a different `tau_g2` fails. Each VK, public arity, field encoding, point and subgroup is checked before aggregation. Canonical infinity is valid for commitments to zero. The ordinary PLONK challenges are recomputed per item. The verifier expresses the two G1 terms as the usual linearized MSM and −Wxi − u·Wxiw.

The outer Keccak-256 transcript starts with `moon-zk/plonk-batch/bn254/v1` or `moon-zk/plonk-batch/bls12381/v1` and the batch length. Each item contributes a VK digest (power, public count, k1, k2, tau and eight fixed commitments), the public count and inputs, nine proof points and six evaluations. Lengths and counters are little-endian u32. Scalars are big-endian. Points use EIP-196/197 on BN254 and compressed encodings on BLS12-381. Each weight hashes `moon-zk/plonk-weight/v1`, the full transcript digest, the zero-based index and a retry counter. Only integers in [1, r−1] are accepted. Sampling fails closed after 1,024 attempts. Distributing these weights over the two MSMs yields one two-pair Miller loop and one final exponentiation.

[Tests](../plonk_batch_wbtest.mbt) exercise batches of 1, 2, 4 and 8, including mixed circuits. They reject a changed signal at each position, changes to all nine commitment/opening points and all six evaluations, malformed fields, degenerate keys and independently valid proofs with different verifier points. The [oracle](../demo/verify_zk.py) uses two circuits per curve with one shared ceremony for the multiplication and multiplication-chain keys. MoonBit checks two snarkjs proofs, six MoonBit proofs and the combined eight, then rejects an altered signal in each batch. snarkjs 0.7.4 independently checks the MoonBit proofs one at a time.

## Sprint Z16 PLONK and application circuits

### Where time went in Z15

One instrumented Native Release process per retained Z15 PLONK key measured the following stages in ms. These diagnostics guided the changes. The rotating benchmark below uses uninstrumented executables.

| Application | Load | Table checks | Power decoding | SRS construction and recurrence | Eight fixed commitments | Prove | Whole quotient | Eight fixed FFTs |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| BN254 Merkle D8 | 2535.30 | 405.96 | 3.17 | 258.11 | 1864.31 (73.5%) | 3070.15 | 749.94 | 355.04 (11.6%) |
| BN254 EdDSA | 5184.69 | 1014.78 | 6.68 | 457.18 | 3698.73 (71.3%) | 5887.84 | 1633.05 | 783.33 (13.3%) |
| BLS12-381 Poseidon | 1139.21 | 77.84 | 250.55 | 169.26 | 638.56 (56.1%) | 878.27 | 146.10 | 66.52 (7.6%) |

The fixed commitments are a share of load time. The FFTs are a share of proving time and part of the whole quotient. On BLS12-381 the nine proving MSMs took about 713 ms together, with under 1 ms per MSM spent preparing signed bases and digits. Z16 also applies the affine bucket queue to large BLS G1 sums. Only subgroup-checked paths use the BLS GLV split. Equal and opposite points bypass the inversion queue. The BN254 base field and both scalar fields use value types for internal carries and borrows, preserving the public U256 tuple API.

### Reconstructing the blinded quotient

The [shared domain code](../plonk_domain.mbt) reuses the eight validated 4n tables and the L1 column in a binary key. Local setup builds those tables once. With w a primitive 4n-th root, the n-point inverse twiddles are w^(-4i). Reversing frequencies lets the 4n inverse reuse the forward twiddles. Public inputs use rotations of L1 up to eight signals and a single interpolated public polynomial for larger counts.

Write N = (X^n − 1)Q. Gate checks, the grand product recurrence and its closure, and Z(1) = 1 give N = 0 on H. Only the other three cosets need pointwise evaluation. Interpolating on the full unshifted domain gives N modulo X^(4n) − 1. Three cosets alone do not determine all 3n + 6 coefficients of Q.

To undo the wrap, compute the six coefficients of N at degrees 4n through 4n + 5 directly. Only the permutation products reach this range. Multiply their reversed leading six coefficients modulo Y^6, including the rotation of Z and the three sigma columns. With n ≥ 8, the constant and linear shifts cannot reach this range. Subtract those six high coefficients from the first six interpolated terms. Then Q[i] = Q[i−n] − N[i] with negative indices zero. Check that Q[3n..3n+5] equals the recovered high part and that all higher coefficients vanish. The proof transcript, split points and masks stay unchanged. Z must be affine for alpha before T and the openings can be computed. Wxi and Wxiw share a final batch inversion.

### Fixed commitment validation and security

Both SRS types retain the negatives and signed GLV images of their private powers. MSM calls use offsets into that array, including the recurrence check. The BLS recurrence now uses the same exact endpoint identity as BN254, with its original BLS transcript. Curve membership, subgroup, canonical encoding, table equality, copy-cycle, padding, Lagrange and SRS checks remain in force. The cache costs three additional affine point arrays per SRS. Local proving keys retain nine 4n columns. Imported keys share the decoder's tables.

[Key import](../plonk_zkey_codec.mbt) checks Σ wᵢ Cᵢ = Commit(Σ wᵢ fᵢ) with one eight-point MSM and one n-point MSM. The Keccak-256 seed binds the curve-specific prefix `moon-zk/plonk-fixed/bn254/v1` or `moon-zk/plonk-fixed/bls12381/v1`, the exact checked header including all commitments and X_2, SHA-256 of section 14 and eight ordered SHA-256 digests of the 32n-byte Montgomery coefficient slices. Lengths are fixed by the checked dimensions. The same rejection sampler as proof batching derives independent nonzero weights by index. For background on deriving batch coefficients from all inputs, see [BIP 340 batch verification](https://bips.dev/340/#batch-verification). The transcript here is specific to PLONK keys.

In a prime-order group, one wrong commitment always fails because its error has nonzero weight. For multiple errors, fixing all but one weight of a nonzero error leaves at most one cancelling value. Under the random-oracle model this gives at most 1/(r−1) per distinct transcript, subject to hash security, with a union bound over attempts. This replaces deterministic individual equalities with a probabilistic batch check. It cannot authenticate a maliciously substituted circuit or establish destruction of toxic waste. Pin the trusted VK and authenticate the ceremony independently. [Regression tests](../plonk_zkey_test.mbt) replace each of eight slots on each curve with a different valid subgroup point and require the specific folded-commitment error.

<a id="sprint-z14-application-circuits"></a>

### Application fixtures

[Application fixtures](../demo/application_circuits.py) · [Independent prover and verifier](../demo/application_oracle.cjs) · [Benchmarks](../demo/benchmark_circuits.py) · [Quick check](../demo/quickstart_verify.py)

### What the proofs bind

| Curve | Statement | Original → oracle R1CS | Wires | Public signals | Groth16 domain | PLONK gates / domain |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| BN254 | Depth-8 Poseidon Merkle membership | 1,977 → 2,601 | 2,611 | root | 4,096 | 4,178 / 8,192 |
| BN254 | Baby Jubjub EdDSA-Poseidon signature | 7,602 → 7,992 | 7,737 | Ax, Ay, message | 8,192 | 12,328 / 16,384 |
| BLS12-381 | Chained Poseidon compressions | 868 | 871 | digest | 1,024 | 1,253 / 2,048 |
| BLS12-381 | Depth-8 Poseidon Merkle membership | 3,497 | 3,507 | root | 4,096 | 5,090 / 8,192 |

The two BN254 examples start with the existing MoonBit gadgets. The first uses leaf 1234567, siblings 11 through 88 in steps of 11 and alternating directions starting on the left. The signature uses the library's demo key and transcript. The oracle rewrites constant-factor constraints as `(kA − C) × 1 = 0` because snarkjs 0.7.4 adds C in that PLONK branch. Each shared wide input gets a new wire and a defining equality. Subtracting multiples of earlier equalities keeps the MDS rows sparse. Eliminating the new wires recovers the original equations. Both protocols use the same normalized R1CS and witness, with public signals checked against the originals.

The external BLS12-381 fixture computes `H(H(0, 1234567), 789)` with private message words. H permutes the state `[0, left, right]` and returns lane zero. It uses the BLS scalar field, Grain with 255-bit rejection sampling, width three, 8 full and 57 partial rounds, exponent five and Cauchy entries `1/(3+i+j)`. The first round folds constant-only powers. This is a demo parameterization without an external Poseidon compatibility claim.

The BLS D8 fixture uses the same H and the same path convention as BN254. The 17 private inputs are the leaf, eight siblings and eight directions. For each level, constrain b(b−1) = 0 and d = b(current−sibling). Hash (sibling+d, current−d). Only the final root is public. A separate numeric evaluation checks all eight intermediate digests. With all other wires fixed, the oracle flips each direction and tries 2 in each slot. The PLONK prover must reject all 16 witnesses. In an application the verifier must pin the approved root.

### Key and proof checks

`python3 demo/verify_zk.py` creates fresh snarkjs 0.7.4 power-14 BN254 and power-13 BLS12-381 transcripts. Each has two local demo contributions and each Groth16 key has two Phase-2 contributions. snarkjs checks the prepared transcripts, witnesses and contributed Groth16 keys. Both provers consume the same key and witness per row. MoonBit checks byte-for-byte round trips of both files. The oracle compares every exported VK field, checks both proof directions and independently changes each public signal and a proof point. The BN254 PLONK CLI accepts `--solidity` after `--check-roundtrip` to emit the verifier and calldata from the imported key.

BN254 now rejects identity, generator and negated generator at the KZG verifier point, SRS constructor and PLONK VK boundary. Tests recompute all powers and fixed commitments at both degenerate values. They also check direct VK rejection and a valid control. These checks cannot prove that a ceremony trapdoor was discarded. The four targets passed `moon check --deny-warn` and `moon test --deny-warn` (109 each on Wasm and Native, 103 each on WasmGC and JS). The BN254 Python differential run passed 112,992 cases with 112,168 distinct inputs. The BLS oracle passed 2,048 cases including 681 Python arithmetic and encoding checks.

### Z16 application timings and EVM execution

Windows 11 x64, Core Ultra 9 275HX, MoonBit 0.1.20261126 Release and Node 24.14.1, 2026-12-17. Each cell shows **load / prove / verify** in milliseconds. Z15 (`afd4954`) and Z16 consumed identical keys and witnesses, including the new BLS Merkle D8 fixture. Each stage reports the median of three fresh processes per target in rotating order. File I/O, startup and ceremonies are excluded. Node V8 hosts both Wasm builds.

MoonBit validates a reusable proving key and decodes the witness before timing the proof. The snarkjs column times VK export on an initialized curve, then its prover reads further key sections and the witness from memory. The load columns measure different operations. Fixed blinding is for MoonBit digest comparisons only. Interoperability tests use fresh randomness.

| Circuit | Z15 Native | Z16 Native | Z16 Wasm | Z16 WasmGC | snarkjs 0.7.4 |
| --- | ---: | ---: | ---: | ---: | ---: |
| BN254 Merkle D8 · Groth16 | 779.99 / 852.36 / 14.76 | 241.33 / 379.68 / 5.08 | 796.90 / 1176.97 / 17.86 | 1390.57 / 1671.15 / 24.79 | 6.59 / 179.52 / 10.08 |
| BN254 Merkle D8 · PLONK | 3040.97 / 3540.20 / 13.47 | 569.62 / 1683.13 / 4.79 | 1366.22 / 4350.40 / 13.02 | 1756.31 / 5195.05 / 16.40 | 1.08 / 3355.25 / 12.85 |
| BN254 EdDSA · Groth16 | 2217.78 / 1559.60 / 14.60 | 808.34 / 765.36 / 4.77 | 2510.02 / 2184.06 / 16.02 | 3199.98 / 2822.52 / 27.95 | 5.18 / 226.54 / 8.94 |
| BN254 EdDSA · PLONK | 5776.52 / 7289.29 / 15.02 | 1225.40 / 4135.89 / 6.12 | 2908.49 / 9643.18 / 17.83 | 4961.96 / 13226.24 / 17.43 | 1.57 / 8308.79 / 18.01 |
| BLS12-381 Poseidon · Groth16 | 591.64 / 240.39 / 7.44 | 543.44 / 231.75 / 8.16 | 2063.92 / 927.04 / 37.40 | 2838.46 / 1435.52 / 42.42 | 8.87 / 199.18 / 17.85 |
| BLS12-381 Poseidon · PLONK | 1489.30 / 1185.35 / 9.71 | 553.28 / 691.66 / 9.32 | 2319.58 / 2770.83 / 43.51 | 2730.78 / 4328.64 / 54.14 | 1.58 / 1313.07 / 24.21 |
| BLS12-381 Merkle D8 · Groth16 | 2385.77 / 905.99 / 16.33 | 2399.83 / 725.93 / 8.80 | 9706.88 / 3085.04 / 35.89 | 11661.54 / 4114.46 / 40.42 | 8.47 / 332.95 / 13.99 |
| BLS12-381 Merkle D8 · PLONK | 4981.91 / 4794.00 / 9.06 | 1819.36 / 2304.39 / 9.74 | 7148.52 / 8671.32 / 33.51 | 8337.04 / 11961.60 / 39.16 | 1.14 / 3101.95 / 18.62 |

**Native PLONK** proved and verified faster than snarkjs on all four applications. The snarkjs/Z16 ratios were 1.35–2.01× for proving and 1.91–2.94× for verification. Against Z15, PLONK load improved 2.69–5.34× and proving improved 1.71–2.10×. For a single proof including load, the sum of load and prove medians on BLS Merkle D8 was 4,123.75 ms versus 3,103.08 ms for snarkjs. Key reuse matters on this circuit.

Native Groth16 verified faster than snarkjs but proved slower on all four. Compared with Z15, BLS Merkle D8 PLONK verification took 7.4% longer, BLS chained Poseidon Groth16 verification took 9.7% longer and BLS Merkle D8 Groth16 loading took 0.6% longer. Both Wasm targets were slower than snarkjs at proving all eight cases. Only BN254 EdDSA PLONK verification was faster on both Wasm targets. Three trials do not establish a stable advantage for close results.

**Eight PLONK proofs, individual → batch (ms).** BN254 combines four Merkle D8 and four EdDSA proofs. BLS12-381 combines four chained Poseidon and four Merkle D8 proofs. All eight snarkjs proofs per curve are distinct. The benchmark warms both paths, alternates their timing order and excludes JSON parsing. The ratio divides the two medians. snarkjs provides only individual verification.

| 8 × PLONK | Z15 Native | Z16 Native | Z16 Wasm | Z16 WasmGC | snarkjs 0.7.4 |
| --- | ---: | ---: | ---: | ---: | ---: |
| BN254 | 98.11 → 27.01 (3.63×) | 37.95 → 13.32 (2.85×) | 108.72 → 39.54 (2.75×) | 153.28 → 43.73 (3.51×) | 85.53 |
| BLS12-381 | 73.62 → 40.40 (1.82×) | 71.10 → 39.93 (1.78×) | 306.75 → 165.70 (1.85×) | 386.21 → 222.70 (1.73×) | 125.86 |

| Operation (ms) | Z15 Native | Z16 Native | Z16 Wasm | Z16 WasmGC |
| --- | ---: | ---: | ---: | ---: |
| Fulu setup | 1595.13 | 1567.47 | 5771.82 | 7543.13 |
| Blob commit | 185.24 | 126.28 | 540.14 | 634.83 |
| Blob prove | 166.44 | 122.57 | 487.09 | 642.69 |
| Blob verify | 9.96 | 8.57 | 33.42 | 36.91 |
| PeerDAS 128 cells + proofs | 4327.42 | 4324.15 | 15936.10 | 19312.57 |
| Authenticate 65 | 45.67 | 47.25 | 148.72 | 165.18 |
| Recover 65 → 128 | 987.40 | 874.96 | 3569.34 | 4055.48 |

All 4,096 blob field elements come from SHA-256 of the four-byte big-endian index reduced modulo Fr. The pinned Fulu setup serves both protocols. Cell generation includes first-use FK20 work. Authentication binds the odd indices and index 64 to one commitment before recovery. The 128 recovered cells and proofs must match byte for byte. snarkjs 0.7.4 has no Blob KZG or PeerDAS API. Native recovery took 11.4% less time and authentication took 3.5% longer. Initial cell generation stayed within 0.1% of Z15.

| BN254 | Runtime B | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: |
| Merkle D8 · Groth16 | 1,314 | 263,104 | 196,283 |
| Merkle D8 · PLONK | 6,160 | 1,233,279 | 285,949 |
| EdDSA · Groth16 | 1,686 | 337,572 | 209,303 |
| EdDSA · PLONK | 6,162 | 1,233,679 | 291,653 |

Local Shanghai EVM execution with solc 0.8.30 (200 optimizer runs) and @ethereumjs/vm 8.1.1. Bytes count deployed runtime code. Gas excludes transaction intrinsic and calldata costs. Ceremony keys can change these figures. BLS12-381 Solidity deployment was not part of Z16 and was added in [Z17](#sprint-z17-pectra-eip-2537-bls12-381-solidity-verifiers).

Ratios above 1× favor Z16 Native. JS in the next table means snarkjs 0.7.4. No ratio is reported for VK export versus full key validation.

| Native comparison | Load Z15/Z16 | Prove Z15/Z16 | Verify Z15/Z16 | Prove JS/Z16 | Verify JS/Z16 |
| --- | ---: | ---: | ---: | ---: | ---: |
| BN254 Merkle D8 · Groth16 | 3.23× | 2.24× | 2.91× | 0.47× | 1.98× |
| BN254 Merkle D8 · PLONK | 5.34× | 2.10× | 2.81× | 1.99× | 2.69× |
| BN254 EdDSA · Groth16 | 2.74× | 2.04× | 3.06× | 0.30× | 1.87× |
| BN254 EdDSA · PLONK | 4.71× | 1.76× | 2.45× | 2.01× | 2.94× |
| BLS12-381 Poseidon · Groth16 | 1.09× | 1.04× | 0.91× | 0.86× | 2.19× |
| BLS12-381 Poseidon · PLONK | 2.69× | 1.71× | 1.04× | 1.90× | 2.60× |
| BLS12-381 Merkle D8 · Groth16 | 0.99× | 1.25× | 1.85× | 0.46× | 1.59× |
| BLS12-381 Merkle D8 · PLONK | 2.74× | 2.08× | 0.93× | 1.35× | 1.91× |

**Earlier Z14 G2 import comparison.** EdDSA Groth16 key validation repeatedly computes [x]Q. A width-4 non-adjacent expansion of the fixed BN parameter uses four odd multiples per point. Tests compare it with generic multiplication on subgroup and non-subgroup points. The five-run alternating Native comparison used a separate contributed key with the same witness. Median load fell from 3,696.91 to 3,138.65 ms (15.10%). Proving changed from 2,638.82 to 2,706.70 ms and verification from 28.04 to 21.17 ms. All ten proof SHA-256 values were `4b96750e6723738f8f59fd55446f6c11e025e9a5ca495ecdd00e4de10d607faf`.

### Fixed-blinding regression

Each SHA-256 covers serialized MoonBit proof JSON. On the original six application keys Z16 Native reproduced the archived Z15 values. On the eight new keys, Z15 Native, Z16 Native, Z16 Wasm and Z16 WasmGC agreed on every trial. A new ceremony changes the keys and therefore the proof hashes.

| Circuit | Retained Z15 inputs | Fresh Z16 inputs |
| --- | ---: | ---: |
| BN254 Merkle D8 · Groth16 | `3fdfdc28f87eebb9134e10923ee494ece478b04d560742309ff7f6680455e1c4` | `66946e34891601a767e92ba5aa2a4e2575de53b0aa58a96f80ca859fdcf2aa23` |
| BN254 Merkle D8 · PLONK | `1ec82bf7ec38728891203f1c987cee556e667444a373430090a2b72b6af8ce30` | `bc272420bb8b1f09ec8908a299dea3545eadbf09bcdf42ed1906a04ac1c1ca19` |
| BN254 EdDSA · Groth16 | `6b12e0eedf7253e546dbba2c98f63983fca30ac95c52e2455b80beb1b7a8b2a9` | `c749dd10af6d0abad253da6a3852d8a58d4b651321dfb70bdb7e1293bb307253` |
| BN254 EdDSA · PLONK | `05478a3427f98d60bd20e9343323f88a23551075d5410d777051c991dc7f5c73` | `bf4e693ff863c3283daa8854ecdc87d7c1876a3f009249330fc1c2f155c99296` |
| BLS12-381 Poseidon · Groth16 | `38b123cf536e16ac9c5f6336b44fcf7e88308b2887e47649fef9cd3196ff6ea5` | `2ba4d965fafec2ee47c22dbce6da0b76afa857ba21763b4a896ec62c5814ce1d` |
| BLS12-381 Poseidon · PLONK | `746ddaf77a0b634220f8ece0cf5afe4d6c2d9ad1912d16ab6146cf617be3d80d` | `424ce5674b9a86e67578c9ef4570b42804633564106a3cc9966c538cf43b9b29` |
| BLS12-381 Merkle D8 · Groth16 | — | `196e6c6bcdc7c42289c421455b3c8abbebbfac605b3cf918594812a018598e3f` |
| BLS12-381 Merkle D8 · PLONK | — | `02a47322123f45bfb1eed2777fa19284e1a0fc9f5e0791f2775e823578c3ad79` |

The six smaller binary PLONK fixtures also matched across the two Native executables on identical keys, including the zero-public cases where snarkjs 0.7.4 cannot produce a proof. The oracle records these values in `demo/out/plonk-zkey-oracle.json` when a baseline is supplied.

| PLONK key | Z15 and Z16 Native proof SHA-256 |
| --- | ---: |
| bls12381 · mul-public-1 | `e5bd8a9d36b00849bf4315e7a2b182a8f22f0b1267fe24893f3a263d5d110033` |
| bls12381 · mul-chain-16 | `6cd1d61d4ac4c21553241d594b76b361c244c180a709e285ac730f0d578a92a3` |
| bls12381 · mul-public-0 | `ae0a4814b1b266f227b3e88a538a77ad84f6aea18a2e9d36c558d3de3e32f7eb` |
| bn128 · mul-public-1 | `d8834c43f277bfa5ca27cf5d29778944b78fc4e66d53d3b6c88dd389039ffc66` |
| bn128 · mul-chain-16 | `8e1a83f2b9ec3f7d2b45add0deccb079f9b7fb8e372bb8d185b6018b519fcc23` |
| bn128 · mul-public-0 | `8732312f267a348d28cb4d8ae47039adcc3c0f850ed0ee8e30037bc85a4751ac` |

Run `python3 demo/verify_zk.py --baseline-cli PATH` followed by `python3 demo/benchmark_circuits.py --baseline-cli PATH` with the saved Z15 Native Release executable. Omit the flag on both commands for a standalone run. The benchmark checks the input digests and batch composition and writes all samples, binary hashes and medians to `demo/out/benchmark-circuits.json`.

## Sprint Z13 binary PLONK keys

[The zk-oracle job](../.github/workflows/ci.yml) runs [verify_zk.py](../demo/verify_zk.py). For each curve, snarkjs 0.7.4 generates three PLONK keys from the prepared Powers of Tau. MoonBit compares every byte after rebuilding the sections, checks the complete exported VK against `zKey.exportVerificationKey` and produces three independently blinded proofs per key. All 18 proofs passed native and snarkjs verification. A changed private wire failed before export in all six cases.

For multiplication (one public signal) and a 16-step chain (three public signals, 32 internal additions), snarkjs also proves with the same key. MoonBit verifies with its own VK export. Both verifiers reject a modified opening and changes to each public signal tested separately. snarkjs additionally rejects a changed `eval_s2`. For the private product, setup writes one Lagrange polynomial. The 0.7.4 prover allocates space for zero polynomials in `computeT` and still reads L1, so the reverse direction is excluded for these two rows. MoonBit uses the standard key unchanged and snarkjs verifies the result with an empty public array.

### Native Release measurements

Local Windows run on 2026-12-15 with MoonBit `0.1.20261126` and Python 3.13.12. Each time is the median in milliseconds across three CLI invocations on the same machine. Decoding includes structural, field, group, polynomial, commitment and SRS checks. Proving includes witness extension. Verification measures native self-verification. Timings exclude process startup, file I/O, re-encoding, witness decoding, entropy acquisition and JSON serialization. The script records samples in `demo/out/plonk-zkey-oracle.json` and the table in `demo/out/zk-oracle-summary.md`.

| Curve | Circuit | Key bytes | Gates | Domain | Decode (ms) | Prove (ms) | Verify (ms) | MoonBit → snarkjs | snarkjs → MoonBit |
|---|---|---:|---:|---:|---:|---:|---:|---|---|
| BN254 | Multiplication | 13,420 | 2 | 8 | 27.09 | 22.38 | 14.02 | PASS | PASS |
| BN254 | Chain, 16 steps | 121,016 | 51 | 64 | 75.05 | 69.27 | 22.09 | PASS | PASS |
| BN254 | Private product | 13,408 | 1 | 8 | 22.70 | 23.00 | 13.02 | PASS | n/a |
| BLS12-381 | Multiplication | 14,204 | 2 | 8 | 17.81 | 15.25 | 7.92 | PASS | PASS |
| BLS12-381 | Chain, 16 steps | 123,592 | 51 | 64 | 66.04 | 56.33 | 9.00 | PASS | PASS |
| BLS12-381 | Private product | 14,192 | 1 | 8 | 15.37 | 13.36 | 7.85 | PASS | n/a |

The four `moon check` and `moon test` runs used `--deny-warn`. Wasm and native passed 100 tests each. Wasm GC and JS passed 94 each. Black-box fixtures use a direct inverse DFT and a known test-only trapdoor to build independent keys with a different section order. Tests cover both protocols and curves, truncated and duplicate sections, count and wire bounds, field overflows, off-curve and non-subgroup points, inconsistent powers and commitments, short entropy, incorrect witnesses and tampering. White-box tests also change copy cycles, padding and Lagrange values while retaining internally consistent FFT samples.

### File layout and validation

The v1 writer in snarkjs 0.7.4 emits sections 3–14 followed by 1 and 2. The decoder requires exactly one of each and preserves physical order. Section 1 contains protocol ID 2. Section 2 stores the widths and primes q and r, then five little-endian u32 counts (variables, public signals, domain, additions and constraints). These counts start at byte 72 for BN254 and 88 for BLS12-381. Two Montgomery scalars k1 and k2 precede eight affine G1 commitments and G2 X_2. Header lengths are 796 and 1,132 bytes respectively.

Section 3 stores two wire indices and two Montgomery factors per addition. Sections 4–6 map A, B and C. Wire 0 in those maps is a zero cell. The original witness still starts with ONE. Sections 7–11 contain Qm, Ql, Qr, Qo and Qc. Sections 12 and 13 contain the three permutation polynomials and max(1, nPublic) Lagrange polynomials. Each block has n coefficients and 4n evaluations. Section 14 contains n + 6 monomial G1 points.

The decoder recomputes the extended FFT tables, checks padding, public and addition gates, reverse copy cycles and Lagrange basis values, and checks all eight commitments against the imported powers using the [Z16 batch check](#fixed-commitment-validation-and-security). The SRS recurrence uses a batched pairing. Canonical infinity is valid for zero commitments. All powers and X_2 must be nonzero. BN254 G1 has cofactor one. BN254 G2 and both BLS groups receive explicit subgroup checks. Authenticate the ceremony and the circuit VK independently.

## Sprint Z12 BLS12-381 universal PLONK

The [zk-oracle script](../demo/verify_zk.py) reuses the power-7 `bls12381` file generated and verified by snarkjs 0.7.4 for Z11. Five circuits have the same G2 verifier point. The script preprocesses each circuit independently, compares that VK with the one exported by each of three fresh proofs, checks that blinding changes the proofs and verifies the last bundle in both MoonBit and snarkjs. Both reject a substituted Wxi and a changed first public signal where present. MoonBit also rejects the factor proof under the cubic VK.

In the opposite direction, snarkjs sets up and proves the external 16-step multiplication chain using the same file. The oracle checks all three signals against the witness. MoonBit verifies the JSON bundle and rejects independent changes to each public signal and to `eval_s2`. That Z12 check uses only the exported JSON in MoonBit. Z13 adds direct use of the binary key.

The local run on 2026-12-15 used these artifacts. The two local Phase-1 contributions draw fresh randomness on each rerun.

- Shared prepared `.ptau` SHA-256 `fb8d9ae8984981c6f9b5327660721d15aef76cbb2ed61b1f0d9f2380f21cda72`
- [c-kzg trusted setup](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/trusted_setup.txt) SHA-256 `d39b9f2d047cc9dca2de58f264b6a09448ccd34db967881a6713eacacf0f26b7`. Cubic preprocessing with Lagrange-only Deneb JSON produced the same VK as proving with the full text file containing Fulu monomial powers.

### Native Release measurements

Windows x64, Intel Core Ultra 9 275HX, MoonBit `0.1.20261126`, Python 3.13.12. The JS unit suite and Node smoke tests ran concurrently. Timings are medians in milliseconds across three fresh CLI processes. Preprocessing combines R1CS compilation and fixed commitments. Verification includes point validation. SRS parsing and recurrence checks, witness construction, randomness acquisition, JSON and I/O are outside the timers. Raw samples and the CI summary go to `demo/out/bls-plonk-oracle.json` and `demo/out/zk-oracle-summary.md`.

| Circuit and setup | Public | Gates | Domain | Preprocess | Prove | Verify | MoonBit / snarkjs |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| cubic · ptau | 1 | 4 | 8 | 11.42 | 15.69 | 11.49 | PASS / PASS |
| factor · ptau | 1 | 4 | 8 | 11.38 | 17.71 | 9.69 | PASS / PASS |
| range8 · ptau | 1 | 16 | 16 | 14.96 | 22.87 | 8.83 | PASS / PASS |
| private_product · ptau | 0 | 1 | 8 | 2.05 | 14.71 | 7.93 | PASS / PASS |
| mul-chain-16 · external R1CS and WTNS · ptau | 3 | 51 | 64 | 42.25 | 65.19 | 9.95 | PASS / PASS |
| cubic · Ethereum | 1 | 4 | 8 | 10.42 | 14.25 | 8.13 | PASS / PASS |

### SRS and proof checks

The loader checks the BLS base prime, power and section lengths, both canonical generators, and every monomial G1 and G2 point in sections 2 and 3 for canonical coordinates, curve membership, non-infinity and subgroup membership. A Fiat–Shamir batched pairing checks the retained G1 recurrence against G2[1]. Authentication of the original file and verification of contributor records remain separate steps. The Ethereum path takes the requested monomial prefix directly or uses a forward G1 FFT on the bit-reversed Lagrange basis. The deployment limit for that setup is a 2,048-point PLONK domain because the quotient requires degree `n + 5`.

The three-wire prover uses the ffjavascript root derived from 5 for PLONK and the Deneb root derived from 7 for Ethereum conversion. It samples eleven masks and uses the Keccak transcript with 96-byte uncompressed G1 points and 32-byte scalars. The verifier checks all points before subgroup MSM and a two-term pairing product. A zero polynomial may commit to the canonical identity. Tests alter each of the seven commitments, two openings and six evaluations independently. They also exercise all eight fixed commitments, noncanonical fields, off-curve points, G1/G2 torsion, a BN254 header, inconsistent powers and undersized SRS inputs.

### Studio

The Node smoke test drives the Worker dispatch for local Groth16, shared-SRS PLONK and PeerDAS. It checks changed A and Wxi points, separate Web Crypto draws, and byte equality of all 128 cells after random samples of 64 and 96. A 63-cell sample fails. In that historical build the interactive path cached the local extension and ran Reed–Solomon recovery without FK20 proof regeneration or KZG authentication. See [Z9](#sprint-z9-authenticated-peerdas-recovery) for authenticated recovery.

On 2026-12-15, `demo/build_web.py` passed all eight existing BN254 Groth16 presets, the PLONK, precompile, signature, external proof and missing-entropy checks, and all three new demos. In that Node 24 run the dispatch calls took 1,627 ms for BLS Groth16 and 6,019 ms for the two PLONK circuits. Recovery took 1,158 ms with 64 cells including the initial extension, then 722 ms with 96 cells using the cached extension. These are single Node samples. Browser rendering and Worker startup are outside the measurement.

Formatting and all four deny-warn checks passed. Wasm and native passed 95 tests each, Wasm GC and JS 89 each. A separate Wasm check compiled the root library with only core imports.

## Sprint Z11 BLS12-381 Groth16

The [zk-oracle job](../.github/workflows/ci.yml) runs [verify_zk.py](../demo/verify_zk.py). A Python fixture writer encodes the multiplication statement `7 × 13 = 91` and a 120-step multiplication chain over BLS12-381 Fr. The chain has three public signals and uses a 128-point FFT domain. The script selects `bls12381` in ffjavascript and uses snarkjs 0.7.4 to generate a power-7 accumulator, make two independent local contributions, prepare Phase 2 and verify the result. It then checks each witness and verifies each final key against its circuit and the prepared accumulator after two more contributions. These local ceremonies exercise the formats and verification procedures. Deployment requires independent participants and an authenticated VK.

| Direction | Prover | Verifier | Both circuits |
| --- | --- | --- | --- |
| A | MoonBit with contributed `.zkey` and `.wtns` | snarkjs with its own exported VK | PASS |
| B | snarkjs with the same contributed key | MoonBit with snarkjs JSON | PASS |
| C | MoonBit with fresh single-party setup and proving | snarkjs with MoonBit JSON | PASS |

For each direction the verifier rejects replacing A with C and independently incrementing the first public signal. The two VK exports under each contributed key agree on all fields, including `vk_alphabeta_12`. The latter uses the cube of the library's exact pairing to match ffjavascript. The zero-public case runs separately in MoonBit tests.

### Native Release timings

The [Z11 run](https://github.com/Sam-Hui-dot/moon-zk/commit/3088cd3) on 2026-12-15 used one Windows x64 host with MoonBit `0.1.20261126` and Python 3.13.12. The table gives the median of three fresh CLI processes per path, in milliseconds. The CLI measures the prover and its own verification separately, including verifier point validation. Setup, key decoding, entropy acquisition, binary round trips, JSON conversion and file I/O fall outside the timers. The JS unit suite was running concurrently, so these values describe the local oracle run under load.

| Constraints | Public signals | Contributed prove | Verify | Local prove | Verify |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1 | 2.69 | 6.95 | 2.53 | 7.35 |
| 120 | 3 | 70.49 | 8.40 | 81.09 | 10.05 |

### Encoding and verification

- The BLS codecs check the 32-byte scalar prime in `.r1cs` v1 and `.wtns` v2. Both files and each contributed `.zkey` v1 round-trip byte for byte in the oracle. The ten-section zkey decoder checks both primes and parses 48-byte Montgomery Fp coordinates, 96-byte Fp2 values in c0/c1 order, coefficients scaled by R² and variable-length Phase-2 records. Re-encoding rebuilds the query tables and preserves section order and transcript bytes.
- The native prover uses a monomial quotient. Imported keys require section 9's shifted Lagrange basis. The shift is `5^((r−1)/(2n))` in ffjavascript. The Deneb root derived from 7 orders those points differently. Both paths use the BLS radix-2 FFT and signed subgroup MSM.
- Before subgroup multiplication or pairing, the verifier validates canonical field values, curve equations and prime-order membership in G1 and G2. Proof and setup points must be finite. IC entries can be canonical identities. Batch verification binds the VK, ordered proofs and public inputs in a domain-separated SHA-256 transcript, derives nonzero weights by HMAC-SHA-256 rejection sampling and shares one final exponentiation across `k + 3` terms.
- Negative tests include cancelling errors in two proofs, invalid witness assignments, insufficient randomness, wrong input counts, malformed JSON, noncanonical decimals and projective triples, off-curve and non-subgroup points, cross-curve headers, malformed sections and out-of-range coefficients. Import checks encoding and group membership. Ceremony authentication remains a separate step.

## Sprint Z10 BLS12-381 performance

Measured on 2026-12-13 on one Windows 11 x64 host (build 26200, Intel Core Ultra 9 275HX, MoonBit `0.1.20261126` / `ccd306a`, Python 3.13.12). Each release median follows one warm-up and uses three timed samples. All 15 medians improved by 1.50×–5.63× (baseline divided by Z10).

The first 11 rows use native `bench-bls` with cached FK20 bases. The last four use the independent PeerDAS consumer in fresh processes. Its positive path includes the first FK20 precomputation and the timed recovery, excluding setup loading, compilation and negative cases. Wasm runs under MoonRun.

| Operation | 70ef86a (ms) | Z10 (ms) | Speedup |
| --- | ---: | ---: | ---: |
| BLS12-381 single pairing | 6.5999 | 2.5796 | 2.56× |
| EIP-2537 G1 MSM, 128 records | 65.6270 | 25.5631 | 2.57× |
| Deneb blob commitment | 277.2501 | 181.6195 | 1.53× |
| Deneb `compute_blob_kzg_proof` | 283.6267 | 175.3998 | 1.62× |
| Deneb `verify_blob_kzg_proof` | 48.6806 | 8.6514 | 5.63× |
| PeerDAS 128 cells and proofs | 1,763.9145 | 914.2702 | 1.93× |
| PeerDAS 64 → 128 with proofs | 1,897.5613 | 946.2871 | 2.01× |
| PeerDAS batch verify, 64 cells | 81.6176 | 43.0671 | 1.90× |
| `bls_sign` | 5.7468 | 2.3119 | 2.49× |
| `bls_verify` | 23.6153 | 5.5161 | 4.28× |
| `bls_fast_aggregate_verify`, 128 signers | 83.5112 | 29.9630 | 2.79× |
| Native demo, positive path | 17,612.6011 | 5,193.0602 | 3.39× |
| Native demo, 65 → 128 recovery | 1,829.2180 | 854.1100 | 2.14× |
| Wasm demo, positive path | 47,114.1925 | 21,139.4566 | 2.23× |
| Wasm demo, 65 → 128 recovery | 5,107.7109 | 3,396.0115 | 1.50× |

These are short local runs. For instance, baseline blob verification ranged from 27.5875 to 49.6659 ms. The ratios describe these samples and include host variability.

### How to reproduce

Run the following Python from the repository root at each revision. The existing benchmark helper builds the release CLI, generates a deterministic dense 4,096-element blob and 128 MSM records, and invokes `cmd/main bench-bls`. File reads, setup parsing, key generation and signature aggregation precede timing. The EIP-2537 measurement includes decoding and subgroup checks. The 64-cell benchmark uses even indices.

```python
import json
import sys
sys.path.insert(0, "demo")
from benchmark import DEMO_OUT, benchmark_bls, ensure_native_cli

DEMO_OUT.mkdir(parents=True, exist_ok=True)
print(json.dumps(benchmark_bls(ensure_native_cli(), 3)["samples_ms"]))
```

Run each [consumer command](#sprint-z9-authenticated-peerdas-recovery) four times, discard its first execution and take separate medians of `Positive path` and `including recovery`. The 65-cell consumer authenticates all odd indices plus index 64. Recovery regenerates every proof. The script's separate `Build and run` timer also includes compilation, setup loading and rejection tests. Its medians fell from 25.84 to 11.47 seconds on native and from 62.89 to 32.32 seconds on Wasm.

### Arithmetic and validation

- **Fp and Fp²**. A square needs 15 cross products and six diagonal products before Montgomery reduction. The full multiplier and squarer share that reduction. The Karatsuba sums stay below twice the modulus, with $4p^2 < p\cdot 2^{384}$ bounding their product.
- **Subgroup operations**. For the negative curve seed $x$, write $k=a+x^2b$ with $a,b<x^2$. G1 uses $[a]P-[b]\phi(P)$ with a shared odd-multiple table. G2 splits once more in radix $|x|$ using $-\psi$. Signed Pippenger chooses the window from the expanded point count. General MSM still supports curve points outside the subgroup. EIP decoding and subgroup checks remain in place. Arithmetic is variable-time.
- **FK20 and pairing**. Split radix replaces some general rotations by quarter turns via $\phi([x]P)$ or its negative. The Miller loop precomputes $3P_x$ and $-P_y$ per pair, starts with the first sparse line and shares the accumulator across pairs.
- **White-box checks**. `bls_perf_wbtest.mbt` compares against shift-and-add multiplication, schoolbook Fp² arithmetic, naive point multiplication and MSM, both directions of the scalar FFT and dense extension-field multiplication. The older sprint tables below record separate historical runs.

## Sprint Z9 Authenticated PeerDAS recovery

From the repository root with MoonBit and Python 3.11+ installed, run either command.

```bash
python3 demo/verify_peerdas_demo.py                 # native release, also in bls-oracle CI
python3 demo/verify_peerdas_demo.py --target wasm   # Wasm release via MoonRun
```

The driver uses `verify_bls.trusted_setup()` to download or reuse the SHA-256-pinned Fulu setup. It stages the independent [consumer](../demo/peerdas_recovery_demo/) and embeds the inputs in a temporary workspace under `demo/out/` against the local library. The application prefixes the raw `LICENSE` bytes with a four-byte big-endian length, zero-pads to 4,096 groups of 31 bytes and prepends a zero byte to each group. Every scalar is below $2^{248}$, so the frame holds up to 126,972 bytes without modular reduction.

The receiver keeps the 64 odd indices plus index 64 in ascending order, losing even the length header. It supplies the producer's commitment A for every claim in one batch before recovery. In an application, obtain A from an authenticated source. Recovery checks the index structure but cannot establish provenance. The demo compares all 128 recovered cells and proofs with the originals, decodes the first 64 cells and checks length, SHA-256 and byte equality.

| Input | Required outcome |
| --- | --- |
| 63 cells | Recovery raises `InvalidInput` |
| 65 cells with a duplicate index | Recovery raises `InvalidInput` |
| One low bit flipped in a canonical scalar | Verification returns `false` before recovery |
| Cell 127 and its proof from a second blob B built from the snarkjs `proof.json` fixture | B alone and the mixed A/B batch verify under their respective commitments. Binding all 65 claims to A returns `false` before recovery |

The positive-path timer includes initial FK20 precomputation and excludes setup loading and negative cases. The recovery timer covers the recovery API including proof regeneration. Neither command uses a browser.

## Sprint Z7 Fusaka PeerDAS cell KZG

The Fulu extended domain uses 8,192 roots of unity. Bit reversal groups the evaluations into 128 cosets, each carrying 64 canonical big-endian scalars. Recovery uses the missing-coset vanishing polynomial $Z(X)=z(X^{64})$ and recovers erased evaluations as $(PZ)'/Z'$. The caller can provide any subset of 64–128 valid cells in strictly ascending index order after verifying them against the same expected blob commitment. Batch verification alone can succeed across different commitments. Inconsistent cells fall outside the recovery guarantee. [Fulu polynomial commitments sampling](https://github.com/ethereum/consensus-specs/blob/v1.6.0/specs/fulu/polynomial-commitments-sampling.md)

The first dense blob proof request precomputes the G1 transforms for FK20 and reuses them for later requests with the same setup. Batch verification deduplicates commitments in first-seen order, derives the challenge using `RCKZGCBATCH__V1_`, aggregates interpolations per coset and verifies a two-pairing equation with the G2 power at index 64. White-box tests check the challenge against the official empty and single-cell digests. [c-kzg FK20 implementation](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/eip7594/fk20.c)

The cross-target recovery tests compare all cells and proofs after retaining 64 odd indices or irregular subsets of 65, 96 and 127 indices. The following tests exercise different proof generation paths.

- **Cross-target white-box test.** For $P(X)=X^{128}$ and cell shift $h$, the quotient is $X^{64}+h^{64}$. The test checks all 128 proofs against $[1+h^{64}]G_1$ at $\tau=1$. Since all 64 FK20 columns coincide at this value of $\tau$, the test transforms one padded column and manually populates the cache with 64 copies. This bypasses full FK20 precomputation.
- **Independent Wasm consumer.** Using the pinned ceremony setup and the public API, the consumer generates all 128 cells and proofs for $P(X)=X^{64}$. The quotient is always 1, so generation takes the low-degree shortcut and skips FK20. The consumer checks that proof 97 is the compressed generator, verifies cell 97 against the blob commitment and checks that substituting cell 96 fails.
- **Native release vectors.** The 72 c-kzg Fulu cases below cover the four operations, including dense inputs that exercise full FK20 precomputation with distinct ceremony powers.

| Official c-kzg Fulu operation | Success output | False claim | Rejected input | Total |
| --- | ---: | ---: | ---: | ---: |
| `compute_cells` | 7 | 0 | 4 | 11 |
| `compute_cells_and_kzg_proofs` | 7 | 0 | 4 | 11 |
| `recover_cells_and_kzg_proofs` | 4 | 0 | 14 | 18 |
| `verify_cell_kzg_proof_batch` | 12 | 3 | 17 | 32 |
| **Total** | **30** | **3** | **39** | **72** |

`demo/verify_bls.py` verifies the pinned c-kzg archive and ceremony setup with SHA-256, runs the Fulu vectors with a single reusable setup, and records totals in `demo/out/bls-oracle-summary.md` and `demo/out/bls-oracle.json`. It also exercises the JSON ceremony format and Deneb compatibility with legacy text setups. [Pinned c-kzg vector archive](https://github.com/ethereum/c-kzg-4844/tree/7043f4d4dd7cedf510294d1336a24522c423d09d/tests)

The Z7 BLS oracle passed **2,048 / 2,048** cases in 62.0 seconds on Windows with a warm download cache. MoonBit checks and tests passed with `--deny-warn` on Wasm, Wasm GC, JS and native. The independent consumer ran on JS and Wasm.

### Native PeerDAS benchmark

The Windows native release run took the median of three executions after one warm-up, with FK20 setup transforms already cached. Recovery uses 64 alternating cells from a dense blob and regenerates all 128 cells and proofs.

| Operation | Median ms |
| --- | ---: |
| Generate 128 cells and proofs | 1,760.491 |
| Recover from 64 of 128 cells | 1,728.568 |
| Verify a batch of 64 cells | 85.873 |

Raw samples are written to `demo/out/benchmark.json`.

## Sprint Z6 Beacon Chain BLS signatures

RFC 9380 XMD uses a 64-byte zero pad and accepts up to 8,160 output bytes with SHA-256. DSTs longer than 255 bytes are hashed with the RFC prefix. Hash-to-G2 reduces four 64-byte big-endian integers modulo the base-field prime, forms two Fp² values in coefficient order, and adds their mapped subgroup points. The EIP-2537 G2 map already applies the effective cofactor. Cofactor multiplication distributes over the sum. [RFC 9380](https://www.rfc-editor.org/rfc/rfc9380.html#section-8.8.2)

The signing and possession domains are separate. Fast aggregate verification requires prior proof of possession for each key. As required by this API, `bls_aggregate_verify` rejects duplicate messages. The draft-04 POP aggregate algorithm itself permits repeats for registered keys. The Altair wrapper accepts the canonical infinity signature with zero keys. Batch verification uses nonzero Fr coefficients derived from caller entropy with HMAC-SHA256 and rejection sampling. Secret-key operations use variable-time arithmetic and provide no secret-memory erasure guarantee. [BLS draft-04](https://datatracker.ietf.org/doc/html/draft-irtf-cfrg-bls-signature-04) · [Altair BLS extensions](https://ethereum.github.io/consensus-specs/specs/altair/bls/)

The v1.5.0 `general.tar.gz` release covers 34 positive and 46 negative Phase 0 and Altair BLS cases. Ethereum publishes one BatchVerify case in its separate `bls12-381-tests` v0.1.0 release. Four local batch cases check swapped signatures, mismatched counts, malformed encoding and short entropy. The white-box tests also exercise KeyGen, PoP, and cancellation of opposite signature offsets. [Consensus test release](https://github.com/ethereum/consensus-spec-tests/releases/tag/v1.5.0) · [Ethereum BLS test release](https://github.com/ethereum/bls12-381-tests/releases/tag/v0.1.0)

| Source | Operation | Passed |
| --- | --- | ---: |
| Ethereum consensus-spec-tests | `sign` | 10 / 10 |
| Ethereum consensus-spec-tests | `verify` | 28 / 28 |
| Ethereum consensus-spec-tests | `aggregate` | 5 / 5 |
| Ethereum consensus-spec-tests | `fast_aggregate_verify` | 12 / 12 |
| Ethereum consensus-spec-tests | `eth_fast_aggregate_verify` | 12 / 12 |
| Ethereum consensus-spec-tests | `aggregate_verify` | 5 / 5 |
| Ethereum consensus-spec-tests | `eth_aggregate_pubkeys` | 8 / 8 |
| Ethereum bls12-381-tests | `batch_verify` | 1 / 1 |
| Local negative cases | `batch_verify` | 4 / 4 |
| RFC 9380 K.1 and K.2 | SHA-256 XMD, including long DST | 20 / 20 |
| RFC 9380 J.10.1 | BLS12381G2 random-oracle hash-to-curve | 5 / 5 |

The Z6 BLS oracle passed **1,973 / 1,973** in 50.4 seconds with a warm download cache on 2026-12-11. The script verifies SHA-256 for the consensus, batch and RFC bundles and writes `demo/out/bls-oracle-summary.md` and `demo/out/bls-oracle.json`. [RFC 9380 hash-to-G2 vectors](https://www.rfc-editor.org/rfc/rfc9380.html#appendix-J.10.1) · [RFC 9380 expander vectors](https://www.rfc-editor.org/rfc/rfc9380.html#appendix-K)

`moon check` and `moon test` passed with `--deny-warn` on all four targets. Wasm and native passed 71 tests each. Wasm GC and JS passed 68 each. Both CLI builds passed, and the independent JS and Wasm consumer exercised signing and both single and fast aggregate verification. Headless Edge 158.0.4370.61 verified the Studio's two-key aggregate and rejected a changed message. The browser recorded zero console errors, warnings, page errors and external requests.

### Native signature benchmark

Measured on Windows 11 with the Intel Core Ultra 9 275HX and MoonBit native release 0.1.20261126. Each median covers three executions after a warm-up. The benchmark prepares the keys and the 128-signature aggregate before timing. Fast aggregate verification includes decoding, subgroup checks and public-key aggregation.

| Operation | Median ms |
| --- | ---: |
| `bls_sign` | 6.194 |
| `bls_verify` | 13.130 |
| `bls_fast_aggregate_verify` (128 signers) | 69.730 |

Raw samples are written to `demo/out/benchmark.json`.

## Sprint Z5 BLS12-381 and Ethereum Blob KZG

The Pectra codecs use 64-byte Fp words with 16 zero high bytes and canonical big-endian coordinates. An Fp² word uses `c0` then `c1`. The separate compressed codec uses the Zcash flag layout, encoding G2's x in `c1` then `c0` order. Addition checks curve membership. MSM and pairing also check subgroup membership. Both maps use the RFC 9380 sign, SWU, isogeny and effective cofactor clearing. [EIP-2537](https://eips.ethereum.org/EIPS/eip-2537) · [RFC 9380](https://www.rfc-editor.org/rfc/rfc9380.html)

Deneb commits directly to evaluation-form blobs in the bit-reversed Lagrange basis. Point proofs use the derivative at a requested domain point. SHA-256 derives the individual and batch challenges with the Deneb domain tags. The setup loader accepts the c-kzg text format with or without the appended G1 monomial section and the equivalent JSON arrays. It checks counts, encodings, subgroup membership, and the G2 generator. The caller authenticates the setup artifact and selects the network. [Deneb polynomial commitments](https://github.com/ethereum/consensus-specs/blob/v1.5.0/specs/deneb/polynomial-commitments.md) · [c-kzg setup parser](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/setup/setup.c)

| Pectra operation | Passed | Deneb operation | Passed |
| --- | ---: | --- | ---: |
| G1 addition | 118 / 118 | Blob commitment | 11 / 11 |
| G1 MSM | 179 / 179 | Compute point proof | 52 / 52 |
| G2 addition | 118 / 118 | Verify point proof | 122 / 122 |
| G2 MSM | 178 / 178 | Compute blob proof | 15 / 15 |
| Pairing check | 115 / 115 | Verify blob proof | 29 / 29 |
| Map Fp to G1 | 110 / 110 | Batch verify blob proofs | 24 / 24 |
| Map Fp² to G2 | 110 / 110 | | |
| **Total** | **928 / 928** | **Total** | **253 / 253** |

The Geth count includes one-record MSM tests. The run also passed 681 deterministic arithmetic and encoding cases and one JSON setup check, for **1,863 / 1,863** total. The arithmetic reference uses Python integers, flat polynomial multiplication and affine curve addition. The suite writes `demo/out/bls-oracle.json` and `demo/out/bls-oracle-summary.md` and keeps the pinned downloads in `demo/.bls-cache/`. [Geth vectors](https://github.com/ethereum/go-ethereum/tree/b9f3a3d964ed3d31e710ec7dd66da9181477ecb2/core/vm/testdata/precompiles) · [c-kzg vectors](https://github.com/ethereum/c-kzg-4844/tree/7043f4d4dd7cedf510294d1336a24522c423d09d/tests)

All four targets passed MoonBit check and test with deny-warn. The Wasm and native release CLI builds passed. The independent JS and Wasm consumer used the public curve, precompile, and versioned-hash APIs. Headless Edge 158.0.4370.61 exercised the BLS panel alongside eight Groth16 and two PLONK presets and recorded zero console errors, warnings, page errors or external requests.

CI runs target and consumer checks, the Studio build and smoke test, and the BN254 and BLS12-381 external oracle suites in parallel. The verify job requires all four jobs to pass.

### Native BLS12-381 benchmark

Measured on Windows 11 with the Intel Core Ultra 9 275HX and MoonBit native release 0.1.20261126. Each value is the median of three measured executions after one warm-up. The 4096-point blob uses deterministic full-width canonical scalars. Blob and MSM file reads and trusted setup parsing happen before the timed operations. The G1 MSM time includes Pectra decoding and subgroup checks.

| Operation | Median ms |
| --- | ---: |
| BLS12-381 single pairing | 6.806 |
| EIP-2537 G1 MSM (128 records) | 69.083 |
| Deneb blob commitment (4096 values) | 312.479 |
| Deneb compute_blob_kzg_proof | 449.148 |
| Deneb verify_blob_kzg_proof | 16.594 |

Raw samples are written to `demo/out/benchmark.json`.

## Sprint Z4 universal PLONK, KZG and Baby Jubjub

- **SRS.** The snarkjs 0.7.4 `.ptau` reader consumes monomial G1 section 2 and G2 section 3 in little-endian Montgomery form. Prepared Lagrange sections and Phase-2 contributions are unnecessary for MoonBit PLONK. The reusable MZKS v1 file starts with `MZKS`, little-endian u32 version and G1 count, followed by one 128-byte EIP-197 G2 point and 64 bytes per EIP-196 G1 point. Structural decoding, monomial recurrence and ceremony transcript verification are separate checks.
- **Protocol.** The five rounds use the locally installed snarkjs 0.7.4 transcript and proof shape. The Keccak-256 inputs are uncompressed big-endian G1 coordinates and big-endian Fr words. The permutation and boundary terms share a quotient that is split at `n` and `2n`. The prover uses blinded wire, grand-product and quotient polynomials, a same-point batched opening at `xi` and a second opening at `omega * xi`. The verifier folds both openings into one pairing product.
- **Interoperation.** Circuit preprocessing can produce different gate orderings and permutation cosets from snarkjs for the same R1CS. Each proof is portable with its matching VK. The proof and VK JSON codecs, standard `.ptau` import, and Solidity verifier export are supported. For direct proving and lossless re-encoding of snarkjs PLONK keys see [Z13](#sprint-z13-binary-plonk-keys). Native tests also exercise a zero-public-input circuit.
- **Signature semantics.** Baby Jubjub uses ERC-2494 Base8 and complete twisted Edwards addition over Fr. The EdDSA circuit proves canonical Schnorr-style signatures with the library's domain-separated Poseidon transcript. It uses a cofactor preimage to constrain the public key to the prime subgroup. See the README for the challenge transcript and input positions. [ERC-2494](https://eips.ethereum.org/EIPS/eip-2494)
- **Measurement scope.** Gas is EVM execution gas, excluding transaction and calldata fees, in EthereumJS VM 8.1.1 with solc 0.8.30, Shanghai and optimizer runs 200. Proof bytes count ABI point and scalar words, excluding public signals and JSON. Timed PLONK setup includes R1CS-to-gate compilation and commitments. Timings exclude the universal ceremony, import, input construction, entropy acquisition and file I/O.

The suite used a power-15 BN254 accumulator with two locally generated contributions. snarkjs verified the accumulator, then moon-zk imported its monomial prefix through degree 32,773 and checked the recurrence. All eight preset VKs have the same G2 tau point. A second cubic proof used fresh masks under the same VK.

| Circuit | R1CS constraints | PLONK gates | Domain | Native / snarkjs / EVM | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: | :---: | ---: | ---: |
| `cubic` | 3 | 4 | 8 | PASS / PASS / PASS | 1,233,679 | 284,849 |
| `factor` | 3 | 4 | 8 | PASS / PASS / PASS | 1,233,479 | 284,849 |
| `mimc7` | 42 | 53 | 64 | PASS / PASS / PASS | 1,233,679 | 285,179 |
| `merkle_mimc` | 89 | 116 | 128 | PASS / PASS / PASS | 1,233,679 | 285,289 |
| `range8` | 51 | 68 | 128 | PASS / PASS / PASS | 1,233,679 | 285,289 |
| `poseidon_merkle` | 989 | 8,702 | 16,384 | PASS / PASS / PASS | 1,233,679 | 286,059 |
| `poseidon_commit` | 507 | 4,371 | 8,192 | PASS / PASS / PASS | 1,233,279 | 288,746 |
| `eddsa_poseidon` | 7,602 | 20,593 | 32,768 | PASS / PASS / PASS | 1,233,679 | 291,763 |

Native verification rejected changed public signals and opening commitments. The local EVM also rejected mutations of each proof point and scalar, noncanonical coordinates and scalars, and changes to every public signal. An external 132-constraint range circuit passed from its original `.r1cs` and `.wtns`, with 291,101 execution gas.

In the opposite direction, moon-zk verified official snarkjs PLONK proofs from the 96-step multiplication chain and the 132-constraint range circuit with zero right-hand sides in its constant-factor rows. The unmodified range fixture reproduced `Polynomial is not divisible` in snarkjs 0.7.4. Its PLONK compiler's constant-factor branch combines the output linear combination with a positive sign. Rewriting each affected `A × 1 = C` row as `(A − C) × 1 = 0` preserved the witness and let the official prover complete.

For `eddsa_poseidon`, both proofs bound the same three public signals. Groth16 used 337,572 CREATE gas and 209,303 verify gas. The EdDSA constraint tests rejected a changed message, a changed or noncanonical scalar, and a torsion-shifted key.

Raw interoperability results are written to `demo/out/plonk-oracle.json` and `demo/out/zk-oracle-summary.md`.

On 2026-12-10, `moon check --deny-warn` and `moon test --deny-warn` passed on Wasm, Wasm GC, JS and native, with 53 tests on each backend. The Python arithmetic oracle matched 112,992 results. The JS production build and Node smoke test passed.

Headless Edge 158.0.4370.61 exercised eight Groth16 presets, browser-local PLONK for cubic and factor with the same imported SRS, and verification of a native EdDSA PLONK bundle. The run checked 38 downloads and recorded zero console errors, warnings, page errors and external requests. The browser-local EdDSA Groth16 proof took 108.5 seconds in that run. Browser-local PLONK proving for that large preset remains outside the patrol.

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

- Both curves support Groth16 and universal PLONK/KZG. Both import snarkjs PLONK v1 keys and re-encode the imported material. Native preprocessing still produces an in-memory proving key. The binary writer does not convert a separately compiled MoonBit circuit into a snarkjs key. Baby Jubjub uses BN254. Solidity verifier export supports both BN254 (EIP-196/197 `0x06`/`0x07`/`0x08`) and BLS12-381 (final Ethereum Pectra EIP-2537 `0x0b`/`0x0c`/`0x0f`, on `main` since Z17).
- `groth16_setup`, `groth16_prove`, `groth16_prove_zkey` and their `bls_` counterparts require fresh, independently drawn CSPRNG bytes. Deterministic seed APIs are explicitly named for testing.
- Local setup assumes a trusted operator who protects and discards the trapdoor. For distributed Groth16 setup, use snarkjs to run and verify both ceremony phases and distribute the authenticated key. PLONK requires an authenticated universal SRS and a pinned circuit VK. Import validates the binary format and points. The verifier pins the VK from the verified ceremony.
- Proving holds the key and working tables in memory. The largest contributed Groth16 `.zkey` fixture uses an 8,192-point FFT domain. The largest PLONK preset uses a 32,768-point domain. The library provides no constant-time side-channel or secret-memory erasure guarantee.
- The BN254 Groth16 zero-public fixture hits an empty MSM error in snarkjs 0.7.4. The BLS12-381 PLONK zero-public fixture passes snarkjs verification. Native unit tests cover zero-public direct proving and verification. The EVM suite exercises zero-public verification with the separate `prove-r1cs` flow.
