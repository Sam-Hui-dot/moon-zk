// SPDX-License-Identifier: Apache-2.0
pragma circom 2.2.3;
include "safe-comparators.circom";

template Compare() {
    signal input value;
    signal input limit;
    signal output below;
    below <== SafeLessThan(64)([value, limit]);
}

component main {public [limit]} = Compare();
