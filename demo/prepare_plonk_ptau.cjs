const assert = require('node:assert/strict');
const { randomBytes } = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const [cache, directory, power] = process.argv.slice(2);
const load = createRequire(path.join(cache, 'package.json'));
const snarkjs = load('snarkjs');
const ff = load('ffjavascript');
(async () => {
    const curve = await ff.getCurveFromName('bn128');
    const [initial, intermediate, final] = ['initial.ptau', 'alice.ptau', 'shared.ptau']
        .map(file => path.join(directory, file));
    await snarkjs.powersOfTau.newAccumulator(curve, Number(power), initial);
    await snarkjs.powersOfTau.contribute(initial, intermediate, 'Z4 demo Alice', randomBytes(64).toString('hex'));
    await snarkjs.powersOfTau.contribute(intermediate, final, 'Z4 demo Bob', randomBytes(64).toString('hex'));
    assert.equal(await snarkjs.powersOfTau.verify(final), true);
    fs.unlinkSync(initial);
    fs.unlinkSync(intermediate);
    await curve.terminate();
    console.log('  [PASS] BN254 Powers of Tau: power ' + power + ', two verified contributions');
    process.exit(0);
})().catch(error => { console.error(error); process.exit(1); });
