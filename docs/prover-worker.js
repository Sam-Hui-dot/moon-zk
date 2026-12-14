importScripts('./moon-zk.js');

self.onmessage = ({ data: { demo, count, circuit, params, options } }) => {
  const zk = self.MoonZk;
  try {
    switch (demo) {
      case 'groth16': return self.postMessage(zk.blsGroth16Demo());
      case 'plonk': return self.postMessage(zk.blsPlonkDemo());
      case 'peerdas': return self.postMessage(zk.peerDasDemo(count));
      default: self.postMessage(zk.proveCircuit(circuit, params, options));
    }
  } catch (error) {
    self.postMessage({ ok: false, error: String(error) });
  }
};
