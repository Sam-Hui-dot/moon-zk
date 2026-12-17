const assert = require('node:assert/strict');
const path = require('node:path');
const { runBrowser, requireRenderedSvg, inspectPlonk, inspectLab } = require('./studio_browser.js');

async function main() {
  const directory = process.argv[2];
  assert.ok(directory, 'Run python3 demo/make_demo_gif.py to capture and assemble the demo.');
  await runBrowser('msedge', async page => {
    async function capture(name, anchor) {
      await page.locator(anchor).evaluate((element, exportView) => {
        const top = window.scrollY + element.getBoundingClientRect().top;
        window.scrollTo(0, exportView ? Math.max(0, top - 340) : 0);
        document.activeElement?.blur();
      }, name === '03-exports');
      await page.mouse.move(1278, 798);
      await page.screenshot({ path: path.join(directory, name + '.png'), animations: 'disabled' });
    }

    await requireRenderedSvg(page, '#pairing-svg', 'pairing');
    await requireRenderedSvg(page, '#r1cs-svg', 'r1cs');
    await capture('01-groth', '#status-bar');
    await inspectPlonk(page, undefined, undefined, capture);
    await inspectLab(page, capture);
  });
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
