# moon-zk

Pure-MoonBit **BN254 (alt_bn128)** Optimal Ate bilinear pairing, R1CS / QAP / Radix-2 Coset FFT, and **Groth16 zk-SNARK** prover & verifier with zero external dependencies in the root library, full bidirectional **`snarkjs`** JSON interoperability, **Ethereum EIP-196 / EIP-197** precompile compatibility, native SVG visualization, and a zero-upload browser studio.

- **Live Browser Studio**: https://sam-hui-dot.github.io/moon-zk/
- **Mooncakes Package**: `Sam-Hui-dot/moon-zk@0.2.2`
- **License**: Apache-2.0

## Architecture

| Layer | Modules | Highlights |
| --- | --- | --- |
| 256-bit Montgomery Field Arithmetic | `u256.mbt`, `fp.mbt`, `fr.mbt` | 4-limb `UInt64` CIOS Montgomery multiplication, canonical `< p` / `< r` validation, $2^{28}$-th primitive roots of unity in $\mathbb{F}_r$ |
| Tower Extensions | `fq2.mbt`, `fq6.mbt`, `fq12.mbt` | $\mathbb{F}_{p^2} \to \mathbb{F}_{p^6} \to \mathbb{F}_{p^{12}}$ Karatsuba arithmetic, sparse `mul_by_034`, Granger-Scott `cyclotomic_square`, Frobenius maps |
| BN254 Groups & Pairing | `g1.mbt`, `g2.mbt`, `pairing.mbt` | Jacobian projective arithmetic, Pippenger MSM (`g1_msm`, `g2_msm`), strict $G_2$ prime-order subgroup check, Optimal Ate pairing with shared final exponentiation, EIP-196/197 wire codecs |
| R1CS / QAP / Groth16 | `r1cs.mbt`, `circuit_builder.mbt`, `poseidon.mbt`, `fft.mbt`, `groth16.mbt` | Composable `CircuitBuilder` DSL (`is_zero`, `is_equal`, `mux`, `num2bits`, `less_than`), BN254 Poseidon sponge & arbitrary-depth Merkle circuits (~980+ constraints), $O(n \log n)$ Coset FFT quotient $H(X)$, full Groth16 `setup` / `prove` / `verify` / randomized `groth16_verify_batch` |
| Interop & Visualization | `snarkjs_codec.mbt`, `iden3_codec.mbt`, `solidity.mbt`, `viz.mbt`, `report.mbt` | Standard `snarkjs` JSON codec, official `iden3` binary `.r1cs` (v1) & `.wtns` (v2) encoder/decoder, EVM `Solidity ^0.8.20` `Groth16Verifier.sol` & calldata exporter, native R1CS & Pairing SVGs |

## Quick Start (Library)

Add `Sam-Hui-dot/moon-zk@0.2.2` to `moon.mod`, then:

```moonbit
fn main raise {
  let (r1cs, witness) = @zk.circuit_cubic(@zk.Fr::from_u64(3UL))
  let (pk, vk) = @zk.groth16_setup(r1cs)
  let proof = @zk.groth16_prove(pk, r1cs, witness)
  let ok = @zk.groth16_verify(vk, r1cs.public_inputs(witness), proof)
  println("verified: \{ok}")
}
```

## CLI Usage

```bash
moon build --target native --release cmd/main

# Generate standard snarkjs JSON artifacts + SVGs for any built-in circuit
./_build/native/release/build/cmd/main/main prove cubic --x 3 --out-dir out/

# Verify any standard snarkjs BN254 Groth16 proof
./_build/native/release/build/cmd/main/main verify out/verification_key.json out/public.json out/proof.json

# Verify an Ethereum EIP-197 hex pairing vector
./_build/native/release/build/cmd/main/main eip197 empty
```

## Verification & External Oracles (`7/7` Circuits Verified by `snarkjs@0.7.4`)

All 7 built-in circuits (including 989-constraint `poseidon_merkle` and 507-constraint `poseidon_commit`) emit standard `snarkjs` JSON, iden3 binary `.r1cs`/`.wtns`, and `Solidity ^0.8.20` `Groth16Verifier.sol`, and pass bidirectional verification against official `snarkjs@0.7.4` plus 7/7 Ethereum EIP-197 vectors in `demo/verify_zk.py`:

| Circuit | Constraints | Wires | `snarkjs@0.7.4` Verify | Tampered Input/Proof | Emitted Artifacts |
| --- | ---: | ---: | --- | --- | --- |
| `cubic` (`x^3 + x + 5 = 35`) | 3 | 5 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `factor` (`a * b = n`) | 3 | 6 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `mimc7` | 42 | 45 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `range8` (8-bit range + salt) | 51 | 53 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `merkle_mimc` | 89 | 93 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `poseidon_commit` (Semaphore-style + 16b range) | **507** | 510 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |
| `poseidon_merkle` (BN254 Grain-LFSR, depth 4) | **989** | 995 | PASS (`TRUE`) | REJECTED (`FALSE`) | JSON + `.r1cs`/`.wtns` + `.sol` + SVG |

```bash
# Four-target tests (--deny-warn)
for target in wasm wasm-gc js native; do
  moon check --target "$target" --deny-warn
  moon test --target "$target" --deny-warn
done

# External Oracle: Ethereum EIP-197 vectors + Bidirectional official snarkjs@0.7.4 cross-verification
python3 demo/verify_zk.py

# Zero-upload browser studio build + Node smoke test
python3 demo/build_web.py
```

## License & Third-Party Notices

- Project license: [Apache-2.0](LICENSE)
- Upstream & compiled artifact notices (`moonbitlang/core` Apache-2.0 §4(d) & embedded Go/V8/fdlibm/musl/FreeBSD/Zlib notices for `docs/moon-zk.js`): see [NOTICE](NOTICE), [docs/NOTICE](docs/NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
