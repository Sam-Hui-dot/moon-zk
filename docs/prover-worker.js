importScripts('./moon-zk.js');

self.onmessage = ({ data: { circuit, params, options } }) => {
  self.postMessage(self.MoonZk.proveCircuit(circuit, params, options));
};
