import unittest
from collections import deque


class cooldown_tracker:
    def __init__(self, rpm_limit: int):
        if rpm_limit <= 0:
            raise ValueError("rpm_limit must be positive")
        self.rpm_limit = rpm_limit
        self._requests = deque()

    def allow(self, now_sec: float) -> bool:
        cutoff = now_sec - 60.0
        while self._requests and self._requests[0] <= cutoff:
            self._requests.popleft()
        if len(self._requests) < self.rpm_limit:
            self._requests.append(now_sec)
            return True
        return False


class TestCooldownTracker(unittest.TestCase):
    def test_normal_allow(self):
        tracker = cooldown_tracker(5)
        self.assertTrue(tracker.allow(100.0))
        self.assertTrue(tracker.allow(100.5))
        self.assertTrue(tracker.allow(101.0))
        self.assertEqual(len(tracker._requests), 3)

    def test_exact_limit_reject(self):
        tracker = cooldown_tracker(2)
        self.assertTrue(tracker.allow(100.0))
        self.assertTrue(tracker.allow(100.5))
        self.assertFalse(tracker.allow(101.0))

    def test_window_expiry_recovery(self):
        tracker = cooldown_tracker(2)
        self.assertTrue(tracker.allow(100.0))
        self.assertTrue(tracker.allow(100.5))
        self.assertFalse(tracker.allow(101.0))
        self.assertTrue(tracker.allow(161.0))

    def test_invalid_rpm_limit(self):
        with self.assertRaises(ValueError):
            cooldown_tracker(0)
        with self.assertRaises(ValueError):
            cooldown_tracker(-5)


if __name__ == "__main__":
    unittest.main()
