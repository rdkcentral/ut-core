#!/usr/bin/env python3
# /*
#  * If not stated otherwise in this file or this component's LICENSE file the
#  * following copyright and licenses apply:
#  *
#  * Copyright 2026 RDK Management
#  *
#  * Licensed under the Apache License, Version 2.0 (the "License");
#  * you may not use this file except in compliance with the License.
#  * You may obtain a copy of the License at
#  *
#  * http://www.apache.org/licenses/LICENSE-2.0
#  *
#  * Unless required by applicable law or agreed to in writing, software
#  * distributed under the License is distributed on an "AS IS" BASIS,
#  * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  * See the License for the specific language governing permissions and
#  * limitations under the License.
#  */
"""Check the -r files written by the CUnit and GoogleTest builds.

Usage: check_results.py <cunit-pair.yaml> <gtest-pair.yaml> [<ut-test.yaml> ...]

The pair files come from the same tests (src/ut_results_pair.c) built for
each backend. They must be valid test-results/1 and differ only in
run.producer.backend, timings and the assertion text each framework
writes (message). Further files only have to be valid.
"""

import copy
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / "tools" / "results" / "src"))

from ut_results import load_file


def comparable(document):
    """Drop what may differ between backends: ids, times, backend, text."""
    document = copy.deepcopy(document)
    for key in ("id", "started", "duration_s"):
        document["run"].pop(key)
    document["run"]["producer"].pop("backend")
    for suite in document["suites"]:
        for test in suite["tests"]:
            test.pop("duration_s")
            test.pop("message", None)
    return document


def tests_by_name(document):
    return {f"{s['name']}/{t['name']}": t for s in document["suites"] for t in s["tests"]}


def main(argv):
    cunit, gtest = load_file(argv[1]), load_file(argv[2])
    problems = []

    def expect(condition, text):
        if not condition:
            problems.append(text)

    expect(cunit["run"]["producer"]["backend"] == "cunit", "first file is not from the CUnit build")
    expect(gtest["run"]["producer"]["backend"] == "gtest", "second file is not from the GoogleTest build")
    expect(comparable(cunit) == comparable(gtest), "files differ beyond backend, timings and messages")
    expect(cunit["totals"] == {"passed": 2, "failed": 2, "skipped": 1, "errors": 0},
           f"unexpected totals {cunit['totals']}")

    for document in (cunit, gtest):
        backend = document["run"]["producer"]["backend"]
        tests = tests_by_name(document)
        twice = tests["ResultsL1/FailsTwice"]
        expect(len(twice.get("message", "").splitlines()) >= 2,
               f"{backend}: FailsTwice should carry one message line per failed assertion")
        expect(twice.get("location", "").endswith(".c:" + twice.get("location", ":").rsplit(":", 1)[1]),
               f"{backend}: FailsTwice has no file:line location")
        expect(tests["ResultsL2/TakesTime"]["duration_s"] >= 0.015,
               f"{backend}: TakesTime duration {tests['ResultsL2/TakesTime']['duration_s']} is not real")
        expect(tests["ResultsL3/Disabled"]["status"] == "skipped", f"{backend}: disabled suite not skipped")
        levels = [s["level"] for s in document["suites"]]
        expect(levels == ["L1", "L2", "L3"], f"{backend}: levels {levels}")
        expect("test_kvp.yaml" in document["run"].get("profile", ""), f"{backend}: profile not recorded")

    for name in argv[3:]:
        load_file(name)

    for problem in problems:
        print(f"FAIL: {problem}")
    if not problems:
        print(f"PASS: {len(argv) - 1} results files valid; CUnit and GoogleTest files match")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
