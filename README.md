# moon-zk

Pure-MoonBit **BN254 (alt_bn128)** Optimal Ate bilinear pairing, R1CS / QAP / Radix-2 Coset FFT, and **Groth16 zk-SNARK** prover & verifier with zero external dependencies in the root library, full bidirectional **`snarkjs`** JSON interoperability, **Ethereum EIP-196 / EIP-197** precompile compatibility, native SVG visualization, and a zero-upload browser studio.

- **Live Browser Studio**: https://sam-hui-dot.github.io/moon-zk/
- **Package version**: `Sam-Hui-dot/moon-zk@0.2.3`
- **License**: Apache-2.0

## Architecture

| Layer | Modules | Highlights |
| --- | --- | --- |
| 256-bit Montgomery Field Arithmetic | `u256.mbt`, `fp.mbt`, `fr.mbt` | 4-limb `UInt64` CIOS Montgomery multiplication, canonical `< p` / `< r` validation, $2^{28}$-th primitive roots of unity in $\mathbb{F}_r$ |
| Tower Extensions | `fq2.mbt`, `fq6.mbt`, `fq12.mbt` | $\mathbb{F}_{p^2} \to \mathbb{F}_{p^6} \to \mathbb{F}_{p^{12}}$ Karatsuba arithmetic, sparse `mul_by_034`, Granger-Scott `cyclotomic_square`, Frobenius maps |
| BN254 Groups & Pairing | `g1.mbt`, `g2.mbt`, `pairing.mbt` | Jacobian projective arithmetic, Pippenger MSM (`g1_msm`, `g2_msm`), strict $G_2$ prime-order subgroup check, Optimal Ate pairing with shared final exponentiation, EIP-196/197 wire codecs |
| R1CS / QAP / Groth16 | `r1cs.mbt`, `circuit_builder.mbt`, `poseidon.mbt`, `fft.mbt`, `groth16.mbt` | Composable `CircuitBuilder` DSL (`is_zero`, `is_equal`, `mux`, `num2bits`, `less_than`), BN254 Poseidon sponge & arbitrary-depth Merkle circuits (~980+ constraints), $O(n \log n)$ Coset FFT quotient $H(X)$, full Groth16 `setup` / `prove` / `verify` / randomized `groth16_verify_batch` |
| Interop & Visualization | `snarkjs_codec.mbt`, `iden3_codec.mbt`, `zkey_codec.mbt`, `solidity.mbt`, `viz.mbt`, `report.mbt` | Standard `snarkjs` JSON, binary `.r1cs` v1 and `.wtns` v2, direct proving from Groth16 `.zkey` v1, Solidity verifier and calldata export, R1CS and pairing SVGs |

## Library

Call setup and proving with separately drawn, secret CSPRNG bytes. This example uses MoonBit core's `@env.rand` on native. The root library also accepts entropy from hosts targeting Wasm, Wasm GC, and JS.

```moonbit
fn main raise {
  let (r1cs, witness) = @zk.circuit_cubic(@zk.Fr::from_u64(3UL))
  guard @env.rand(2048) is Some(setup_entropy) else {
    abort("OS entropy unavailable")
  }
  let (pk, vk) = @zk.groth16_setup(r1cs, setup_entropy[:])
  let pk_json = @zk.proving_key_to_json(pk).stringify()
  let restored = @zk.proving_key_from_str(pk_json)

  guard @env.rand(2048) is Some(proof_entropy) else {
    abort("OS entropy unavailable")
  }
  let proof = @zk.groth16_prove(restored, r1cs, witness, proof_entropy[:])
  println(@zk.groth16_verify(vk, r1cs.public_inputs(witness), proof))
}
```

Applications can persist the versioned proving-key JSON and the snarkjs verification-key JSON separately. The library uses rejection sampling to draw nonzero BN254 scalars and raises an error if the supplied bytes run out. The functions ending in `_deterministic_for_test` take explicit public test seeds for reproducible test vectors.

## Setup trust and randomness

