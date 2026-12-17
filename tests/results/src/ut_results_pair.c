/*
 * If not stated otherwise in this file or this component's LICENSE file the
 * following copyright and licenses apply:
 *
 * Copyright 2026 RDK Management
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
*/


/**
 * @file ut_results_pair.c
 * @brief The same tests for both backends, to check -r writes the same file.
 *
 * Built as C for CUnit (VARIANT=C) and as C++ for GoogleTest (VARIANT=CPP),
 * so suite names, test names and assertion lines are identical. Some tests
 * fail on purpose, and ResultsSetup's suite set-up fails, so its test is an
 * error. ResultsCleanup's test passes but its suite cleanup fails, which
 * adds a "Suite cleanup" error. run_results_tests.sh builds and runs both.
 */

#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <ut.h>

#ifdef UT_CUNIT
#define RESULTS_TEST(suite, name) static void suite##_##name(void)

/* The suite set-up fails, so its tests can't run. */
static int ResultsSetup_init(void)
{
    return -1;
}

/* The suite cleanup fails after its test passed. */
static int ResultsCleanup_clean(void)
{
    return -1;
}

/* With RESULTS_MANY_SUITES set, this many suites fail their init and as
 * many more fail their cleanup: well past the old limit of 100 suites. */
#define RESULTS_MANY_SUITES 105

static void ResultsMany_Passes(void)
{
    UT_ASSERT_TRUE(1);
}

static void addManySuites(void)
{
    for (int i = 0; i < 2 * RESULTS_MANY_SUITES; i++)
    {
        char name[32];
        bool initFails = (i < RESULTS_MANY_SUITES);
        UT_test_suite_t *pSuite;

        snprintf(name, sizeof(name), "%s%03d", initFails ? "ManyInit" : "ManyCleanup", i);
        pSuite = UT_add_suite_withGroupID(strdup(name), initFails ? ResultsSetup_init : NULL,
                                          initFails ? NULL : ResultsCleanup_clean, UT_TESTS_L2);
        UT_add_test(pSuite, "Passes", ResultsMany_Passes);
    }
}
#else
class ResultsL1 : public UTCore {};
class ResultsL2 : public UTCore {};
class ResultsL3 : public UTCore {};
class ResultsSetup : public UTCore
{
public:
    /* The suite set-up fails, so its tests can't run. */
    static void SetUpTestSuite()
    {
        UT_ASSERT_TRUE_FATAL(0);
    }
};
class ResultsCleanup : public UTCore
{
public:
    /* The suite cleanup fails after its test passed. */
    static void TearDownTestSuite()
    {
        UT_ASSERT_TRUE_FATAL(0);
    }
};
/* With RESULTS_GLOBAL_SETUP_FAILS or RESULTS_GLOBAL_TEARDOWN_FAILS set, a
 * global environment whose set-up fails before every suite (so every test
 * is skipped) or whose tear-down fails after every suite has run
 * (GoogleTest only: CUnit has no global set-up or tear-down). */
class ResultsGlobal : public ::testing::Environment
{
public:
    void SetUp() override
    {
        UT_ASSERT_TRUE_FATAL(getenv("RESULTS_GLOBAL_SETUP_FAILS") == NULL);
    }
    void TearDown() override
    {
        UT_ASSERT_TRUE_FATAL(getenv("RESULTS_GLOBAL_TEARDOWN_FAILS") == NULL);
    }
};
UT_ADD_TEST_TO_GROUP(ResultsL1, UT_TESTS_L1)
UT_ADD_TEST_TO_GROUP(ResultsL2, UT_TESTS_L2)
UT_ADD_TEST_TO_GROUP(ResultsL3, UT_TESTS_L3)
UT_ADD_TEST_TO_GROUP(ResultsSetup, UT_TESTS_L1)
UT_ADD_TEST_TO_GROUP(ResultsCleanup, UT_TESTS_L1)
#define RESULTS_TEST(suite, name) UT_ADD_TEST(suite, name)
#endif

RESULTS_TEST(ResultsL1, Passes)
{
    UT_ASSERT_EQUAL(1, 1);
}

RESULTS_TEST(ResultsL1, FailsTwice)
{
    UT_ASSERT_EQUAL(1, 2);
    UT_ASSERT_TRUE(0);
}

RESULTS_TEST(ResultsL1, FailsFatal)
{
    UT_ASSERT_TRUE_FATAL(0);
    UT_ASSERT_TRUE(0); /* never reached */
}

/* With RESULTS_FAIL_FIRST set, fails on its first call only, so a repeated
 * run (GTEST_REPEAT) fails once and then passes. */
RESULTS_TEST(ResultsL2, TakesTime)
{
    static int calls = 0;

    usleep(20000);
    UT_ASSERT_TRUE(getenv("RESULTS_FAIL_FIRST") == NULL || calls++ > 0);
}

RESULTS_TEST(ResultsL3, Disabled)
{
    UT_ASSERT_TRUE(1);
}

RESULTS_TEST(ResultsSetup, NeverRuns)
{
    UT_ASSERT_TRUE(1);
}

RESULTS_TEST(ResultsCleanup, PassesBeforeCleanup)
{
    UT_ASSERT_TRUE(1);
}

int main(int argc, char **argv)
{
    UT_init(argc, argv);

#ifdef UT_CUNIT
    UT_test_suite_t *pSuite;

    pSuite = UT_add_suite_withGroupID("ResultsL1", NULL, NULL, UT_TESTS_L1);
    UT_add_test(pSuite, "Passes", ResultsL1_Passes);
    UT_add_test(pSuite, "FailsTwice", ResultsL1_FailsTwice);
    UT_add_test(pSuite, "FailsFatal", ResultsL1_FailsFatal);
    pSuite = UT_add_suite_withGroupID("ResultsL2", NULL, NULL, UT_TESTS_L2);
    UT_add_test(pSuite, "TakesTime", ResultsL2_TakesTime);
    pSuite = UT_add_suite_withGroupID("ResultsL3", NULL, NULL, UT_TESTS_L3);
    UT_add_test(pSuite, "Disabled", ResultsL3_Disabled);
    pSuite = UT_add_suite_withGroupID("ResultsSetup", ResultsSetup_init, NULL, UT_TESTS_L1);
    UT_add_test(pSuite, "NeverRuns", ResultsSetup_NeverRuns);
    pSuite = UT_add_suite_withGroupID("ResultsCleanup", NULL, ResultsCleanup_clean, UT_TESTS_L1);
    UT_add_test(pSuite, "PassesBeforeCleanup", ResultsCleanup_PassesBeforeCleanup);
    if (getenv("RESULTS_MANY_SUITES") != NULL)
    {
        addManySuites();
    }
#else
    if (getenv("RESULTS_GLOBAL_SETUP_FAILS") != NULL || getenv("RESULTS_GLOBAL_TEARDOWN_FAILS") != NULL)
    {
        ::testing::AddGlobalTestEnvironment(new ResultsGlobal);
    }
#endif

    return (UT_run_tests() == UT_STATUS_OK) ? 0 : 1;
}
