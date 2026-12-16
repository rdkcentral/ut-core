#!/usr/bin/env bash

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

#* ************************************************************************
#*
#*   ** Project      : Test autogenerate_fff.sh
#*   ** @addtogroup  : ut
#*   ** @file        : shell
#*   ** @date        : 2026
#*   **
#*   ** @brief : Self-contained checks of autogenerate_fff.sh (no network):
#*   **          parse a fixture header, check each fake it emits and each
#*   **          declaration it skips, compile the output against ut_mock.h,
#*   **          and confirm the committed example fakes are up to date.
#*   **          Needs a built C framework (cd tests && make) for the compile
#*   **          check; without one that check fails rather than skipping.
#*   **
#* ************************************************************************

cd "$(dirname "$0")"
UT_CORE_DIR="$(cd .. && pwd)"

total_tests=0
success_count=0
failure_count=0

run_command() {
  ((total_tests++))
  eval "$@"
  local status=$?
  if [ $status -ne 0 ]; then
    echo "Command '$*' failed with exit status $status"
    ((failure_count++))
  else
    ((success_count++))
  fi
}

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

cat > "${TMP}/fixture_api.h" <<'HDR'
#ifndef FIXTURE_API_H
#define FIXTURE_API_H
#include <stddef.h>
#define FIXTURE_MAX 4 /* a macro line, ignored */

#ifdef __cplusplus
extern "C" {
#endif

typedef struct { int a; char *b; } fixture_pair_t;   /* typedef with a body */
typedef enum { FIX_A, FIX_B } fixture_mode_t;
typedef int (*fixture_cb_t)(int);
struct fixture_ctx { int id; };

int fixture_init(void);                          // (void)
void fixture_reset();                            /* empty () */
extern int fixture_open(const char *pName, int *pHandle);
void fixture_close(int handle);
char *fixture_name(int id);                      /* pointer bound to name */
const char * fixture_label (void);
int fixture_fill(char buf[16], size_t len);      /* array param: skipped */
int fixture_set(const int level, int * const pOut);
int fixture_ctx(struct fixture_ctx *pCtx, struct fixture_ctx);
long fixture_unnamed(int, unsigned long, const size_t);
int fixture_matrix(int **ppRows,
                   fixture_mode_t mode);         /* split across lines */
int fixture_old(int x) __attribute__((deprecated("use fixture_set")));
fixture_pair_t fixture_pair(fixture_pair_t in);

static inline int fixture_inline(int v) { return v + 1; }
int fixture_log(const char *pFmt, ...);          /* variadic: skipped */
int fixture_cb(fixture_cb_t cb, int (*raw)(int)); /* fn-pointer param: skipped */

#ifdef __cplusplus
}
#endif
#endif
HDR

OUT="${TMP}/out"
run_command "./autogenerate_fff.sh -f ${TMP}/fixture_api.h -o ${OUT} > ${TMP}/gen.log 2>&1"
H="${OUT}/mock_fixture_api.h"
C="${OUT}/mock_fixture_api.c"

expect_line() {  # expect_line <file> <exact line>
  run_command "grep -qxF -- '$2' '$1'"
}
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_init);'
expect_line "$H" 'UT_MOCK_DECLARE_VOID_FUNC(fixture_reset);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_open, const char *, int *);'
expect_line "$H" 'UT_MOCK_DECLARE_VOID_FUNC(fixture_close, int);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(char *, fixture_name, int);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(const char *, fixture_label);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_set, int, int *);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_ctx, struct fixture_ctx *, struct fixture_ctx);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(long, fixture_unnamed, int, unsigned long, size_t);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_matrix, int **, fixture_mode_t);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(int, fixture_old, int);'
expect_line "$H" 'UT_MOCK_DECLARE_VALUE_FUNC(fixture_pair_t, fixture_pair, fixture_pair_t);'
expect_line "$H" '#include "fixture_api.h"'
expect_line "$C" 'UT_MOCK_DEFINE_VALUE_FUNC(int, fixture_open, const char *, int *);'
expect_line "$C" '    UT_MOCK_RESET(fixture_matrix);'
expect_line "$C" '    UT_MOCK_RESET_HISTORY();'
# Exactly the 12 fakeable functions, nothing from typedefs or bodies
run_command "test \$(grep -c '^UT_MOCK_DECLARE_' '$H') -eq 12"
run_command "! grep -q 'fixture_inline\|fixture_log\|fixture_cb\|fixture_fill\|fixture_mode_t;' '$H'"
# Each skip is reported
run_command "grep -q 'fixture_inline.*static or inline' '${TMP}/gen.log'"
run_command "grep -q 'fixture_log.*variadic' '${TMP}/gen.log'"
run_command "grep -q 'fixture_cb.*function pointer' '${TMP}/gen.log'"
run_command "grep -q 'fixture_fill.*array parameter' '${TMP}/gen.log'"
run_command "grep -q '12 faked, 4 skipped' '${TMP}/gen.log'"
# Usage errors
run_command "! ./autogenerate_fff.sh > /dev/null 2>&1"
run_command "! ./autogenerate_fff.sh -f ${TMP}/missing.h > /dev/null 2>&1"

