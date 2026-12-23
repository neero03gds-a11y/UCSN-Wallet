"""Regression tests for the machine-output gate."""

import unittest

from check_s05 import REQUIRED, evaluate


def sample(cases=REQUIRED):
    events = [[{"event": "test.startedProcess"}]]
    for i, (path, name) in enumerate(sorted(cases)):
        events.extend(
            [
                {"type": "suite", "suite": {"id": i, "path": path}},
                {
                    "type": "testStart",
                    "test": {
                        "id": i,
                        "name": name,
                        "suiteID": i,
                        "metadata": {"skip": False},
                    },
                },
                {
                    "type": "testDone",
                    "testID": i,
                    "skipped": False,
                    "hidden": False,
                    "result": "success",
                },
            ]
        )
    return events + [{"type": "done", "success": True}]


class Gate(unittest.TestCase):
    def test_all(self):
        cases, errors = evaluate(sample())
        self.assertEqual(errors, [])
        self.assertEqual(len(cases), len(REQUIRED))

    def test_green_but_skipped(self):
        events = sample()
        events[3]["skipped"] = True
        self.assertTrue(evaluate(events)[1])

    def test_removed_test(self):
        self.assertTrue(evaluate(sample(sorted(REQUIRED)[1:]))[1])

    def test_truncated(self):
        self.assertTrue(evaluate(sample()[:-1])[1])
        self.assertTrue(evaluate(sample()[:-2] + sample()[-1:])[1])

    def test_failed_or_hidden(self):
        for key, value in (("result", "error"), ("hidden", True)):
            events = sample()
            events[3][key] = value
            self.assertTrue(evaluate(events)[1])

    def test_duplicate(self):
        self.assertTrue(evaluate(sample(list(REQUIRED) * 2))[1])


if __name__ == "__main__":
    unittest.main()
