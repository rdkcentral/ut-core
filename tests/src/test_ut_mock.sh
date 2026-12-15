#!/bin/bash

# *
# * If not stated otherwise in this file or this component's LICENSE file the
# * following copyright and licenses apply:
# *
# * Copyright 2023 RDK Management
# *
# * Licensed under the Apache License, Version 2.0 (the "License");
# * you may not use this file except in compliance with the License.
# * You may obtain a copy of the License at
# *
# * http://www.apache.org/licenses/LICENSE-2.0
# *
# * Unless required by applicable law or agreed to in writing, software
# * distributed under the License is distributed on an "AS IS" BASIS,
# * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# * See the License for the specific language governing permissions and
# * limitations under the License.
# *

# Checks the FFF mocking example (c_source/ut_test_mock.c) through the real
# test binary: met expectations pass and exit 0; with UT_MOCK_EXAMPLE_UNMET
# set, every unmet expectation is a CUnit test failure and the run exits
# non-zero, in basic and automated mode. Run from the bin directory.

cd "$(dirname "$0")"

EXPECTED_UNMET=14
failures=0

check() {
    local description="$1"
    shift
    if "$@"; then
        echo "PASS: ${description}"
    else
        echo "FAIL: ${description}"
        failures=$((failures + 1))
    fi
}

# Failed-test count from the CUnit "Run Summary" tests row (Failed column)
failed_tests() {
    sed 's/\x1b\[[0-9;]*m//g' "$1" | awk '$1 == "tests" { print $5; exit }'
}

OUT_OK="$(mktemp)"
OUT_UNMET="$(mktemp)"
OUT_AUTO="$(mktemp)"
trap 'rm -f "${OUT_OK}" "${OUT_UNMET}" "${OUT_AUTO}"' EXIT

./run.sh -b > "${OUT_OK}" 2>&1
STATUS_OK=$?
check "met expectations exit 0" test "${STATUS_OK}" -eq 0
check "mock suite ran" grep -q "Running Suite : .*\[L1 ut-core FFF mock\]" "${OUT_OK}"
check "no failed tests" test "$(failed_tests "${OUT_OK}")" = "0"
check "unmet suite not registered by default" \
    bash -c "! grep -q 'FFF mock unmet' '${OUT_OK}'"

UT_MOCK_EXAMPLE_UNMET=1 ./run.sh -b > "${OUT_UNMET}" 2>&1
STATUS_UNMET=$?
check "unmet expectations exit non-zero" test "${STATUS_UNMET}" -ne 0
check "all ${EXPECTED_UNMET} unmet tests fail in CUnit" \
    test "$(failed_tests "${OUT_UNMET}")" = "${EXPECTED_UNMET}"
check "every failure is in the unmet suite" \
    test "$(grep -c 'Suite \[L1 ut-core FFF mock unmet\], Test .* had failures' "${OUT_UNMET}")" -eq "${EXPECTED_UNMET}"

UT_MOCK_EXAMPLE_UNMET=1 ./run.sh -a > "${OUT_AUTO}" 2>&1
STATUS_AUTO=$?
check "automated mode exits non-zero on unmet expectations" test "${STATUS_AUTO}" -ne 0

if [ "${failures}" -ne 0 ]; then
    echo "test_ut_mock.sh: ${failures} check(s) failed"
    exit 1
fi
echo "test_ut_mock.sh: all checks passed"
