importScripts('./moon-zk.js');

self.onmessage = ({ data: { demo, count, circuit, params, options, curve, protocol, zkey, wtns } }) => {
  const zk = self.MoonZk;
  try {
    switch (demo) {
      case 'groth16': return self.postMessage(zk.blsGroth16Demo());
      case 'plonk': return self.postMessage(zk.blsPlonkDemo());
      case 'peerdas': return self.postMessage(zk.peerDasDemo(count));
      case 'proveZkey': {
        if (!(zkey instanceof Uint8Array) || !(wtns instanceof Uint8Array)) throw new Error('Select both binary files');
        const result = zk.proveZkey(curve, protocol, zkey, wtns);
        if (result.ok && !result.verified) throw new Error('Proof rejected by local verifier');
        return self.postMessage(result);
      }
      case undefined: return self.postMessage(zk.proveCircuit(circuit, params, options));
      default: throw new Error("Unknown Worker operation");
    }
  } catch (error) {
    self.postMessage({ ok: false, error: String(error) });
  } finally {
    if (demo === "proveZkey" && wtns instanceof Uint8Array) wtns.fill(0);
  }
};
