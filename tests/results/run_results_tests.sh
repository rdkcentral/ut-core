#!/bin/bash

# *
# * If not stated otherwise in this file or this component's LICENSE file the
# * following copyright and licenses apply:
# *
# * Copyright 2026 RDK Management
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


# Builds the CUnit and GoogleTest variants in turn and checks the -r
# results file each writes (docs/results-schema.md):
#   - ut-results-test (src/ut_results_pair.c) gives the same file from both
#     backends, apart from backend, timings and assertion text, with a
#     failed suite set-up reported as an error, and a failed suite cleanup
#     (TearDownTestSuite()) as a "Suite cleanup" error, in -b and -a modes;
#   - a results stream whose earlier write failed is never published
#     (preload/stream_error.c);
#   - the file is created 0644 whatever the umask allows, run.id differs
#     between runs, and run.profile lists each -p;
#   - GoogleTest console mode keeps every suite run, not just the last;
#   - the exit code is nonzero when a test failed or errored, or the -r
#     file couldn't be written, and 0 only on a clean run: -b, -a, -c,
#     with and without a results file; a console session that only lists
#     tests exits 0; with GTEST_REPEAT a failure in any repeat fails -b and -a;
#   - CUnit runs and reports more than 100 suites, every failed init and
#     cleanup among them included;
#   - a failed GoogleTest global Environment::SetUp() or TearDown() is a
#     "Global/Global setup" or "Global/Global teardown" error;
#   - ut-test, ut-core's own suite, writes a valid file with its usual totals;
#   - old command lines without -r (-a, -t, -l, -p, -d, -e) still work and
#     write the results file by default beside the log, or in $XTS_RUN_DIR;
#     --no-results writes none; a folder that can't be written only warns;
#     CUnit's JUnit XML carries real test times.
# Needs python3 with PyYAML. Usage: tests/results/run_results_tests.sh
# Build output goes to tests/results/out/*.log.

# pass() always succeeds, so "check && pass || fail" is a safe if-then-else.
# shellcheck disable=SC2015
set -u
MY_DIR="$(cd "$(dirname "$0")" && pwd)"
UT_CORE_DIR="$(cd "${MY_DIR}/../.." && pwd)"
OUT="${MY_DIR}/out"
FAILED=0

rm -rf "${OUT}" && mkdir -p "${OUT}"
OUT="$(realpath "${OUT}")"
export LD_LIBRARY_PATH="${UT_CORE_DIR}/framework/ut-control/build/linux/lib:${UT_CORE_DIR}/build/linux/cpp_libs/lib:${LD_LIBRARY_PATH:-}"

fail() { echo "FAIL: $*"; FAILED=1; }
pass() { echo "PASS: $*"; }

expect_totals() {   # file passed failed skipped errors
    python3 - "$@" <<'PY' || return 1
import sys, yaml
totals = yaml.safe_load(open(sys.argv[1]))["totals"]
want = dict(zip(("passed", "failed", "skipped", "errors"), map(int, sys.argv[2:6])))
if totals != want:
    sys.exit(f"{sys.argv[1]}: totals {totals}, expected {want}")
PY
}

build_variant() {
    local variant=$1 log="${OUT}/build-$1.log"
    ( make -C "${UT_CORE_DIR}" clean TARGET=linux
      make -C "${UT_CORE_DIR}/tests" clean TARGET=linux
      make -C "${MY_DIR}" clean
      make -C "${UT_CORE_DIR}/tests" framework VARIANT="${variant}"
      make -C "${MY_DIR}" build VARIANT="${variant}" ) > "${log}" 2>&1
}

# The LD_PRELOAD shim that sets a write error on the results stream.
SHIM="${OUT}/stream_error.so"
if ! cc -shared -fPIC -o "${SHIM}" "${MY_DIR}/preload/stream_error.c" -ldl > "${OUT}/build-shim.log" 2>&1; then
    fail "stream_error.so build failed, see ${OUT}/build-shim.log"
fi

