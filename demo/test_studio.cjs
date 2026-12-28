// Run the page handlers and real Worker dispatch under Node with a minimal DOM.
// No browser, socket, or external service. This exercises wiring, not layout.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const docs = path.resolve(__dirname, '../docs');
const html = fs.readFileSync(path.join(docs, 'index.html'), 'utf8');
require('../docs/presets.js');
globalThis.self = globalThis;
globalThis.importScripts = file => require(path.resolve(docs, file));
require('../docs/prover-worker.js');

class Element {
  children = [];
  dataset = {};
  files = [];
  value = '';
  textContent = '';
  selectedOptions = [{dataset: {size: '256'}}];
  classList = {toggle() {}, add() {}, remove() {}};
  setAttribute(name, value) { this[name] = value; }
  removeAttribute(name) { delete this[name]; }
  append(...nodes) { this.children.push(...nodes); }
  appendChild(node) { this.append(node); return node; }
  replaceChildren() { this.children = []; }
  querySelectorAll() { return []; }
  querySelector() { return new Element(); }
}
const el = new Map();
for (const [, id] of html.matchAll(/<[^>]+ id="([^"]+)"/g)) {
  assert(!el.has(id), 'duplicate id ' + id);
  el.set(id, new Element());
}
const get = id => {
  assert(el.has(id), 'missing element ' + id);
  return el.get(id);
};
const document = {
  createElement: () => new Element(),
  createRange: () => ({selectNodeContents() {}}),
  getElementById: get,
  querySelectorAll: () => [],
};
el.set('in-x', Object.assign(new Element(), {value: '3'}));
get('proof-system').value = 'groth16';
let copied;
const clipboard = {writeText: text => { copied = text; }};
class Worker {
  constructor(url) { assert.equal(url, './prover-worker.js'); }
  postMessage(data, transfer = []) {
    self.postMessage = result => this.onmessage({data: structuredClone(result)});
    self.onmessage({data: structuredClone(data, {transfer})});
  }
}
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
vm.runInNewContext(script, {
  MOON_ZK_PRESETS, MoonZk, document, Worker, Uint8Array, performance, setInterval, clearInterval,
  getSelection: () => null,
  navigator: {clipboard},
});
const fixtures = path.join(__dirname, 'fixtures/studio');
const file = name => new Blob([fs.readFileSync(path.join(fixtures, name))]);
async function main() {
  await new Promise(resolve => setImmediate(resolve));
  assert.match(get('status-bar').textContent, /VERIFIED/);
  get('tab-lab').onclick();
  for (const protocol of ['groth16', 'plonk']) {
    get('run-' + protocol).onclick();
    assert.equal(get('proof-status').className, 'status-bar status-pass');
    const groups = get('proof-exports').children;
    assert.equal(groups.length, protocol === 'plonk' ? 2 : 1);
    for (const group of groups) {
      const [, sol, code, args, data] = group.children;
      assert.match(code.textContent, /contract Bls/);
      for (const [label, text] of [[sol, code], [args, data]]) {
        await label.children[0].onclick();
        assert.equal(copied, text.textContent);
      }
    }
    console.log('PAGE_OK', protocol, 'view and copy');
  }
  clipboard.writeText = () => { throw new Error('denied'); };
  const copy = get('proof-exports').children[0].children[1].children[0];
  await copy.onclick();
  assert.equal(copy.textContent, 'Select and copy manually');
  await get('run-key').onclick();
  assert.match(get('key-status').textContent, /Choose/);
  for (const curve of ['bn128', 'bls12381']) {
    get('key-curve').value = curve;
    for (const protocol of ['groth16', 'plonk']) {
      get('key-protocol').value = protocol;
      get('key-file').files = [file(curve + '-' + protocol + '.zkey')];
      get('witness-file').files = [file(curve + '.wtns')];
      const status = get('key-status');
      let firstProof;
      // Same key bytes, different multiplication (8 * 13 instead of 7 * 13).
      const other = fs.readFileSync(path.join(fixtures, curve + '.wtns'));
      other.writeUInt32LE(104, 76 + 32);
      other.writeUInt32LE(8, 76 + 64);
      for (let run = 0; run < 2; run++) {
        if (run) {
          get('witness-file').files = [new Blob([other])];
          get('witness-file').onchange();
        }
        const pending = get('run-key').onclick();
        assert.equal(status.className, 'status-bar');
        assert.equal(status['aria-busy'], 'true');
        assert.equal(status.textContent, 'Reading local files…');
        assert.equal(get('key-exports').children.length, 0);
        await pending;
        assert.equal(status['aria-busy'], 'false');
        assert.match(status.textContent, /Verified locally.*full subgroup checks [\d.]+ ms/);
        assert.equal(status.textContent.includes('cache hit'), run === 1);
        const view = get('key-exports').children[0].children;
        assert.deepEqual(JSON.parse(view[4].textContent), [run ? '104' : '91']);
        if (!run) firstProof = view[2].textContent;
        else assert.notEqual(view[2].textContent, firstProof);
      }
      const [group] = get('key-exports').children;
      assert.equal(group.children.length, 9);
      assert.equal(JSON.parse(group.children[2].textContent).protocol, protocol);
      const key = fs.readFileSync(path.join(fixtures, curve + '-' + protocol + '.zkey'));
      const bad = Buffer.from(key);
      bad[0] ^= 1;
      get('key-file').files = [new Blob([bad])];
      await get('run-key').onclick();
      assert.equal(status.className, 'status-bar status-fail');
      assert.equal(get('key-exports').children.length, 0);
      const fresh = MoonZk.proveZkey(curve, protocol, key, other);
      assert(fresh.verified && !fresh.cacheHit);
      const hit = MoonZk.proveZkey(curve, protocol, key, other);
      assert(hit.verified && hit.cacheHit && hit.loadMs === 0 && hit.firstLoadMs === fresh.firstLoadMs);
      assert.notDeepEqual(hit.proof, fresh.proof);
      const dir = path.resolve(__dirname, 'out/studio', curve, protocol === 'plonk' ? 'plonk' : '');
      fs.mkdirSync(dir, {recursive: true});
      const name = (curve === 'bn128' ? '' : 'Bls') + (protocol === 'plonk' ? 'Plonk' : 'Groth16');
      fs.writeFileSync(path.join(dir, name + 'Verifier.sol'), group.children[6].textContent);
      fs.writeFileSync(path.join(dir, 'calldata.txt'), group.children[8].textContent);
      get('witness-file').onchange();
      assert.equal(status['aria-busy'], undefined);
      assert.equal(get('key-exports').children.length, 0);
      console.log('PAGE_OK', curve, protocol, 'local files, repeat and clearing');
    }
  }
  get('key-file').files = [{arrayBuffer: async () => { throw new Error('read failed'); }}];
  await get('run-key').onclick();
  assert.equal(get('key-status').textContent, 'read failed');
  assert.equal(get('key-status')['aria-busy'], 'false');
  assert.equal(get('run-key').disabled, false);
  const packed = globalThis.MOON_ZK_CELL_DATA;
  try {
    globalThis.MOON_ZK_CELL_DATA = undefined;
    const missing = MoonZk.peerDasDemo(65);
    assert.equal(missing.ok, false);
    assert.match(missing.error, /wrong PeerDAS fixture size/);
    console.log('PAGE_OK PeerDAS missing fixture');
  } finally {
    globalThis.MOON_ZK_CELL_DATA = packed;
  }
  for (const n of [65, 63]) {
    get('sample-count').value = String(n);
    get('run-peerdas').onclick();
    assert.match(get('cell-status').textContent, n === 65 ? /65 sampled/ : /64 to 128/);
    assert.equal(get('cell-checks').children.length, n === 65 ? 5 : 0);
    console.log('PAGE_OK PeerDAS', n);
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
