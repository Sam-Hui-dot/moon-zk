// The reference prover and verifier consume exactly the key used by MoonBit.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const [cache, protocol, key, witness, moon, out] = process.argv.slice(2);
const snarkjs = createRequire(path.join(cache, 'package.json'))('snarkjs');
const read = name => JSON.parse(fs.readFileSync(path.join(moon, name + '.json')));
const write = (name, value) => fs.writeFileSync(path.join(out, name + '.json'), JSON.stringify(value));

(async () => {
    const api = snarkjs[protocol];
    const vk = await snarkjs.zKey.exportVerificationKey(key);
    assert.deepEqual(read('verification_key'), vk);
    const signals = read('public');
    const proof = read('proof');
    const verify = (s, p) => api.verify(structuredClone(vk), s, p);
    const tamper = p => protocol === 'plonk' ? {...p, Wxi: p.A} : {...p, pi_a: p.pi_c};
    assert.equal(await verify(signals, proof), true);
    assert.equal(await verify(signals, tamper(proof)), false);
    for (let i = 0; i < signals.length; i++) {
        const changed = signals.with(i, (BigInt(signals[i]) ^ 1n).toString());
        assert.equal(await verify(changed, proof), false);
        write('changed-' + i, changed);
    }
    const reference = await api.prove(key, witness);
    assert.deepEqual(reference.publicSignals, signals);
    assert.equal(await verify(signals, reference.proof), true);
    write('proof', reference.proof);
    write('tampered', tamper(reference.proof));
    if (protocol === 'plonk') {
        // Distinct, freshly blinded proofs for the eight-proof benchmark.
        const batch = [[vk, signals, reference.proof]];
        const count = vk.curve === 'bn128' ? 4 : 8;
        while (batch.length < count) {
            const next = await api.prove(key, witness);
            assert.deepEqual(next.publicSignals, signals);
            assert.equal(await verify(signals, next.proof), true);
            batch.push([vk, signals, next.proof]);
        }
        write('batch', batch);
    }
    process.exit(0);
})().catch(error => { console.error(error); process.exit(1); });
