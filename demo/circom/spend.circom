// SPDX-License-Identifier: Apache-2.0
pragma circom 2.2.3;
include "poseidon.circom";

// Prove knowledge of a note opening and bind its spend tag to a public scope.
// The application checks the registered commitment and uniqueness of the tag.
template Spend() {
    signal input secret;
    signal input salt;
    signal input scope;
    signal output commitment;
    signal output nullifier;
    commitment <== Compress(1)(secret, salt);
    nullifier <== Compress(2)(secret, scope);
}

component main {public [scope]} = Spend();
