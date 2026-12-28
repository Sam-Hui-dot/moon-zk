// SPDX-License-Identifier: Apache-2.0
// Local implementations of the three interfaces required by the MIT templates.
pragma circom 2.2.3;

// Horner evaluation of little-endian digits. The caller supplies constrained bits.
template Bits2Num(width) {
    signal input in[width];
    signal output out;
    var acc = 0;
    for (var k = width; k > 0; k--) {
        acc = 2 * acc + in[k-1];
    }
    out <== acc;
}

// Generalize the boolean constraints in the moon-zk balance example.
// At 254 bits on BN254 a second bound is needed to exclude field aliases.
template SplitDigits(width) {
    signal input in;
    signal output out[width];
    for (var j = 0; j < width; j++) {
        out[j] <-- (in >> j) & 1;
        out[j] * out[j] === out[j];
    }
    component join = Bits2Num(width);
    join.in <== out;
    in === join.out;
}

template Num2Bits(width) {
    assert(width > 0 && width <= 253);
    signal input in;
    signal output out[width];
    out <== SplitDigits(width)(in);
}

// The upstream UnpackElement interface expects precisely 254 binary digits.
// While the more significant bits equal p-1, a zero in p-1 forbids a one.
// A smaller prefix lifts the restriction on all subsequent digits.
template CanonicalBN254() {
    var maxValue = 21888242871839275222246405745257275088548364400416034343698204186575808495616;
    assert(maxValue == -1);
    signal input digits[254];
    signal equal[255];
    equal[254] <== 1;
    for (var k = 253; k >= 0; k--) {
        if ((maxValue >> k) & 1) {
            equal[k] <== equal[k+1] * digits[k];
        } else {
            equal[k+1] * digits[k] === 0;
            equal[k] <== equal[k+1];
        }
    }
}

template Num2Bits_strict() {
    signal input in;
    signal output out[254];
    out <== SplitDigits(254)(in);
    component bound = CanonicalBN254();
    bound.digits <== out;
}
