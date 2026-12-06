import unittest
from collections import deque
from typing import Deque


class CooldownTracker:
    """Tracks requests within a sliding 60-second window to enforce RPM limits."""

    def __init__(self, rpm_limit: int):
        if rpm_limit <= 0:
            raise ValueError("rpm_limit must be a positive integer")
        self.rpm_limit = rpm_limit
        self._timestamps: Deque[float] = deque()

    def allow(self, now_sec: float) -> bool:
        """Check if a request at now_sec should be allowed.

        Args:
            now_sec: Current time in seconds (e.g., from time.time()).

        Returns:
            True if the request is allowed, False if it would exceed the RPM limit.
        """
        # Remove timestamps older than 60 seconds
        cutoff = now_sec - 60.0
        while self._timestamps and self._timestamps[0] < cutoff:
            self._timestamps.popleft()

        # Check if we're under the limit
        if len(self._timestamps) < self.rpm_limit:
            self._timestamps.append(now_sec)
            return True
        return False


class TestCooldownTracker(unittest.TestCase):
    """Unit tests for CooldownTracker."""

    def test_normal_allow(self):
        """Test that requests under the limit are allowed."""
        tracker = CooldownTracker(rpm_limit=5)
        for i in range(5):
            self.assertTrue(tracker.allow(now_sec=float(i)))

    def test_exact_limit_reject(self):
        """Test that the request at exactly the limit is rejected."""
        tracker = CooldownTracker(rpm_limit=3)
        for i in range(3):
            tracker.allow(now_sec=float(i))
        # The 4th request should be rejected
        self.assertFalse(tracker.allow(now_sec=3.0))

    def test_window_expiry_recovery(self):
        """Test that old requests expire and allow new ones."""
        tracker = CooldownTracker(rpm_limit=2)
        # Use up the limit
        tracker.allow(now_sec=0.0)
        tracker.allow(now_sec=1.0)
        # Should be rejected
        self.assertFalse(tracker.allow(now_sec=2.0))
        # After 60 seconds, the first request expires
        self.assertTrue(tracker.allow(now_sec=61.0))

    def test_invalid_rpm_limit(self):
        """Test that invalid rpm_limit raises ValueError."""
        with self.assertRaises(ValueError):
            CooldownTracker(rpm_limit=0)
        with self.assertRaises(ValueError):
            CooldownTracker(rpm_limit=-1)


if __name__ == "__main__":
    unittest.main()
