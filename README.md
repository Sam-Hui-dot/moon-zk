# moon-zk

![moon-zk Studio 演示](docs/demo.gif)

动图由仓库脚本驱动真实本地 Studio 自动生成。构建后运行 `python3 demo/make_demo_gif.py` 即可重新录制。

## 评审 30 秒快速上手

在仓库根目录执行 `python3 demo/quickstart_verify.py`。本机缓存初始化参数后用时 14.88 秒。需 Python 3.11+、MoonBit 和 Native 编译工具链。首次运行需联网下载带 SHA-256 校验的以太坊初始化参数，编译和下载会影响总用时。看到 `PASS 65/128`、四条负例和最后的 `PASS core build` 即通过。

[评审导览](docs/JUDGING.md) · [在线 Studio](https://sam-hui-dot.github.io/moon-zk/) · [验收脚本](demo/quickstart_verify.py) · [完整跨端计时和 Gas](#z16-application-benchmarks)

## 双曲线能力与实测速览

| 曲线 | 实测应用与 R1CS 约束 | 双向互操作 | 本地 EVM 验证 Gas（Groth16 / PLONK） |
| --- | --- | --- | ---: |
| BN254 | 深度 8 Poseidon Merkle，2,601 | Groth16、PLONK | 196,283 / 285,949 |
| BN254 | Baby Jubjub EdDSA-Poseidon，7,992 | Groth16、PLONK | 209,303 / 291,653 |
| BLS12-381 | 两次串联 Poseidon，868 | Groth16、PLONK | 182,924 / 318,363 (Pectra EIP-2537) |
| BLS12-381 | 深度 8 Poseidon Merkle，3,497 | Groth16、PLONK | 182,924 / 318,583 (Pectra EIP-2537) |

四条应用电路共用八把 snarkjs 二进制密钥做双向对拍，并在本地 EVM 完成 Groth16 与 PLONK 链上验签闭环（BN254 使用 Shanghai EIP-196/197，BLS12-381 使用 Pectra EIP-2537 `0x0b`/`0x0c`/`0x0f`）。BLS12-381 验证 Gas 已按 EIP-2929 预热所有活跃预编译地址，仅计执行开销。MoonBit 直接读入密钥和见证，双方及本地 EVM 均拒绝篡改的公开输入、证明点、非规范坐标与非子群点。每条曲线各用两个电路、每个电路四份不同的 PLONK 证明做混合批验。当前已发布版本为 0.9.0，包含 Z18、Sprint Z17 Pectra EIP-2537 链上验签闭环与 `moon 0.1.20261218` 兼容修复。

Pure-MoonBit Optimal Ate pairings on **BN254 (alt_bn128)** and **BLS12-381**, with only MoonBit core in the library and official `moonbitlang/async` in the CLI. Both curves support R1CS, Groth16, universal PLONK/KZG and bidirectional proof verification with snarkjs. BN254 also supports Ethereum EIP-196/197. BLS12-381 provides the seven Ethereum Pectra **EIP-2537** precompiles, Deneb **EIP-4844** blob KZG, Fusaka **EIP-7594** PeerDAS cell KZG, RFC 9380 hash-to-G2, and Beacon Chain BLS aggregate signatures with proof of possession. The zero-upload Browser Studio runs proofs on both curves, PeerDAS recovery, the EIP-2537 byte ABI and BLS signatures locally.

- **Live Browser Studio**: https://sam-hui-dot.github.io/moon-zk/
- `Sam-Hui-dot/moon-zk@0.9.0` is published on [Mooncakes](https://mooncakes.io/docs/Sam-Hui-dot/moon-zk) · [0.9.0 发版回执](docs/release-verification.json)
- **License**: Apache-2.0

## Z20 · 一把密钥连续出证（开发分支）

在当前工作目录准备 `paths.json`，内容为 `["a.wtns","b.wtns"]`。运行 `moon-zk prove-zkey circuit.zkey --batch paths.json --out-dir proofs`。BN254 PLONK、BLS12-381 Groth16 和 BLS12-381 PLONK 分别用 `plonk-prove-zkey`、`bls-groth16-prove-zkey` 和 `bls-plonk-prove-zkey`。原有单份 `--witness` 命令保持不变。

批量模式只完整加载一次密钥。每条见证独立取随机数、出证并验真。整批通过后才写共享的 `verification_key.json` 和从 1 开始编号的 `proof.json`、`public.json`。标准输出的 JSON 给出加载、逐条出证、验真与均摊耗时。Studio 在当前 Worker 内按曲线、协议和密钥字节 SHA-256 复用一个句柄。换见证时可看到缓存命中和首次完整校验用时。密钥和见证留在本地。

`python demo/test_batch.py` 覆盖独立验真、交换公开输入、损坏密钥与见证、约束不满足和重新盲化。`python demo/verify_circom.py` 校验 zk-kit 固定提交的原文件和 MIT 许可证。上游默认接入 GPL 的 circomlib。本仓库保持两个 MIT 模板字节不变，在隔离目录用独立编写的 Apache-2.0 位分解接口满足同名 include。64 位比较覆盖两条曲线，五段解包限 BN254。[依赖树、负例和计时口径](docs/conformance.md#sprint-z20-batch-proving)与[机器回执](docs/verification-receipt.json)分别列出审查结果和实测数据。

下表为同机五轮中位数，单位为毫秒。G 表示 Groth16，P 表示 PLONK。单份独立启动，批量每次使用五份不同见证，均摊包含一次加载和逐条验真。snarkjs 的加载只计导出验证密钥，出证时还会解码其他段。表中不含进程启动和文件读写。

| 电路 | MoonBit 单份 | MoonBit 批量均摊 | snarkjs 批量均摊 |
| --- | ---: | ---: | ---: |
| BN EdDSA G | 1213.0 | 682.7 | 231.4 |
| BN Merkle d8 G | 436.7 | 290.5 | 104.2 |
| BN Merkle d8 P | 1395.2 | 1150.5 | 2834.0 |
| BLS Merkle d8 G | 2024.2 | 823.3 | 171.4 |
| BLS Merkle d8 P | 3255.1 | 2339.7 | 3233.0 |
| BN SafeLessThan G | 39.9 | 18.3 | 31.8 |
| BN SafeLessThan P | 157.1 | 130.8 | 267.8 |
| BN UnpackElement G | 59.4 | 32.2 | 39.0 |
| BN UnpackElement P | 231.4 | 183.5 | 413.3 |
| BLS SafeLessThan G | 141.1 | 45.1 | 32.2 |
| BLS SafeLessThan P | 343.5 | 248.6 | 209.1 |

11 组中 MoonBit 批量均摊均低于自身单份用时。两条曲线的深度 8 Merkle 均是 MoonBit 的 PLONK 更快，snarkjs 的 Groth16 更快。snarkjs 另行验过全部 275 份 MoonBit 批量证明，交换公开输入后全部拒绝。

## Z19 · 官方 Circom 双曲线互操作（开发分支）

运行 `python demo/verify_circom.py`。脚本按 SHA-256 校验官方 Circom v2.2.3 编译器，用它生成 R1CS、Wasm 和 JS 见证计算器。下表三条电路均为本仓库自写的 Apache-2.0 实现。各自完成原生 R1CS 读取，以及 snarkjs 0.7.4 建钥、MoonBit 加载二进制密钥和见证、Groth16 / PLONK 双向出证验真、合约本地执行。每项公开输入和证明的篡改在两个方向均被拒绝。

| 电路 | 曲线 | R1CS 约束 | PLONK 门 | EVM 拒绝数（Groth16 / PLONK） |
|---|---|---:|---:|---:|
| member · 8 层私密路径、成员根和作用域内防重标识 | BN254 | 5,222 | 7,183 | 8 / 21 |
| balance · 金额承诺与 64 位余额下限 | BN254 | 715 | 1,098 | 7 / 20 |
| spend · 票据承诺开口和作用域绑定 | BLS12-381 | 1,038 | 1,431 | 20 / 28 |

这些电路采用仓库的 Poseidon 参数生成方法，未验证与特定 Semaphore 部署的参数兼容性。应用须核对已登记的根或承诺、指定作用域并保存已用标识。测试见证和本地仪式仅供复现，未经独立安全审计。

相对冻结基线 `34bd66a`，同机五轮交替冷进程中位数如下（毫秒）。每格为基线 → Z19，墙钟包含启动、文件读写和退出。这里沿用原应用密钥，和上方三条新编译电路分开计量。

| 应用 | 加载 | 出证 | 墙钟 |
|---|---:|---:|---:|
| BN EdDSA G | 659.8 → 656.0 | 544.5 → 512.5 | 1249.8 → 1207.6 |
| BN d8 G | 182.1 → 177.4 | 259.9 → 243.6 | 470.6 → 454.0 |
| BN d8 P | 391.1 → 377.3 | 1030.0 → 984.9 | 1461.5 → 1399.7 |
| BLS d8 G | 1571.4 → 1516.5 | 496.7 → 472.7 | 2100.1 → 2015.1 |
| BLS d8 P | 1480.3 → 1418.4 | 1837.4 → 1785.0 | 3338.4 → 3246.1 |

G 表示 Groth16，P 表示 PLONK。BLS d8 PLONK 单独验真从 7.93 增至 8.72 毫秒。保留了基域减法和除二的掩码修正、PLONK 密钥表零填充 FFT 的前两级合并。每个点仍独立检查规范编码、曲线方程和子群归属，BLS 公开子群接口也先检查曲线方程。

用 `python demo/generate_verification_receipt.py --check` 离线核对[回执](docs/verification-receipt.json)。[完整计时、消融与复现步骤](docs/conformance.md#sprint-z19-circom-and-key-loading)区分了本次开发结果与已发布的 0.9.0。

## Z18 · 双曲线出证与应用验真

核心库仅依赖 MoonBit core（`moonbitlang/core`），CLI 工具使用官方 `moonbitlang/async`。两条曲线都能读取 snarkjs 密钥、用本地见证出证、交叉验证并导出以太坊合约。Mooncakes 0.9.0 已涵盖 Z18。

下表每格为**出证 / 总计**（毫秒）。总计是每轮加载、出证和验证之和的中位数，变化率相对 `a1d27c1`。基线和 Z18 均用 moon 0.1.20261218、moonc v1.0.0-rc3+59b6157b9 构建。在同一台 Windows 11 主机上用 Node 24.14.1 运行 JS 和 Wasm，串行轮换三轮。每个样本用新进程，输入已在内存。snarkjs 加载只计导出 VK，出证时继续解析密钥，MoonBit 加载含完整密钥检查。原始电路和为两种协议归一化的电路分开列出。

| Circuit | R1CS | Protocol | a1d27c1 | Z18 | snarkjs 0.7.4 | Δ total |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| poseidon_merkle | 989 | Groth16 | 144.3 / 242.4 | 138.1 / 233.9 | 81.8 / 92.9 | -3.5% |
| eddsa_poseidon | 7,602 | Groth16 | 612.5 / 1,295.2 | 518.8 / 1,179.7 | 202.0 / 213.5 | -8.9% |
| poseidon_merkle_d8 | 2,601 | Groth16 | 281.7 / 470.9 | 253.0 / 434.8 | 100.2 / 111.4 | -7.7% |
| poseidon_merkle_d8 | 2,601 | PLONK | 1,168.0 / 1,591.9 | 1,001.6 / 1,383.1 | 2,148.3 / 2,159.1 | -13.1% |
| eddsa_poseidon | 7,992 | Groth16 | 606.9 / 1,306.4 | 547.9 / 1,210.1 | 183.9 / 195.9 | -7.4% |
| eddsa_poseidon | 7,992 | PLONK | 2,144.0 / 3,052.2 | 1,882.5 / 2,720.7 | 4,437.1 / 4,448.7 | -10.9% |
| bls_poseidon | 868 | Groth16 | 163.0 / 566.8 | 170.6 / 567.5 | 74.0 / 86.5 | +0.1% |
| bls_poseidon | 868 | PLONK | 529.1 / 933.8 | 548.4 / 944.0 | 615.6 / 630.6 | +1.1% |
| bls_poseidon_merkle_d8 | 3,497 | Groth16 | 456.7 / 2,021.8 | 481.6 / 2,047.8 | 158.2 / 171.3 | +1.3% |
| bls_poseidon_merkle_d8 | 3,497 | PLONK | 1,865.4 / 3,433.4 | 1,719.9 / 3,150.9 | 2,258.7 / 2,274.1 | -8.2% |

与同编译器基线相比，10 组中有 7 组总耗时下降。BN254 六组降幅为 3.5% 至 13.1%，其中深度八 Merkle PLONK 从 1,591.9 毫秒降至 1,383.1 毫秒。BLS12-381 深度八 Merkle PLONK 下降 8.2%，Groth16 上升 1.3%。短 Poseidon 的 Groth16 和 PLONK 分别上升 0.1% 和 1.1%。每组只有三轮样本，小幅差异可能受主机负载影响。

与 snarkjs 相比，BN254 的两组 PLONK 总耗时更短。BLS12-381 的两组 PLONK 出证更快，计入密钥加载和验证后总耗时更长。六组 Groth16 总耗时均高于 snarkjs。

本地运行 `python3 demo/build_web.py` 和 `node demo/test_studio.cjs`。在 **Local keys · BLS12-381 · PeerDAS** 页签选择曲线、协议和配套的 `.zkey` / `.wtns` 即可在 Worker 中出证和验证。可用 `demo/fixtures/studio/` 的公开乘法样例（7 × 13 = 91）。BLS 演示可展开并复制 Pectra 合约和 calldata。PeerDAS 默认对比 65 格验真恢复、63 格不足、损坏格及错误证明，显示时间、承诺和摘要。Z18 仅执行 Node 检查，未做浏览器实测。

运行 `python3 demo/generate_verification_receipt.py --check` 离线核对[机器回执](docs/verification-receipt.json)。[复现步骤、原始计时口径及消融](docs/conformance.md#sprint-z18-checked-proving-and-studio)包含全量重跑和带本机证据的校验方法。变时算术，未经第三方安全审计，无恒定时间或侧信道防护保证。使用方须独立认证仪式参数、验证密钥及预期承诺。

## Architecture

| Layer | Modules | Highlights |
| --- | --- | --- |
| 256-bit Montgomery Field Arithmetic | `u256.mbt`, `fp.mbt`, `fr.mbt` | 4-limb `UInt64` CIOS Montgomery multiplication, canonical `< p` / `< r` validation, $2^{28}$-th primitive roots of unity in $\mathbb{F}_r$ |
| Tower Extensions | `fq2.mbt`, `fq6.mbt`, `fq12.mbt` | $\mathbb{F}_{p^2} \to \mathbb{F}_{p^6} \to \mathbb{F}_{p^{12}}$ Karatsuba arithmetic, sparse `mul_by_034`, Granger-Scott `cyclotomic_square`, Frobenius maps |
| BN254 Groups & Pairing | `g1.mbt`, `glv.mbt`, `g1_buckets.mbt`, `g2.mbt`, `pairing.mbt` | GLV multiplication on G1, batched affine additions, Pippenger MSM (`g1_msm`, `g2_msm`), strict $G_2$ prime-order subgroup check, Optimal Ate pairing with shared final exponentiation, EIP-196/197 wire codecs |
| BLS12-381 fields, groups and pairing | bls_fp*.mbt, bls_fr.mbt, bls_fft.mbt, bls_g*.mbt, bls_pairing.mbt | 6-limb Fp and 4-limb Fr Montgomery fields, 2³²-order root, signed Pippenger MSM, endomorphism-based subgroup checks and shared final exponentiation |
| Ethereum BLS precompiles and blobs | bls_map.mbt, eip2537.mbt, bls_kzg_setup.mbt, eip4844.mbt, eip7594.mbt, bls_fk20.mbt, sha256.mbt | Pectra byte ABI, Deneb blob KZG, Fulu Reed–Solomon cell extension and recovery, FK20 cell proofs, and batch verification |
| Beacon Chain BLS signatures | `bls_hash_to_curve.mbt`, `bls_signature.mbt` | RFC 9380 SHA-256 XMD and G2 hashing, draft-04 POP signatures, Altair wrappers and randomized batch verification |
| BLS12-381 Groth16 | `bls_r1cs.mbt`, `bls_qap.mbt`, `bls_groth16.mbt`, `bls_*_codec.mbt` | Witness propagation, setup, randomized proving, single and batch verification, iden3 binaries and snarkjs JSON |
| BN254 R1CS / QAP / Groth16 | `r1cs.mbt`, `circuit_builder.mbt`, `poseidon.mbt`, `fft.mbt`, `groth16.mbt` | Composable `CircuitBuilder` DSL (`is_zero`, `is_equal`, `mux`, `num2bits`, `less_than`), BN254 Poseidon sponge & arbitrary-depth Merkle circuits (~980+ constraints), $O(n \log n)$ Coset FFT quotient $H(X)$, full Groth16 `setup` / `prove` / `verify` / randomized `groth16_verify_batch` |
| BLS12-381 universal KZG / PLONK | `bls_kzg.mbt`, `bls_plonk*.mbt` | snarkjs and Ethereum setup import, KZG openings, three-wire gates and snarkjs-verifiable PLONK proofs |
| BN254 universal KZG / PLONK | `kzg.mbt`, `plonk.mbt`, `plonk_circuit.mbt`, `keccak.mbt` | Monomial Powers of Tau import, KZG openings, Fiat–Shamir batched verification, three-wire PLONK gates and five-round proving |
| Baby Jubjub / EdDSA | `jubjub.mbt`, `eddsa.mbt` | ERC-2494 group arithmetic and circuit gadgets, a private-signature Poseidon verification circuit for both proof systems |
| Interop & Visualization | `snarkjs_codec.mbt`, `iden3_codec.mbt`, `zkey_codec.mbt`, `solidity.mbt`, `plonk_solidity.mbt`, `bls_solidity.mbt`, `bls_plonk_solidity.mbt`, `viz.mbt`, `report.mbt` | Standard `snarkjs` JSON, binary `.r1cs` v1 and `.wtns` v2, direct proving from Groth16 and PLONK `.zkey` v1 on both curves, BN254 EIP-196/197 and BLS12-381 Pectra EIP-2537 Solidity verifier/calldata export, R1CS and pairing SVGs |

## BLS12-381 Groth16

Version 0.9.0 supports snarkjs 0.7.4 on `bls12381`. Use a matching private witness and a fresh output directory. For a ceremony key, verify both phases with snarkjs and pin the independently authenticated VK before accepting proofs.

```bash
moon build --target native --release --deny-warn cmd/main
CLI=./_build/native/release/build/cmd/main/main  # main.exe on Windows

"$CLI" bls-groth16-prove-zkey final.zkey --witness private.wtns --out-dir proof
"$CLI" bls-groth16-verify pinned-vk.json proof/public.json proof/proof.json

# Single-party demo with fresh setup and proof randomness
"$CLI" bls-groth16-prove circuit.r1cs --witness private.wtns --out-dir local
snarkjs groth16 verify local/verification_key.json local/public.json local/proof.json
```

Both proving commands self-verify before writing `verification_key.json`, `proof.json` and `public.json`. For external files only, append `--check-roundtrip` to compare the re-encoded inputs byte for byte in memory. Append `--solidity` to also emit `BlsGroth16Verifier.sol` (Pectra EIP-2537 `0x0b`/`0x0c`/`0x0f`) and `calldata.txt`. The CLI reports library prove and verify times in milliseconds. The local setup creates a new VK each run. Keep the witness and setup secrets private.

`BlsR1csBuilder` allocates public wires before private wires. `BlsR1cs::solve_witness` fills missing wires when successive constraints are linear in one unknown, then checks the full witness. Try `bls_circuit_cubic`, `bls_circuit_factor` (field multiplication with both factors different from one) or `bls_circuit_private_product` (zero public signals). Supply fresh independent CSPRNG bytes to `bls_groth16_setup`, `bls_groth16_prove` and `bls_groth16_prove_zkey` (2048 bytes recommended per call). Seeded variants ending in `_for_test` are reproducible and reveal their randomness.

Run `python3 demo/verify_zk.py` for [three-way cross-checks and Native Release timings](docs/conformance.md#sprint-z11-bls12-381-groth16).

## BLS12-381 universal PLONK and KZG

One authenticated BLS12-381 SRS serves multiple circuits. Each circuit still needs its own verification key. The CLI accepts a snarkjs BLS12-381 `.ptau` or the [Ethereum ceremony file](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/trusted_setup.txt) in c-kzg text or setup JSON format.

```bash
SRS=ceremony.ptau  # or trusted_setup.txt
"$CLI" bls-plonk-preprocess cubic --srs "$SRS" --out-dir cubic-vk
"$CLI" bls-plonk-prove cubic --srs "$SRS" --out-dir cubic-bls
"$CLI" bls-plonk-verify cubic-vk/verification_key.json cubic-bls/public.json cubic-bls/proof.json
snarkjs plonk verify cubic-vk/verification_key.json cubic-bls/public.json cubic-bls/proof.json
"$CLI" bls-plonk-prove range8 --srs "$SRS" --out-dir byte-bls
"$CLI" bls-plonk-prove circuit.r1cs --srs "$SRS" --witness private.wtns --out-dir external-bls
```

The built-in examples are `cubic`, `factor`, `range8` and `private_product` (zero public signals). Preprocessing writes the public VK. Proving recomputes the key, checks the witness, self-verifies and exports only VK, public signals and proof JSON. Pin the independently preprocessed VK. Use a fresh output directory for each command.

For in-memory reuse, compile each R1CS with `bls_plonk_compile` and select the largest `domain_size() + 5`. Load that degree once with `bls_kzg_srs_from_ptau` or `bls_kzg_srs_from_setup` on a parsed `BlsKzgSetup`. Ethereum's 4,096 G1 powers support degree 4,095 and PLONK domains up to 2,048 without another ceremony. Pass the same SRS to `bls_plonk_preprocess` and `bls_plonk_prove`. Supply fresh independent CSPRNG bytes for every proof (2,048 recommended). Verify with `bls_plonk_verify(pk.vk, public, proof)`. The standalone commitment API exposes `bls_kzg_commit`, `bls_kzg_open` and `bls_kzg_verify`. The seeded `bls_kzg_setup_deterministic_for_test` reveals the trapdoor and is for tests only.

[Z12 measurements and checks](docs/conformance.md#sprint-z12-bls12-381-universal-plonk) cover five circuits sharing one snarkjs file plus cubic with the Ethereum setup. Both MoonBit and snarkjs 0.7.4 checked the exported proofs. MoonBit also verified a snarkjs-generated PLONK proof for the 16-step chain. [Z13](docs/conformance.md#sprint-z13-binary-plonk-keys) covers binary PLONK keys on both curves. Append `--solidity` to `bls-plonk-preprocess`, `bls-plonk-prove`, or `bls-plonk-prove-zkey` (or call `bls_plonk_export_solidity_verifier` / `bls_plonk_export_solidity_calldata`) to emit a Pectra EIP-2537 BLS12-381 Solidity verifier (`BlsPlonkVerifier.sol`) and `calldata.txt`; see [Z17](docs/conformance.md#sprint-z17-pectra-eip-2537-bls12-381-solidity-verifiers).

The Studio Worker checks cell proofs against a pinned demonstration commitment before recovery. For external data use the full authenticated setup and a commitment from an independent source, as in the [standalone consumer](demo/peerdas_recovery_demo/main.mbt).

## BLS12-381 Ethereum APIs

Use `eip2537_precompile` with address `0x0b` through `0x11` and a `BytesView` of the Pectra calldata. The seven named wrappers expose addition, MSM, pairing checks, and the map operations. Pairing check returns a 32-byte big-endian boolean. Length, padding, field encoding, curve and subgroup violations raise `ZkError`. [EIP-2537](https://eips.ethereum.org/EIPS/eip-2537)

Load the network's authenticated ceremony file once through `BlsKzgSetup::from_text` or `BlsKzgSetup::from_json`. Text follows c-kzg's 4096/65 format. JSON takes the `g1_lagrange` and `g2_monomial` arrays, with an optional `g1_monomial` array. The loader validates the points and bit-reverses the Lagrange basis for blob order. Authenticate the artifact independently of the loader. [Ethereum ceremony setup](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/trusted_setup.txt)

A blob is a 131,072-byte binary file containing 4,096 canonical 32-byte big-endian scalars. Blob commitments and proofs are 48-byte compressed G1 points. Verification returns `false` for a well-formed `false` claim and raises `ZkError` for malformed input. [Deneb polynomial commitments](https://github.com/ethereum/consensus-specs/blob/v1.5.0/specs/deneb/polynomial-commitments.md)

```bash
moon build --target native --release --deny-warn cmd/main
CLI=./_build/native/release/build/cmd/main/main  # main.exe on Windows

"$CLI" bls-eip2537 map-fp --file fp64.hex
COMMITMENT=$("$CLI" eip4844-commit --setup trusted_setup.txt --blob blob.bin)
PROOF=$("$CLI" eip4844-prove --setup trusted_setup.txt --blob blob.bin --commitment "$COMMITMENT")
"$CLI" eip4844-verify --setup trusted_setup.txt --blob blob.bin --commitment "$COMMITMENT" --proof "$PROOF"
"$CLI" eip4844-versioned-hash --commitment "$COMMITMENT"
```

Use `--z` instead of `--commitment` to compute a point opening. The CLI prints a JSON array containing the proof and y. Verify a point opening with `--z` and `--y` in place of `--blob`. The library also supports `eip4844_verify_blob_kzg_proof_batch`.

The [full BLS12-381 oracle](docs/conformance.md#bls12-381-oracle-totals) passed **2,048/2,048** cases. The 1,367 standards and compatibility checks include 928 Geth Pectra vectors and all 253 c-kzg Deneb vectors for the six core blob functions. The other 681 cases use an independent Python reference. Run `python3 demo/verify_bls.py` for the pinned vectors and `python3 demo/benchmark.py` for same-machine native timings. [Conformance results and benchmark](docs/conformance.md#sprint-z5-bls12-381-and-ethereum-blob-kzg)

### Fusaka PeerDAS cell KZG

Each extended blob contains 8,192 field elements in 128 bit-reversed cells of 64 elements (2,048 bytes) each. The first 64 cells contain the original Deneb blob in byte order. PeerDAS uses the same ceremony setup with 4,096 G1 monomial points in the trailing text section or the JSON `g1_monomial` array. A legacy Deneb setup raises `InvalidInput` for PeerDAS operations that require a setup. [EIP-7594](https://eips.ethereum.org/EIPS/eip-7594) · [Fulu polynomial commitments sampling](https://github.com/ethereum/consensus-specs/blob/v1.6.0/specs/fulu/polynomial-commitments-sampling.md)

| Library API | Result |
| --- | --- |
| `eip7594_compute_cells` | All 128 cells |
| `eip7594_compute_cells_and_kzg_proofs` | Cells and their 128 compressed 48-byte proofs |
| `eip7594_recover_cells_and_kzg_proofs` | All cells and proofs from 64–128 cells with strictly ascending indices |
| `eip7594_verify_cell_kzg_proof_batch` | Boolean for well-formed claims, including `true` for an empty batch |

The verifier accepts one commitment, index, cell and proof per claim. A batch may contain multiple commitments. Before recovery, check that every cell refers to the same expected blob commitment and that the batch verifier returns `true` for those cells. Recovery takes no commitments or proofs and cannot authenticate its inputs. Malformed encodings, non-subgroup points, indices outside 0–127 and mismatched array lengths raise `ZkError`.

```bash
"$CLI" eip7594-cells --setup trusted_setup.txt --blob blob.bin
"$CLI" eip7594-recover --setup trusted_setup.txt --input available.json
"$CLI" eip7594-verify-batch --setup trusted_setup.txt --input batch.json
```

Cell generation and recovery print `[cells, proofs]` as a pair of hex arrays. Pass `--cells-only` to generation to print just the cell array. Recovery reads only `cell_indices` and `cells` from the JSON object. **`eip7594-recover` ignores `commitments` and `proofs` even when present.** Passing a batch file directly to recovery skips verification. Write each index as a JSON integer from 0 through 127 using digits only. The CLI rejects signs, fractions, exponents and quoted numbers. Verification adds `commitments` and `proofs` to that object and prints `VALID` or `INVALID`. See the [Fulu conformance report](docs/conformance.md#sprint-z7-fusaka-peerdas-cell-kzg).

Run `python3 demo/verify_peerdas_demo.py` for the [end-to-end recovery demo](docs/conformance.md#sprint-z9-authenticated-peerdas-recovery) (native release, add `--target wasm` for MoonRun). The independent consumer keeps 65 of 128 cells, authenticates every claim against **one trusted commitment**, and checks the recovered bytes and SHA-256. A valid proof for a different blob can pass a multi-commitment batch. Obtain the expected commitment independently of the packets before calling recovery.

### Beacon Chain BLS signatures

`bls_key_gen` derives a nonzero key from at least 32 secret random bytes and optional `key_info`. The POP ciphersuite consumes message bytes and encodes public keys as 48-byte compressed G1 and signatures as 96-byte compressed G2. A consensus application passes the signing root it computed for the relevant fork and domain. [Beacon Chain BLS signatures](https://ethereum.github.io/consensus-specs/specs/phase0/beacon-chain/#bls-signatures)

Use `bls_pop_prove` and `bls_pop_verify` to register keys before aggregating. Call `bls_fast_aggregate_verify` for a shared message and `bls_aggregate_verify` for distinct messages. The Altair wrapper `bls_eth_fast_aggregate_verify` also accepts an empty signer set with the canonical infinity signature. `bls_eth_aggregate_pubkeys` validates and sums a nonempty list of keys. `bls_batch_verify` checks independent signatures, including repeated messages, using at least 32 fresh secret CSPRNG bytes drawn after the batch is fixed. [BLS draft-04](https://datatracker.ietf.org/doc/html/draft-irtf-cfrg-bls-signature-04#section-3.3) · [Altair BLS extensions](https://ethereum.github.io/consensus-specs/specs/altair/bls/)

For application-supplied DSTs, `sha256_expand_message_xmd` and `bls_hash_to_g2` expose the RFC 9380 primitives. Use `bls_pairing_checked`, `bls_multi_pairing_checked`, or `bls_pairing_check` with untrusted curve points. The low-level `bls_pairing`, `bls_multi_pairing`, and `bls_miller_loop` require prevalidated subgroup points. [RFC 9380](https://www.rfc-editor.org/rfc/rfc9380.html#section-8.8.2)

```bash
"$CLI" bls-pubkey "$SK_HEX"
"$CLI" bls-sign "$SK_HEX" "$MESSAGE_HEX"
"$CLI" bls-verify "$PK_HEX" "$MESSAGE_HEX" "$SIGNATURE_HEX"
"$CLI" bls-aggregate "$SIGNATURE1_HEX" "$SIGNATURE2_HEX"
"$CLI" bls-fast-aggregate-verify "$MESSAGE_HEX" "$AGGREGATE_HEX" "$PK1_HEX" "$PK2_HEX"
```

The native oracle passed 80/80 Phase 0 and Altair cases from `consensus-spec-tests` v1.5.0, 1/1 official signature-set case from `ethereum/bls12-381-tests` v0.1.0, and 25/25 RFC 9380 cases. [Conformance details](docs/conformance.md#sprint-z6-beacon-chain-bls-signatures)

CLI secret keys use canonical 32-byte big-endian hex. Command-line signing is for local fixtures because arguments may appear in shell history or process listings. The library's secret-key operations use variable-time arithmetic. [Vector coverage and timings](docs/conformance.md#sprint-z6-beacon-chain-bls-signatures)

### BLS12-381 release performance

Z10 uses symmetric six-limb squaring, GLV on G1 and four-way Frobenius decomposition on G2 for known subgroup points. Signed Pippenger uses the shorter scalars. The FK20 split-radix FFT skips infinity inputs and uses the curve seed for quarter turns. Miller loops reuse line factors across rounds.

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

These are short local runs. For instance, baseline blob verification ranged from 27.5875 to 49.6659 ms. The ratios describe these samples and include host variability. [Reproduction and algorithm details](docs/conformance.md#sprint-z10-bls12-381-performance)

## Installation & Library Usage

Version `0.9.0` is published on [Mooncakes](https://mooncakes.io/docs/Sam-Hui-dot/moon-zk) ([0.9.0 release receipt](docs/release-verification.json)). The root library depends only on `moonbitlang/core` (the repository CLI additionally uses `moonbitlang/async@0.22.4`).

Install from Mooncakes:

```bash
moon add Sam-Hui-dot/moon-zk@0.9.0
```

Or declare the dependency in `moon.mod` and import the package in `moon.pkg`:

```moonbit
// moon.mod
import {
  "Sam-Hui-dot/moon-zk@0.9.0",
}

// moon.pkg
import {
  "Sam-Hui-dot/moon-zk" @zk,
}
```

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

## Proving with snarkjs PLONK keys

The repository CLI accepts a snarkjs 0.7.4 PLONK `.zkey` and its matching private `.wtns`. The key supplies the wire maps, fixed polynomials, permutation and monomial powers. Proving requires no separate R1CS or Powers of Tau file. Build from this checkout for the Z13 commands.

```bash
moon build --target native --release cmd/main
CLI=_build/native/release/build/cmd/main/main
# For BLS12-381 use bls-plonk-inspect-zkey, bls-plonk-export-vk and bls-plonk-prove-zkey.
"$CLI" plonk-inspect-zkey circuit.zkey --format json
"$CLI" plonk-export-vk circuit.zkey --out vk.json
"$CLI" plonk-prove-zkey circuit.zkey --witness private.wtns --out-dir proof --check-roundtrip
snarkjs plonk verify vk.json proof/public.json proof/proof.json
```

Use a fresh output directory. The prover draws OS entropy, verifies locally and writes only `verification_key.json`, `proof.json` and `public.json`. The optional round-trip check rebuilds all 14 sections and compares every byte. The JSON timing report separates decoding, proving and verification.

In MoonBit, call `plonk_zkey_from_bytes`, `plonk_zkey_info`, `plonk_zkey_to_bytes` and `plonk_zkey_verification_key`. Pass the imported key, `decode_iden3_wtns` result and fresh secret CSPRNG bytes (2,048 recommended) to `plonk_prove_zkey`. Prefix each API with `bls_` for BLS12-381. The witness includes ONE followed by public signals and private wires. Its length is `num_variables - num_additions`.

Authenticate the setup and pin the expected circuit VK independently. The codec re-encodes imported keys and keeps their decoded tables in memory. For zero public inputs, MoonBit can prove and snarkjs can verify. The 0.7.4 snarkjs prover fails while reading L1 in this case. See [binary format checks and timings](docs/conformance.md#sprint-z13-binary-plonk-keys).

## Batch verification of PLONK proofs

Use `plonk_verify_batch([(vk1, inputs1, proof1), (vk2, inputs2, proof2)])` on BN254 or `bls_plonk_verify_batch` on BLS12-381. Different circuits can share a batch when their verification keys have the same `tau_g2`. Empty batches and mixed verifier points return `false`. Each item undergoes the single verifier's checks and challenge derivation. A separate Fiat–Shamir transcript binds the ordered batch before the verifier combines the opening equations in one two-pair check.

The CLI takes a JSON array of triples. Each triple contains the actual snarkjs VK object, public signal array and proof object. Pin each expected VK independently and check your application's public inputs before trusting the result. The following files are generated by `python3 demo/verify_zk.py`.

```bash
"$CLI" plonk-verify-batch demo/out/application-keys/bn128-batch.json
"$CLI" bls-plonk-verify-batch demo/out/application-keys/bls12381-batch.json
```

## BN254 universal PLONK and KZG

PLONK reuses one authenticated BN254 Powers of Tau across circuits. Preprocessing compiles an R1CS into three-wire arithmetic gates, constructs the copy permutation and commits to the selectors. It is deterministic and has no circuit-specific secret. A domain of size `n` requires G1 powers through degree `n + 5`. The verifier pins the circuit-specific VK and checks the public signals against the application's policy.

```moonbit
fn prove_with_tau(
  ptau : BytesView,
  entropy : BytesView,
) -> Bool raise {
  let (r1cs, witness) = @zk.circuit_cubic(@zk.Fr::from_int(3))
  let circuit = @zk.plonk_compile(r1cs)
  let srs = @zk.kzg_srs_from_ptau(ptau, circuit.domain_size() + 5)
  let pk = @zk.plonk_setup(srs, circuit)
  let proof = @zk.plonk_prove(srs, pk, witness, entropy)
  @zk.plonk_verify(pk.vk, r1cs.public_inputs(witness), proof)
}
```

KZG accepts polynomials as ascending monomial coefficients. Use `kzg_commit`, `kzg_open` and `kzg_verify` for a single opening. The batch API permits different points and returns one G1 proof per query. The verifier binds each commitment, point, value and proof into a Keccak-256 challenge and checks the randomized aggregate with two pairings. `kzg_validate_srs` checks the monomial recurrence. Authenticate the ceremony transcript and its digest separately. `kzg_srs_to_bytes` and `kzg_srs_from_bytes` round-trip the standalone MZKS v1 format.

```bash
# Authenticate the ceremony artifact before using it.
snarkjs powersoftau verify ceremony.ptau
moon build --target native --release --deny-warn cmd/main
CLI=./_build/native/release/build/cmd/main/main  # main.exe on Windows

"$CLI" kzg-import ceremony.ptau --degree 32773 --out universal.mzks
"$CLI" plonk-setup cubic --srs universal.mzks --out-dir cubic-key
"$CLI" plonk-prove cubic --srs universal.mzks --x 3 --out-dir cubic-proof
"$CLI" plonk-prove factor --srs universal.mzks --a 17 --b 23 --out-dir factor-proof
"$CLI" plonk-verify cubic-key/verification_key.json cubic-proof/public.json cubic-proof/proof.json
snarkjs plonk verify cubic-key/verification_key.json cubic-proof/public.json cubic-proof/proof.json
```

`--srs` accepts a standard `.ptau` directly or an MZKS file. Use a new output directory. `plonk-setup` exports the VK and Solidity contract. `plonk-prove` exports those two files plus `proof.json`, `public.json` and `calldata.txt`. Its output contains only public material. To use an external circuit, pass the `.r1cs` path as the circuit argument and give `plonk-prove` a separate `--witness private.wtns` input. Proof JSON and VK JSON can also be imported from snarkjs 0.7.4. For a circuit already set up by snarkjs, use the binary key workflow below.

The BN254 Studio panel can prove the same presets with Groth16 or PLONK and verify either proof format in the external verifier tab. A selected `.ptau` or MZKS file stays in the tab. The browser can also create and cache a single-party PLONK demonstration SRS. A Web Worker keeps the interface responsive during proving. Supply fresh proof entropy and authenticate the SRS and VK in deployed applications. The implementation has no independent security audit or constant-time guarantee.

## Baby Jubjub EdDSA-Poseidon

`BabyJubPoint` implements the ERC-2494 affine group law and Base8. `CircuitBuilder` provides point addition, doubling, curve membership and fixed-base multiplication constraints. `eddsa_poseidon` proves knowledge of private `(Rx, Ry, S)` for public `[Ax, Ay, message]`. Its constraints bind the key to the prime subgroup, enforce canonical scalars and reject identity points. The signature relation is `[S]Base8 = R + [H]A`. Challenge `H` starts at the big-endian field word `moon-zk/eddsa/v1` and folds `Rx, Ry, Ax, Ay, message` into the state using the library's two-input Poseidon. Use this transcript when preparing signatures. Circomlib's EdDSA-Poseidon signature encoding and transcript are outside the supported format. [ERC-2494](https://eips.ethereum.org/EIPS/eip-2494)

```bash
"$CLI" prove eddsa_poseidon --local-setup --out-dir eddsa-groth16
"$CLI" plonk-prove eddsa_poseidon --srs universal.mzks --out-dir eddsa-plonk
```

These commands use the fixed sample signature. To supply a signature, give `--inputs FILE` containing decimal strings for `ax`, `ay`, `message`, `rx`, `ry` and `s`. Keep signature inputs private and pin the public key and application message policy at verification.

## Same-machine Groth16 and PLONK measurements

Windows 11, Intel Core Ultra 9 275HX and MoonBit native release. Each time is the median of three runs after warm-up. The protocols ran in alternating order on the same R1CS and witness while other verification jobs were active. Groth16 setup measures local key generation. PLONK setup measures circuit compilation and commitments using the shared SRS. The universal ceremony, SRS import, circuit and witness construction, and file I/O are outside the timings.

Columns show Groth16 / PLONK. The ABI proof is 256 / 768 bytes, excluding public signals. EVM measurements use solc 0.8.30 and EthereumJS VM 8.1.1 with Shanghai and optimizer runs 200. CREATE gas depends on the sampled key, so the separate conformance run can differ.

| Circuit | PLONK domain | Setup ms | Prove ms | Verify ms | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `cubic` | 8 | 47.309 / 38.441 | 14.309 / 70.075 | 16.970 / 18.479 | 262,904 / 1,233,479 | 196,283 / 284,849 |
| `factor` | 8 | 34.773 / 23.517 | 13.339 / 47.364 | 16.600 / 18.182 | 263,104 / 1,233,679 | 196,283 / 284,849 |
| `mimc7` | 64 | 90.774 / 77.959 | 54.013 / 98.827 | 18.691 / 14.539 | 262,904 / 1,233,679 | 196,283 / 285,179 |
| `merkle_mimc` | 128 | 88.352 / 139.321 | 75.392 / 166.783 | 18.564 / 16.579 | 263,104 / 1,233,679 | 196,283 / 285,289 |
| `range8` | 128 | 107.948 / 110.638 | 47.887 / 139.150 | 17.088 / 15.546 | 262,698 / 1,233,679 | 196,283 / 285,289 |
| `poseidon_merkle` | 16,384 | 608.726 / 10,316.678 | 453.095 / 10,626.749 | 13.661 / 18.895 | 263,104 / 1,233,679 | 196,283 / 286,059 |
| `poseidon_commit` | 8,192 | 271.115 / 3,850.919 | 242.207 / 4,566.350 | 14.694 / 14.576 | 298,935 / 1,233,079 | 202,835 / 288,746 |
| `eddsa_poseidon` | 32,768 | 2,577.592 / 11,181.099 | 2,188.610 / 16,699.211 | 13.290 / 11.363 | 337,572 / 1,233,879 | 209,303 / 291,763 |

KZG at degree 2,048 took **232.751 ms** to commit, **229.423 ms** to open and **14.621 ms** to verify. The native benchmark uses dense coefficients. Four-backend unit tests also cover distinct-point batching and rejection of altered evaluations, openings and commitments.

Run `python -u demo/benchmark.py` to regenerate measurements and raw samples in `demo/out/benchmark.json`. See the [conformance results](docs/conformance.md#sprint-z4-universal-plonk-kzg-and-baby-jubjub) for the shared-SRS domains, Solidity deployments and bidirectional snarkjs checks.

## Groth16 setup trust and randomness

- Setup is circuit-specific. It consumes independent secret bytes for the trapdoor scalars. The CLI draws them from the OS through `@env.rand` (native) or the WASI host (Wasm) and persists only group parameters. Anyone who learns the setup trapdoor can forge proofs. A verifier independently authenticates the matching verification key, and a prover obtains the matching proving key.
- Each proof consumes fresh independent blinding randomness. The CLI draws it from the same platform source in a separate call. The browser Studio's prover worker calls Web Crypto `getRandomValues` separately for setup and proof and fails if Web Crypto is unavailable.
- The Studio and CLI `--local-setup` are single-party demonstrations. They create a key under the prover's control. The Studio's R1CS diagram exposes witness-derived values locally, so use sample inputs there. A separate single-party setup assumes trust in the operator and system, including disposal of setup secrets. The local implementation has no guaranteed erasure of setup secrets or side-channel hardening for production secrets.
- A deployment with mutually distrustful participants needs a verified multi-party setup, including the circuit-specific phase, and a way to distribute the authenticated verification key and root. With a correctly verified ceremony, security relies on at least one honest contributor destroying their secret in each phase. moon-zk accepts the resulting BN254 or BLS12-381 Groth16 `.zkey`. Ceremony execution and transcript authentication happen separately. [snarkjs ceremony documentation](https://github.com/iden3/snarkjs#15-set-up).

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

The BN254 commands above handle standard ten-section Groth16 v1 keys. For BLS12-381, use [bls-groth16-prove-zkey](#bls12-381-groth16). The library retains the input and decoded tables in memory and gives no constant-time side-channel guarantee. See the [ceremony interoperability results](docs/conformance.md#sprint-z3-multi-party-zkey-interoperability).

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

The following BN254 commands accept `.r1cs` v1 and `.wtns` v2 files. The wire order is constant one, public outputs, public inputs, then private and intermediate wires. The Groth16 path supports rank-1 constraints. Custom-gate sections may be absent or contain exactly one little-endian zero count. Malformed sections and nonzero counts are rejected. [iden3 binary format](https://github.com/iden3/r1csfile/blob/master/doc/r1cs_bin_format.md)

```bash
"$CLI" setup-r1cs circuit.r1cs --out-dir setup-keys
"$CLI" prove-r1cs circuit.r1cs --proving-key setup-keys/proving_key.json \
  --witness witness.wtns --out-dir proof-public
"$CLI" verify setup-keys/verification_key.json proof-public/public.json proof-public/proof.json
```

Use fresh output directories. External setup writes the moon-zk proving key and the snarkjs verification key. The proving key records a Poseidon digest of the exact input file, so keep the original `.r1cs` for proving. This detects accidental key and circuit mismatches. The prover still obtains its key from the setup operator it trusts. Each proof draws fresh bytes from the OS CSPRNG. The proof directory contains `proof.json`, `public.json`, `Groth16Verifier.sol`, and `calldata.txt`. Keep the original `.wtns` in private storage.

## Verification and external oracles

The Groth16 cross-check covers seven built-in circuits with `snarkjs@0.7.4`, verifies a proof produced by snarkjs in moon-zk, and exercises seven EIP-197 vectors. The Python fixture writer independently encodes these four BN254 iden3 circuits and witnesses.

| External fixture | Constraints | Wires | Public outputs + inputs |
| --- | ---: | ---: | ---: |
| `mul-public-2` | 1 | 4 | 1 + 1 |
| `mul-public-0` | 1 | 3 | 0 + 0 |
| `mul-chain-96` | 96 | 100 | 1 + 2 |
| `range-2x64` | 132 | 134 | 1 + 2 |

`snarkjs.r1cs.info` checks the shape and `snarkjs.wtns.check` checks the witness. Separate native processes run `setup-r1cs`, `prove-r1cs`, and `verify`. Native and snarkjs verification accept two independently blinded proofs per fixture and reject changes to each public signal or to a proof coordinate. With zero public signals, `snarkjs@0.7.4` throws `Scalar size does not match` on its empty MSM. The suite checks that case with ffjavascript's pairing equation and the local EVM.

The EVM check compiles all four fixture contracts and the built-in Poseidon commitment verifier with `solc@0.8.30` targeting Shanghai. It deploys each contract in `@ethereumjs/vm@8.1.1` and uses `ethers@6.15.0` to ABI-encode the exported arguments. It checks valid calldata, independent changes to A, B and C, each public signal, values outside the field, and unexpected signals on the zero-public contract. Oracle dependencies are cached in the ignored `demo/.snarkjs-cache/`. The script removes its temporary fixture and key directories after the run.

The snarkjs JSON codecs require unsigned decimal strings for coordinates and public signals. Zero is encoded as `"0"`. Leading zeros, whitespace, signs, hexadecimal, and JSON number literals raise a structured error with the offending field. Binary decoders reject truncated files, inconsistent counts or section lengths, incorrect curve-specific scalar moduli, and out-of-range wire IDs.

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
python3 demo/make_demo_gif.py  # Requires Pillow 10.1+ and installed Microsoft Edge.
```

The Sprint Z2 arithmetic run covers 112,992 operation vectors, including full-width limb products, raw Montgomery encodings and reductions, all three BN254 extension fields, Jacobian group operations, and signed Pippenger MSM in both groups. The [conformance record](docs/conformance.md#sprint-z2-regression-checks) lists the per-operation counts and minimized regression cases.

The headless test serves the local Studio build on `127.0.0.1`. It runs all eight BN254 Groth16 presets, both shared-SRS BN254 PLONK circuits, the BLS12-381 Groth16 and PLONK demos, and the PeerDAS 65-cell recovery and 63-cell rejection. It verifies the downloaded Solidity contracts, calldata and diagrams and asserts zero browser and HTTP errors. Install the local Playwright package only if it is missing. You can pass an authenticated SRS and a matching native EdDSA PLONK proof directory with `node demo/studio_browser.js msedge ceremony.ptau eddsa-plonk`. Use `chrome` in place of `msedge` to launch installed Chrome.

## Z16 application benchmarks

Z16 reuses checked extended tables and SRS points on both curves. Fixed commitments use a transcript-bound batch check. See [quotient reconstruction, security assumptions and proof hashes](docs/conformance.md#sprint-z16-plonk-and-application-circuits).

Run `python3 demo/verify_zk.py --baseline-cli PATH` followed by `python3 demo/benchmark_circuits.py --baseline-cli PATH` with the saved Z15 Native Release executable. Omit the flag on both commands for a standalone run. The benchmark checks the input digests and batch composition and writes all samples, binary hashes and medians to `demo/out/benchmark-circuits.json`.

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

Local Shanghai EVM execution with solc 0.8.30 (200 optimizer runs) and @ethereumjs/vm 8.1.1. Bytes count deployed runtime code. Gas excludes transaction intrinsic and calldata costs. Ceremony keys can change these figures. BLS12-381 Solidity deployment was added in Z17 below.

## Sprint Z17: Pectra EIP-2537 BLS12-381 Solidity verifiers & JS bundle timings

Included in `0.8.1`, `bls_solidity.mbt` and `bls_plonk_solidity.mbt` export self-contained Solidity verifiers and EIP-2537 calldata targeting the final Ethereum Pectra EIP-2537 precompiles (`0x0b` G1ADD, `0x0c` G1MSM, `0x0f` PAIRING_CHECK). Contracts compile with `solc 0.8.30` (`cancun`, optimizer 200 runs, no `--via-ir`, zero warnings) and validate canonical `< p` / `< r` bounds, non-identity Groth16 proof points, and precompile `returndatasize()`.

Because `@ethereumjs/vm@8.1.1` (`@ethereumjs/evm@3.1.1`) ships the pre-Pectra 9-precompile draft (`0x0b..0x13` with draft gas schedule and missing subgroup checks), `demo/verify_bls_evm.cjs` mounts the final 7 Pectra precompiles (`0x0b..0x11`, gas formula `375`, `12000*k*discount/1000`, `37700+32600*k`) via `customPrecompiles` backed by `@noble/curves/bls12-381`. All 11 deployed BLS12-381 contracts accepted valid proofs and together rejected **240/240** adversarial negatives (mutated points/evals/signals, `>= r`, `>= p`, non-zero 16-byte padding, off-curve, non-subgroup G1/G2, truncated calldata, and missing precompiles on pre-Pectra Cancun). Five contracts also accepted an independently reblinded proof via `--repeat` (Groth16 `mul-public-1` and `mul-chain-120`, PLONK `cubic`, `private_product` and `mul-chain-16`).

Verify gas measures the first valid call with all active precompiles warmed under EIP-2929, including Pectra `0x0b..0x11`. Gas figures exclude transaction intrinsic and calldata costs.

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

**Node.js 24 V8 JS bundle (`docs/moon-zk.js`) large-circuit timings** (single run on Node.js `v24.14.1` V8; distinct from the earlier Z4 headless Edge browser run): `MoonZk.proveCircuit('eddsa_poseidon')` (7,602 R1CS, full local setup + prove + verify + SVG + Solidity export) took **160,681.63 ms**; `MoonZk.proveZkey` measured load / prove / verify (ms) as `poseidon_merkle_d8` Groth16 **14,913.90 / 19,712.33 / 228.47**, `eddsa_poseidon` Groth16 **49,023.57 / 44,348.33 / 256.55**, `bls_poseidon` Groth16 **38,172.62 / 17,240.50 / 488.28**, `bls_poseidon` PLONK **37,925.75 / 60,037.62 / 773.09**, `bls_poseidon_merkle_d8` Groth16 **173,158.03 / 49,674.02 / 552.85**, and `bls_poseidon_merkle_d8` PLONK **150,206.27 / 192,018.39 / 833.49**. Full details in [Z17 conformance](docs/conformance.md#sprint-z17-pectra-eip-2537-bls12-381-solidity-verifiers).

**Earlier Z14 G2 import comparison.** EdDSA Groth16 key validation repeatedly computes [x]Q. A width-4 non-adjacent expansion of the fixed BN parameter uses four odd multiples per point. Tests compare it with generic multiplication on subgroup and non-subgroup points. The five-run alternating Native comparison used a separate contributed key with the same witness. Median load fell from 3,696.91 to 3,138.65 ms (15.10%). Proving changed from 2,638.82 to 2,706.70 ms and verification from 28.04 to 21.17 ms. All ten proof SHA-256 values were `4b96750e6723738f8f59fd55446f6c11e025e9a5ca495ecdd00e4de10d607faf`.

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
- Upstream & compiled artifact notices (`moonbitlang/core` Apache-2.0 §4(d) & embedded Go and V8 (BSD-3-Clause), FreeBSD (BSD-2-Clause), fdlibm and musl notices for `docs/moon-zk.js`): see [NOTICE](NOTICE), [docs/NOTICE](docs/NOTICE), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
