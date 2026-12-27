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
