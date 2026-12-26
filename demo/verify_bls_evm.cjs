const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

const [cache, ...directories] = process.argv.slice(2);
const load = createRequire(path.resolve(cache, 'package.json'));
const solc = load('solc');
const { VM } = load('@ethereumjs/vm');
const { Common, Chain, Hardfork } = load('@ethereumjs/common');
const { Address } = load('@ethereumjs/util');
const { bls12_381 } = load('@noble/curves/bls12-381');
const { Interface, getBytes } = load('ethers');

// Final Ethereum Pectra (May 2025) EIP-2537 parameters.
// Note: @ethereumjs/vm@8.1.1 (@ethereumjs/evm@3.1.1) ships the pre-Pectra draft
// 9-precompile layout (0x0b..0x13 with G1MUL/G2MUL, draft gas schedule, missing
// subgroup checks, and an early-return infinity bug in NobleBLS.pairingCheck).
// We mount the 7 final Pectra EIP-2537 precompiles (0x0b..0x11) via
// customPrecompiles backed by @noble/curves/bls12-381 with full Pectra validation
// and gas accounting.
const BLS_P = 0x1a0111ea397fe69a4b1ba7b6434bacd764774b84f38512bf6730d2a0f6b0f6241eabfffeb153ffffb9feffffffffaaabn;
const BLS_R = 0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001n;
const P_HI = BLS_P >> 256n;
const P_LO = BLS_P & ((1n << 256n) - 1n);

const G1_MSM_DISCOUNTS = [
    1000, 949, 848, 797, 764, 750, 738, 728, 719, 712, 705, 698, 692, 687, 682, 677,
    673, 669, 665, 661, 658, 654, 651, 648, 645, 642, 640, 637, 635, 632, 630, 627,
    625, 623, 621, 619, 617, 615, 613, 611, 609, 608, 606, 604, 603, 601, 599, 598,
    596, 595, 593, 592, 591, 589, 588, 586, 585, 584, 582, 581, 580, 579, 577, 576,
    575, 574, 573, 572, 570, 569, 568, 567, 566, 565, 564, 563, 562, 561, 560, 559,
    558, 557, 556, 555, 554, 553, 552, 551, 550, 549, 548, 547, 547, 546, 545, 544,
    543, 542, 541, 540, 540, 539, 538, 537, 536, 536, 535, 534, 533, 532, 532, 531,
    530, 529, 528, 528, 527, 526, 525, 525, 524, 523, 522, 522, 521, 520, 520, 519,
];
const G2_MSM_DISCOUNTS = [
    1000, 1000, 923, 884, 855, 832, 812, 796, 782, 770, 759, 749, 740, 732, 724, 717,
    711, 704, 699, 693, 688, 683, 679, 674, 670, 666, 663, 659, 655, 652, 649, 646,
    643, 640, 637, 634, 632, 629, 627, 624, 622, 620, 618, 615, 613, 611, 609, 607,
    606, 604, 602, 600, 598, 597, 595, 593, 592, 590, 589, 587, 586, 584, 583, 582,
    580, 579, 578, 576, 575, 574, 573, 571, 570, 569, 568, 567, 566, 565, 563, 562,
    561, 560, 559, 558, 557, 556, 555, 554, 553, 552, 552, 551, 550, 549, 548, 547,
    546, 545, 545, 544, 543, 542, 541, 541, 540, 539, 538, 537, 537, 536, 535, 535,
    534, 533, 532, 532, 531, 530, 530, 529, 528, 528, 527, 526, 526, 525, 524, 524,
];

function bytesToBigInt(bytes) {
    let v = 0n;
    for (const b of bytes) v = (v << 8n) | BigInt(b);
    return v;
}

function bigIntToBytes(value, length) {
    const out = new Uint8Array(length);
    let v = value;
    for (let i = length - 1; i >= 0; i--) {
        out[i] = Number(v & 0xffn);
        v >>= 8n;
    }
    return out;
}

function wordHex(value) {
    return '0x' + value.toString(16).padStart(64, '0');
}

