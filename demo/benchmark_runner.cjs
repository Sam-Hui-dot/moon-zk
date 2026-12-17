// Node hosts the two MoonBit Wasm targets and the independent snarkjs baseline.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const [runtime, mode, key, input] = process.argv.slice(2);
const data = [Buffer.from(mode), fs.readFileSync(key), mode.endsWith('-batch') ? Buffer.from(input) : fs.readFileSync(input)];

async function run() {
    if (runtime !== 'snarkjs') {
        const { WASI } = require('node:wasi');
        const wasi = new WASI({version: 'preview1'});
        const { instance } = await WebAssembly.instantiate(fs.readFileSync(runtime), {
            ...wasi.getImportObject(),
            fixture: {
                length: slot => data[slot].length,
                read: (slot, index) => data[slot][index],
            },
            __moonbit_time_unstable: {
                instant_now: () => performance.now(),
                instant_elapsed_as_secs_f64: start => (performance.now() - start) / 1000,
            },
            spectest: { print_char: code => process.stdout.write(String.fromCodePoint(code)) },
        });
        if (instance.exports.memory) assert.equal(wasi.start(instance), 0);
        else instance.exports._start();
        return;
    }

    const load = createRequire(path.join(__dirname, '.snarkjs-cache', 'package.json'));
    const snarkjs = load('snarkjs');
    const [curve, protocol] = mode.split('-');
    const field = await load('ffjavascript').getCurveFromName(curve);
    if (protocol === 'batch') {
        // 0.7.4 exposes individual verification only.
        const rows = JSON.parse(data[1]);
        assert.equal(rows.length, 8);
        async function verifyAll() {
            for (const [vk, signals, proof] of rows) {
                assert.equal(await snarkjs.plonk.verify(vk, signals, proof), true);
            }
        }
        await verifyAll();
        const start = performance.now();
        await verifyAll();
        console.log(JSON.stringify({individual: performance.now() - start}));
        await field.terminate();
        return;
    }
    // snarkjs reads additional sections inside prove. Its public API does
    // not expose a reusable decoded proving key. Both files start in RAM.
    const zkey = new Uint8Array(data[1]);
    const witness = new Uint8Array(data[2]);
    const start = performance.now();
    const vk = await snarkjs.zKey.exportVerificationKey(zkey);
    const loaded = performance.now();
    const {proof, publicSignals} = await snarkjs[protocol].prove(zkey, witness);
    const proved = performance.now();
    const ok = await snarkjs[protocol].verify(vk, publicSignals, proof);
    const verified = performance.now();
    assert.equal(ok, true);
    console.log(JSON.stringify({load: loaded-start, prove: proved-loaded, verify: verified-proved}));
    await field.terminate();
}
run().catch(error => { console.error(error); process.exit(1); });
