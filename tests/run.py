"""Run the tests side by side, several times faster than `python3 -m unittest`.

    python3 tests/run.py [part of a test name ...]
"""

import sys
import time
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


def flat(suite):
    for t in suite:
        yield from flat(t) if isinstance(t, unittest.TestSuite) else [t]


def run(test):
    result, start = unittest.TestResult(), time.time()
    test.run(result)
    bad = result.failures + result.errors
    word = "FAIL" if bad or result.unexpectedSuccesses else "skip" if result.skipped else "ok"
    print(f"{word:<5}{time.time() - start:6.0f} s  {test.id()}", *(text for _, text in bad), sep="\n" if bad else "", flush=True)
    return word


if __name__ == "__main__":
    here = str(Path(__file__).parent)
    tests = [t for t in flat(unittest.defaultTestLoader.discover(here)) if not sys.argv[1:] or any(a in t.id() for a in sys.argv[1:])]
    with ThreadPoolExecutor(max_workers=16) as pool:
        words = list(pool.map(run, tests))
    print(f"{len(words)} tests: " + ", ".join(f"{words.count(w)} {w}" for w in ("ok", "skip", "FAIL")))
    sys.exit("FAIL" in words or not words)