for variant in C CPP; do
    lower=$(echo "${variant}" | tr '[:upper:]' '[:lower:]')
    if ! build_variant "${variant}"; then
        fail "${variant} build failed, see ${OUT}/build-${variant}.log"
        continue
    fi
    pair="${MY_DIR}/build/bin/ut-results-test"
    suite_dir="${UT_CORE_DIR}/tests/build/bin"
    run_log="${OUT}/run-${variant}.log"

    # The paired tests: group 3 disabled, so ResultsL3 is skipped. Run with
    # umask 000 so the file mode shows what the writer asked for.
    ( umask 000; "${pair}" -b -d 3 -l "${OUT}" -p "${UT_CORE_DIR}/tests/src/assets/test_kvp.yaml" \
        -p "${UT_CORE_DIR}/tests/src/assets/config-test.yaml" \
        -r "${OUT}/pair-${lower}.yaml" ) >> "${run_log}" 2>&1
    [ -f "${OUT}/pair-${lower}.yaml" ] && pass "${variant}: -r wrote pair-${lower}.yaml" \
        || fail "${variant}: -r wrote no file"
    mode=$(stat -c %a "${OUT}/pair-${lower}.yaml" 2>/dev/null)
    [ "${mode}" = 644 ] && pass "${variant}: results file created 0644" \
        || fail "${variant}: results file mode ${mode}, expected 644"
    # Something already at the results path, a symlink included, is
    # replaced, never followed: the file it points at is left as it was.
    echo keep > "${OUT}/victim-${lower}"
    ln -sf "${OUT}/victim-${lower}" "${OUT}/linked-${lower}.yaml"
    "${pair}" -b -d 3 -r "${OUT}/linked-${lower}.yaml" >> "${run_log}" 2>&1
    if [ "$(cat "${OUT}/victim-${lower}")" = keep ] && [ ! -L "${OUT}/linked-${lower}.yaml" ] \
        && expect_totals "${OUT}/linked-${lower}.yaml" 3 2 1 2; then
        pass "${variant}: a symlink at the results path is replaced, not followed"
    else
        fail "${variant}: a symlink at the results path was followed or not replaced"
    fi
    compgen -G "${OUT}/linked-${lower}.yaml.*" > /dev/null && fail "${variant}: temporary results file left behind"
    "${pair}" -b -d 3 --results "${OUT}/pair-long-${lower}.yaml" >> "${run_log}" 2>&1
    [ -f "${OUT}/pair-long-${lower}.yaml" ] && pass "${variant}: --results works" \
        || fail "${variant}: --results wrote no file"

    # Automated mode (-a) records the failed suite cleanup too.
    mkdir -p "${OUT}/auto-${lower}"
    "${pair}" -a -d 3 -l "${OUT}/auto-${lower}" -r "${OUT}/auto-${lower}.yaml" >> "${run_log}" 2>&1
    expect_totals "${OUT}/auto-${lower}.yaml" 3 2 1 2 \
        && pass "${variant}: -a reports the failed suite cleanup as an error" \
        || fail "${variant}: -a results totals"

    # A write that failed earlier on the results stream (its error flag set,
    # a later fflush succeeding) must fail the -r run and publish nothing.
    if [ -f "${SHIM}" ]; then
        werr="${OUT}/write-error-${lower}.yaml"
        out=$(UT_STREAM_ERROR_PATH="${werr}." LD_PRELOAD="${SHIM}" "${pair}" -b -d 1 -d 3 -r "${werr}" 2>&1); got=$?
        echo "${out}" >> "${run_log}"
        if ! grep -q "stream_error: error set on ${werr}\." <<< "${out}"; then
            fail "${variant}: write-error shim never reached the results stream"
        elif [ "${got}" != 0 ] && [ ! -e "${werr}" ] && ! compgen -G "${werr}.*" > /dev/null; then
            pass "${variant}: a failed earlier write fails the run and publishes no file"
        else
            fail "${variant}: a failed earlier write: exit ${got}, file published or temp left"
        fi
    fi

    # Exit codes: nonzero when any test failed or errored (ResultsL1 fails,
    # ResultsSetup errors, ResultsCleanup's cleanup fails), 0 only on a
    # clean run (-d 1 -d 3 leaves only ResultsL2, which passes). Above, a
    # write error on a clean run already had to exit nonzero.
    expect_exit() {   # expected-exit description command...
        local want=$1 what=$2 got
        shift 2
        "$@" >> "${run_log}" 2>&1; got=$?
        if { [ "${want}" = 0 ] && [ "${got}" = 0 ]; } || { [ "${want}" != 0 ] && [ "${got}" != 0 ]; }; then
            pass "${variant}: exit ${got} for ${what}"
        else
            fail "${variant}: exit ${got} for ${what}, expected ${want}"
        fi
    }
    expect_exit 1 "-b with failures" "${pair}" -b -d 3 -r "${OUT}/exit-fail-${lower}.yaml"
    expect_exit 0 "-b clean run" "${pair}" -b -d 1 -d 3 -r "${OUT}/exit-clean-${lower}.yaml"
    expect_exit 1 "-b with failures, --no-results" "${pair}" -b -d 3 --no-results
    expect_exit 1 "-a with failures" "${pair}" -a -d 3 -l "${OUT}/auto-${lower}" --no-results
    expect_exit 0 "-a clean run" "${pair}" -a -d 1 -d 3 -l "${OUT}/auto-${lower}" --no-results
    expect_exit 1 "-c run all" sh -c "printf 'R\nQ\n' | timeout 60 '${pair}' -c --no-results"
    expect_exit 0 "-c list only" sh -c "printf 'L\nQ\n' | timeout 60 '${pair}' -c --no-results"
    if [ "${variant}" = CPP ]; then
        expect_exit 0 "-c ran only the passing suite" \
            sh -c "printf 'S\n2\nR\nM\nQ\n' | timeout 60 '${pair}' -c --no-results"
        # GTEST_REPEAT=2: TakesTime fails, then passes. The file holds the
        # last run, but the earlier failure still fails -b and -a.
        RESULTS_FAIL_FIRST=1 GTEST_REPEAT=2 "${pair}" -b -d 1 -d 3 -r "${OUT}/repeat-${lower}.yaml" >> "${run_log}" 2>&1; got=$?
        if [ "${got}" != 0 ] && expect_totals "${OUT}/repeat-${lower}.yaml" 1 0 6 0; then
            pass "CPP: exit ${got} for -b when an earlier repeat failed"
        else
            fail "CPP: exit ${got} for -b when an earlier repeat failed, expected nonzero"
        fi
        expect_exit 1 "-a when an earlier repeat failed" env RESULTS_FAIL_FIRST=1 GTEST_REPEAT=2 \
            "${pair}" -a -d 1 -d 3 -l "${OUT}/auto-${lower}" --no-results
    fi

    # ut-core's own suite, with -r added to its usual command line.
    ( cd "${suite_dir}" && LD_LIBRARY_PATH="${suite_dir}:${LD_LIBRARY_PATH}" ./ut-test -b -l "${OUT}" -p ./assets/test_kvp.yaml -p assets/config-test.yaml \
        -p assets/5d.yaml -r "${OUT}/ut-test-${lower}.yaml" ) >> "${run_log}" 2>&1
    if [ "${variant}" = C ]; then
        expect_totals "${OUT}/ut-test-${lower}.yaml" 27 0 0 0 && pass "C: ut-test totals 27 passed" \
            || fail "C: ut-test totals"
    else
        expect_totals "${OUT}/ut-test-${lower}.yaml" 41 3 2 0 && pass "CPP: ut-test totals 41/3/2" \
            || fail "CPP: ut-test totals"
    fi

    # Old command lines, no -r: they run as before, plus the results file
    # by default, beside the log.
    legacy="${OUT}/legacy-${lower}"
    mkdir -p "${legacy}"
    "${pair}" -a -l "${legacy}" -p "${UT_CORE_DIR}/tests/src/assets/test_kvp.yaml" -d 3 >> "${run_log}" 2>&1
    "${pair}" -t -l "${legacy}" -e 1 >> "${run_log}" 2>&1
    if ! compgen -G "${legacy}/*.xml" > /dev/null; then
        fail "${variant}: -a wrote no JUnit XML"
    elif [ ! -f "${legacy}/ut-results-test-results.yaml" ]; then
        fail "${variant}: a run without -r wrote no default results file beside the log"
    else
        pass "${variant}: -a, -t, -l, -p, -d, -e without -r unchanged, plus the default results file"
    fi

    # Under xts the default goes to $XTS_RUN_DIR; --no-results writes none.
    rundir="${OUT}/xts-run-${lower}"
    norun="${OUT}/no-results-${lower}"
    mkdir -p "${rundir}" "${norun}"
    XTS_RUN_DIR="${rundir}" "${pair}" -b -d 3 -l "${norun}" >> "${run_log}" 2>&1
    [ -f "${rundir}/ut-results-test-results.yaml" ] && ! compgen -G "${norun}/*.yaml" > /dev/null \
        && pass "${variant}: default results file goes to \$XTS_RUN_DIR" \
        || fail "${variant}: default results file not in \$XTS_RUN_DIR"
    "${pair}" -b -d 3 -l "${norun}" --no-results >> "${run_log}" 2>&1
    compgen -G "${norun}/*.yaml" > /dev/null && fail "${variant}: --no-results wrote a results file" \
        || pass "${variant}: --no-results writes no results file"

    # A default folder that can't be written warns and leaves the outcome alone.
    "${pair}" -b -d 3 -l "${norun}" --no-results > /dev/null 2>&1; expected=$?
    out=$(XTS_RUN_DIR=/proc "${pair}" -b -d 3 -l "${norun}" 2>&1); got=$?
    if [ "${got}" = "${expected}" ] && grep -q "Results: can't write to \[/proc\]" <<< "${out}"; then
        pass "${variant}: unwritable default folder warns, exit code unchanged (${got})"
    else
        fail "${variant}: unwritable default folder: exit ${got}, expected ${expected}, or no warning"
    fi
    if [ "${variant}" = C ]; then
        if grep -h 'name="TakesTime"' "${legacy}"/*.xml | grep -q 'time="0\.0[1-9]'; then
            pass "C: JUnit XML records real test times"
        else
            fail "C: JUnit XML time for TakesTime is not real"
        fi
    fi

    # -d keeps its meaning: groups 1 and 3 disabled leaves only ResultsL2 running.
    "${pair}" -b -d 1 -d 3 -r "${OUT}/disabled-${lower}.yaml" >> "${run_log}" 2>&1
    expect_totals "${OUT}/disabled-${lower}.yaml" 1 0 6 0 \
        && pass "${variant}: -d 1 -d 3 runs only group 2" || fail "${variant}: -d 1 -d 3"

    # Over 100 suites (CUnit): 105 fail their init and 105 their cleanup,
    # and every one of those failures is in the file.
    if [ "${variant}" = C ]; then
        RESULTS_MANY_SUITES=1 "${pair}" -b -d 3 -r "${OUT}/many-${lower}.yaml" >> "${run_log}" 2>&1
        expect_totals "${OUT}/many-${lower}.yaml" 108 2 1 212 \
            && pass "C: 210 extra suites run, every failed init and cleanup reported" \
            || fail "C: suites past 100 lost or their failures dropped"
    fi

    # A global environment whose TearDown() fails after every suite (GoogleTest
    # only; CUnit has no global hook) adds a "Global teardown" error.
    if [ "${variant}" = CPP ]; then
        RESULTS_GLOBAL_TEARDOWN_FAILS=1 "${pair}" -b -d 3 -r "${OUT}/global-${lower}.yaml" >> "${run_log}" 2>&1
        if expect_totals "${OUT}/global-${lower}.yaml" 3 2 1 3 && python3 - "${OUT}/global-${lower}.yaml" <<'PY'
import sys, yaml
suites = yaml.safe_load(open(sys.argv[1]))["suites"]
last = suites[-1]
test = last["tests"][0] if last["tests"] else {}
if not (last["name"] == "Global" and len(last["tests"]) == 1 and test.get("name") == "Global teardown"
        and test.get("status") == "error" and "Environment::TearDown() failed" in test.get("message", "")
        and ".c:" in test.get("location", "")):
    sys.exit(f"last suite {last}")
PY
        then
            pass "CPP: failed global Environment::TearDown() is a Global teardown error"
        else
            fail "CPP: failed global Environment::TearDown() missing from the results"
        fi
        # A failed global SetUp() skips every test; the failure itself is an error.
        RESULTS_GLOBAL_SETUP_FAILS=1 "${pair}" -b -d 3 -r "${OUT}/global-setup-${lower}.yaml" >> "${run_log}" 2>&1
        if expect_totals "${OUT}/global-setup-${lower}.yaml" 0 0 7 1 && python3 - "${OUT}/global-setup-${lower}.yaml" <<'PY'
import sys, yaml
suites = yaml.safe_load(open(sys.argv[1]))["suites"]
last = suites[-1]
test = last["tests"][0] if last["tests"] else {}
if not (last["name"] == "Global" and len(last["tests"]) == 1 and test.get("name") == "Global setup"
        and test.get("status") == "error" and "Environment::SetUp() failed" in test.get("message", "")
        and ".c:" in test.get("location", "")):
    sys.exit(f"last suite {last}")
PY
        then
            pass "CPP: failed global Environment::SetUp() is a Global setup error"
        else
            fail "CPP: failed global Environment::SetUp() missing from the results"
        fi
    fi

    # Console mode: run suite 1 (ResultsL1), then suite 2 (ResultsL2), then
    # quit. Both suites' outcomes must be in the file, not just the last.
    if [ "${variant}" = CPP ]; then
        printf 'S\n1\nR\nM\nS\n2\nR\nM\nQ\n' | timeout 60 "${pair}" -c \
            -r "${OUT}/console-${lower}.yaml" >> "${run_log}" 2>&1
        expect_totals "${OUT}/console-${lower}.yaml" 2 2 3 0 \
            && pass "CPP: console mode keeps suite A and suite B results" \
            || fail "CPP: console mode results"
    fi
done

if [ -f "${OUT}/pair-c.yaml" ] && [ -f "${OUT}/pair-cpp.yaml" ]; then
    python3 "${MY_DIR}/check_results.py" "${OUT}/pair-c.yaml" "${OUT}/pair-cpp.yaml" \
        "${OUT}/pair-long-c.yaml" "${OUT}/pair-long-cpp.yaml" \
        "${OUT}/ut-test-c.yaml" "${OUT}/ut-test-cpp.yaml" || FAILED=1
fi

[ "${FAILED}" = 0 ] && echo "ALL PASSED" || echo "SOME CHECKS FAILED"
exit "${FAILED}"
