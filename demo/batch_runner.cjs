// Same files as moon-zk. Export one VK per process and call the public prove API N times.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const load = require('node:module').createRequire(path.join(__dirname, '.snarkjs-cache/package.json'));
const [curve, protocol, file, manifest, out] = process.argv.slice(2);
const snark = load('snarkjs');
const api = snark[protocol];
const read = p => JSON.parse(fs.readFileSync(p));
const binary = p => new Uint8Array(fs.readFileSync(p));

(async () => {
    const field = await load('ffjavascript').getCurveFromName(curve);
    const key = binary(file);
    if (manifest === '--check') {
        const vk = await snark.zKey.exportVerificationKey(key);
        assert.deepEqual(read(path.join(out, 'verification_key.json')), vk);
        const signals = i => read(path.join(out, String(i), 'public.json'));
        for (let i = 1; i <= 5; i++) {
            const proof = read(path.join(out, String(i), 'proof.json'));
            assert.equal(await api.verify(vk, signals(i), proof), true);
            assert.equal(await api.verify(vk, signals(i % 5 + 1), proof), false);
        }
        await field.terminate();
        return;
    }
    const inputs = read(manifest).map(binary);
    const start = performance.now();
    const vk = await snark.zKey.exportVerificationKey(key);
    const key_load_ms = performance.now() - start;
    const results = [];
    const signals = [];
    for (const input of inputs) {
        const t = performance.now();
        const {proof, publicSignals} = await api.prove(key, input);
        const u = performance.now();
        const verified = await api.verify(vk, publicSignals, proof);
        const v = performance.now();
        assert.equal(verified, true);
        results.push({index: results.length+1, prove_ms: u-t, verify_ms: v-u, verified});
        signals.push(publicSignals);
    }
    fs.writeFileSync(out, JSON.stringify(signals));
    console.log(JSON.stringify({key_load_ms, results}));
    await field.terminate();
})().catch(e => { console.error(e); process.exit(1); });
