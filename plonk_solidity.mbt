///|
/// Encode the 24 proof words and array of public signals for verifyProof.
pub fn export_plonk_solidity_calldata(
  proof : PlonkProof,
  public : Array[Fr],
) -> String {
  let words = []
  for point in proof.commitments() {
    let (x, y) = plonk_solidity_xy(point)
    words.push(jstr(x))
    words.push(jstr(y))
  }
  for scalar in proof.evaluations() {
    words.push(jstr(scalar.to_decimal()))
  }
  jarr([jarr(words), public_inputs_to_snarkjs_json(public)]).stringify()
}

///|
fn plonk_solidity_xy(point : G1Affine) -> (String, String) {
  if point.is_identity() {
    ("0", "0")
  } else {
    (point.x.to_decimal(), point.y.to_decimal())
  }
}

///|
fn plonk_solidity_g2(point : G2Affine) -> String {
  "\{point.x.c1.to_decimal()}, \{point.x.c0.to_decimal()}, \{point.y.c1.to_decimal()}, \{point.y.c0.to_decimal()}"
}

///|
/// Export an EVM verifier pinned to this circuit's PLONK key.
pub fn export_plonk_solidity_verifier(vk : PlonkVerificationKey) -> String {
  let n = 1 << vk.power
  let w = try! Fr::root_of_unity(vk.power)
  let inv_n = Fr::from_int(n).inv().unwrap()
  let fixed = []
  for point in vk.fixed_commitments {
    let (x, y) = plonk_solidity_xy(point)
    fixed.push(x)
    fixed.push(y)
  }
  let constants =
    $|// SPDX-License-Identifier: Apache-2.0
    $|pragma solidity >=0.8.20 <0.9.0;
    $|
    $|contract PlonkVerifier {
    $|    uint256 constant P = \{fp_modulus.to_decimal()};
    $|    uint256 constant R = \{fr_modulus.to_decimal()};
    $|    uint256 constant N = \{n};
    $|    uint256 constant N_PUBLIC = \{vk.num_public};
    $|    uint256 constant OMEGA = \{w.to_decimal()};
    $|    uint256 constant INV_N = \{inv_n.to_decimal()};
    $|    uint256 constant K1 = \{vk.k1.to_decimal()};
    $|    uint256 constant K2 = \{vk.k2.to_decimal()};
    $|
    $|    function fixedKey() private pure returns (uint256[16] memory) {
    $|        return [uint256(\{fixed[0]}), \{fixed[1:].to_owned().join(", ")}];
    $|    }
    $|
  let pair =
    $|    function checkPair(Point memory lhs, Point memory rhs) private view returns (bool ok) {
    $|        uint256[12] memory input = [
    $|            lhs.x, lhs.y, \{plonk_solidity_g2(G2Affine::generator())},
    $|            rhs.x, rhs.y == 0 ? 0 : P - rhs.y, \{plonk_solidity_g2(vk.tau_g2)}
    $|        ];
    $|        uint256[1] memory output;
    $|        assembly ("memory-safe") {
    $|            ok := staticcall(gas(), 8, input, 384, output, 32)
    $|        }
    $|        return ok && output[0] == 1;
    $|    }
    $|}
  constants + "\n" + plonk_solidity_body + "\n" + pair + "\n"
}

