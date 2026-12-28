// SPDX-License-Identifier: Apache-2.0
pragma circom 2.2.3;
include "poseidon.circom";

// The verifier authenticates the root, selects the scope and records spent nullifiers.
template Member(depth) {
    signal input secret;
    signal input salt;
    signal input siblings[depth];
    signal input right[depth];
    signal input scope;
    signal output root;
    signal output nullifier;
    signal nodes[depth+1];
    signal swap[depth];
    nodes[0] <== Compress(1)(secret, salt);
    for (var i = 0; i < depth; i++) {
        right[i] * (right[i] - 1) === 0;
        swap[i] <== right[i] * (siblings[i] - nodes[i]);
        nodes[i+1] <== Compress(0)(nodes[i] + swap[i], siblings[i] - swap[i]);
    }
    root <== nodes[depth];
    nullifier <== Compress(2)(secret, scope);
}

component main {public [scope]} = Member(8);
