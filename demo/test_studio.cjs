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
  getElementById: get,
  querySelectorAll: () => [],
};
el.set('in-x', Object.assign(new Element(), {value: '3'}));
get('proof-system').value = 'groth16';
let copied;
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
  navigator: {clipboard: {writeText: text => { copied = text; }}},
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
  await get('run-key').onclick();
  assert.match(get('key-status').textContent, /Choose/);
  for (const curve of ['bn128', 'bls12381']) {
    get('key-curve').value = curve;
    get('key-protocol').value = 'groth16';
    get('key-file').files = [file(curve + '-groth16.zkey')];
    get('witness-file').files = [file(curve + '.wtns')];
    await get('run-key').onclick();
    assert.match(get('key-status').textContent, /Verified locally/);
    const group = get('key-exports').children[0];
    assert.equal(group.children.length, 9);
    assert.deepEqual(JSON.parse(group.children[4].textContent), ['91']);
    const dir = path.resolve(__dirname, 'out/studio', curve);
    fs.mkdirSync(dir, {recursive:true});
    fs.writeFileSync(path.join(dir, (curve === 'bn128' ? '' : 'Bls') + 'Groth16Verifier.sol'), group.children[6].textContent);
    fs.writeFileSync(path.join(dir, 'calldata.txt'), group.children[8].textContent);
    get('witness-file').onchange();
    assert.equal(get('key-exports').children.length, 0);
    console.log('PAGE_OK', curve, 'local files and clearing');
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
