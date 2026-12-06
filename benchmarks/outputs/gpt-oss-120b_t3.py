import unittest
import collections
from typing import Deque


class cooldown_tracker:
    """
    Tracks events to enforce a maximum number of calls (rpm_limit) within any
    sliding 60‑second window.
    """

    def __init__(self, rpm_limit: int):
        if not isinstance(rpm_limit, int) or rpm_limit <= 0:
            raise ValueError("rpm_limit must be a positive integer")
        self.rpm_limit = rpm_limit
        self._times: Deque[float] = collections.deque()

    def allow(self, now_sec: float) -> bool:
        """
        Returns True if a new event at `now_sec` is allowed under the rate limit,
        otherwise False. The method also records the event when allowed.
        """
        # Remove timestamps older than the sliding window (now_sec - 60)
        cutoff = now_sec - 60.0
        while self._times and self._times[0] <= cutoff:
            self._times.popleft()

        if len(self._times) < self.rpm_limit:
            self._times.append(now_sec)
            return True
        return False


class TestCooldownTracker(unittest.TestCase):
    def test_normal_allow(self):
        """Calls below the limit should all be allowed."""
        tracker = cooldown_tracker(rpm_limit=5)
        for t in range(5):
            self.assertTrue(tracker.allow(t), f"allow({t}) should be True")

    def test_exact_limit_reject(self):
        """The call that would exceed the limit must be rejected."""
        tracker = cooldown_tracker(rpm_limit=5)
        for t in range(5):
            self.assertTrue(tracker.allow(t))
        # Sixth call within the same 60‑second window should be rejected
        self.assertFalse(tracker.allow(5), "allow(5) should be False (limit reached)")

    def test_window_expiry_recovery(self):
        """After the oldest event falls out of the 60‑second window, new calls are allowed."""
        tracker = cooldown_tracker(rpm_limit=5)
        for t in range(5):
            self.assertTrue(tracker.allow(t))
        # At time 61 seconds, the event at t=0 is out of the window
        self.assertTrue(tracker.allow(61), "allow(61) should be True after window expiry")

    def test_invalid_rpm_limit(self):
        """Creating a tracker with non‑positive rpm_limit must raise ValueError."""
        with self.assertRaises(ValueError):
            cooldown_tracker(rpm_limit=0)
        with self.assertRaises(ValueError):
            cooldown_tracker(rpm_limit=-3)


if __name__ == "__main__":
    unittest.main()
