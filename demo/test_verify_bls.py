"""Offline checks for the pinned vector cache."""
import hashlib
import io
import ssl
import tempfile
import unittest
from datetime import datetime, timezone
from http.client import BadStatusLine, IncompleteRead
from pathlib import Path
from unittest.mock import call, patch
from urllib.error import HTTPError, URLError

import verify_bls as bls


def response(data=b"complete", length=None):
    stream = io.BytesIO(data)
    stream.headers = {"Content-Length": str(len(data) if length is None else length)}
    return stream


class Downloads(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.cache = Path(folder.name)
        self.path = self.cache / "vectors"
        self.enterContext(patch.object(bls, "CACHE", self.cache))
        self.open = self.enterContext(patch.object(bls, "urlopen"))
        self.sleep = self.enterContext(patch.object(bls.time, "sleep"))
        self.enterContext(patch.object(bls.random, "uniform", return_value=0.25))

    def fetch(self):
        return bls.download("vectors", "https://example.invalid/vectors",
                            hashlib.sha256(b"complete").hexdigest())

    def test_503_then_success_and_cache_hit(self):
        self.open.side_effect = [HTTPError("url", 503, "", {"Retry-After": "6"}, None), response()]
        self.assertEqual(self.fetch().read_bytes(), b"complete")
        self.sleep.assert_called_once_with(6)
        self.assertEqual(self.fetch(), self.path)
        self.assertEqual(self.open.call_count, 2)

    def test_retry_after_date(self):
        with patch.object(bls.time, "time", return_value=3):
            self.assertEqual(bls.retry_after({"Retry-After": "Thu, 01 Jan 1970 00:00:10 GMT"}), 7)
            self.assertEqual(bls.retry_after({"Retry-After": "invalid"}), 0)

    def test_asctime_is_utc(self):
        for year in (1970, datetime.now(timezone.utc).year):
            date = datetime(year, 1, 1, 0, 0, 10, tzinfo=timezone.utc)
            with self.subTest(year=year), patch.object(bls.time, "time", return_value=date.timestamp() - 7):
                self.assertEqual(bls.retry_after({"Retry-After": date.ctime()}), 7)

    def test_retry_after_bounds(self):
        for header, delay in [("²", 0), ("00004", 4), ("61", 60), ("9" * 5000, 60)]:
            self.assertEqual(bls.retry_after({"Retry-After": header}), delay)
        with patch.object(bls.time, "time", return_value=0):
            self.assertEqual(bls.retry_after({"Retry-After": "Thu, 01 Jan 1970 00:02:00 GMT"}), 60)
        with patch.object(bls, "parsedate_to_datetime", side_effect=OSError(22, "invalid date")):
            self.assertEqual(bls.retry_after({"Retry-After": "bad date"}), 0)

    def test_transport_recovery(self):
        self.open.side_effect = [ssl.SSLEOFError(), BadStatusLine("broken"), response()]
        self.assertEqual(self.fetch().read_bytes(), b"complete")
        self.assertEqual(self.sleep.call_args_list, [call(1.25), call(2.25)])

    def test_backoff_and_truncated_body(self):
        self.open.side_effect = [URLError("reset"), TimeoutError(), IncompleteRead(b"a"),
                                 response(b"part", 8), response()]
        self.assertEqual(self.fetch().read_bytes(), b"complete")
        self.assertEqual(self.sleep.call_args_list, [call(n + .25) for n in (1, 2, 4, 8)])

    def test_transient_http(self):
        self.open.side_effect = [HTTPError("url", n, "", {}, None) for n in (429, 500, 502, 504)] + [response()]
        self.assertEqual(self.fetch().read_bytes(), b"complete")

    def test_404_is_final(self):
        self.open.side_effect = HTTPError("url", 404, "", {}, None)
        with self.assertRaises(HTTPError):
            self.fetch()
        self.sleep.assert_not_called()
        self.assertFalse(list(self.cache.iterdir()))

    def test_mismatched_digest_never_published(self):
        self.open.side_effect = [response(b"bad") for _ in range(5)]
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            self.fetch()
        self.assertEqual(self.open.call_count, 5)
        self.assertFalse(list(self.cache.iterdir()))

    def test_atomic_healing(self):
        self.path.write_bytes(b"stale")
        self.open.side_effect = [response(b"bad"), response()]
        replace = Path.replace

        def publish(temp, target):
            self.assertEqual(temp.parent, self.cache)
            self.assertEqual(target.read_bytes(), b"stale")
            self.assertEqual(temp.read_bytes(), b"complete")
            return replace(temp, target)

        with patch.object(Path, "replace", autospec=True, side_effect=publish) as move:
            self.assertEqual(self.fetch().read_bytes(), b"complete")
            move.assert_called_once()
        self.assertEqual(list(self.cache.iterdir()), [self.path])


if __name__ == "__main__":
    unittest.main()
