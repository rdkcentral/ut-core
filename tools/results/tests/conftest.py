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
"""Shared fixtures for the ut-results tests."""

import copy
import pathlib

import pytest

EXAMPLES = pathlib.Path(__file__).resolve().parent.parent / "examples"


def minimal(**tests_by_suite):
    """Build a valid results mapping; ``tests_by_suite`` maps a suite name
    to a list of ``(test name, status)`` pairs."""
    suites = []
    for suite, tests in tests_by_suite.items():
        suites.append({"name": suite, "level": "L1",
                       "tests": [{"name": n, "status": s, "duration_s": 0.001} for n, s in tests]})
    totals = {"passed": 0, "failed": 0, "skipped": 0, "errors": 0}
    for suite in suites:
        for test in suite["tests"]:
            totals["errors" if test["status"] == "error" else test["status"]] += 1
    return {
        "schema": "test-results/1",
        "run": {"id": "run-1", "started": "2026-12-11T10:15:00Z", "duration_s": 1.0,
                "producer": {"name": "ut-core", "version": "5.2.0", "backend": "cunit"}},
        "totals": totals,
        "suites": suites,
    }


@pytest.fixture
def examples():
    return sorted(EXAMPLES.glob("*.yaml"))


@pytest.fixture
def make():
    return lambda **kw: copy.deepcopy(minimal(**kw))
