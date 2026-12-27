"""Offline validation of the committed receipt, including rehashed bad inputs."""
import copy
import unittest

import generate_verification_receipt as receipt


class VerificationReceipt(unittest.TestCase):
    def setUp(self):
        self.data = receipt.read(receipt.RECEIPT)

    def reject(self, rehash=True):
        if rehash:
            self.data.pop("payload_sha256")
            self.data["payload_sha256"] = receipt.digest(self.data)
        with self.assertRaises((ValueError, KeyError)):
            receipt.validate(self.data)

    def test_complete(self):
        receipt.validate(self.data)

    def test_missing_evidence(self):
        self.data["evidence_sha256"].pop("zk-oracle.json")
        self.reject()

    def test_wrong_archive(self):
        self.data["bls12_381"]["sha256"]["setup.txt"] = "0" * 64
        self.reject()

    def test_wrong_classification_with_same_total(self):
        rows = self.data["bls12_381"]
        rows["official"] += 1
        rows["local"] -= 1
        self.reject()

    def test_raw_failed_vector(self):
        rows = [dict(suite=label, passed=True) for label, n in
                (receipt.OFFICIAL | receipt.LOCAL | receipt.REFERENCE).items() for _ in range(n)]
        data = dict(receipt.PINS, cases=rows, total=2048, passed=2048, fulu_total=72, fulu_passed=72)
        self.assertEqual(receipt.oracle(data)["official"], 1359)
        rows[-1]["passed"] = False
        with self.assertRaisesRegex(ValueError, "failed oracle case"):
            receipt.oracle(data)

    def test_missing_reverse(self):
        self.data["interop"]["binary_plonk"][0]["reverse"] = False
        self.reject()

    def test_duplicate_contract(self):
        rows = self.data["evm"]["bls12381"]["contracts"]
        rows[0] = copy.deepcopy(rows[2])
        self.reject()

    def test_wrong_count(self):
        self.data["evm"]["bls12381"]["negative_rejected"] -= 1
        self.reject()

    def test_gas_tampering(self):
        self.data["evm"]["bn128"]["contracts"][0]["verifyGas"] += 7
        self.reject(rehash=False)

    def test_wrong_gas_summary(self):
        self.data["evm"]["bls12381"]["gas_by_protocol"]["plonk"]["verifyGas"]["median"] += 1
        self.reject()

    def test_missing_benchmark_scope(self):
        self.data["benchmark"].pop("scope")
        self.reject()

    def test_missing_rejection(self):
        self.data["peerdas"]["wasm"]["rejected"].pop()
        self.reject()

    def test_bad_payload(self):
        self.data["peerdas"]["native"]["sha256"] = "a" * 64
        self.reject()

    def test_missing_sample(self):
        self.data["benchmark"]["cases"][0]["samples"]["before"].pop()
        self.reject()

    def test_wrong_median(self):
        self.data["benchmark"]["cases"][-1]["median_ms"]["snarkjs"]["prove"] += 1
        self.reject()

    def test_wrong_total(self):
        self.data["benchmark"]["cases"][0]["samples"]["native"][1]["total"] += 1
        self.reject()

    def test_missing_security_boundary(self):
        self.data["safety"].pop()
        self.reject()

    def test_bad_commit(self):
        self.data["source_commit"] = "main"
        self.reject()


if __name__ == "__main__":
    unittest.main()