function fpToWords(value) {
    return [wordHex(value >> 256n), wordHex(value & ((1n << 256n) - 1n))];
}

function wordsToFp(hi, lo) {
    return (BigInt(hi) << 256n) | BigInt(lo);
}

function negateFpWords(hi, lo) {
    const y = wordsToFp(hi, lo);
    const negY = y === 0n ? 0n : (BLS_P - y);
    return fpToWords(negY);
}

function decodeFp(buf, offset) {
    for (let i = 0; i < 16; i++) {
        if (buf[offset + i] !== 0) throw new Error('nonzero EIP-2537 Fp padding');
    }
    const v = bytesToBigInt(buf.subarray(offset + 16, offset + 64));
    if (v >= BLS_P) throw new Error('Fp >= p');
    return v;
}

function encodeFp(v) {
    return bigIntToBytes(v, 64);
}

function isOnG1Curve(x, y) {
    const Fp = bls12_381.fields.Fp;
    return Fp.eql(Fp.sqr(y), Fp.add(Fp.mul(Fp.sqr(x), x), 4n));
}

function isOnG2Curve(x, y) {
    const Fp2 = bls12_381.fields.Fp2;
    const b2 = Fp2.create({ c0: 4n, c1: 4n });
    return Fp2.eql(Fp2.sqr(y), Fp2.add(Fp2.mul(Fp2.sqr(x), x), b2));
}

function decodeG1(buf, offset, checkSubgroup) {
    const x = decodeFp(buf, offset);
    const y = decodeFp(buf, offset + 64);
    if (x === 0n && y === 0n) return bls12_381.G1.ProjectivePoint.ZERO;
    if (!isOnG1Curve(x, y)) throw new Error('G1 point not on curve');
    const pt = bls12_381.G1.ProjectivePoint.fromAffine({ x, y });
    if (checkSubgroup && !pt.isTorsionFree()) throw new Error('G1 point outside subgroup');
    return pt;
}

function encodeG1(pt) {
    if (pt.equals(bls12_381.G1.ProjectivePoint.ZERO)) return new Uint8Array(128);
    const a = pt.toAffine();
    const out = new Uint8Array(128);
    out.set(encodeFp(a.x), 0);
    out.set(encodeFp(a.y), 64);
    return out;
}

function decodeG2(buf, offset, checkSubgroup) {
    const x0 = decodeFp(buf, offset);
    const x1 = decodeFp(buf, offset + 64);
    const y0 = decodeFp(buf, offset + 128);
    const y1 = decodeFp(buf, offset + 192);
    if (x0 === 0n && x1 === 0n && y0 === 0n && y1 === 0n) return bls12_381.G2.ProjectivePoint.ZERO;
    const x = { c0: x0, c1: x1 };
    const y = { c0: y0, c1: y1 };
    if (!isOnG2Curve(x, y)) throw new Error('G2 point not on curve');
    const pt = bls12_381.G2.ProjectivePoint.fromAffine({ x, y });
    if (checkSubgroup && !pt.isTorsionFree()) throw new Error('G2 point outside subgroup');
    return pt;
}

function encodeG2(pt) {
    if (pt.equals(bls12_381.G2.ProjectivePoint.ZERO)) return new Uint8Array(256);
    const a = pt.toAffine();
    const out = new Uint8Array(256);
    out.set(encodeFp(a.x.c0), 0);
    out.set(encodeFp(a.x.c1), 64);
    out.set(encodeFp(a.y.c0), 128);
    out.set(encodeFp(a.y.c1), 192);
    return out;
}

function precompileFail(gasLimit, reason) {
    return {
        executionGasUsed: gasLimit,
        returnValue: new Uint8Array(0),
        exceptionError: { error: reason, errorType: 'EvmError' },
    };
}

function msmGas(k, baseCost, table) {
    if (k === 0) return 0n;
    const discount = BigInt(table[Math.min(k, table.length) - 1]);
    return (BigInt(k) * baseCost * discount) / 1000n;
}

