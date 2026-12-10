const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const http = require('node:http');
const path = require('node:path');
const { chromium } = require(require.resolve('playwright', {
  paths: [__dirname, path.join(__dirname, 'out', 'playwright')],
}));

const docs = path.join(__dirname, '..', 'docs');
const assets = new Map([
  ['/index.html', 'text/html; charset=utf-8'],
  ['/moon-zk.js', 'text/javascript; charset=utf-8'],
  ['/presets.js', 'text/javascript; charset=utf-8'],
]);
const circuits = new Map([
  ['cubic', 3], ['factor', 3], ['mimc7', 42], ['merkle_mimc', 89],
  ['range8', 51], ['poseidon_merkle', 989], ['poseidon_commit', 507],
]);
const exportsToCheck = [
  ['solidity', 'Groth16Verifier.sol'],
  ['calldata', 'calldata.txt'],
  ['r1cs_svg', 'r1cs.svg'],
  ['pairing_svg', 'pairing.svg'],
];

async function studioServer() {
  const files = new Map(await Promise.all([...assets].map(async ([url, type]) => [
    url, { type, body: await fs.readFile(path.join(docs, url.slice(1))) },
  ])));
  const server = http.createServer((req, res) => {
    const file = files.get(req.url);
    if (req.method !== 'GET' || !file) {
      res.writeHead(404).end();
      return;
    }
    res.writeHead(200, { 'Content-Type': file.type }).end(file.body);
  });
  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', resolve);
  });
  return server;
}

async function requireStatus(page, id, status, text) {
  const bar = page.locator(id);
  assert.ok(await bar.isVisible(), id);
  assert.ok((await bar.getAttribute('class')).split(' ').includes('status-' + status), id);
  const message = await bar.textContent();
  assert.match(message, text, id);
  return message;
}

async function requireRenderedSvg(page, id, kind) {
  const svg = page.locator(id + ' > svg');
  assert.ok(await svg.isVisible(), id);
  assert.equal(await svg.getAttribute('class'), 'moon-zk-' + kind, id);
  const box = await svg.boundingBox();
  assert.ok(box && box.width > 0 && box.height > 0, id);
}

async function download(page, key, filename) {
  const [file] = await Promise.all([
    page.waitForEvent('download'),
    page.locator(`[data-export="${key}"]`).click(),
  ]);
  assert.equal(file.suggestedFilename(), filename);
  assert.equal(await file.failure(), null);
  return fs.readFile(await file.path(), 'utf8');
}

