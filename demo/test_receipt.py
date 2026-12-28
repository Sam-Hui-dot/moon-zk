"""Offline validation of the committed receipt, including rehashed bad inputs."""
import copy
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import generate_verification_receipt as receipt


class VerificationReceipt(unittest.TestCase):
    def setUp(self):
        self.data = receipt.read(receipt.RECEIPT)

    def reject(self, rehash=True, refresh=True):
        if refresh:
            self.data["evidence_sha256"]["z20/benchmark.json"] = receipt.digest(self.data["batch"])
            for path, content in receipt.z19_files(self.data).items():
                self.data["evidence_sha256"][path] = receipt.digest(content)
        if rehash:
            self.data.pop("payload_sha256")
            self.data["payload_sha256"] = receipt.digest(self.data)
        with self.assertRaises((ValueError, KeyError)):
            receipt.validate(self.data)

    def test_complete(self):
        receipt.validate(self.data)

    def test_replay_on_another_branch_and_detached_head(self):
        # Exercise the real CLI and ancestry checks without switching the caller's branch.
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder) / "replay"
            subprocess.run(["git", "clone", "--quiet", "--local", "--no-hardlinks", "--no-checkout",
                            str(receipt.ROOT), str(root)], check=True)
            check = [sys.executable, "demo/generate_verification_receipt.py", "--check",
                     "--output", str(receipt.RECEIPT)]
            for switch in (["-b", "receipt-replay"], ["--detach"]):
                subprocess.run(["git", "checkout", "--quiet", *switch, "HEAD"], cwd=root, check=True)
                # Before the first source commit, the measured index contains the
                # implementation. Reproduce that index in the disposable clone.
                if switch[0] == "-b" and receipt.command("git", "rev-parse", "HEAD") == receipt.Z19:
                    # Install byte-preserving rules before applying the source patch.
                    attrs = "demo/circom/.gitattributes"
                    for paths in ([attrs], [".", ":(exclude)" + attrs]):
                        patch = subprocess.check_output(["git", "diff", "--cached", "--binary", "--", *paths],
                                                        cwd=receipt.ROOT)
                        subprocess.run(["git", "apply", "--index", "--whitespace=nowarn"], input=patch,
                                       cwd=root, check=True)
                subprocess.run(check, cwd=root, check=True, stdout=subprocess.PIPE)
            with (root / "README.md").open("a", encoding="utf-8") as stream:
                stream.write("\nRelease notes\n")
            subprocess.run(check, cwd=root, check=True, stdout=subprocess.PIPE)
            with (root / "web/bridge.mbt").open("a", encoding="utf-8") as stream:
                stream.write("\n// source drift\n")
            failed = subprocess.run(check, cwd=root, capture_output=True, text=True)
            self.assertNotEqual(failed.returncode, 0)
            self.assertIn("checkout differs from receipt source", failed.stderr)

    def test_only_module_version_can_change(self):
        original = 'version = "0.8.1"\nimport { "example@1.0.0" }'
        normalize = receipt.module_without_version
        self.assertEqual(normalize(original), normalize(original.replace("0.8.1", "0.8.2")))
        self.assertNotEqual(normalize(original), normalize(original.replace("1.0.0", "2.0.0")))

    def test_only_ci_consumer_version_can_change(self):
        original = '  "Sam-Hui-dot/moon-zk@0.8.1",\n  "example@1.0.0",\n  timeout-minutes: 30'
        normalize = receipt.ci_without_version
        bumped = original.replace("0.8.1", "0.9.0")
        self.assertEqual(normalize(original), normalize(bumped))
        for old, new in [("1.0.0", "2.0.0"), ("30", "60"), ('",', '"'), ("  ", " ")]:
            self.assertNotEqual(normalize(original), normalize(bumped.replace(old, new)))
        for bad in ("", "0.9", "0x9x0", "0.9.0-rc1"):
            with self.assertRaises(ValueError):
                normalize(original.replace("0.8.1", bad))
        with self.assertRaises(ValueError):
            normalize(bumped + "\n" + original)

    def test_empty_branch(self):
        self.data["branch"] = ""
        self.reject()

    def test_tool_path(self):
        self.data["versions"]["moonc"] += r" D:\tools\moonc.exe"
        self.reject()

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

    def test_circom_wrong_compiler(self):
        self.data["circom"]["sha256"] = "0" * 64
        self.reject()

    def test_missing_circom_case(self):
        self.data["circom"]["cases"].pop()
        self.reject()

    def test_circom_wrong_prime(self):
        self.data["circom"]["cases"][-1]["curve"] = "bn128"
        self.reject()

    def test_circom_mismatched_witness(self):
        self.data["circom"]["cases"][1]["witness_sha256"] = "0" * 64
        self.reject()

    def test_circom_unbound_signal(self):
        self.data["circom"]["cases"][0]["public"][-1] = "0"
        self.reject()

    def test_circom_no_reverse(self):
        self.data["circom"]["cases"][2]["reverse"] = False
        self.reject()

    def test_circom_missing_negative(self):
        self.data["circom"]["cases"][-1]["evm"]["negativeRejected"] -= 1
        self.reject()

    def test_z19_missing_round(self):
        self.data["z19"]["cases"][1]["samples"]["native"].pop()
        self.reject()

    def test_z19_bad_baseline(self):
        self.data["z19"]["baseline_commit"] = receipt.BASE
        self.reject()

    def test_z19_wrong_median(self):
        self.data["z19"]["cases"][0]["median_ms"]["before"]["wall"] += 1
        self.reject()

    def test_z19_bad_wall_time(self):
        self.data["z19"]["cases"][0]["samples"]["native"][0]["wall"] = 1
        self.reject()

    def test_z19_missing_subgroup(self):
        self.data["profiles"]["base"]["bls_poseidon_merkle_d8-groth16.zkey"]["stages"]["g1"] = 0
        self.reject()

    def test_z19_missing_ablation(self):
        self.data["ablation"].pop("bn128-groth16-group")
        self.reject()

    def test_z19_mixed_proof(self):
        self.data["profiles"]["z19"]["poseidon_merkle_d8-plonk.zkey"]["sha256"] = "c" * 64
        self.reject()

    def test_z19_evidence_digest(self):
        self.data["evidence_sha256"]["z19/circom.json"] = "f" * 64
        self.reject(refresh=False)
    def test_z19_wrong_domain(self):
        self.data["z19"]["cases"][0]["domain"] *= 2
        self.reject()

    def test_z19_wrong_runtime(self):
        self.data["z19"]["node"] = "v0"
        self.reject()

    def test_circom_missing_native_r1cs(self):
        self.data["circom"]["cases"][0]["native_r1cs"] = False
        self.reject()

    def test_circom_missing_witness_failure(self):
        self.data["circom"]["invalid_witness_rejected"].pop()
        self.reject()

    def test_different_fixed_binary(self):
        self.data["fixed_comparison"]["native_sha256"] = "0"*64
        self.data["evidence_sha256"]["z20/fixed.json"] = receipt.digest(self.data["fixed_comparison"])
        self.reject()

    def test_upstream_hash(self):
        self.data["zk_kit"]["license_sha256"]["LICENSE"] = "0"*64
        self.reject()

    def test_upstream_dependency(self):
        self.data["zk_kit"]["files"]["packages/utils/src/safe-comparators.circom"]["includes"].clear()
        self.reject()

    def test_replaced_license(self):
        self.data["circom"]["zk_kit"]["local_license"] = "GPL-3.0"
        self.reject()

    def test_nonlocal_dependency(self):
        self.data["circom"]["zk_kit"]["local"]["bitify.circom"]["includes"].append("circomlib/bitify.circom")
        self.reject()

    def test_wrong_template_hash(self):
        self.data["circom"]["zk_kit"]["files"]["packages/utils/src/unpack-element.circom"] = "0"*64
        self.reject()

    def test_kit_batch_key(self):
        self.data["batch"]["cases"][-1]["key_sha256"] = "0"*64
        self.reject()

    def test_missing_bound(self):
        self.data["circom"]["bound_rejected"].pop()
        self.reject()

    def test_upstream_pin(self):
        self.data["zk_kit"]["commit"] = "0"*40
        self.reject()

    def test_duplicate_witness(self):
        witnesses = self.data["batch"]["cases"][0]["witness_sha256"]
        witnesses[1] = witnesses[0]
        self.reject()

    def test_missed_batch(self):
        self.data["batch"]["cases"][1]["samples"]["native_5"].pop()
        self.reject()

    def test_unverified_batch_member(self):
        self.data["batch"]["cases"][2]["samples"]["native_5"][2]["rows"][3]["verified"] = False
        self.reject()

    def test_cross_verification(self):
        self.data["batch"]["cases"][2]["cross_rejections"] = 24
        self.reject()

    def test_wrong_batch_total(self):
        self.data["batch"]["cases"][0]["samples"]["snarkjs_5"][0]["per_proof"] *= 5
        self.reject()

    def test_wrong_batch_median(self):
        self.data["batch"]["cases"][0]["median_ms"]["native_5"]["per_proof"] += 1
        self.reject()

    def test_bad_commit(self):
        self.data["source_commit"] = "main"
        self.reject()


if __name__ == "__main__":
    unittest.main()
