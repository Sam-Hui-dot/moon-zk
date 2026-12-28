# moon-zk 0.9.0 · 2027 年 1 月评审导览

[0.9.0](../moon.mod) 已在 Mooncakes 正式发布 · [本次发布的源码改动](https://github.com/Sam-Hui-dot/moon-zk/compare/a1d27c1...40a8449) · [完整对拍记录](conformance.md)

## 30 秒本地验收

在仓库根目录执行 `python3 demo/quickstart_verify.py`。本机缓存初始化参数后用时 14.88 秒。需 Python 3.11+、MoonBit 和 Native 工具链，首次下载初始化参数需要联网。脚本并行构建独立消费者和检查根库。确认终端输出两条曲线的 `PASS`、65 格验真后恢复 128 格的结果，以及 63 格、重复索引、篡改和混入其他承诺四组拒绝结果。完整的密钥生成、双向出证和 EVM 测量另由 `demo/verify_zk.py` 执行。

[一键脚本](../demo/quickstart_verify.py) · [在线 Studio](https://sam-hui-dot.github.io/moon-zk/) · [Z16 跨端与 EVM 实测](#z16-应用实测) · [电路构造与边界](conformance.md#sprint-z16-plonk-and-application-circuits)

## Z20 · 一把密钥连续出证（开发分支）

在当前工作目录准备 `paths.json`，内容为 `["a.wtns","b.wtns"]`。运行 `moon-zk prove-zkey circuit.zkey --batch paths.json --out-dir proofs`。BN254 PLONK、BLS12-381 Groth16 和 BLS12-381 PLONK 分别用 `plonk-prove-zkey`、`bls-groth16-prove-zkey` 和 `bls-plonk-prove-zkey`。原有单份 `--witness` 命令保持不变。

批量模式只完整加载一次密钥。每条见证独立取随机数、出证并验真。整批通过后才写共享的 `verification_key.json` 和从 1 开始编号的 `proof.json`、`public.json`。标准输出的 JSON 给出加载、逐条出证、验真与均摊耗时。Studio 在当前 Worker 内按曲线、协议和密钥字节 SHA-256 复用一个句柄。换见证时可看到缓存命中和首次完整校验用时。密钥和见证留在本地。

`python demo/test_batch.py` 覆盖独立验真、交换公开输入、损坏密钥与见证、约束不满足和重新盲化。`python demo/verify_circom.py` 校验 zk-kit 固定提交的原文件和 MIT 许可证。上游默认接入 GPL 的 circomlib。本仓库保持两个 MIT 模板字节不变，在隔离目录用独立编写的 Apache-2.0 位分解接口满足同名 include。64 位比较覆盖两条曲线，五段解包限 BN254。[依赖树、负例和计时口径](conformance.md#sprint-z20-batch-proving)与[机器回执](verification-receipt.json)分别列出审查结果和实测数据。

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

用 `python demo/generate_verification_receipt.py --check` 离线核对[回执](verification-receipt.json)。[完整计时、消融与复现步骤](conformance.md#sprint-z19-circom-and-key-loading)区分了本次开发结果与已发布的 0.9.0。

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

运行 `python3 demo/generate_verification_receipt.py --check` 离线核对[机器回执](verification-receipt.json)。[复现步骤、原始计时口径及消融](conformance.md#sprint-z18-checked-proving-and-studio)包含全量重跑和带本机证据的校验方法。变时算术，未经第三方安全审计，无恒定时间或侧信道防护保证。使用方须独立认证仪式参数、验证密钥及预期承诺。

## 验证闭环实录：外部 Oracle 与负例回归拦截的代表性缺陷

- **Z14（`8127451`）**：退化 BN254 密钥与非规范输入负例审计。测试明确拒绝非规范域元素、非子群点以及退化 VK / `.zkey`，并将这些拒绝路径固化到 Wasm、Wasm GC、JS 和 native 的跨目标回归中。
- **Z13 / Z16（`e5cd531` / `43f1126`）**：`snarkjs@0.7.4` 双曲线双向对拍覆盖 PLONK `.zkey` 导入、重编码、VK 和证明互验。`plonk_zkey_wbtest.mbt` 固化批量固定承诺篡改拒绝回归，`plonk_divide_vanishing` 对商多项式高 6 项做一致性校验。
- **Z5–Z7（2,048/2,048 BLS Oracle）**：Geth 928 条 EIP-2537、c-kzg 253 条 Deneb 和 72 条 Fulu 向量全量守门，另含 PeerDAS 63 格不足拒绝与篡改证明拒绝。
## Studio 历史浏览器实测

以下为此前的 Edge 记录。Z16 只执行了 Web 构建和 Node 冒烟检查。

Microsoft Edge 159.0.4402.55 无头运行，测试对象为 `demo/build_web.py` 生成并通过 `127.0.0.1` 提供的本地 Studio。浏览器执行了八个 BN254 Groth16 预设和两个共享 SRS 的 BN254 PLONK 电路，核对了 40 份下载文件，并拒绝了修改后的证明和公开输入。BLS12-381 页签通过 Groth16 和共享 SRS 的双电路 PLONK 验证，保留 65 格后恢复的全部 128 格逐字节一致，直接提交 63 格则显示至少需要 64 格。

| `console_errors` | `page_errors` | `request_failed` | `non_200` |
| ---: | ---: | ---: | ---: |
| 0 | 0 | 0 | 0 |

本地构建后运行 `node demo/studio_browser.js` 复测。安装 Pillow 10.1+ 后运行 `python3 demo/make_demo_gif.py`，脚本会操作同一个本地 Studio 并重新录制动图。[回归脚本](../demo/studio_browser.js) · [演示动图](demo.gif)

## 第 1 分钟 · 看两条曲线各自验证了什么

moon-zk 用纯 MoonBit 实现两条曲线的 Optimal Ate 配对。[核心库](../moon.pkg)仅依赖 `moonbitlang/core`，[CLI 工具](../cmd/main/moon.pkg)使用官方 `moonbitlang/async`。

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

本地 Studio 的蓝格表示收到的单元格，绿格表示恢复出的单元格。默认 65 格，支持 64 至 128 格，直接选 63 格会报错。Worker 使用预计算的 128 份证明，对采样格按同一个固定 KZG 承诺做批验证，通过后再恢复并核对全部字节。下方独立消费程序还会重新生成和比较全部 FK20 证明。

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

## Z16 应用实测

两条曲线的 Merkle D8 使用相同的叶子、兄弟节点和方向约定，只公开根。BLS12-381 新电路有 3,497 条 R1CS 约束、3,507 根线和 5,090 个 PLONK 门。每层用一条布尔约束和一次乘法决定左右顺序。逐层翻转方向或填入 2 的 16 份错误见证均被拒绝。

Z16 复用 4n 扩域表和 SRS 点，出证不再重复做 8 次固定多项式 FFT。加载时一次大 MSM 校验 8 项固定承诺。单项错误必拒，多项错误的概率界和缓存开销见[安全说明](conformance.md#fixed-commitment-validation-and-security)。[固定盲因子回归](conformance.md#fixed-blinding-regression)覆盖六组原应用、八组新应用及六组小型 PLONK 密钥。

2026-12-17，Windows 11 x64、Core Ultra 9 275HX、MoonBit 0.1.20261126 Release、Node 24.14.1。Z15（`afd4954`）与 Z16 使用相同密钥和见证。每格为**加载 / 出证 / 验签**，单位毫秒。各目标轮换顺序，独立进程跑 3 轮，分阶段取中位数。文件已读入内存，不计启动和仪式时间。Wasm 与 WasmGC 由 Node V8 执行。

MoonBit 加载并校验整把密钥，见证解码在出证计时前完成。snarkjs 预先初始化曲线，第一项只计导出 VK，其余密钥段和见证读取计入出证。加载耗时不可直接比较。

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

**Native 的四组 PLONK 出证和验签均快于 snarkjs**，出证加速 1.35–2.01 倍，验签加速 1.91–2.94 倍。对比 Z15，PLONK 加载加速 2.69–5.34 倍，出证加速 1.71–2.10 倍。若只出一份证明，BLS Merkle D8 的加载与出证中位数之和为 4,123.75 ms，高于 snarkjs 的 3,103.08 ms。重复出证可以复用已校验的密钥。

四组 Native Groth16 验签快于 snarkjs，出证仍较慢。与 Z15 相比，BLS Merkle D8 的 PLONK 验签慢 7.4%，BLS 串联 Poseidon 的 Groth16 验签慢 9.7%，BLS Merkle D8 的 Groth16 加载慢 0.6%。Wasm 与 WasmGC 在八组出证中均慢于 snarkjs，验签仅在 BN254 EdDSA PLONK 上双双领先。每项只有三轮样本，微小差距可能随负载变化。

**八份 PLONK 证明逐验 → 批验（ms）**。BN254 混合 4 份 Merkle D8 和 4 份 EdDSA，BLS12-381 混合 4 份串联 Poseidon 和 4 份 Merkle D8。每组均为独立加盲的 snarkjs 证明。预热后交替计时，排除 JSON 解析，倍数为逐验和批验中位数之比。snarkjs 仅支持逐验。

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

Blob 含 4,096 个域元素，使用同一份 Fulu 参数。PeerDAS 首次生成包含 FK20 预计算。对同一承诺批验全部奇数索引及第 64 格后，恢复并逐项核对 128 格和证明。snarkjs 0.7.4 没有这两项 API。Native 恢复耗时降低 11.4%，65 格验真耗时增加 3.5%，128 格生成耗时基本持平。

| BN254 | Runtime B | CREATE gas | Verify gas |
| --- | ---: | ---: | ---: |
| Merkle D8 · Groth16 | 1,314 | 263,104 | 196,283 |
| Merkle D8 · PLONK | 6,160 | 1,233,279 | 285,949 |
| EdDSA · Groth16 | 1,686 | 337,572 | 209,303 |
| EdDSA · PLONK | 6,162 | 1,233,679 | 291,653 |

本地 Shanghai EVM，solc 0.8.30，优化器 200 runs，@ethereumjs/vm 8.1.1。字节数为已部署运行时代码大小，Gas 只计执行，未含交易基础费与 calldata 费用。新仪式的密钥可能改变字节数和 Gas。Z16 阶段未部署 BLS12-381 合约；Z17（已纳入 0.8.1 发布）已补齐 Pectra EIP-2537 BLS12-381 链上验证闭环，见下方实测。

## Z17：Pectra EIP-2537 BLS12-381 链上验证合约与 JS bundle 实测

Sprint Z17（已纳入 `0.8.1` 发布）新增 `bls_groth16_export_solidity_verifier` / `bls_groth16_export_solidity_calldata` 与 `bls_plonk_export_solidity_verifier` / `bls_plonk_export_solidity_calldata`，并在 CLI 子命令（`bls-groth16-prove`、`bls-groth16-prove-zkey`、`bls-plonk-preprocess`、`bls-plonk-prove`、`bls-plonk-prove-zkey`）暴露 `--solidity` 导出选项。合约严格按以太坊最终 Pectra EIP-2537 预编译地址编码（`0x0b` G1ADD、`0x0c` G1MSM、`0x0f` PAIRING_CHECK），通过 `solc 0.8.30`（`cancun`，optimizer 200 runs，无 `--via-ir`）零警告编译。

鉴于本地缓存的 `@ethereumjs/vm@8.1.1`（`@ethereumjs/evm@3.1.1`）内置的仍是 Pectra 定稿前的 9 预编译草案（`0x0b..0x13` 含 G1MUL/G2MUL、旧 Gas 表且缺子群校验），`demo/verify_bls_evm.cjs` 通过 `customPrecompiles` 挂载基于 `@noble/curves/bls12-381` 实现的最终 7 项 Pectra EIP-2537 预编译（含完整规范检查与 Pectra Gas 计费），在本地 EVM 部署的 11 份 BLS12-381 合约均通过有效证明验签，共拒绝 **240/240** 项敌对负例（公开输入 +1 / `>= r`、证明点与求值篡改、`>= p`、非零 16 字节高位填充、非曲线点、G1/G2 非子群点、截断 calldata 及预编译缺失的 pre-Pectra 链环境）。其中 5 份合约还通过了 `--repeat` 重新加盲证明复验。

Verify gas 取首次有效验签的执行开销。每次调用前按 EIP-2929 预热所有活跃预编译地址，包括 Pectra 的 `0x0b..0x11`。表中 Gas 不含交易基础费和 calldata 费用。

| BLS12-381 电路 | 协议 | 公开输入 | Runtime B | CREATE gas | Verify gas | 负例拒绝 |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `private_product` | Groth16 | 0 | 1,808 | 361,997 | 170,269 | 17 / 17 |
| `cubic` | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `mul-public-1` | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `mul-chain-120` | Groth16 | 3 | 2,351 | 470,703 | 201,684 | 20 / 20 |
| `bls_poseidon`（868 R1CS） | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `bls_poseidon_merkle_d8`（3,497 R1CS） | Groth16 | 1 | 1,983 | 397,028 | 182,924 | 18 / 18 |
| `private_product` | PLONK | 0 | 7,470 | 1,495,559 | 316,863 | 25 / 25 |
| `cubic` | PLONK | 1 | 7,748 | 1,551,222 | 317,483 | 26 / 26 |
| `mul-chain-16` | PLONK | 3 | 7,657 | 1,533,001 | 323,903 | 28 / 28 |
| `bls_poseidon`（domain 2,048） | PLONK | 1 | 7,751 | 1,551,822 | 318,363 | 26 / 26 |
| `bls_poseidon_merkle_d8`（domain 8,192） | PLONK | 1 | 7,751 | 1,551,822 | 318,583 | 26 / 26 |

**Node.js 24 V8 JS bundle（`docs/moon-zk.js`）大电路实测**（单次实测，明确区别于 Z4 的无头 Edge 浏览器记录）：在 Node.js `v24.14.1` 中直接调用最新构建的 `docs/moon-zk.js`，`MoonZk.proveCircuit('eddsa_poseidon')`（7,602 约束，含本地 setup + 出证 + 验签 + SVG + Solidity 导出）耗时 **160,681.63 ms**；经 `MoonZk.proveZkey` 加载/出证/验签（ms）分别为 `poseidon_merkle_d8` Groth16 **14,913.90 / 19,712.33 / 228.47**、`eddsa_poseidon` Groth16 **49,023.57 / 44,348.33 / 256.55**、`bls_poseidon` Groth16 **38,172.62 / 17,240.50 / 488.28**、`bls_poseidon` PLONK **37,925.75 / 60,037.62 / 773.09**、`bls_poseidon_merkle_d8` Groth16 **173,158.03 / 49,674.02 / 552.85**、`bls_poseidon_merkle_d8` PLONK **150,206.27 / 192,018.39 / 833.49**。详见 [Z17 对拍记录](conformance.md#sprint-z17-pectra-eip-2537-bls12-381-solidity-verifiers)。

**Z14 的 G2 历史对照**　BN254 的 G2 子群检查改用固定参数的 4 位非相邻形式。另一把 EdDSA Groth16 密钥上，Native 优化前后各跑 5 次，交替顺序。加载中位数从 3,696.91 降至 3,138.65 ms（降低 15.10%），出证从 2,638.82 变为 2,706.70 ms，验签从 28.04 变为 21.17 ms。十次证明哈希一致。

保存 Z15 的 Native Release 程序后，给 `demo/verify_zk.py` 和 `demo/benchmark_circuits.py` 都加上 `--baseline-cli PATH` 即可复现同机对比。原始样本保存在 `demo/out/benchmark-circuits.json`。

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

[GitHub Actions CI](https://github.com/Sam-Hui-dot/moon-zk/actions/workflows/ci.yml) · [GitHub Pages Studio](https://sam-hui-dot.github.io/moon-zk/) · [Mooncakes 包与已发布版本](https://mooncakes.io/docs/Sam-Hui-dot/moon-zk) · [0.9.0 发版回执](release-verification.json) · [LICENSE](../LICENSE) · [NOTICE](../NOTICE) · [第三方声明](../THIRD_PARTY_NOTICES.md) · [Pages 许可证](LICENSE)及[声明](NOTICE)
