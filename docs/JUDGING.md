# moon-zk 0.5.0 · 12 月验收评审导览

[0.5.0](../moon.mod) 已在 Mooncakes 正式发布 · [本次发布的改动](https://github.com/Sam-Hui-dot/moon-zk/compare/4b11162...04b060f) · [完整对拍记录](conformance.md)

## 30 秒本地验收

在仓库根目录执行 `python3 demo/quickstart_verify.py`。本机缓存初始化参数后用时 10.46 秒。需 Python 3.11+、MoonBit 和 Native 工具链，首次下载初始化参数需要联网。脚本并行构建独立消费者和检查根库。确认终端输出两条曲线的 `PASS`、65 格验真后恢复 128 格的结果，以及 63 格、重复索引、篡改和混入其他承诺四组拒绝结果。完整的密钥生成、双向出证和 EVM 测量另由 `demo/verify_zk.py` 执行。

[一键脚本](../demo/quickstart_verify.py) · [在线 Studio](https://sam-hui-dot.github.io/moon-zk/) · [Z14 跨端与 EVM 实测](#z14-应用实测) · [电路构造与边界](conformance.md#sprint-z14-application-circuits)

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

## Z14 应用实测

2026-12-16，Windows 11 x64、Core Ultra 9 275HX、MoonBit 0.1.20261126 Release、Node 24.14.1。每格为**加载 / 出证 / 验签**，单位毫秒。每项轮换运行 3 轮，每轮独立进程，分阶段取中位数。文件已读入内存，排除启动和仪式时间。部分样本与其他本地检查同时运行。

| Circuit | Native | Wasm | WasmGC | snarkjs 0.7.4 |
| --- | ---: | ---: | ---: | ---: |
| BN254 Merkle D8 · Groth16 | 785.11 / 872.58 / 15.94 | 975.18 / 1,933.77 / 25.98 | 1,065.53 / 2,116.25 / 27.57 | 7.62 / 168.98 / 12.14 |
| BN254 Merkle D8 · PLONK | 4,526.53 / 4,338.11 / 14.75 | 8,664.25 / 10,312.81 / 24.88 | 9,513.31 / 10,251.55 / 20.93 | 1.44 / 3,690.67 / 17.84 |
| BN254 EdDSA · Groth16 | 2,306.66 / 1,932.07 / 15.94 | 3,615.64 / 3,829.12 / 28.12 | 3,860.29 / 4,351.46 / 25.30 | 5.92 / 260.64 / 10.58 |
| BN254 EdDSA · PLONK | 9,379.97 / 9,036.86 / 12.88 | 16,239.80 / 18,955.73 / 22.69 | 18,617.72 / 18,200.49 / 19.00 | 1.41 / 7,054.53 / 14.88 |
| BLS12-381 Poseidon · Groth16 | 487.17 / 215.71 / 6.51 | 1,841.57 / 832.44 / 30.68 | 2,222.45 / 1,161.87 / 30.75 | 6.30 / 79.61 / 10.34 |
| BLS12-381 Poseidon · PLONK | 1,265.30 / 996.61 / 8.78 | 4,580.52 / 3,374.11 / 34.03 | 5,982.56 / 4,504.32 / 34.78 | 0.88 / 786.66 / 16.49 |

MoonBit 加载并校验整把密钥。snarkjs 预先初始化曲线，第一项只计导出 VK，其余密钥段和见证读取计入出证。两者的加载时间不能直接比较。Wasm 和 WasmGC 由 Node V8 执行。基准用固定盲因子核对三个 MoonBit 目标的证明哈希，互操作验收使用新鲜随机数。

| Operation (ms) | Native | Wasm | WasmGC | snarkjs 0.7.4 |
| --- | ---: | ---: | ---: | ---: |
| Shared setup | 1,480.10 | 5,422.57 | 7,157.11 | N/A |
| Blob · commit | 152.33 | 605.63 | 882.53 | N/A |
| Blob · prove | 157.49 | 614.33 | 882.81 | N/A |
| Blob · verify | 8.29 | 29.09 | 31.97 | N/A |
| PeerDAS · compute 128 cells + proofs | 3,883.56 | 14,675.42 | 19,157.12 | N/A |
| PeerDAS · authenticate 65 | 43.61 | 139.56 | 184.20 | N/A |
| PeerDAS · recover 128 + proofs | 799.39 | 2,979.00 | 3,976.88 | N/A |

两项共用 Fulu 参数。Blob 含 4,096 个域元素。PeerDAS 生成 128 格和证明后，先按同一承诺批验全部奇数索引及第 64 格，再恢复并逐项核对 128 格和证明。snarkjs 0.7.4 没有这两项 API。

| BN254 | Runtime B | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: |
| Merkle D8 · Groth16 | 1,313 | 262,904 | 196,283 |
| Merkle D8 · PLONK | 6,159 | 1,233,079 | 285,949 |
| EdDSA · Groth16 | 1,686 | 337,572 | 209,303 |
| EdDSA · PLONK | 6,162 | 1,233,679 | 291,653 |

本地 Shanghai EVM，solc 0.8.30，优化器 200 runs，@ethereumjs/vm 8.1.1。字节数为已部署运行时代码大小，Gas 只计执行，未含交易基础费与 calldata 费用。新仪式的密钥可能改变字节数和 Gas。BLS12-381 未部署合约。

**优化对照**　BN254 的 G2 子群检查改用固定参数的 4 位非相邻形式。另一把 EdDSA Groth16 密钥上，Native 优化前后各跑 5 次，交替顺序。加载中位数从 3,696.91 降至 3,138.65 ms（降低 15.10%），出证从 2,638.82 变为 2,706.70 ms，验签从 28.04 变为 21.17 ms。十次证明哈希一致。

运行 `python3 demo/benchmark_circuits.py` 可复用上一次验收生成的六把密钥。脚本核对文件摘要，原始样本保存在 `demo/out/benchmark-circuits.json`。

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

[GitHub Actions CI](https://github.com/Sam-Hui-dot/moon-zk/actions/workflows/ci.yml) · [GitHub Pages Studio](https://sam-hui-dot.github.io/moon-zk/) · [Mooncakes 包与已发布版本](https://mooncakes.io/docs/Sam-Hui-dot/moon-zk) · [0.5.0 发版回执](release-verification.json) · [LICENSE](../LICENSE) · [NOTICE](../NOTICE) · [第三方声明](../THIRD_PARTY_NOTICES.md) · [Pages 许可证](LICENSE)及[声明](NOTICE)
