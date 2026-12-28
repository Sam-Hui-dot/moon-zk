# Third-Party Notices and Licenses (Sam-Hui-dot/moon-zk)

`Sam-Hui-dot/moon-zk` itself is licensed under the **Apache License, Version 2.0** (see [`LICENSE`](LICENSE)).

## 1. `moonbitlang/core` & Embedded Standard Library Components

- **Scope**: compiled browser studio JavaScript bundle (`docs/moon-zk.js`)
- **Upstream**: https://github.com/moonbitlang/core
- **License**: Apache-2.0 (see [`LICENSE`](LICENSE) and [`docs/LICENSE`](docs/LICENSE)) plus embedded BSD-3-Clause (Golang, V8), BSD-2-Clause (FreeBSD), MIT (musl / Arm Limited / Rich Felker), and Sun fdlibm components.
- **Verbatim Attribution**: See [`NOTICE`](NOTICE) (also mirrored alongside compiled artifacts).

## 2. Ethereum KZG Ceremony verification points

The Studio fixture [cells.json](demo/fixtures/studio/cells.json) and the generated
`docs/moon-zk.js` bundle include 65 public monomial verification points from the
Ethereum KZG Ceremony. [prepare_studio.py](demo/prepare_studio.py) extracts G1
powers 0 through 63 and G2 power 64 from
[ethereum/c-kzg-4844 at 7043f4d, src/trusted_setup.txt](https://github.com/ethereum/c-kzg-4844/blob/7043f4d4dd7cedf510294d1336a24522c423d09d/src/trusted_setup.txt)
([Apache-2.0](LICENSE)). The demo commitment and cell proofs are computed locally.

## 3. zk-kit.circom utility templates

The [upstream directory](demo/circom/upstream/zk-kit/) preserves the original
bytes of two files from [privacy-scaling-explorations/zk-kit.circom at
c322e17468dd601729a2c6544807c742939553ab](https://github.com/privacy-scaling-explorations/zk-kit.circom/tree/c322e17468dd601729a2c6544807c742939553ab).
The [repository MIT license](demo/circom/upstream/zk-kit/LICENSE) names
Ethereum Foundation (2025). The [utils MIT license](demo/circom/upstream/zk-kit/packages/utils/LICENSE)
names Ethereum Foundation (2024).

| Upstream file | SHA-256 |
| --- | --- |
| LICENSE | `cfcf88f57e7bdeeae0a02b1ed1c2e320b88ebfe527fd25b5237b7dc829c7620c` |
| packages/utils/LICENSE | `4c464ee9833d8723f3643cbff029f8febd1cf40e0e57e81ee0cfd298d1feee5f` |
| packages/utils/src/safe-comparators.circom | `236912cfeb6fcfa4b5675ee87dc18e7fbc8e58eed378b23b0b9758be7edf0a50` |
| packages/utils/src/unpack-element.circom | `5c6d570185177001102a8f6b0b650d5e04cbcfbdcad16c4044da40876a8d1ebc` |

The [upstream include inventory](demo/circom/zk-kit-audit.json) records the
original dependency on circomlib 2.0.5 (GPL-3.0). Only the two MIT source
files above enter the isolated compiler input directories, each alongside
a thin main and the project's independently written Apache-2.0
[bit interfaces](demo/circom/adapters/bitify.circom). No circomlib code is
distributed or used to compile these examples. See the [audit and test
scope](docs/conformance.md#upstream-include-audit).