///|
let plonk_solidity_body : String =
  #|    struct Point { uint256 x; uint256 y; }
  #|    struct Challenges {
  #|        uint256 beta;
  #|        uint256 gamma;
  #|        uint256 alpha;
  #|        uint256 xi;
  #|        uint256 v;
  #|        uint256 u;
  #|        uint256 xin;
  #|        uint256 zh;
  #|    }
  #|
  #|    function verifyProof(uint256[24] calldata p, uint256[] calldata signals) external view returns (bool) {
  #|        if (signals.length != N_PUBLIC) return false;
  #|        for (uint256 i; i < signals.length; ++i) if (signals[i] >= R) return false;
  #|        for (uint256 i; i < 18; i += 2) if (!onCurve(p[i], p[i + 1])) return false;
  #|        for (uint256 i = 18; i < 24; ++i) if (p[i] >= R) return false;
  #|
  #|        uint256[16] memory key = fixedKey();
  #|        Challenges memory f = challenges(p, signals, key);
  #|        if (f.zh == 0 || f.xi == 0) return false;
  #|        (uint256[10] memory weights, uint256 r0) = linearization(p, signals, f);
  #|        weights[5] = addmod(weights[5], f.u, R);
  #|        Point memory lhs = linearCommitment(p, key, weights, f.v);
  #|        lhs = add(lhs, add(mul(point(p, 14), f.xi), mul(point(p, 16), mulmod(mulmod(f.xi, OMEGA, R), f.u, R))));
  #|        lhs = add(lhs, mul(Point(1, 2), neg(evaluation(p, f, r0))));
  #|        Point memory rhs = add(point(p, 14), mul(point(p, 16), f.u));
  #|        return checkPair(lhs, rhs);
  #|    }
  #|
  #|    function point(uint256[24] calldata p, uint256 i) private pure returns (Point memory) {
  #|        return Point(p[i], p[i + 1]);
  #|    }
  #|
  #|    function onCurve(uint256 x, uint256 y) private pure returns (bool) {
  #|        return (x == 0 && y == 0) ||
  #|            (x < P && y < P && mulmod(y, y, P) == addmod(mulmod(mulmod(x, x, P), x, P), 3, P));
  #|    }
  #|
  #|    function neg(uint256 a) private pure returns (uint256) {
  #|        return a == 0 ? 0 : R - a;
  #|    }
  #|
  #|    function challenges(uint256[24] calldata p, uint256[] calldata signals, uint256[16] memory key)
  #|        private pure returns (Challenges memory f)
  #|    {
  #|        uint256[6] memory wires = [p[0], p[1], p[2], p[3], p[4], p[5]];
  #|        f.beta = uint256(keccak256(abi.encodePacked(key, signals, wires))) % R;
  #|        f.gamma = uint256(keccak256(abi.encodePacked(f.beta))) % R;
  #|        f.alpha = uint256(keccak256(abi.encodePacked(f.beta, f.gamma, p[6], p[7]))) % R;
  #|        uint256[6] memory ts = [p[8], p[9], p[10], p[11], p[12], p[13]];
  #|        f.xi = uint256(keccak256(abi.encodePacked(f.alpha, ts))) % R;
  #|        uint256[6] memory evals = [p[18], p[19], p[20], p[21], p[22], p[23]];
  #|        f.v = uint256(keccak256(abi.encodePacked(f.xi, evals))) % R;
  #|        f.u = uint256(keccak256(abi.encodePacked(p[14], p[15], p[16], p[17]))) % R;
  #|        f.xin = f.xi;
  #|        for (uint256 pow = N; pow > 1; pow >>= 1) f.xin = mulmod(f.xin, f.xin, R);
  #|        f.zh = addmod(f.xin, R - 1, R);
  #|    }
  #|
  #|    function inverse(uint256 a) private view returns (uint256) {
  #|        uint256[6] memory input = [uint256(32), 32, 32, a, R - 2, R];
  #|        uint256[1] memory output;
  #|        bool ok;
  #|        assembly ("memory-safe") { ok := staticcall(gas(), 5, input, 192, output, 32) }
  #|        require(ok);
  #|        return output[0];
  #|    }
  #|
  #|    function publicTerms(uint256[] calldata signals, Challenges memory f)
  #|        private view returns (uint256 pi, uint256 boundary)
  #|    {
  #|        uint256 zhOverN = mulmod(f.zh, INV_N, R);
  #|        uint256 l1 = mulmod(zhOverN, inverse(addmod(f.xi, R - 1, R)), R);
  #|        boundary = mulmod(l1, mulmod(f.alpha, f.alpha, R), R);
  #|        if (signals.length == 0) return (0, boundary);
  #|        pi = neg(mulmod(signals[0], l1, R));
  #|        uint256 root = OMEGA;
  #|        for (uint256 i = 1; i < signals.length; ++i) {
  #|            uint256 li = mulmod(mulmod(root, zhOverN, R), inverse(addmod(f.xi, neg(root), R)), R);
  #|            pi = addmod(pi, neg(mulmod(li, signals[i], R)), R);
  #|            root = mulmod(root, OMEGA, R);
  #|        }
  #|    }
  #|
  #|    function linearization(uint256[24] calldata p, uint256[] calldata signals, Challenges memory f)
  #|        private view returns (uint256[10] memory w, uint256 r0)
  #|    {
  #|        (uint256 pi, uint256 boundary) = publicTerms(signals, f);
  #|        w[0] = mulmod(p[18], p[19], R);
  #|        w[1] = p[18];
  #|        w[2] = p[19];
  #|        w[3] = p[20];
  #|        w[4] = 1;
  #|        w[5] = addmod(identityWeight(p, f), boundary, R);
  #|        uint256 shifted = shiftedWeight(p, f);
  #|        w[6] = neg(mulmod(shifted, f.beta, R));
  #|        w[7] = neg(f.zh);
  #|        w[8] = mulmod(w[7], f.xin, R);
  #|        w[9] = mulmod(w[8], f.xin, R);
  #|        r0 = addmod(pi, neg(addmod(mulmod(shifted, addmod(p[20], f.gamma, R), R), boundary, R)), R);
  #|    }
  #|
  #|    function identityWeight(uint256[24] calldata p, Challenges memory f) private pure returns (uint256) {
  #|        uint256 betaXi = mulmod(f.beta, f.xi, R);
  #|        uint256 a = addmod(addmod(p[18], f.gamma, R), betaXi, R);
  #|        uint256 b = addmod(addmod(p[19], f.gamma, R), mulmod(betaXi, K1, R), R);
  #|        uint256 c = addmod(addmod(p[20], f.gamma, R), mulmod(betaXi, K2, R), R);
  #|        return mulmod(mulmod(mulmod(a, b, R), c, R), f.alpha, R);
  #|    }
  #|
  #|    function shiftedWeight(uint256[24] calldata p, Challenges memory f) private pure returns (uint256) {
  #|        uint256 a = addmod(addmod(p[18], f.gamma, R), mulmod(f.beta, p[21], R), R);
  #|        uint256 b = addmod(addmod(p[19], f.gamma, R), mulmod(f.beta, p[22], R), R);
  #|        return mulmod(mulmod(a, b, R), mulmod(f.alpha, p[23], R), R);
  #|    }
  #|
  #|    function linearCommitment(uint256[24] calldata p, uint256[16] memory key, uint256[10] memory w, uint256 v)
  #|        private view returns (Point memory sum)
  #|    {
  #|        for (uint256 i; i < 5; ++i) sum = add(sum, mul(Point(key[2 * i], key[2 * i + 1]), w[i]));
  #|        sum = add(sum, mul(point(p, 6), w[5]));
  #|        sum = add(sum, mul(Point(key[14], key[15]), w[6]));
  #|        for (uint256 i; i < 3; ++i) sum = add(sum, mul(point(p, 8 + 2 * i), w[7 + i]));
  #|        // The five same-point opening terms are added in evaluation order.
  #|        uint256 weight = v;
  #|        for (uint256 i; i < 3; ++i) {
  #|            sum = add(sum, mul(point(p, 2 * i), weight));
  #|            weight = mulmod(weight, v, R);
  #|        }
  #|        sum = add(sum, mul(Point(key[10], key[11]), weight));
  #|        sum = add(sum, mul(Point(key[12], key[13]), mulmod(weight, v, R)));
  #|    }
  #|
  #|    function evaluation(uint256[24] calldata p, Challenges memory f, uint256 r0)
  #|        private pure returns (uint256 value)
  #|    {
  #|        value = addmod(neg(r0), mulmod(f.u, p[23], R), R);
  #|        uint256 weight = f.v;
  #|        for (uint256 i; i < 5; ++i) {
  #|            value = addmod(value, mulmod(weight, p[18 + i], R), R);
  #|            weight = mulmod(weight, f.v, R);
  #|        }
  #|    }
  #|
  #|    function add(Point memory a, Point memory b) private view returns (Point memory dst) {
  #|        uint256[4] memory input = [a.x, a.y, b.x, b.y];
  #|        bool ok;
  #|        assembly ("memory-safe") { ok := staticcall(gas(), 6, input, 128, dst, 64) }
  #|        require(ok);
  #|    }
  #|
  #|    function mul(Point memory a, uint256 scalar) private view returns (Point memory dst) {
  #|        uint256[3] memory input = [a.x, a.y, scalar];
  #|        bool ok;
  #|        assembly ("memory-safe") { ok := staticcall(gas(), 7, input, 96, dst, 64) }
  #|        require(ok);
  #|    }
