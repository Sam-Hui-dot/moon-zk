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
| Interop & Visualization | `snarkjs_codec.mbt`, `iden3_codec.mbt`, `solidity.mbt`, `viz.mbt`, `report.mbt` | Standard `snarkjs` JSON codec, official `iden3` binary `.r1cs` (v1) & `.wtns` (v2) encoder/decoder, EVM `Solidity ^0.8.20` `Groth16Verifier.sol` & calldata exporter, native R1CS & Pairing SVGs |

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
- A deployment with mutually distrustful participants needs a verified multi-party setup, including the circuit-specific phase, and a way to distribute the authenticated verification key and root. With a correctly verified ceremony, security relies on at least one honest contributor destroying their secret. The package can verify standard BN254 Groth16 snarkjs JSON and can persist its own proving-key format. Ceremony execution and import of snarkjs `.zkey` proving keys are outside the package scope. [snarkjs ceremony documentation](https://github.com/iden3/snarkjs#15-set-up).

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

## Verification & External Oracles (`7/7` Circuits Verified by `snarkjs@0.7.4`)

The oracle suite checks proofs for all seven built-in circuits in snarkjs, a proof produced by snarkjs in moon-zk, and seven EIP-197 vectors.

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

# External Oracle: Ethereum EIP-197 vectors + Bidirectional official snarkjs@0.7.4 cross-verification
python3 demo/verify_zk.py

# Zero-upload browser studio build + Node smoke test
python3 demo/build_web.py
```

## License & Third-Party Notices

- Project license: [Apache-2.0](LICENSE)
- Upstream & compiled artifact notices (`moonbitlang/core` Apache-2.0 §4(d) & embedded Go/V8/fdlibm/musl/FreeBSD/Zlib notices for `docs/moon-zk.js`): see [NOTICE](NOTICE), [docs/NOTICE](docs/NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
