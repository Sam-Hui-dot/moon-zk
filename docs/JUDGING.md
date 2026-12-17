# moon-zk 0.6.0 · 12 月验收评审导览

[0.6.0](../moon.mod) 已在 Mooncakes 正式发布 · [本次发布的源码改动](https://github.com/Sam-Hui-dot/moon-zk/compare/04b060f...00f5f40) · [完整对拍记录](conformance.md)

## 30 秒本地验收

在仓库根目录执行 `python3 demo/quickstart_verify.py`。本机缓存初始化参数后用时 17.86 秒。需 Python 3.11+、MoonBit 和 Native 工具链，首次下载初始化参数需要联网。脚本并行构建独立消费者和检查根库。确认终端输出两条曲线的 `PASS`、65 格验真后恢复 128 格的结果，以及 63 格、重复索引、篡改和混入其他承诺四组拒绝结果。完整的密钥生成、双向出证和 EVM 测量另由 `demo/verify_zk.py` 执行。

[一键脚本](../demo/quickstart_verify.py) · [在线 Studio](https://sam-hui-dot.github.io/moon-zk/) · [Z15 跨端与 EVM 实测](#z15-应用实测) · [电路构造与边界](conformance.md#sprint-z14-application-circuits)

## Studio 本机浏览器实测

Microsoft Edge 159.0.4402.55 无头运行，测试对象为 `demo/build_web.py` 生成并通过 `127.0.0.1` 提供的本地 Studio。浏览器执行了八个 BN254 Groth16 预设和两个共享 SRS 的 BN254 PLONK 电路，核对了 40 份下载文件，并拒绝了修改后的证明和公开输入。BLS12-381 页签通过 Groth16 和共享 SRS 的双电路 PLONK 验证，保留 65 格后恢复的全部 128 格逐字节一致，直接提交 63 格则显示至少需要 64 格。

| `console_errors` | `page_errors` | `request_failed` | `non_200` |
| ---: | ---: | ---: | ---: |
| 0 | 0 | 0 | 0 |

本地构建后运行 `node demo/studio_browser.js` 复测。安装 Pillow 10.1+ 后运行 `python3 demo/make_demo_gif.py`，脚本会操作同一个本地 Studio 并重新录制动图。[回归脚本](../demo/studio_browser.js) · [演示动图](demo.gif)

## 第 1 分钟 · 看两条曲线各自验证了什么

moon-zk 用纯 MoonBit 实现两条曲线的 Optimal Ate 配对。[根库](../moon.pkg)只导入 MoonBit 标准库，第三方依赖为零。[命令行工具](../cmd/main/moon.pkg)另用 `moonbitlang/async` 读写文件。

| 曲线 | 从输入到验证 |
| --- | --- |
| **BN254** | R1CS 电路可走 Groth16，或用通用 SRS 做 KZG / PLONK。包括 Baby Jubjub 上的 EdDSA-Poseidon 电路。可直接用 snarkjs Groth16 或 PLONK `.zkey` 与 `.wtns` 证明，或导入 `.ptau` 供 PLONK 跨电路复用。 |
| **BLS12-381** | 通用 PLONK/KZG 可复用 snarkjs 的 BLS12-381 `.ptau` 或以太坊 Deneb/Fulu 初始化参数。支持 R1CS 见证求解与校验、Groth16 原生初始化、出证、单验和批验，可直接用 Groth16 或 PLONK `.zkey` 和对应 `.wtns` 出证。曲线与配对支持 EIP-2537 七项预编译、EIP-4844 blob KZG、EIP-7594 PeerDAS 单元格扩展、FK20 证明与恢复，以及 BLS 签名、持有证明和聚合验证。 |

| 实测项目 | 核验结果与来源 |
| --- | --- |
| [BLS12-381 标准与兼容性](conformance.md#bls12-381-oracle-totals) | **1,367/1,367**。上游官方或标准向量 **1,359** 项，含 Geth Pectra 928、c-kzg Deneb 253、c-kzg Fulu 72、Ethereum consensus-spec-tests 80、bls12-381-tests 1、RFC 9380 25。另有本地初始化兼容检查 4 项和批量验证负例 4 项。 |
| [BLS12-381 Python 参考向量](../demo/bls_arithmetic_oracle.py) | 算术与编解码 **681/681**。两组合计 **2,048/2,048**。 |
| [双曲线 PLONK 批验签](conformance.md#sprint-z15-glv-and-plonk-batches) | `plonk_verify_batch` 和 `bls_plonk_verify_batch` 逐份检查 VK、输入、证明并重算挑战，再由整批内容派生非零权重。不同电路可共用一次双配对。空批次及 `tau_g2` 不同的批次返回 `false`。应用须独立固定可信 VK。 |
| [双曲线二进制 PLONK 密钥](conformance.md#sprint-z13-binary-plonk-keys) | Z13 在仓库源码中提供。两条曲线各用乘法、16 步乘法链和零公开输入乘积验证 3 把 snarkjs 密钥。6 把均逐字节往返，导出 VK 全字段一致。乘法和乘法链各自用同一把密钥双向出证验签，双方均拒绝改动的证明点和公开输入。 |
| [BLS12-381 通用 PLONK](conformance.md#sprint-z12-bls12-381-universal-plonk) | 同一份 power-7 `.ptau` 覆盖三次式、乘积分解、8 位范围、零公开输入乘积及外部 16 步乘法链。以太坊参数另跑三次式。六组均通过 MoonBit 和 snarkjs 验签。反向验证 snarkjs 的 16 步乘法链证明也已通过。三次式在共享 `.ptau` 上的预处理、出证、验签中位数分别为 11.42、15.69、11.49 ms。 |
| [BLS12-381 Groth16 互操作](conformance.md#sprint-z11-bls12-381-groth16) | 1 条与 120 条约束的电路分别验证三条路径。snarkjs 接受 MoonBit 用多方密钥和本地初始化密钥生成的两类证明，MoonBit 接受 snarkjs 的证明。替换证明点或修改公开输入均被拒绝。Groth16 与通用 PLONK 互操作均由 `zk-oracle` 核验，不计入上述 2,048 项。 |
| [BN254 互操作](../demo/verify_zk.py) | moon-zk 与 `snarkjs@0.7.4` 双向验证 [Groth16](conformance.md#sprint-z3-multi-party-zkey-interoperability) 和 [PLONK](conformance.md#sprint-z4-universal-plonk-kzg-and-baby-jubjub) 证明。`solc@0.8.30` 编译导出的合约，`@ethereumjs/vm@8.1.1` 本地部署后接受有效证明，拒绝篡改。 |
| [BN254 算术边界](conformance.md#sprint-z2-regression-checks) | Native 与 Python 逐项对拍 **112,992/112,992**，去重后 112,168 个向量，覆盖宽乘、Montgomery 归约、扩域、群运算与 MSM。 |

## 第 2 分钟 · 看恢复结果和耗时

**[Studio](https://sam-hui-dot.github.io/moon-zk/) 的 BLS12-381 Proofs & PeerDAS 页签**提供 Groth16 和共用同一份本地 SRS 的双电路 PLONK 演示。选择保留 64 至 127 格后可重新采样，蓝色表示收到的格，绿色表示恢复的格。页面会比对 128 格全部字节并展示 63 格拒绝结果。演示用本地样本做纠删恢复，不生成 FK20 证明。对外来单元格的验真见下方示例。

**[Z9 独立示例](../demo/peerdas_recovery_demo/main.mbt)** 将 `LICENSE` 编码为 blob，仅保留 65 个单元格。接收方用同一可信承诺 A 批量验真，恢复全部 128 个单元格和证明，逐项比对，再核对文件长度、SHA-256 和原始字节。

[四组负例](conformance.md#sprint-z9-authenticated-peerdas-recovery)中，只有 63 格或索引重复时，恢复接口报 `InvalidInput`。翻转一位或换入另一 blob 的第 127 号单元格及其有效证明时，绑定 A 的验证在恢复前返回 `false`。混用各自的承诺仍可通过批验，因此必须先固定 A。

**[Z10 同机基准](conformance.md#sprint-z10-bls12-381-performance)** 的 15/15 项均加速，范围 **1.50×–5.63×**。下表摘录 11 项 Native 微基准中加速最高的一项，以及独立示例的全部四项计时。

| 操作 | 70ef86a（ms） | bdd8dad（ms） | 加速 |
| --- | ---: | ---: | ---: |
| Native · Deneb blob 证明验证 | 48.6806 | 8.6514 | 5.63× |
| Native · 端到端正例 | 17,612.6011 | 5,193.0602 | 3.39× |
| Native · 其中 65 → 128 恢复 | 1,829.2180 | 854.1100 | 2.14× |
| Wasm · 端到端正例 | 47,114.1925 | 21,139.4566 | 2.23× |
| Wasm · 其中 65 → 128 恢复 | 5,107.7109 | 3,396.0115 | 1.50× |

2026-12-13，Windows 11 x64、Core Ultra 9 275HX、MoonBit `0.1.20261126`，Wasm 使用 MoonRun。Release 预热 1 次后取 3 次中位数。正例含首次 FK20 预计算和恢复，排除编译、加载初始化参数和负例。恢复含重新生成证明。

## Z15 应用实测

2026-12-17，Windows 11 x64、Core Ultra 9 275HX、MoonBit 0.1.20261126 Release、Node 24.14.1。Z14（`8127451`）与 Z15 的 Native 程序在同机使用同一批新密钥和见证。每格按**加载 / 出证 / 验签**排列，单位毫秒。倍数为 Z14 用时除以 Z15 用时，低于 1× 表示变慢。每项轮换运行 3 轮，每轮独立进程，分阶段取中位数。文件已读入内存，排除启动和仪式时间。部分样本与其他本地检查同时运行，小幅波动可能受系统负载影响。

| Circuit | Z14 Native | Z15 Native | Z14 / Z15 | snarkjs 0.7.4 |
| --- | ---: | ---: | ---: | ---: |
| BN254 Merkle D8 · Groth16 | 737.52 / 1,050.04 / 16.71 | 768.91 / 776.79 / 13.99 | 0.96× / 1.35× / 1.19× | 6.66 / 304.15 / 13.23 |
| BN254 Merkle D8 · PLONK | 4,483.01 / 5,196.22 / 15.72 | 3,268.95 / 4,268.07 / 12.79 | 1.37× / 1.22× / 1.23× | 1.58 / 5,252.24 / 17.91 |
| BN254 EdDSA · Groth16 | 2,256.90 / 2,426.80 / 17.05 | 2,408.98 / 1,943.72 / 14.62 | 0.94× / 1.25× / 1.17× | 6.41 / 310.70 / 12.48 |
| BN254 EdDSA · PLONK | 8,088.71 / 8,222.43 / 11.86 | 5,582.23 / 6,396.34 / 11.28 | 1.45× / 1.29× / 1.05× | 1.34 / 6,016.83 / 12.12 |
| BLS12-381 Poseidon · Groth16 | 474.52 / 201.88 / 6.46 | 456.63 / 213.16 / 6.63 | 1.04× / 0.95× / 0.97× | 6.28 / 75.13 / 9.93 |
| BLS12-381 Poseidon · PLONK | 1,272.35 / 969.61 / 8.18 | 1,157.19 / 933.29 / 8.06 | 1.10× / 1.04× / 1.01× | 0.86 / 796.39 / 15.48 |

| Circuit | Z15 Wasm | Z15 WasmGC |
| --- | ---: | ---: |
| BN254 Merkle D8 · Groth16 | 1,122.29 / 1,562.36 / 28.32 | 1,966.80 / 2,992.20 / 40.63 |
| BN254 Merkle D8 · PLONK | 6,077.49 / 7,537.97 / 22.52 | 10,266.25 / 12,197.41 / 27.35 |
| BN254 EdDSA · Groth16 | 3,776.23 / 3,229.68 / 26.18 | 6,426.51 / 4,794.00 / 30.70 |
| BN254 EdDSA · PLONK | 9,761.28 / 11,845.87 / 19.95 | 12,892.65 / 14,719.86 / 18.98 |
| BLS12-381 Poseidon · Groth16 | 1,656.21 / 796.38 / 25.75 | 1,965.17 / 1,016.58 / 30.43 |
| BLS12-381 Poseidon · PLONK | 4,562.53 / 3,637.26 / 34.38 | 6,118.57 / 4,562.03 / 37.97 |

两组 BN254 PLONK 加载加速 1.37× 和 1.45×，出证加速 1.22× 和 1.29×。两组 BN254 Groth16 出证也有提升，但加载用时分别增加约 4% 和 7%。BLS12-381 Groth16 出证和验签略慢。

MoonBit 加载并校验整把密钥。snarkjs 预先初始化曲线，第一项只计导出 VK，其余密钥段和见证读取计入出证。两者的加载时间不能直接比较。Wasm 和 WasmGC 由 Node V8 执行。基准用固定盲因子核对三个 MoonBit 目标的证明哈希，互操作验收使用新鲜随机数。

**8 份 PLONK 证明逐验 → 批验（ms）**。BN254 混合 4 份 Merkle D8 和 4 份 EdDSA，BLS12-381 使用 8 份独立加盲的串联 Poseidon 证明。每个进程对同一批 snarkjs 证明预热两条路径，轮换计时顺序，不计 JSON 解析。加速比取各目标逐验和批验中位数之比。snarkjs 0.7.4 只提供逐验。

| 8 × PLONK | Native | Wasm | WasmGC | snarkjs 0.7.4 × 8 |
| --- | ---: | ---: | ---: | ---: |
| BN254 | 104.90 → 29.59 (3.55×) | 157.35 → 48.81 (3.22×) | 292.60 → 77.70 (3.77×) | 83.95 |
| BLS12-381 | 86.08 → 45.81 (1.88×) | 341.28 → 177.24 (1.93×) | 649.70 → 370.67 (1.75×) | 145.69 |

| Operation (ms) | Z14 Native | Z15 Native | Z15 Wasm | Z15 WasmGC |
| --- | ---: | ---: | ---: | ---: |
| Shared setup | 1,608.10 | 1,369.12 | 5,769.44 | 5,908.02 |
| Blob · commit | 152.54 | 135.79 | 627.22 | 863.48 |
| Blob · prove | 155.51 | 139.38 | 621.89 | 856.14 |
| Blob · verify | 7.84 | 7.55 | 30.27 | 32.96 |
| PeerDAS · compute 128 cells + proofs | 3,908.06 | 3,798.60 | 15,138.82 | 18,098.42 |
| PeerDAS · authenticate 65 | 43.91 | 40.65 | 148.42 | 177.46 |
| PeerDAS · recover 128 + proofs | 821.94 | 824.97 | 3,169.26 | 3,899.63 |

两项共用 Fulu 参数。Blob 含 4,096 个域元素。PeerDAS 生成 128 格和证明后，先按同一承诺批验全部奇数索引及第 64 格，再恢复并逐项核对 128 格和证明。snarkjs 0.7.4 没有这两项 API。

| BN254 | Runtime B | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: |
| Merkle D8 · Groth16 | 1,314 | 263,104 | 196,283 |
| Merkle D8 · PLONK | 6,159 | 1,233,079 | 285,949 |
| EdDSA · Groth16 | 1,686 | 337,572 | 209,303 |
| EdDSA · PLONK | 6,161 | 1,233,479 | 291,653 |

本地 Shanghai EVM，solc 0.8.30，优化器 200 runs，@ethereumjs/vm 8.1.1。字节数为已部署运行时代码大小，Gas 只计执行，未含交易基础费与 calldata 费用。新仪式的密钥可能改变字节数和 Gas。BLS12-381 未部署合约。

**Z14 的 G2 历史对照**　BN254 的 G2 子群检查改用固定参数的 4 位非相邻形式。另一把 EdDSA Groth16 密钥上，Native 优化前后各跑 5 次，交替顺序。加载中位数从 3,696.91 降至 3,138.65 ms（降低 15.10%），出证从 2,638.82 变为 2,706.70 ms，验签从 28.04 变为 21.17 ms。十次证明哈希一致。

预先保存 Z14 的 Native Release 程序，用 `python3 demo/benchmark_circuits.py --baseline-cli PATH` 加入同机轮换。脚本可复用上一次验收生成的六把密钥。脚本核对文件摘要，原始样本保存在 `demo/out/benchmark-circuits.json`。

## 第 3 分钟 · 本地复现

从仓库根目录用 Bash 运行。需 MoonBit、Python 3.11+、Node.js 与 npm，首次对拍需联网。可先运行独立示例，查找 `PASS 65/128` 和四条负例通过记录。全套耗时取决于编译、下载和机器性能。

```bash
set -e
export MOON_WORK=off
python3 demo/verify_peerdas_demo.py
python3 demo/verify_peerdas_demo.py --target wasm

moon fmt --check
for target in wasm wasm-gc js native; do
  moon check --target "$target" --deny-warn
  moon test --target "$target" --deny-warn
done

python3 demo/verify_bls.py
python3 demo/verify_zk.py
python3 demo/benchmark_circuits.py
python3 demo/build_web.py
python3 -u demo/verify_arith_fuzz.py
```

对拍摘要见 `demo/out/bls-oracle-summary.md` 和 `demo/out/zk-oracle-summary.md`。算术对拍看终端末行的 `0 differences`。

**[范围与限制](conformance.md#known-scope-boundaries)**　两条曲线均支持 Groth16 和通用 PLONK/KZG，可无损重编码导入的 PLONK `.zkey`。零公开输入时，snarkjs 0.7.4 出证会在读取 L1 时越界，MoonBit 可用该密钥出证并由 snarkjs 验签。BN254 零公开输入的 Groth16 样例触发 snarkjs 空 MSM 错误，改用 ffjavascript 与本地 EVM 核验。实现未经独立安全审计，无恒定时间、防侧信道或秘密内存擦除保证。使用方需独立认证仪式参数和验证密钥。

[GitHub Actions CI](https://github.com/Sam-Hui-dot/moon-zk/actions/workflows/ci.yml) · [GitHub Pages Studio](https://sam-hui-dot.github.io/moon-zk/) · [Mooncakes 包与已发布版本](https://mooncakes.io/docs/Sam-Hui-dot/moon-zk) · [0.6.0 发版回执](release-verification.json) · [LICENSE](../LICENSE) · [NOTICE](../NOTICE) · [第三方声明](../THIRD_PARTY_NOTICES.md) · [Pages 许可证](LICENSE)及[声明](NOTICE)