async function inspectExports(page, proof, vk, signals) {
  const contents = {};
  for (const [key, filename] of exportsToCheck) {
    contents[key] = await download(page, key, filename);
  }
  assert.match(contents.solidity, /contract Groth16Verifier\s*\{/);
  assert.match(contents.solidity, /function verifyProof\(/);
  assert.ok(contents.solidity.includes(`ALPHA_X = ${vk.vk_alpha_1[0]};`));
  assert.deepEqual(JSON.parse(contents.calldata), [
    proof.pi_a.slice(0, 2),
    proof.pi_b.slice(0, 2).map(pair => [pair[1], pair[0]]),
    proof.pi_c.slice(0, 2),
    signals,
  ]);
  for (const kind of ['r1cs', 'pairing']) {
    assert.equal(await page.locator('#' + kind + '-svg > svg').evaluate((rendered, raw) => {
      const xml = new DOMParser().parseFromString(raw, 'image/svg+xml');
      const root = xml.documentElement;
      if (root.localName !== 'svg' || root.namespaceURI !== 'http://www.w3.org/2000/svg') return false;
      const expected = new DOMParser().parseFromString(raw, 'text/html').querySelector('svg');
      return rendered.isEqualNode(expected);
    }, contents[kind + '_svg']), true, kind + ' SVG download matches the rendered diagram');
  }
}

async function inspectStudio(page, url) {
  await page.addInitScript(() => {
    const crypto = window.crypto;
    const nativeRandomValues = crypto.getRandomValues.bind(crypto);
    window.entropyRequests = [];
    crypto.getRandomValues = (buffer) => {
      const result = nativeRandomValues(buffer);
      window.entropyRequests.push(buffer.byteLength);
      return result;
    };
  });
  const response = await page.goto(url, { waitUntil: 'load' });
  assert.equal(response.status(), 200);
  assert.equal(await page.evaluate(() => window.isSecureContext), true);
  // The MoonBit runtime may also seed its hash tables during module initialization.
  const startupEntropy = await page.evaluate(() => window.entropyRequests.filter(n => n === 2048));
  assert.deepEqual(startupEntropy, [2048, 2048]);
  assert.deepEqual(await page.locator('#preset-list [data-circuit]').evaluateAll(
    buttons => buttons.map(button => button.dataset.circuit).sort(),
  ), [...circuits.keys()].sort());

  const checkEntropy = async (before) => {
    assert.deepEqual(await page.evaluate(n => window.entropyRequests.slice(n), before), [2048, 2048]);
  };
  const entropyCount = () => page.evaluate(() => window.entropyRequests.length);
  await page.locator('#tab-verifier').click();
  const fixture = {
    vk: await page.locator('#ext-vk').inputValue(),
    proof: await page.locator('#ext-proof').inputValue(),
    signals: await page.locator('#ext-pub').inputValue(),
  };
  await requireStatus(page, '#ext-status', 'pass', /^VERIFIED \(PASS\)/);
  await requireRenderedSvg(page, '#ext-svg', 'pairing');
  await page.locator('#btn-ext-tamper').click();
  await requireStatus(page, '#ext-status', 'fail', /^REJECTED \(FAIL\).*Pairing equation/);

  for (const [circuit, constraints] of circuits) {
    await page.locator('#tab-prover').click();
    const before = await entropyCount();
    await page.locator(`[data-circuit="${circuit}"]`).click();
    await checkEntropy(before);
    let result = await requireStatus(page, '#status-bar', 'pass', /^VERIFIED \(PASS\)/);
    assert.ok(result.includes(`constraints=${constraints} |`), result);
    if (circuit === 'cubic') {
      assert.match(result, /public=\["35"\]/);
      const count = await entropyCount();
      await page.locator('#in-x').fill('4');
      await page.locator('#btn-prove').click();
      await checkEntropy(count);
      result = await requireStatus(page, '#status-bar', 'pass', /public=\["73"\]/);
    }
    if (circuit === 'poseidon_merkle') {
      assert.match(result, /5158528250984222547200392901730576393069962824377276537068022388424392857890/);
    }
    const timing = await page.locator('#timing').textContent();
    const milliseconds = Number(timing.match(/time: (\d+(?:\.\d+)?) ms/)?.[1]);
    assert.ok(milliseconds > 0, timing);
    await requireRenderedSvg(page, '#r1cs-svg', 'r1cs');
    await requireRenderedSvg(page, '#pairing-svg', 'pairing');
    const proof = JSON.parse(await page.locator('#out-proof').textContent());
    const { public: signals, vk } = JSON.parse(await page.locator('#out-vk').textContent());
    await inspectExports(page, proof, vk, signals);

    // A real verifier interaction: keep the exact proof and VK, change only the public signal.
    await page.locator('#tab-verifier').click();
    await page.locator('#ext-vk').fill(JSON.stringify(vk));
    await page.locator('#ext-proof').fill(JSON.stringify(proof));
    await page.locator('#ext-pub').fill(JSON.stringify(signals));
    const beforeVerify = await entropyCount();
    await page.locator('#btn-ext-verify').click();
    await requireStatus(page, '#ext-status', 'pass', /^VERIFIED \(PASS\)/);
    await page.locator('#btn-ext-tamper').click();
    const modified = JSON.parse(await page.locator('#ext-pub').inputValue());
    assert.deepEqual(modified, [(BigInt(signals[0]) + 1n).toString(), ...signals.slice(1)]);
    await requireStatus(page, '#ext-status', 'fail', /^REJECTED \(FAIL\).*Pairing equation/);
    await requireRenderedSvg(page, '#ext-svg', 'pairing');
    assert.equal(await entropyCount(), beforeVerify);
    console.log(`STUDIO_OK ${circuit} constraints=${constraints} local_ms=${milliseconds} downloads=4 tamper_public=rejected`);
  }

  // Keep an independent fixture in the same UI flow, and cover proof-coordinate tampering.
  await page.locator('#ext-vk').fill(fixture.vk);
  await page.locator('#ext-proof').fill(fixture.proof);
  await page.locator('#ext-pub').fill(fixture.signals);
  await page.locator('#btn-ext-verify').click();
  await requireStatus(page, '#ext-status', 'pass', /^VERIFIED \(PASS\)/);
  await page.locator('#tab-prover').click();
  const before = await entropyCount();
  await page.locator('#btn-tamper').click();
  await checkEntropy(before);
  await requireStatus(page, '#status-bar', 'fail', /^REJECTED \(FAIL\).*pi_a/);
  assert.equal(await page.locator('#local-exports').isVisible(), false);
  console.log('STUDIO_OK external_snarkjs valid=true tamper_public=rejected; tamper_pi_a=rejected');
}

async function main() {
  const channel = process.argv[2] ?? 'msedge';
  assert.ok(['msedge', 'chrome'].includes(channel), 'usage: node demo/studio_browser.js [msedge|chrome]');
  const server = await studioServer();
  const origin = `http://127.0.0.1:${server.address().port}`;
  let browser;
  const issues = { error: [], warning: [], pageerror: [] };
  const external = [];
  try {
    browser = await chromium.launch({ channel, headless: true });
    console.log(`STUDIO_BROWSER ${channel} ${browser.version()} headless=true`);
    const context = await browser.newContext({ acceptDownloads: true });
    await context.route('**/*', route => {
      if (route.request().url().startsWith(origin + '/')) return route.continue();
      external.push(route.request().url());
      return route.abort();
    });
    const page = await context.newPage();
    // Poseidon setup and proving run synchronously in the browser.
    page.setDefaultTimeout(180000);
    page.on('console', msg => {
      if (Object.hasOwn(issues, msg.type())) issues[msg.type()].push(msg.text());
    });
    page.on('pageerror', err => issues.pageerror.push(err.message));
    await inspectStudio(page, origin + '/index.html');
    assert.deepEqual(issues, { error: [], warning: [], pageerror: [] });
    assert.deepEqual(external, []);
    console.log('STUDIO_TOTAL circuits=7 downloads=28 console_error=0 console_warning=0 page_error=0 external_requests=0');
  } finally {
    try {
      await browser?.close();
    } finally {
      await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
    }
    for (const [type, events] of Object.entries(issues)) {
      for (const event of events) console.error(`[${type}] ${event}`);
    }
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
