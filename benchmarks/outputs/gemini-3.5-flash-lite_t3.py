from collections import deque
import unittest


class cooldown_tracker:
    """Tracks rate limits using a sliding 60-second window based on RPM (Requests Per Minute)."""

    def __init__(self, rpm_limit: int):
        if not isinstance(rpm_limit, int) or rpm_limit <= 0:
            raise ValueError("rpm_limit must be a positive integer.")
        self.rpm_limit = rpm_limit
        self.timestamps: deque[float] = deque()

    def allow(self, now_sec: float) -> bool:
        window_start = now_sec - 60.0

        # Remove timestamps older than the sliding 60-second window
        while self.timestamps and self.timestamps[0] <= window_start:
            self.timestamps.popleft()

        # Check if we are within the limit
        if len(self.timestamps) < self.rpm_limit:
            self.timestamps.append(now_sec)
            return True

        return False


class TestCooldownTracker(unittest.TestCase):

    def test_normal_allow(self):
        """Test that requests within the limit are allowed."""
        tracker = cooldown_tracker(rpm_limit=3)
        self.assertTrue(tracker.allow(10.0))
        self.assertTrue(tracker.allow(20.0))
        self.assertTrue(tracker.allow(30.0))
        self.assertEqual(len(tracker.timestamps), 3)

    def test_exact_limit_reject(self):
        """Test that requests exceeding the limit in the window are rejected."""
        tracker = cooldown_tracker(rpm_limit=2)
        self.assertTrue(tracker.allow(10.0))
        self.assertTrue(tracker.allow(15.0))
        # 3rd request at the same or close timestamp should be rejected
        self.assertFalse(tracker.allow(20.0))

    def test_window_expiry_recovery(self):
        """Test that old requests expire past the 60-second window, allowing new ones."""
        tracker = cooldown_tracker(rpm_limit=1)
        self.assertTrue(tracker.allow(10.0))
        # Immediate next request rejected
        self.assertFalse(tracker.allow(20.0))
        # Request after 60 seconds have elapsed should be allowed (strictly greater than 10.0 + 60.0)
        self.assertTrue(tracker.allow(70.1))

    def test_invalid_rpm_limit(self):
        """Test that non-positive or invalid rpm_limit raises ValueError."""
        with self.assertRaises(ValueError):
            cooldown_tracker(rpm_limit=0)
        with self.assertRaises(ValueError):
            cooldown_tracker(rpm_limit=-5)


if __name__ == "__main__":
    unittest.main()