# The output compiles against ut_mock.h with warnings as errors
FW="${UT_CORE_DIR}/framework"
run_command "test -f '${FW}/fff/fff.h' -a -d '${FW}/CUnit-2.1-3/CUnit/Headers' -a -d '${FW}/ut-control/include'"
run_command "gcc -Wall -Wextra -Werror -DUT_CUNIT -c '$C' -o '${TMP}/mock_fixture_api.o' \
  -I'${UT_CORE_DIR}/include' -I'${FW}/fff' -I'${FW}/CUnit-2.1-3/CUnit/Headers' -I'${FW}/ut-control/include'"

# Declarations under #if/#ifdef/#else keep their conditions: one fake per
# branch, and the output compiles whichever branch the defines pick
cat > "${TMP}/cond_api.h" <<'HDR'
#ifndef COND_API_H
#define COND_API_H
int cond_open(void);
#ifdef DEVICE_V2
int cond_read(int handle, long *pValue);
#else
int cond_read(int handle);
#endif
#if defined(DEVICE_V2) && \
    defined(HAS_CAL)
#  if CAL_LEVEL > 1
void cond_calibrate(int level);
#  elif CAL_LEVEL == 1
void cond_calibrate_basic(void);
#  endif
#endif
#endif
HDR
run_command "./autogenerate_fff.sh -f ${TMP}/cond_api.h -o ${TMP}/cond > ${TMP}/cond.log 2>&1"
run_command "grep -q '5 faked, 0 skipped' '${TMP}/cond.log'"
run_command "! grep -qx '#ifndef COND_API_H' '${TMP}/cond/mock_cond_api.h' '${TMP}/cond/mock_cond_api.c'"
for defs in "" "-DDEVICE_V2" "-DDEVICE_V2 -DHAS_CAL -DCAL_LEVEL=2" "-DDEVICE_V2 -DHAS_CAL -DCAL_LEVEL=1"; do
  run_command "gcc -Wall -Wextra -Werror -DUT_CUNIT ${defs} -c '${TMP}/cond/mock_cond_api.c' -o '${TMP}/cond.o' \
    -I'${UT_CORE_DIR}/include' -I'${FW}/fff' -I'${FW}/CUnit-2.1-3/CUnit/Headers' -I'${FW}/ut-control/include'"
done
# the right fakes exist under each set of defines
run_command "nm '${TMP}/cond.o' | grep -q 'cond_calibrate_basic_fake' && ! nm '${TMP}/cond.o' | grep -q ' cond_calibrate_fake'"

# A guard spelt #if !defined(X) or #if !defined X is still the guard: the
# mock includes the header first, so replaying it would drop every fake
for spelling in '#if !defined(GUARD_API_H)' '#if !defined GUARD_API_H' '# if ! defined ( GUARD_API_H )'; do
  printf '%s\n#define GUARD_API_H\nint guard_open(void);\n#endif\n' "${spelling}" > "${TMP}/guard_api.h"
  rm -rf "${TMP}/guard"
  run_command "./autogenerate_fff.sh -f ${TMP}/guard_api.h -o ${TMP}/guard > /dev/null 2>&1"
  run_command "! grep -qw 'GUARD_API_H' '${TMP}/guard/mock_guard_api.h' '${TMP}/guard/mock_guard_api.c'"
  run_command "gcc -Wall -Wextra -Werror -DUT_CUNIT -c '${TMP}/guard/mock_guard_api.c' -o '${TMP}/guard.o' \
    -I'${UT_CORE_DIR}/include' -I'${FW}/fff' -I'${FW}/CUnit-2.1-3/CUnit/Headers' -I'${FW}/ut-control/include' \
    && nm '${TMP}/guard.o' | grep -q ' guard_open_fake'"
done

# The committed example fakes match what the generator produces now
EX="${UT_CORE_DIR}/tests/src/c_source/mock_example"
run_command "./autogenerate_fff.sh -f '${EX}/example_hal.h' -o '${TMP}/example' > /dev/null"
run_command "diff -u '${EX}/mock_example_hal.h' '${TMP}/example/mock_example_hal.h'"
run_command "diff -u '${EX}/mock_example_hal.c' '${TMP}/example/mock_example_hal.c'"

echo
echo "Total tests run: $total_tests"
echo "Successful tests: $success_count"
echo "Failed tests: $failure_count"
echo
if [ "$failure_count" -eq 0 ]; then
  echo "All commands executed successfully."
  exit 0
fi
echo "Some commands failed. Check the output above for details."
exit 1
