// SPDX-License-Identifier: Apache-2.0
pragma circom 2.2.3;
include "parameters.circom";

// Width 3, alpha 5, 8 full and 57 partial rounds. Domain is the capacity lane.
// verify_circom.py derives the field-specific constants before compilation.
template Compress(domain) {
    signal input left;
    signal input right;
    signal output digest;
    var rc[195] = roundConstants();
    signal state[66][3];
    state[0][0] <== domain;
    state[0][1] <== left;
    state[0][2] <== right;
    for (var r = 0; r < 65; r++) {
        var s[3];
        for (var j = 0; j < 3; j++) {
            var x = state[r][j] + rc[3*r+j];
            if (j == 0 || r < 4 || r >= 61) {
                s[j] = Fifth()(x);
            } else {
                s[j] = x;
            }
        }
        for (var i = 0; i < 3; i++) {
            state[r+1][i] <== s[0]/(i+3) + s[1]/(i+4) + s[2]/(i+5);
        }
    }
    digest <== state[65][0];
}

template Fifth() {
    signal input x;
    signal output y;
    signal square <== x * x;
    signal fourth <== square * square;
    y <== fourth * x;
}