function pectraPrecompiles() {
    const addr = hex => Address.fromString('0x' + hex.padStart(40, '0'));
    return [
        {
            address: addr('0b'), // BLS12_G1ADD
            function: async opts => {
                const gas = 375n;
                if (opts.data.length !== 256) return precompileFail(opts.gasLimit, 'BLS12_G1ADD invalid length');
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    const p1 = decodeG1(opts.data, 0, false);
                    const p2 = decodeG1(opts.data, 128, false);
                    return { executionGasUsed: gas, returnValue: encodeG1(p1.add(p2)) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('0c'), // BLS12_G1MSM
            function: async opts => {
                if (opts.data.length === 0 || opts.data.length % 160 !== 0) {
                    return precompileFail(opts.gasLimit, 'BLS12_G1MSM invalid length');
                }
                const k = opts.data.length / 160;
                const gas = msmGas(k, 12000n, G1_MSM_DISCOUNTS);
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    let acc = bls12_381.G1.ProjectivePoint.ZERO;
                    for (let i = 0; i < k; i++) {
                        const off = i * 160;
                        const pt = decodeG1(opts.data, off, true);
                        const s = bytesToBigInt(opts.data.subarray(off + 128, off + 160)) % BLS_R;
                        if (s !== 0n && !pt.equals(bls12_381.G1.ProjectivePoint.ZERO)) {
                            acc = acc.add(pt.multiply(s));
                        }
                    }
                    return { executionGasUsed: gas, returnValue: encodeG1(acc) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('0d'), // BLS12_G2ADD
            function: async opts => {
                const gas = 600n;
                if (opts.data.length !== 512) return precompileFail(opts.gasLimit, 'BLS12_G2ADD invalid length');
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    const p1 = decodeG2(opts.data, 0, false);
                    const p2 = decodeG2(opts.data, 256, false);
                    return { executionGasUsed: gas, returnValue: encodeG2(p1.add(p2)) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('0e'), // BLS12_G2MSM
            function: async opts => {
                if (opts.data.length === 0 || opts.data.length % 288 !== 0) {
                    return precompileFail(opts.gasLimit, 'BLS12_G2MSM invalid length');
                }
                const k = opts.data.length / 288;
                const gas = msmGas(k, 22500n, G2_MSM_DISCOUNTS);
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    let acc = bls12_381.G2.ProjectivePoint.ZERO;
                    for (let i = 0; i < k; i++) {
                        const off = i * 288;
                        const pt = decodeG2(opts.data, off, true);
                        const s = bytesToBigInt(opts.data.subarray(off + 256, off + 288)) % BLS_R;
                        if (s !== 0n && !pt.equals(bls12_381.G2.ProjectivePoint.ZERO)) {
                            acc = acc.add(pt.multiply(s));
                        }
                    }
                    return { executionGasUsed: gas, returnValue: encodeG2(acc) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('0f'), // BLS12_PAIRING_CHECK
            function: async opts => {
                if (opts.data.length === 0 || opts.data.length % 384 !== 0) {
                    return precompileFail(opts.gasLimit, 'BLS12_PAIRING_CHECK invalid length');
                }
                const k = opts.data.length / 384;
                const gas = 37700n + 32600n * BigInt(k);
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    const pairs = [];
                    for (let i = 0; i < k; i++) {
                        const off = i * 384;
                        const g1 = decodeG1(opts.data, off, true);
                        const g2 = decodeG2(opts.data, off + 128, true);
                        if (!g1.equals(bls12_381.G1.ProjectivePoint.ZERO) && !g2.equals(bls12_381.G2.ProjectivePoint.ZERO)) {
                            pairs.push({ g1, g2 });
                        }
                    }
                    let ok = true;
                    if (pairs.length > 0) {
                        const res = bls12_381.pairingBatch(pairs);
                        ok = bls12_381.fields.Fp12.eql(res, bls12_381.fields.Fp12.ONE);
                    }
                    const out = new Uint8Array(32);
                    if (ok) out[31] = 1;
                    return { executionGasUsed: gas, returnValue: out };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('10'), // BLS12_MAP_FP_TO_G1
            function: async opts => {
                const gas = 5500n;
                if (opts.data.length !== 64) return precompileFail(opts.gasLimit, 'BLS12_MAP_FP_TO_G1 invalid length');
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    const u = decodeFp(opts.data, 0);
                    const pt = bls12_381.G1.mapToCurve([u]);
                    return { executionGasUsed: gas, returnValue: encodeG1(pt) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
        {
            address: addr('11'), // BLS12_MAP_FP2_TO_G2
            function: async opts => {
                const gas = 23800n;
                if (opts.data.length !== 128) return precompileFail(opts.gasLimit, 'BLS12_MAP_FP2_TO_G2 invalid length');
                if (opts.gasLimit < gas) return precompileFail(opts.gasLimit, 'out of gas');
                try {
                    const c0 = decodeFp(opts.data, 0);
                    const c1 = decodeFp(opts.data, 64);
                    const pt = bls12_381.G2.mapToCurve([c0, c1]);
                    return { executionGasUsed: gas, returnValue: encodeG2(pt) };
                } catch (e) {
                    return precompileFail(opts.gasLimit, e.message);
                }
            },
        },
    ];
}

// Find deterministic on-curve non-subgroup points for adversarial testing.
const NON_SUBGROUP_G1 = (() => {
    assert.equal(isOnG1Curve(0n, 2n), true);
    const pt = bls12_381.G1.ProjectivePoint.fromAffine({ x: 0n, y: 2n });
    assert.equal(pt.isTorsionFree(), false);
    return [...fpToWords(0n), ...fpToWords(2n)];
})();

const NON_SUBGROUP_G2 = (() => {
    const Fp2 = bls12_381.fields.Fp2;
    const b2 = Fp2.create({ c0: 4n, c1: 4n });
    for (let k = 1n; k < 200n; k++) {
        const x = Fp2.create({ c0: k, c1: 0n });
        const rhs = Fp2.add(Fp2.mul(Fp2.sqr(x), x), b2);
        try {
            const y = Fp2.sqrt(rhs);
            assert.equal(isOnG2Curve(x, y), true);
            const pt = bls12_381.G2.ProjectivePoint.fromAffine({ x, y });
            if (!pt.isTorsionFree()) {
                return [...fpToWords(x.c0), ...fpToWords(x.c1), ...fpToWords(y.c0), ...fpToWords(y.c1)];
            }
        } catch (_) {}
    }
    throw new Error('failed to construct non-subgroup G2 point');
})();

const OFF_CURVE_G1 = [...fpToWords(1n), ...fpToWords(1n)];

async function createPectraVm() {
    const common = new Common({ chain: Chain.Mainnet, hardfork: Hardfork.Cancun });
    return VM.create({ common, evmOpts: { customPrecompiles: pectraPrecompiles() } });
}

async function createPrePectraVm() {
    const common = new Common({ chain: Chain.Mainnet, hardfork: Hardfork.Cancun });
    return VM.create({ common });
}

// Each top-level runCall bypasses runTx. Start with a fresh access set and
// warm the active precompiles (including custom Pectra addresses) per EIP-2929.
function runCall(vm, opts) {
    const { evm } = vm;
    evm.journal.cleanJournal();
    for (const address of evm.precompiles.keys()) {
        evm.journal.addAlwaysWarmAddress(address);
    }
    return evm.runCall(opts);
}

async function selfTestPrecompiles() {
    const vm = await createPectraVm();
    const callPrecompile = (hexAddr, data) => runCall(vm, {
        to: Address.fromString('0x' + hexAddr.padStart(40, '0')),
        data,
        gasLimit: 1_000_000n,
        isStatic: true,
    });
    const g1 = encodeG1(bls12_381.G1.ProjectivePoint.BASE);
    const g1Neg = encodeG1(bls12_381.G1.ProjectivePoint.BASE.negate());
    const g2 = encodeG2(bls12_381.G2.ProjectivePoint.BASE);
    // 0x0b G1ADD: G1 + (-G1) == O, gas == 375
    const addIn = new Uint8Array(256);
    addIn.set(g1, 0);
    addIn.set(g1Neg, 128);
    const addRes = await callPrecompile('0b', addIn);
    assert.equal(addRes.execResult.exceptionError, undefined);
    assert.equal(addRes.execResult.executionGasUsed, 375n);
    assert.deepEqual(addRes.execResult.returnValue, new Uint8Array(128));
    // 0x0c G1MSM: k = 123 uses the final discount of 522 per thousand.
    const msm123 = await callPrecompile('0c', new Uint8Array(123 * 160));
    assert.equal(msm123.execResult.exceptionError, undefined);
    assert.equal(msm123.execResult.executionGasUsed, 770_472n);
    // 0x0c G1MSM: rejects non-subgroup G1 point even with scalar 0
    const badMsm = new Uint8Array(160);
    badMsm.set(encodeG1(bls12_381.G1.ProjectivePoint.fromAffine({ x: 0n, y: 2n })), 0);
    const badMsmRes = await callPrecompile('0c', badMsm);
    assert.notEqual(badMsmRes.execResult.exceptionError, undefined, 'G1MSM must reject non-subgroup point');
    // 0x0f PAIRING_CHECK: [(O, G2), (G1, G2)] must return 0 (not 1!) and cost 37700 + 2*32600 = 102900
    const pairIn = new Uint8Array(768);
    pairIn.set(g2, 128);
    pairIn.set(g1, 384);
    pairIn.set(g2, 512);
    const pairRes = await callPrecompile('0f', pairIn);
    assert.equal(pairRes.execResult.exceptionError, undefined);
    assert.equal(pairRes.execResult.executionGasUsed, 102900n);
    assert.equal(pairRes.execResult.returnValue[31], 0, 'PAIRING_CHECK infinity-pair must not short-circuit to 1');
    console.log('  [PASS] Pectra EIP-2537 precompile adapter self-test (0x0b/0x0c/0x0f gas, G1MSM k=123: 770472 gas, subgroup, infinity-pair)');
}

async function verifyContract(directory, repeatDirectory) {
    const plonk = fs.existsSync(path.join(directory, 'BlsPlonkVerifier.sol'));
    const contractName = plonk ? 'BlsPlonkVerifier' : 'BlsGroth16Verifier';
    const name = contractName + '.sol';
    const source = fs.readFileSync(path.join(directory, name), 'utf8');
    const args = JSON.parse(fs.readFileSync(path.join(directory, 'calldata.txt'), 'utf8'));
    const result = JSON.parse(solc.compile(JSON.stringify({
        language: 'Solidity',
        sources: { [name]: { content: source } },
        settings: {
            evmVersion: 'cancun',
            optimizer: { enabled: true, runs: 200 },
            outputSelection: { '*': { '*': ['abi', 'evm.bytecode.object'] } },
        },
    })));
    const diagnostics = (result.errors || []).filter(d => d.severity === 'error' || d.severity === 'warning');
    assert.equal(diagnostics.length, 0, diagnostics.map(d => d.formattedMessage).join('\n'));
    const contract = result.contracts[name][contractName];
    const abi = new Interface(contract.abi);
    const bytecode = getBytes('0x' + contract.evm.bytecode.object);

    const vm = await createPectraVm();
    const gasLimit = 10_000_000n;
    const deployment = await runCall(vm, { data: bytecode, gasLimit });
    assert.equal(deployment.execResult.exceptionError, undefined, 'CREATE failed');
    const address = deployment.createdAddress;
    assert.ok(address, 'Missing contract address');
    const code = await vm.stateManager.getContractCode(address);
    assert.ok(code.length > 0, 'No deployed runtime bytecode');
    const nameForLog = path.basename(repeatDirectory === undefined ? directory : path.dirname(directory));
    console.log(`  [PASS] ${nameForLog} (${contractName}): CREATE ${code.length} bytes (${deployment.execResult.executionGasUsed} execution gas)`);

    const cases = plonk ? [
        ['valid proof', true, () => {}],
        ...['A', 'B', 'C', 'Z', 'T1', 'T2', 'T3', 'Wxi', 'Wxiw'].map((label, i) => [
            label,
            false,
            a => {
                const [nh, nl] = negateFpWords(a[0][4 * i + 2], a[0][4 * i + 3]);
                a[0][4 * i + 2] = nh;
                a[0][4 * i + 3] = nl;
            },
        ]),
        ...['a', 'b', 'c', 's1', 's2', 'zw'].map((label, i) => [
            'eval_' + label,
            false,
            a => { a[0][36 + i] = ((BigInt(a[0][36 + i]) + 1n) % BLS_R).toString(); },
        ]),
        ['noncanonical A.y == p', false, a => { a[0][2] = wordHex(P_HI); a[0][3] = wordHex(P_LO); }],
        ['nonzero padding A.x', false, a => { a[0][0] = wordHex(BigInt(a[0][0]) | (1n << 128n)); }],
        ['noncanonical Wxi.y == p', false, a => { a[0][30] = wordHex(P_HI); a[0][31] = wordHex(P_LO); }],
        ['off-curve A', false, a => { for (let j = 0; j < 4; j++) a[0][j] = OFF_CURVE_G1[j]; }],
        ['non-subgroup A', false, a => { for (let j = 0; j < 4; j++) a[0][j] = NON_SUBGROUP_G1[j]; }],
        ['non-subgroup Wxi', false, a => { for (let j = 0; j < 4; j++) a[0][28 + j] = NON_SUBGROUP_G1[j]; }],
        ['noncanonical eval_a == r', false, a => { a[0][36] = BLS_R.toString(); }],
    ] : [
        ['valid proof', true, () => {}],
        ['pi_a', false, a => { const [nh, nl] = negateFpWords(a[0][2], a[0][3]); a[0][2] = nh; a[0][3] = nl; }],
        ['pi_b', false, a => {
            const [nh0, nl0] = negateFpWords(a[1][4], a[1][5]);
            const [nh1, nl1] = negateFpWords(a[1][6], a[1][7]);
            a[1][4] = nh0; a[1][5] = nl0; a[1][6] = nh1; a[1][7] = nl1;
        }],
        ['pi_c', false, a => { const [nh, nl] = negateFpWords(a[2][2], a[2][3]); a[2][2] = nh; a[2][3] = nl; }],
        ['identity pi_a', false, a => { a[0] = [wordHex(0n), wordHex(0n), wordHex(0n), wordHex(0n)]; }],
        ['identity pi_b', false, a => { a[1] = Array(8).fill(wordHex(0n)); }],
        ['identity pi_c', false, a => { a[2] = [wordHex(0n), wordHex(0n), wordHex(0n), wordHex(0n)]; }],
        ['noncanonical pi_a.y == p', false, a => { a[0][2] = wordHex(P_HI); a[0][3] = wordHex(P_LO); }],
        ['nonzero padding pi_a.x', false, a => { a[0][0] = wordHex(BigInt(a[0][0]) | (1n << 128n)); }],
        ['noncanonical pi_b.x0 == p', false, a => { a[1][0] = wordHex(P_HI); a[1][1] = wordHex(P_LO); }],
        ['noncanonical pi_c.y == p', false, a => { a[2][2] = wordHex(P_HI); a[2][3] = wordHex(P_LO); }],
        ['off-curve pi_a', false, a => { a[0] = [...OFF_CURVE_G1]; }],
        ['non-subgroup pi_a', false, a => { a[0] = [...NON_SUBGROUP_G1]; }],
        ['non-subgroup pi_c', false, a => { a[2] = [...NON_SUBGROUP_G1]; }],
        ['non-subgroup pi_b', false, a => { a[1] = [...NON_SUBGROUP_G2]; }],
    ];

    if (repeatDirectory !== undefined) {
        cases.splice(1, 0, [
            'reblinded proof',
            true,
            () => {},
            JSON.parse(fs.readFileSync(path.join(repeatDirectory, 'calldata.txt'), 'utf8')),
        ]);
    }

    const publicIndex = plonk ? 1 : 3;
    if (args[publicIndex].length > 0) {
        for (let i = 0; i < args[publicIndex].length; i++) {
            cases.push([`pubSignals[${i}]`, false, a => {
                a[publicIndex][i] = ((BigInt(a[publicIndex][i]) + 1n) % BLS_R).toString();
            }]);
        }
        cases.push(['noncanonical pubSignals == r', false, a => { a[publicIndex][0] = BLS_R.toString(); }]);
    } else {
        cases.push(['unexpected pubSignals', false, a => { a[publicIndex].push('0'); }]);
    }

    let verifyGas;
    let negativeRejected = 0;
    for (const [label, expected, mutate, original = args] of cases) {
        const inputs = structuredClone(original);
        mutate(inputs);
        const encoded = getBytes(abi.encodeFunctionData('verifyProof', inputs));
        const call = await runCall(vm, { to: address, data: encoded, gasLimit, isStatic: true });
        assert.equal(call.execResult.exceptionError, undefined, `${label} reverted unexpectedly`);
        const [ok] = abi.decodeFunctionResult('verifyProof', call.execResult.returnValue);
        assert.equal(ok, expected, label);
        if (label === 'valid proof') verifyGas = Number(call.execResult.executionGasUsed);
        if (!expected) negativeRejected++;
    }

    // Truncated calldata must revert in the ABI decoder (never return true).
    const validEncoded = getBytes(abi.encodeFunctionData('verifyProof', args));
    const truncatedCall = await runCall(vm, {
        to: address,
        data: validEncoded.subarray(0, validEncoded.length - 4),
        gasLimit,
        isStatic: true,
    });
    assert.notEqual(truncatedCall.execResult.exceptionError, undefined, 'truncated calldata must revert');
    negativeRejected++;

    // Pre-Pectra chain guard: calling on Cancun without EIP-2537 precompiles must return false.
    const preVm = await createPrePectraVm();
    const preDeploy = await runCall(preVm, { data: bytecode, gasLimit });
    assert.equal(preDeploy.execResult.exceptionError, undefined);
    const preCall = await runCall(preVm, {
        to: preDeploy.createdAddress,
        data: validEncoded,
        gasLimit,
        isStatic: true,
    });
    assert.equal(preCall.execResult.exceptionError, undefined, 'pre-Pectra call reverted');
    const [preOk] = abi.decodeFunctionResult('verifyProof', preCall.execResult.returnValue);
    assert.equal(preOk, false, 'pre-Pectra missing precompiles must be rejected via returndatasize');
    negativeRejected++;

    console.log(
        `  [PASS] ${nameForLog} (${contractName}): valid=true (${verifyGas} gas), ` +
        `${negativeRejected}/${negativeRejected} adversarial negatives rejected (incl. non-subgroup, >=p, >=r, truncated, pre-Pectra)`
    );
    console.log('EVM_RESULT ' + JSON.stringify({
        directory,
        curve: 'bls12381',
        protocol: plonk ? 'plonk' : 'groth16',
        runtimeBytes: code.length,
        createGas: Number(deployment.execResult.executionGasUsed),
        verifyGas,
        negativeRejected,
    }));
}

(async () => {
    console.log(`=== Local Pectra EIP-2537 EVM: solc ${solc.version()}, EthereumJS VM 8.1.1 + Pectra 0x0b..0x11 (@noble/curves/bls12-381) ===`);
    await selfTestPrecompiles();
    for (let i = 0; i < directories.length; i++) {
        const directory = directories[i];
        const repeat = directories[i + 1] === '--repeat' ? directories[i + 2] : undefined;
        if (repeat !== undefined) i += 2;
        await verifyContract(directory, repeat);
    }
})().catch(error => { console.error(error); process.exitCode = 1; });
