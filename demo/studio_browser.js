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
  ['/prover-worker.js', 'text/javascript; charset=utf-8'],
  ['/LICENSE', 'text/plain; charset=utf-8'],
  ['/NOTICE', 'text/plain; charset=utf-8'],
]);
const circuits = new Map([
  ['cubic', 3], ['factor', 3], ['mimc7', 42], ['merkle_mimc', 89],
  ['range8', 51], ['poseidon_merkle', 989], ['poseidon_commit', 507], ['eddsa_poseidon', 7602],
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
  const plonk = proof.protocol === 'plonk';
  const contents = {};
  for (const [key, filename] of exportsToCheck) {
    contents[key] = await download(page, key, key === 'solidity' && plonk ? 'PlonkVerifier.sol' : filename);
  }
  assert.match(contents.solidity, /function verifyProof\(/);
  if (plonk) {
    assert.match(contents.solidity, /contract PlonkVerifier\s*\{/);
    const words = ['A', 'B', 'C', 'Z', 'T1', 'T2', 'T3', 'Wxi', 'Wxiw']
      .flatMap(name => proof[name][2] === '0' ? ['0', '0'] : proof[name].slice(0, 2))
      .concat(['eval_a', 'eval_b', 'eval_c', 'eval_s1', 'eval_s2', 'eval_zw'].map(name => proof[name]));
    assert.deepEqual(JSON.parse(contents.calldata), [words, signals]);
  } else {
    assert.match(contents.solidity, /contract Groth16Verifier\s*\{/);
    assert.ok(contents.solidity.includes(`ALPHA_X = ${vk.vk_alpha_1[0]};`));
    assert.deepEqual(JSON.parse(contents.calldata), [
      proof.pi_a.slice(0, 2),
      proof.pi_b.slice(0, 2).map(pair => [pair[1], pair[0]]),
      proof.pi_c.slice(0, 2),
      signals,
    ]);
  }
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

async function waitForProof(page, status, expected) {
  await page.locator('#status-bar:is(.status-pass, .status-fail)').waitFor();
  return requireStatus(page, '#status-bar', status, expected);
}

async function openStudio(page, url) {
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
  assert.deepEqual(startupEntropy, []);
  await waitForProof(page, 'pass', /^VERIFIED \(PASS\).*Groth16$/);
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth),
    'Studio fits the viewport after rendering proof JSON');
}

async function inspectStudio(page) {
  assert.deepEqual(await page.locator('#preset-list [data-circuit]').evaluateAll(
    buttons => buttons.map(button => button.dataset.circuit).sort(),
  ), [...circuits.keys()].sort());

  // The build smoke test instruments Web Crypto directly. The Studio's
  // prover now draws its entropy inside a worker with its own global scope.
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
    await page.locator(`[data-circuit="${circuit}"]`).click();
    const result = await waitForProof(page, 'pass', /^VERIFIED \(PASS\).*Groth16$/);
    assert.ok(result.includes(`constraints=${constraints} |`), result);
    if (circuit === 'cubic') {
      assert.match(result, /public=\["35"\]/);
      await page.locator('#in-x').fill('4');
      await page.locator('#btn-prove').click();
      await waitForProof(page, 'pass', /public=\["73"\]/);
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
  await page.locator('[data-circuit="cubic"]').click();
  await waitForProof(page, 'pass', /^VERIFIED \(PASS\).*— cubic \|/);
  await page.locator('#btn-tamper').click();
  await waitForProof(page, 'fail', /^REJECTED \(FAIL\).*pi_a/);
  assert.equal(await page.locator('#local-exports').isVisible(), false);
  console.log('STUDIO_OK external_snarkjs valid=true tamper_public=rejected; tamper_pi_a=rejected');
}


async function inspectPlonk(page, ptau, bundle, capture = async () => {}) {
  await page.locator('#proof-system').selectOption('plonk');
  assert.ok(await page.locator('#srs-field').isVisible());
  const names = ['cubic', 'factor'];
  if (ptau) await page.locator('#srs-file').setInputFiles(ptau);
  let tau;
  for (const circuit of names) {
    await page.locator('#tab-prover').click();
    await page.locator('[data-circuit="' + circuit + '"]').click();
    const status = await waitForProof(page, 'pass', /^VERIFIED \(PASS\)/);
    assert.ok(status.includes('— ' + circuit + ' |') && status.endsWith(' | PLONK'), status);
    await requireRenderedSvg(page, '#r1cs-svg', 'r1cs');
    await requireRenderedSvg(page, '#pairing-svg', 'pairing');
    const { public: signals, vk } = JSON.parse(await page.locator('#out-vk').textContent());
    const proof = JSON.parse(await page.locator('#out-proof').textContent());
    assert.equal(vk.protocol, 'plonk');
    assert.equal(proof.protocol, 'plonk');
    if (tau) assert.deepEqual(vk.X_2, tau);
    else tau = vk.X_2;
    await inspectExports(page, proof, vk, signals);
    if (circuit === 'factor') {
      await capture('02-plonk', '#status-bar');
      await capture('03-exports', '#local-exports');
    }
    await page.locator('#tab-verifier').click();
    await page.locator('#ext-vk').fill(JSON.stringify(vk));
    await page.locator('#ext-proof').fill(JSON.stringify(proof));
    await page.locator('#ext-pub').fill(JSON.stringify(signals));
    await page.locator('#btn-ext-verify').click();
    await requireStatus(page, '#ext-status', 'pass', /^VERIFIED \(PASS\).*PLONK/);
    await page.locator('#btn-ext-tamper').click();
    await requireStatus(page, '#ext-status', 'fail', /^REJECTED \(FAIL\)/);
    await requireRenderedSvg(page, '#ext-svg', 'pairing');
    console.log("STUDIO_OK PLONK " + circuit + " downloads=4 tamper_public=rejected");
  }
  // Exercise the interactive tamper path with a small circuit.
  await page.locator('#tab-prover').click();
  await page.locator('[data-circuit="cubic"]').click();
  await waitForProof(page, 'pass', /^VERIFIED \(PASS\).*— cubic \|/);
  await page.locator('#btn-tamper').click();
  await waitForProof(page, 'fail', /^REJECTED \(FAIL\).*Wxi/);
  assert.equal(await page.locator('#local-exports').isVisible(), false);
  await capture('04-tamper', '#status-bar');
  if (bundle) {
    const [vk, proof, signals] = await Promise.all(
      ['verification_key.json', 'proof.json', 'public.json']
        .map(file => fs.readFile(path.join(bundle, file), 'utf8')));
    assert.equal(JSON.parse(vk).protocol, 'plonk');
    assert.equal(JSON.parse(signals).length, 3);
    if (ptau) assert.deepEqual(JSON.parse(vk).X_2, tau);
    await page.locator('#tab-verifier').click();
    await page.locator('#ext-vk').fill(vk);
    await page.locator('#ext-proof').fill(proof);
    await page.locator('#ext-pub').fill(signals);
    await page.locator('#btn-ext-verify').click();
    await requireStatus(page, '#ext-status', 'pass', /^VERIFIED \(PASS\).*PLONK/);
    await page.locator('#btn-ext-tamper').click();
    await requireStatus(page, '#ext-status', 'fail', /^REJECTED \(FAIL\)/);
    console.log('STUDIO_OK EdDSA PLONK native bundle verified=true tamper_public=rejected');
  }
  return names.length;
}

async function inspectLab(page, capture = async () => {}) {
  await page.locator('#tab-lab').click();
  for (const [protocol, button, status, frame, signals] of [
    ['groth16', '#run-groth16', /^Cubic verified\. Changed Groth16 point A rejected\./, '05-bls-groth', ['35']],
    ['plonk', '#run-plonk', /^Cubic and factor verified with one SRS\. Both changed Wxi openings rejected\./,
      '06-bls-plonk', ['35', '91']],
  ]) {
    await page.locator(button).click();
    await page.locator('#proof-status[aria-busy="false"]').waitFor();
    await requireStatus(page, '#proof-status', 'pass', status);
    await page.locator('#proof-details > summary').click();
    const result = JSON.parse(await page.locator('#lab-proof').innerText());
    assert.deepEqual(result.map(row => row.public), signals.map(signal => [signal]));
    for (const row of result) {
      assert.equal(row.proof.protocol, protocol);
      assert.equal(row.proof.curve, 'bls12381');
      assert.equal(row.verified, true);
      assert.equal(row.tamperRejected, true);
    }
    if (protocol === 'plonk') {
      assert.deepEqual(result.map(row => row.circuit), ['cubic', 'factor']);
      assert.match(result[0].tauG2, /^[0-9a-f]{192}$/);
      assert.equal(result[0].tauG2, result[1].tauG2);
    }
    await page.locator('#proof-details > summary').click();
    const outputs = page.locator('#proof-exports details');
    assert.equal(await outputs.count(), result.length);
    for (let i = 0; i < result.length; i++) {
      const [source, args] = await outputs.nth(i).locator('pre').allTextContents();
      for (const addr of ['0x0b', '0x0c', '0x0f']) assert.ok(source.includes('staticcall(gas(), ' + addr));
      assert.deepEqual(JSON.parse(args).at(-1), result[i].public);
    }
    await capture(frame, '#panel-lab');
  }
  const slider = page.locator('#sample-count');
  await slider.fill('65');
  assert.equal(await page.locator('#kept').innerText(), '65');
  await page.locator('#run-peerdas').click();
  await page.locator('#cell-status[aria-busy="false"]').waitFor();
  const recovery = /^65 sampled, 63 recovered\. All 128 match byte for byte\. 63-cell attempt rejected\./;
  await requireStatus(page, '#cell-status', 'pass', recovery);
  assert.match(await page.locator('#cell-map').getAttribute('aria-label'), recovery);
  assert.equal(await page.locator('#cell-map > .sampled').count(), 65);
  assert.equal(await page.locator('#cell-map > .restored').count(), 63);
  assert.equal(await page.locator('#cell-map > span').count(), 128);
  assert.match(await page.locator('#cell-checks').innerText(), /commitment verified[\s\S]+both rejected[\s\S]+Blob SHA-256/);
  await capture('07-recover', '#panel-lab');
  await slider.fill('63');
  assert.equal(await page.locator('#kept').innerText(), '63');
  await page.locator('#run-peerdas').click();
  await page.locator('#cell-status[aria-busy="false"]').waitFor();
  await requireStatus(page, '#cell-status', 'fail', /64 to 128/);
  assert.equal(await page.locator('#cell-map > :is(.sampled, .restored)').count(), 0);
  await capture('08-threshold', '#panel-lab');
  const fixtures = path.join(__dirname, 'fixtures/studio');
  await page.locator('#key-curve').selectOption('bls12381');
  await page.locator('#key-protocol').selectOption('plonk');
  await page.locator('#key-file').setInputFiles(path.join(fixtures, 'bls12381-plonk.zkey'));
  await page.locator('#witness-file').setInputFiles(path.join(fixtures, 'bls12381.wtns'));
  await page.locator('#run-key').click();
  await page.locator('#key-status[aria-busy="false"]').waitFor();
  await requireStatus(page, '#key-status', 'pass', /Verified locally/);
  assert.equal(await page.locator('#key-exports pre').count(), 4);
  console.log('STUDIO_OK BLS12-381 Groth16 and shared-SRS PLONK verified; 65/128 byte match; 63 rejected');
}

async function runBrowser(channel, flow) {
  const server = await studioServer();
  const origin = `http://127.0.0.1:${server.address().port}`;
  let browser;
  const issues = {
    console_errors: [], page_errors: [], request_failed: [], non_200: [],
    console_warnings: [], external_requests: [],
  };
  try {
    browser = await chromium.launch({ channel, headless: true });
    console.log(`STUDIO_BROWSER ${channel} ${browser.version()} headless=true`);
    const context = await browser.newContext({
      acceptDownloads: true, viewport: { width: 1280, height: 800 }, deviceScaleFactor: 1,
      serviceWorkers: 'block',
    });
    context.on('console', msg => {
      if (msg.type() === 'error') issues.console_errors.push(msg.text());
      if (msg.type() === 'warning') {
        // Edge opens its own downloads hub in this context after export.
        const internal = [msg.page()?.url(), msg.location().url]
          .some(url => url?.startsWith('edge://downloads-hub/'));
        if (!internal) issues.console_warnings.push(msg.text());
      }
    });
    context.on('weberror', event => issues.page_errors.push(event.error().message));
    context.on('requestfailed', request => issues.request_failed.push(
      `${request.method()} ${request.url()} ${request.failure()?.errorText}`,
    ));
    context.on('response', response => {
      if (response.status() !== 200) issues.non_200.push(`${response.status()} ${response.url()}`);
    });
    await context.route('**/*', route => {
      if (route.request().url().startsWith(origin + '/')) return route.continue();
      issues.external_requests.push(route.request().url());
      return route.abort();
    });
    const page = await context.newPage();
    // Large native-JS proofs can take several minutes in the worker.
    page.setDefaultTimeout(900000);
    await openStudio(page, origin + '/index.html');
    await flow(page);
    for (const [type, events] of Object.entries(issues)) assert.deepEqual(events, [], type);
  } finally {
    try {
      await browser?.close();
    } finally {
      await new Promise((resolve, reject) => server.close(error => error ? reject(error) : resolve()));
      for (const [type, events] of Object.entries(issues)) {
        for (const event of events) console.error(`[${type}] ${event}`);
      }
      console.log('STUDIO_COUNTS ' + Object.entries(issues).map(([type, events]) => `${type}=${events.length}`).join(' '));
    }
  }
}

async function inspectBlsPrecompiles(page) {
  await page.locator('#tab-bls').click();
  await page.locator('#bls-operation').selectOption('15');
  await page.locator('#btn-bls-run').click();
  await requireStatus(page, '#bls-status', 'pass', /Pairing check passed/);
  assert.equal(await page.locator('#bls-output').textContent(), '0x' + '00'.repeat(31) + '01');
  await page.locator('#bls-input').fill('00');
  await page.locator('#btn-bls-run').click();
  await requireStatus(page, '#bls-status', 'fail', /InvalidInput/);
  assert.equal(await page.locator('#bls-output').isVisible(), false);
  await page.locator('#bls-operation').selectOption('17');
  await page.locator('#btn-bls-run').click();
  await requireStatus(page, '#bls-status', 'pass', /Precompile completed/);
  assert.match(await page.locator('#bls-output').textContent(), /^0x[0-9a-f]{512}$/);
  await page.locator('#btn-bls-sign').click();
  await requireStatus(page, '#bls-sign-status', 'pass', /^Aggregate signature verified$/);
  const blsSignatureOutput = await page.locator('#bls-sign-output').textContent();
  assert.match(blsSignatureOutput, /Aggregate signature\n0x[0-9a-f]{192}$/);
  await page.locator('#btn-bls-tamper').click();
  await requireStatus(page, '#bls-sign-status', 'fail', /^Aggregate signature rejected$/);
  assert.equal(await page.locator('#bls-sign-output').textContent(), blsSignatureOutput);
  const fixtures = path.join(__dirname, 'fixtures/studio');
  await page.locator('#key-curve').selectOption('bls12381');
  await page.locator('#key-protocol').selectOption('plonk');
  await page.locator('#key-file').setInputFiles(path.join(fixtures, 'bls12381-plonk.zkey'));
  await page.locator('#witness-file').setInputFiles(path.join(fixtures, 'bls12381.wtns'));
  await page.locator('#run-key').click();
  await page.locator('#key-status[aria-busy="false"]').waitFor();
  await requireStatus(page, '#key-status', 'pass', /Verified locally/);
  assert.equal(await page.locator('#key-exports pre').count(), 4);
  console.log('STUDIO_OK BLS12-381 pairing, map Fp2, aggregate signatures and malformed inputs');
}

async function main() {
  const [channel = 'msedge', ptau, bundle] = process.argv.slice(2);
  assert.ok(['msedge', 'chrome'].includes(channel), 'usage: node demo/studio_browser.js [msedge|chrome] [SRS_FILE [EDDSA_PLONK_BUNDLE]]');
  await runBrowser(channel, async page => {
    await inspectStudio(page);
    const plonkCount = await inspectPlonk(page, ptau, bundle);
    await inspectLab(page);
    await inspectBlsPrecompiles(page);
    console.log('STUDIO_TOTAL groth16=' + circuits.size + ' plonk=' + plonkCount +
      ' downloads=' + ((circuits.size + plonkCount) * 4));
  });
}

module.exports = { runBrowser, requireRenderedSvg, inspectPlonk, inspectLab };
if (require.main === module) main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
