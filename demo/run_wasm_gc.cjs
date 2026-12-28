// Node 24 host for the Wasm GC command. Use only with a trusted local CLI build.
const fs = require('node:fs');
const {randomBytes} = require('node:crypto');
const args = process.argv.slice(2);
if (!args.length) throw new Error('usage: node demo/run_wasm_gc.cjs main.wasm COMMAND ...');
let buffer, path;
function input(data) {
    if (data.length > 0x7fffffff) throw new RangeError('CLI input exceeds Int32 length');
    buffer = data;
    return buffer.length;
}
const cli = {
    argCount: () => args.length,
    argument: i => input(Buffer.from(args[i])),
    begin: size => { buffer = Buffer.alloc(size); },
    put: (i, byte) => { buffer[i] = byte; },
    get: i => buffer[i],
    selectPath: () => { path = buffer.toString('utf8'); },
    read: () => input(fs.readFileSync(path)),
    randomFill: size => input(randomBytes(size)),
    mkdir: recursive => fs.mkdirSync(path, {recursive: !!recursive}),
    save: (exclusive, mode) => fs.writeFileSync(path, buffer, {flag: exclusive ? 'wx' : 'w', mode}),
};
const done = Symbol('exit');
const program = new WebAssembly.Module(fs.readFileSync(args[0]));
const instance = new WebAssembly.Instance(program, {
    cli,
    __moonbit_sys_unstable: {exit: code => { process.exitCode = code; throw done; }},
    __moonbit_time_unstable: {
        instant_now: () => performance.now(),
        instant_elapsed_as_secs_f64: start => (performance.now() - start) / 1000,
    },
    spectest: {print_char: code => process.stdout.write(String.fromCodePoint(code))},
});
try {
    instance.exports._start();
} catch (error) {
    if (error !== done) throw error;
}
