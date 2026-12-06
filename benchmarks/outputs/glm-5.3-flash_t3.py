import unittest
from collections import deque


class cooldown_tracker:
    """Rate limiter enforcing a sliding 60-second window.

    Allows at most `rpm_limit` calls within any rolling 60-second window.
    Timestamps are supplied by the caller via `now_sec` (monotonic seconds).
    """

    WINDOW_SEC = 60.0

    def __init__(self, rpm_limit: int):
        if not isinstance(rpm_limit, int) or isinstance(rpm_limit, bool) or rpm_limit <= 0:
            raise ValueError("rpm_limit must be a positive integer")
        self.rpm_limit = rpm_limit
        self._events = deque()

    def allow(self, now_sec: float) -> bool:
        # Evict timestamps older than the sliding window.
        cutoff = now_sec - self.WINDOW_SEC
        while self._events and self._events[0] <= cutoff:
            self._events.popleft()

        if len(self._events) < self.rpm_limit:
            self._events.append(now_sec)
            return True
        return False
