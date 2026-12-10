const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

const [cache, action, ...args] = process.argv.slice(2);
const snarkjs = createRequire(path.join(cache, 'package.json'))('snarkjs');
const read = (dir, name) => JSON.parse(fs.readFileSync(path.join(dir, name + '.json'), 'utf8'));
const write = (dir, name, value) => fs.writeFileSync(path.join(dir, name + '.json'), JSON.stringify(value));
const r = 21888242871839275222246405745257275088548364400416034343698204186575808495617n;
const q = 21888242871839275222246405745257275088696311157297823662689037894645226208583n;
const increment = value => ((BigInt(value) + 1n) % r).toString();

async function main() {
    if (action === 'verify') {
        for (const dir of args) {
            const vk = read(dir, 'verification_key');
            const proof = read(dir, 'proof');
            const signals = read(dir, 'public');
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals, proof), true, dir);
            for (let i = 0; i < signals.length; ++i) {
                const changed = signals.with(i, increment(signals[i]));
                assert.equal(await snarkjs.plonk.verify(structuredClone(vk), changed, proof), false, 'public[' + i + ']');
            }
            const changed = structuredClone(proof);
            changed.Wxi[1] = (q - BigInt(proof.Wxi[1])).toString();
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals, changed), false, 'Wxi');
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals,
                { ...proof, eval_s2: increment(proof.eval_s2) }), false, 'eval_s2');
            console.log('  [PASS] MoonBit → snarkjs PLONK: ' + path.basename(dir));
        }
    } else if (action === 'prove') {
        const [ptau, r1cs, witness, outDir] = args;
        const key = path.join(outDir, 'snarkjs-plonk.zkey');
        assert.equal(await snarkjs.wtns.check(r1cs, witness), true);
        await snarkjs.plonk.setup(r1cs, ptau, key);
        const vk = await snarkjs.zKey.exportVerificationKey(key);
        const { proof, publicSignals } = await snarkjs.plonk.prove(key, witness);
        assert.equal(await snarkjs.plonk.verify(structuredClone(vk), publicSignals, proof), true);
        write(outDir, 'verification_key', vk);
        write(outDir, 'proof', proof);
        write(outDir, 'public', publicSignals);
    } else {
        throw new Error('Expected verify or prove');
    }
    process.exit(0);
}

main().catch(error => { console.error(error); process.exit(1); });
