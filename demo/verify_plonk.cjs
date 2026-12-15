const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

const [cache, action, ...args] = process.argv.slice(2);
const snarkjs = createRequire(path.join(cache, 'package.json'))('snarkjs');
const read = (dir, name) => JSON.parse(fs.readFileSync(path.join(dir, name + '.json'), 'utf8'));
const write = (dir, name, value) => fs.writeFileSync(path.join(dir, name + '.json'), JSON.stringify(value));

async function main() {
    if (action === 'verify') {
        for (const dir of args) {
            const vk = read(dir, 'verification_key');
            const r = vk.curve === 'bls12381'
                ? 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001n
                : 21888242871839275222246405745257275088548364400416034343698204186575808495617n;
            const increment = value => ((BigInt(value) + 1n) % r).toString();
            const proof = read(dir, 'proof');
            const signals = read(dir, 'public');
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals, proof), true, dir);
            for (let i = 0; i < signals.length; ++i) {
                const changed = signals.with(i, increment(signals[i]));
                assert.equal(await snarkjs.plonk.verify(structuredClone(vk), changed, proof), false, 'public[' + i + ']');
            }
            const changed = structuredClone(proof);
            const q = vk.curve === 'bls12381'
                ? 0x1a0111ea397fe69a4b1ba7b6434bacd764774b84f38512bf6730d2a0f6b0f6241eabfffeb153ffffb9feffffffffaaabn
                : 21888242871839275222246405745257275088696311157297823662689037894645226208583n;
            changed.Wxi[1] = (q - BigInt(proof.Wxi[1])).toString();
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals, changed), false, 'Wxi');
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), signals,
                { ...proof, eval_s2: increment(proof.eval_s2) }), false, 'eval_s2');
            console.log('  [PASS] MoonBit → snarkjs PLONK: ' + path.basename(dir));
        }
    } else if (action === 'prove' || action === 'setup') {
        const [ptau, r1cs, witness, outDir] = args;
        const key = path.join(outDir, 'snarkjs-plonk.zkey');
        assert.equal(await snarkjs.wtns.check(r1cs, witness), true);
        await snarkjs.plonk.setup(r1cs, ptau, key);
        const vk = await snarkjs.zKey.exportVerificationKey(key);
        write(outDir, 'verification_key', vk);
        if (action === 'prove') {
            const { proof, publicSignals } = await snarkjs.plonk.prove(key, witness);
            assert.equal(await snarkjs.plonk.verify(structuredClone(vk), publicSignals, proof), true);
            write(outDir, 'proof', proof);
            write(outDir, 'public', publicSignals);
        }
    } else {
        throw new Error('Expected verify, setup or prove');
    }
    process.exit(0);
}

main().catch(error => { console.error(error); process.exit(1); });
