const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

const [cache, ...directories] = process.argv.slice(2);
const load = createRequire(path.join(cache, 'package.json'));
const solc = load('solc');
const { VM } = load('@ethereumjs/vm');
const { Interface, getBytes } = load('ethers');
const scalarField = 21888242871839275222246405745257275088548364400416034343698204186575808495617n;
const baseField = 21888242871839275222246405745257275088696311157297823662689037894645226208583n;
const negate = y => ((baseField - BigInt(y)) % baseField).toString();

async function verifyContract(directory, repeatDirectory) {
    const plonk = fs.existsSync(path.join(directory, 'PlonkVerifier.sol'));
    const contractName = plonk ? 'PlonkVerifier' : 'Groth16Verifier';
    const name = contractName + '.sol';
    const source = fs.readFileSync(path.join(directory, name), 'utf8');
    const args = JSON.parse(fs.readFileSync(path.join(directory, 'calldata.txt'), 'utf8'));
    const result = JSON.parse(solc.compile(JSON.stringify({
        language: 'Solidity',
        sources: { [name]: { content: source } },
        settings: {
            evmVersion: 'shanghai',
            optimizer: { enabled: true, runs: 200 },
            outputSelection: { '*': { '*': ['abi', 'evm.bytecode.object'] } },
        },
    })));
    const errors = (result.errors || []).filter(d => d.severity === 'error');
    assert.equal(errors.length, 0, errors.map(d => d.formattedMessage).join('\n'));
    const contract = result.contracts[name][contractName];
    const abi = new Interface(contract.abi);
    const vm = await VM.create();
    const gasLimit = 10_000_000n;
    const deployment = await vm.evm.runCall({
        data: getBytes('0x' + contract.evm.bytecode.object), gasLimit,
    });
    assert.equal(deployment.execResult.exceptionError, undefined, 'CREATE failed');
    const address = deployment.createdAddress;
    assert.ok(address, 'Missing contract address');
    const code = await vm.stateManager.getContractCode(address);
    assert.ok(code.length > 0, 'No deployed runtime bytecode');
    const nameForLog = path.basename(repeatDirectory === undefined ? directory : path.dirname(directory));
    console.log(`  [PASS] ${nameForLog}: CREATE ${code.length} bytes (${deployment.execResult.executionGasUsed} execution gas)`);

    const cases = plonk ? [
        ['valid proof', true, () => {}],
        ...['A', 'B', 'C', 'Z', 'T1', 'T2', 'T3', 'Wxi', 'Wxiw'].map((label, i) =>
            [label, false, a => { a[0][2 * i + 1] = negate(a[0][2 * i + 1]); }]),
        ...['a', 'b', 'c', 's1', 's2', 'zw'].map((label, i) =>
            ['eval_' + label, false, a => { a[0][18 + i] = ((BigInt(a[0][18 + i]) + 1n) % scalarField).toString(); }]),
        ['noncanonical A.y', false, a => { a[0][1] = baseField.toString(); }],
        ['noncanonical eval_a', false, a => { a[0][18] = scalarField.toString(); }],
    ] : [
        ['valid proof', true, () => {}],
        ['pi_a', false, a => { a[0][1] = negate(a[0][1]); }],
        ['pi_b', false, a => { a[1][1] = a[1][1].map(negate); }],
        ['pi_c', false, a => { a[2][1] = negate(a[2][1]); }],
        ['noncanonical pi_a.y', false, a => { a[0][1] = baseField.toString(); }],
    ];
    if (repeatDirectory !== undefined) {
        cases.splice(1, 0, ['reblinded proof', true, () => {},
            JSON.parse(fs.readFileSync(path.join(repeatDirectory, 'calldata.txt'), 'utf8'))]);
    }
    const publicIndex = plonk ? 1 : 3;
    if (args[publicIndex].length > 0) {
        for (let i = 0; i < args[publicIndex].length; i++) {
            cases.push([`pubSignals[${i}]`, false, a => {
                a[publicIndex][i] = ((BigInt(a[publicIndex][i]) + 1n) % scalarField).toString();
            }]);
        }
        cases.push(['noncanonical pubSignals', false, a => { a[publicIndex][0] = scalarField.toString(); }]);
    } else {
        cases.push(['unexpected pubSignals', false, a => { a[publicIndex].push('0'); }]);
    }
    let verifyGas;
    for (const [label, expected, mutate, original = args] of cases) {
        const inputs = structuredClone(original);
        mutate(inputs);
        const call = await vm.evm.runCall({
            to: address, data: getBytes(abi.encodeFunctionData('verifyProof', inputs)),
            gasLimit, isStatic: true,
        });
        assert.equal(call.execResult.exceptionError, undefined, `${label} reverted`);
        const [ok] = abi.decodeFunctionResult('verifyProof', call.execResult.returnValue);
        assert.equal(ok, expected, label);
        if (label === 'valid proof') verifyGas = Number(call.execResult.executionGasUsed);
        console.log(`  [PASS] ${label} => ${ok} (${call.execResult.executionGasUsed} execution gas)`);
    }
    console.log('EVM_RESULT ' + JSON.stringify({
        directory, negativeRejected: cases.filter(([, expected]) => !expected).length,
        protocol: plonk ? 'plonk' : 'groth16', runtimeBytes: code.length, verifyGas, createGas: Number(deployment.execResult.executionGasUsed),
    }));
}

(async () => {
    console.log(`=== Local EVM: solc ${solc.version()}, EthereumJS VM 8.1.1 ===`);
    for (let i = 0; i < directories.length; i++) {
        const directory = directories[i];
        const repeat = directories[i + 1] === '--repeat' ? directories[i + 2] : undefined;
        if (repeat !== undefined) i += 2;
        await verifyContract(directory, repeat);
    }
})().catch(error => { console.error(error); process.exitCode = 1; });