- Setup is circuit-specific. It consumes independent secret bytes for the trapdoor scalars. The CLI draws them from the OS through `@env.rand` (native) or the WASI host (Wasm) and persists only group parameters. Anyone who learns the setup trapdoor can forge proofs. A verifier independently authenticates the matching verification key, and a prover obtains the matching proving key.
- Each proof consumes fresh independent blinding randomness. The CLI draws it from the same platform source in a separate call. The browser Studio calls `window.crypto.getRandomValues` separately for setup and proof and fails if Web Crypto is unavailable.
- The Studio and CLI `--local-setup` are single-party demonstrations. They create a key under the prover's control. The Studio's R1CS diagram exposes witness-derived values locally, so use sample inputs there. A separate single-party setup assumes trust in the operator and system, including disposal of setup secrets. The local implementation has no guaranteed erasure of setup secrets or side-channel hardening for production secrets.
- A deployment with mutually distrustful participants needs a verified multi-party setup, including the circuit-specific phase, and a way to distribute the authenticated verification key and root. With a correctly verified ceremony, security relies on at least one honest contributor destroying their secret in each phase. moon-zk accepts the resulting BN254 Groth16 `.zkey`. Ceremony execution and transcript authentication happen separately. [snarkjs ceremony documentation](https://github.com/iden3/snarkjs#15-set-up).

## Prove with a multi-party ceremony key

1. The ceremony operator runs Powers of Tau and the circuit-specific Phase 2 with snarkjs, verifies the final key against the circuit and prepared Powers of Tau, and publishes the authenticated `.zkey` and verification key.
2. The prover obtains the authenticated `.zkey` and keeps its matching `.wtns` private. `inspect-zkey` reports the circuit dimensions, FFT domain and Phase-2 contribution count. JSON mode includes the full snarkjs verification key. `prove-zkey` draws fresh OS CSPRNG bytes, proves from the two binaries, and checks the proof locally before export.
3. The independent verifier pins the ceremony's verification key and applies its own policy to the public signals. The proof can be checked by moon-zk, snarkjs or the exported Solidity verifier deployed with that key.

```bash
# Ceremony operator verifies the final artifacts.
snarkjs powersoftau verify prepared.ptau
snarkjs zkey verify circuit.r1cs prepared.ptau circuit.zkey
snarkjs zkey export verificationkey circuit.zkey ceremony_vk.json

# Prover builds the native CLI and uses the ceremony key.
moon build --target native --release --deny-warn cmd/main
CLI=./_build/native/release/build/cmd/main/main  # main.exe on Windows
"$CLI" inspect-zkey circuit.zkey --format json
"$CLI" prove-zkey circuit.zkey --witness private.wtns --out-dir proof-public

# Independent verifier uses its pinned ceremony_vk.json.
"$CLI" verify ceremony_vk.json proof-public/public.json proof-public/proof.json
snarkjs groth16 verify ceremony_vk.json proof-public/public.json proof-public/proof.json
```

Use a fresh output directory. It contains `proof.json`, `public.json`, `verification_key.json`, `Groth16Verifier.sol` and `calldata.txt`. Keep the `.wtns` separate. No `.r1cs` file is required for proving.

The root library exposes `zkey_from_bytes`, `zkey_to_bytes`, `zkey_info`, `zkey_verification_key` and `groth16_prove_zkey`. Pass `decode_iden3_wtns` output and fresh secret CSPRNG bytes to the prover, then verify the proof before use. The `.zkey` coefficient table carries A and B terms. Proof verification detects an unsatisfied witness or an incompatible key. Binary decoding checks the format and group membership. Use snarkjs to verify the ceremony transcript.

The importer handles standard ten-section Groth16 v1 keys over BN254. The library retains the input and decoded tables in memory and gives no constant-time side-channel guarantee. See the [ceremony interoperability results](docs/conformance.md#sprint-z3-multi-party-zkey-interoperability).

### Same-machine zkey proving

`python -u demo/benchmark.py` runs both CLIs against the same contributed `.zkey` and `.wtns` in each row. The comparison uses medians of three runs after one warm-up per CLI, on Windows 11 with an Intel Core Ultra 9 275HX and Node.js 24.14.1. Timing starts at process launch and includes decoding, proving and file output. moon-zk also checks the proof locally and exports the VK, Solidity verifier and calldata. Ceremony time is outside the timed runs.

| Circuit | Constraints | moon-zk native release (ms) | snarkjs 0.7.4 (ms) |
| --- | ---: | ---: | ---: |
| `mul-chain-96` | 96 | 186.894 | 463.481 |
| `range-2x64` | 132 | 146.641 | 389.109 |
| `poseidon_merkle` | 989 | 710.363 | 452.258 |

## Independent Poseidon membership example

A registry approves the depth-four root below. The sample private path has leaf `1234567`, siblings `[11, 22, 33, 44]`, and direction bits `[1, 0, 1, 0]` from leaf to root. A `1` places the current node on the left. The verifier trusts the registry's root and the setup's verification key before receiving a proof.

```bash
moon build --target native --release --deny-warn cmd/main
CLI=./_build/native/release/build/cmd/main/main  # main.exe on Windows

# Setup operator generates the circuit-specific key pair in a new directory.
"$CLI" setup poseidon_merkle --out-dir setup-keys
mkdir -p prover verifier/inbox
cp setup-keys/proving_key.json prover/
cp setup-keys/verification_key.json verifier/
APPROVED_ROOT=5158528250984222547200392901730576393069962824377276537068022388424392857890

# Prover constructs the witness from its private inputs. Only the PK is required.
printf '%s\n' '{"leaf":"1234567","s0":"11","s1":"22","s2":"33","s3":"44","dir0":"1","dir1":"0","dir2":"1","dir3":"0"}' > prover/inputs.json
"$CLI" prove poseidon_merkle --proving-key prover/proving_key.json \
  --inputs prover/inputs.json --out-dir prover/public
cp prover/public/proof.json prover/public/public.json verifier/inbox/

# Independent verifier applies its own root policy and verification key.
"$CLI" verify verifier/verification_key.json verifier/inbox/public.json \
  verifier/inbox/proof.json --expected-root "$APPROVED_ROOT"
```

`demo/verify_zk.py` runs this split in separate processes and also checks it with `snarkjs@0.7.4`. The two proofs of the approved member verify and differ after reblinding. A proof for a second root satisfies the Groth16 equation under the same key but fails the verifier's root policy. Using the approved root with a verification key from another setup fails the pairing check. This attests to knowledge of a path for the approved root. Issuance, revocation and replay protection for an anonymous credential protocol are outside the demo.

`prove --out-dir` creates a fresh directory containing public JSON, an R1CS diagram without witness values, pairing SVG, R1CS binary, Solidity verifier and calldata. To opt into exporting the full private witness, use `--out-witness PRIVATE_FILE` with a separate path. For an ephemeral sample, use `prove cubic --local-setup --out-dir out-cubic`.

The `factor` preset constrains `a * b = n mod r` in the BN254 scalar field and excludes `1` for each operand. The circuit allows zero and has no range constraints on the factors or integer no-wrap guarantee.

## Prove with external iden3 files

The CLI accepts BN254 `.r1cs` v1 and `.wtns` v2 files. The wire order is constant one, public outputs, public inputs, then private and intermediate wires. The Groth16 path supports rank-1 constraints. Custom-gate sections may be absent or contain exactly one little-endian zero count. Malformed sections and nonzero counts are rejected. [iden3 binary format](https://github.com/iden3/r1csfile/blob/master/doc/r1cs_bin_format.md)

```bash
"$CLI" setup-r1cs circuit.r1cs --out-dir setup-keys
"$CLI" prove-r1cs circuit.r1cs --proving-key setup-keys/proving_key.json \
  --witness witness.wtns --out-dir proof-public
"$CLI" verify setup-keys/verification_key.json proof-public/public.json proof-public/proof.json
```

Use fresh output directories. External setup writes the moon-zk proving key and the snarkjs verification key. The proving key records a Poseidon digest of the exact input file, so keep the original `.r1cs` for proving. This detects accidental key and circuit mismatches. The prover still obtains its key from the setup operator it trusts. Each proof draws fresh bytes from the OS CSPRNG. The proof directory contains `proof.json`, `public.json`, `Groth16Verifier.sol`, and `calldata.txt`. Keep the original `.wtns` in private storage.

## Verification and external oracles

The suite checks all seven built-in circuits with `snarkjs@0.7.4`, verifies a proof produced by snarkjs in moon-zk, and exercises seven EIP-197 vectors. The Python fixture writer independently encodes these four BN254 iden3 circuits and witnesses.

| External fixture | Constraints | Wires | Public outputs + inputs |
| --- | ---: | ---: | ---: |
| `mul-public-2` | 1 | 4 | 1 + 1 |
| `mul-public-0` | 1 | 3 | 0 + 0 |
| `mul-chain-96` | 96 | 100 | 1 + 2 |
| `range-2x64` | 132 | 134 | 1 + 2 |

`snarkjs.r1cs.info` checks the shape and `snarkjs.wtns.check` checks the witness. Separate native processes run `setup-r1cs`, `prove-r1cs`, and `verify`. Native and snarkjs verification accept two independently blinded proofs per fixture and reject changes to each public signal or to a proof coordinate. With zero public signals, `snarkjs@0.7.4` throws `Scalar size does not match` on its empty MSM. The suite checks that case with ffjavascript's pairing equation and the local EVM.

The EVM check compiles all four fixture contracts and the built-in Poseidon commitment verifier with `solc@0.8.30` targeting Shanghai. It deploys each contract in `@ethereumjs/vm@8.1.1` and uses `ethers@6.15.0` to ABI-encode the exported arguments. It checks valid calldata, independent changes to A, B and C, each public signal, values outside the field, and unexpected signals on the zero-public contract. Oracle dependencies are cached in the ignored `demo/.snarkjs-cache/`. The script removes its temporary fixture and key directories after the run.

The snarkjs JSON codecs require unsigned decimal strings for coordinates and public signals. Zero is encoded as `"0"`. Leading zeros, whitespace, signs, hexadecimal, and JSON number literals raise a structured error with the offending field. Binary decoders reject truncated files, inconsistent counts or section lengths, incorrect BN254 scalar moduli, and out-of-range wire IDs.

| Circuit | Constraints | Wires | `snarkjs@0.7.4` Verify | Tampered Input/Proof |
| --- | ---: | ---: | --- | --- |
| `cubic` (`x^3 + x + 5 = 35`) | 3 | 5 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `factor` (`a * b = n`) | 3 | 6 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `mimc7` | 42 | 45 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `range8` (8-bit range + salt) | 51 | 53 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `merkle_mimc` | 89 | 93 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `poseidon_commit` (Semaphore-style + 16b range) | **507** | 510 | PASS (`TRUE`) | REJECTED (`FALSE`) |
| `poseidon_merkle` (BN254 Grain-LFSR, depth 4) | **989** | 995 | PASS (`TRUE`) | REJECTED (`FALSE`) |

```bash
# Four-target tests (--deny-warn)
for target in wasm wasm-gc js native; do
  moon check --target "$target" --deny-warn
  moon test --target "$target" --deny-warn
done

moon fmt --check
git diff --check

# Independent snarkjs and local EVM oracles
python3 demo/verify_zk.py

# Native BN254 differential checks against Python integers
python3 -u demo/verify_arith_fuzz.py

# Native performance samples and medians
python3 demo/benchmark.py

# Browser Studio build and Node smoke test, followed by headless Edge
python3 demo/build_web.py
npm install --prefix demo/out/playwright --no-save --no-package-lock playwright
node demo/studio_browser.js
```

The Sprint Z2 arithmetic run covers 112,992 operation vectors, including full-width limb products, raw Montgomery encodings and reductions, all three BN254 extension fields, Jacobian group operations, and signed Pippenger MSM in both groups. The [conformance record](docs/conformance.md#sprint-z2-regression-checks) lists the per-operation counts and minimized regression cases.

The headless Studio test serves the generated Pages files over loopback HTTP. It runs all seven circuits with browser Web Crypto, checks all four downloads per circuit, and verifies that changing a public signal invalidates the original proof. Use `node demo/studio_browser.js chrome` to launch installed Chrome instead of Edge.

## Native performance

Run `python3 -u demo/benchmark.py` from the repository root. The script builds the native release CLI, measures each operation with the MoonBit monotonic clock, and saves the raw samples in `demo/out/benchmark.json`. Use `--iters N` to change the sample count. Save the baseline JSON before rerunning and pass it with `--baseline PATH` for a comparison with the same environment and circuit dimensions.

Setup includes query generation. Prove and Verify reuse one key pair. Each circuit warms up Setup, Prove and Verify. Timed operations exclude process startup, circuit construction, random byte acquisition, JSON and file I/O. The batch tests use independently blinded proofs of the same witness under one key. Sequential and batch verification use the same proofs and alternate run order.

Both runs were measured on 2026-12-09 on Windows 11 x64 (build 26200), Intel Core Ultra 9 275HX, MoonBit `0.1.20261126` (`ccd306a`), and Python 3.13.12. Values are native release medians of three samples in milliseconds. Each cell shows `2df7ba7` → optimized, with the baseline divided by the optimized time in parentheses.

| Circuit | Constraints | Wires | Setup ms | Prove ms | Verify ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| cubic | 3 | 5 | 233.896 → 17.973 (13.01x) | 88.036 → 5.758 (15.29x) | 128.351 → 14.079 (9.12x) |
| factor | 3 | 6 | 244.958 → 21.048 (11.64x) | 157.411 → 11.595 (13.58x) | 130.811 → 14.614 (8.95x) |
| mimc7 | 42 | 45 | 878.206 → 64.522 (13.61x) | 996.370 → 37.072 (26.88x) | 140.358 → 14.582 (9.63x) |
| merkle_mimc | 89 | 93 | 1790.010 → 68.138 (26.27x) | 1439.155 → 71.871 (20.02x) | 149.508 → 15.118 (9.89x) |
| range8 | 51 | 53 | 947.037 → 76.105 (12.44x) | 937.321 → 35.772 (26.20x) | 132.905 → 14.488 (9.17x) |
| poseidon_merkle | 989 | 995 | 17728.153 → 433.156 (40.93x) | 8245.190 → 425.842 (19.36x) | 164.309 → 14.509 (11.32x) |
| poseidon_commit | 507 | 510 | 9903.025 → 302.220 (32.77x) | 5096.025 → 273.428 (18.64x) | 181.239 → 17.178 (10.55x) |
| poseidon_merkle_d10 | 2471 | 2483 | 49326.495 → 1003.625 (49.15x) | 18273.588 → 927.634 (19.70x) | 143.860 → 13.436 (10.71x) |

### Sequential and batch verification

| Circuit | Proofs | Sequential Verify ms | Batch Verify ms |
| --- | ---: | ---: | ---: |
| cubic | 4 | 597.279 → 58.419 (10.22x) | 470.046 → 38.133 (12.33x) |
| cubic | 8 | 1208.137 → 122.049 (9.90x) | 798.711 → 73.906 (10.81x) |
| cubic | 16 | 2379.054 → 237.740 (10.01x) | 1403.860 → 115.173 (12.19x) |
| factor | 4 | 549.242 → 57.050 (9.63x) | 427.408 → 35.945 (11.89x) |
| factor | 8 | 1096.402 → 119.364 (9.19x) | 702.166 → 63.301 (11.09x) |
| factor | 16 | 2151.883 → 226.823 (9.49x) | 1281.353 → 109.440 (11.71x) |
| mimc7 | 4 | 600.411 → 70.230 (8.55x) | 422.869 → 40.729 (10.38x) |
| mimc7 | 8 | 1262.517 → 139.948 (9.02x) | 828.851 → 78.896 (10.51x) |
| mimc7 | 16 | 2601.951 → 296.100 (8.79x) | 1612.844 → 147.146 (10.96x) |
| merkle_mimc | 4 | 618.243 → 56.053 (11.03x) | 484.685 → 37.542 (12.91x) |
| merkle_mimc | 8 | 1226.138 → 118.427 (10.35x) | 836.810 → 67.290 (12.44x) |
| merkle_mimc | 16 | 2314.560 → 239.333 (9.67x) | 1541.477 → 123.021 (12.53x) |
| range8 | 4 | 622.310 → 58.094 (10.71x) | 489.543 → 38.561 (12.70x) |
| range8 | 8 | 1175.639 → 112.353 (10.46x) | 820.285 → 64.070 (12.80x) |
| range8 | 16 | 2631.059 → 237.189 (11.09x) | 1541.075 → 115.356 (13.36x) |
| poseidon_merkle | 4 | 542.726 → 69.931 (7.76x) | 431.451 → 46.492 (9.28x) |
| poseidon_merkle | 8 | 1360.655 → 140.653 (9.67x) | 933.028 → 82.121 (11.36x) |
| poseidon_merkle | 16 | 2610.252 → 359.641 (7.26x) | 1751.217 → 143.760 (12.18x) |
| poseidon_commit | 4 | 584.337 → 74.542 (7.84x) | 477.869 → 52.365 (9.13x) |
| poseidon_commit | 8 | 1308.172 → 149.307 (8.76x) | 905.447 → 87.320 (10.37x) |
| poseidon_commit | 16 | 2665.838 → 297.550 (8.96x) | 1704.240 → 162.312 (10.50x) |
| poseidon_merkle_d10 | 4 | 648.810 → 63.482 (10.22x) | 527.362 → 40.966 (12.87x) |
| poseidon_merkle_d10 | 8 | 1276.496 → 179.989 (7.09x) | 865.045 → 70.031 (12.35x) |
| poseidon_merkle_d10 | 16 | 2545.332 → 241.241 (10.55x) | 1585.952 → 118.952 (13.33x) |

### Arithmetic and proving hotspots

The generated native C for the baseline allocated carry/borrow pairs and a temporary eight-word array for each wide Montgomery product. The arithmetic path now uses value types for the limbs, products and carry pairs. Squaring computes each off-diagonal product once. Fq2 uses inline field values, and Fq6 and Fq12 keep their tower formulas while benefiting from the cheaper base field. In an instrumented native release build, 8,192 updates of `x = (x * y)^2` took the following median time over three samples.

| Field | Baseline → optimized (ms) |
| --- | ---: |
| Fp | 30.428 → 1.189 (25.59x) |
| Fr | 30.698 → 1.212 (25.33x) |
| Fq2 | 94.756 → 5.891 (16.08x) |
| Fq6 | 798.654 → 76.426 (10.45x) |
| Fq12 | 2840.475 → 259.431 (10.95x) |

Setup batch-inverts the Lagrange denominators and affine query coordinates. Its fixed-base tables are affine, so query generation uses mixed Jacobian-affine addition. Prove reuses converted witness scalars, reduces signed MSM buckets sized to the active pairs, and shares FFT twiddles and coset powers across all three QAP polynomials. A single instrumented depth-10 run measured these phase times.

| Phase | Baseline → optimized (ms) |
| --- | ---: |
| Setup Lagrange basis | 2960.895 → 2.118 (1398.17x) |
| Setup query points and tables | 44652.506 → 821.832 (54.33x) |
| Prove witness validation, QAP and scalar preparation | 1335.942 → 42.366 (31.53x) |
| Prove group operations | 17620.820 → 735.864 (23.95x) |
| Verify pairing and public-input multiplication | 133.447 → 10.397 (12.84x) |

A fixed-seed comparison across all eight benchmark circuits gave identical canonical JSON for every proving key, verification key and proof. The depth-10 proof also passed direct snarkjs and local EVM verification, including public-signal and proof-coordinate tamper rejection.

## License & Third-Party Notices

- Project license: [Apache-2.0](LICENSE)
- Upstream & compiled artifact notices (`moonbitlang/core` Apache-2.0 §4(d) & embedded Go/V8/fdlibm/musl/FreeBSD/Zlib notices for `docs/moon-zk.js`): see [NOTICE](NOTICE), [docs/NOTICE](docs/NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
