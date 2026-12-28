// SPDX-License-Identifier: Apache-2.0
pragma circom 2.2.3;
include "poseidon.circom";

template Unsigned64() {
    signal input value;
    signal bits[64];
    var sum = 0;
    for (var i = 0; i < 64; i++) {
        bits[i] <-- (value >> i) & 1;
        bits[i] * (bits[i] - 1) === 0;
        sum += bits[i] * (1 << i);
    }
    sum === value;
}

// Prove a lower bound on a committed amount. Bounding all three quantities
// prevents a negative difference from wrapping around the scalar field.
template Balance() {
    signal input amount;
    signal input salt;
    signal input minimum;
    signal output commitment;
    component a = Unsigned64();
    component b = Unsigned64();
    component c = Unsigned64();
    a.value <== amount;
    b.value <== minimum;
    c.value <== amount - minimum;
    commitment <== Compress(3)(amount, salt);
}

component main {public [minimum]} = Balance();
