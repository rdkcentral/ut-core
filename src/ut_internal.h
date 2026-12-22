/*
 * If not stated otherwise in this file or this component's LICENSE file the
 * following copyright and licenses apply:
 *
 * Copyright 2023 RDK Management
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
 * @file ut_internal.h
 * @brief Internal header file for the Unit Testing (UT) framework.
 *
 * This header defines common types, enums, and function prototypes used internally by the UT framework.
 */

/** @addtogroup UT
 *  Unit Testing Framework
 *  @{
 */

#ifndef __UT_INTERNAL_H
#define __UT_INTERNAL_H

#include <string.h>
#include <stdbool.h>

#define UT_MAX_FILENAME_STRING_SIZE (32)
#define MAX_OPTIONS 50
#define MAX_GROUPS 100

/**
 * @brief Enumerates the different testing modes supported by the UT framework.
 */
typedef enum
{
    UT_MODE_BASIC=0,    /**< Basic Mode: Runs all tests and outputs results to the console. */
    UT_MODE_AUTOMATED,  /**< Automated Mode: Runs tests without console output, generates xUnit XML report. */
    UT_MODE_CONSOLE     /**< Console Mode: Runs tests and interacts with the user through the console. */
} TestMode_t;

/**
 * @brief Structure to hold configuration options and flags for the UT framework.
 */

typedef struct
{
    int group_value[MAX_OPTIONS];  /**< Flag to hold group value of optargs -d or -e> */
    int switch_value[MAX_OPTIONS]; /**< Flag to hold enable/disable value of optargs -d or -e> */
    int group_flag_count;          /**< Flag to hold index of optargs -d or -e> */
} groupFlag_t;

typedef struct
{
    TestMode_t  testMode; /**< The selected testing mode. */
    bool        listTest; /**< Flag to indicate whether to list available tests. */
    bool        noResults; /**< --no-results: write no common results file. */
    char        filenameRoot[UT_MAX_FILENAME_STRING_SIZE]; /**< Base filename for test results. */
    char        filename[UT_MAX_FILENAME_STRING_SIZE];  /**< Full filename for test results. */
    bool        help; /**< Flag to indicate whether to display help information. */
} optionFlags_t;

#define TEST_INFO(x) printf x; // Consider replacing with a more robust logging mechanism

/**
 * @brief Sets the output file name for the test summary results.
 *
 * @param szFilenameRoot The base filename (including path) for the results file.
 */
extern void UT_set_results_output_filename(const char* szFilenameRoot);

/**
 * @brief Sets the testing mode for the UT framework.
 *
 * @param mode The desired testing mode.
 */
extern void UT_set_test_mode(TestMode_t mode);

/**
 * @brief Enables or disables suites based on group Ids
 *
 * @param groupID group ID to determine the suite which needs to be enabled or disabled
 * @param enable_disable flag to enable or disable suites
 */
extern void UT_toggle_suite_activation_based_on_groupID(UT_groupID_t groupId, bool enable_disable);

/**
 * @brief Manages the Suite activation/deactivation
 *
 * @param groupID group ID that needs to be activated or de-acativated
 * @param enable_disable enable or disable value based on the optargs
 */
extern void UT_Manage_Suite_Activation(int groupID, bool enable_disable);

/**
 * @brief Toggle the status of suite depending on the input param
 *
 * @param enable_disable flag to enable or disable suite
 */
extern void UT_toggle_all_suites(bool enable_disable);

/**
 * @brief Initializes and starts up the system.
 *
 * @return UT_status_t
 *         - A status code indicating the success or failure of the startup operation.
 *           - UT_STATUS_OK: The system started successfully.
 *           - UT_STATUS_FAILURE: The startup encountered an error.
 */
extern UT_status_t startup_system( void );

/**
 * @brief Status of one test in the common results file (test-results/1).
 */
typedef enum
{
    UT_RESULT_PASSED = 0, /**< The test ran and every assertion held. */
    UT_RESULT_FAILED,     /**< The test ran and an assertion failed. */
    UT_RESULT_SKIPPED,    /**< The test was registered but not run (disabled, or ignored). */
    UT_RESULT_ERROR       /**< The test could not run (its suite failed to initialise), or its suite's cleanup failed. */
} UT_result_status_t;

/** Name of the extra error entry added to a suite whose cleanup failed. */
#define UT_RESULTS_SUITE_CLEANUP "Suite cleanup"

/** Suite and entry names for a failed global set-up or tear-down (GoogleTest Environment). */
#define UT_RESULTS_GLOBAL_SUITE "Global"
#define UT_RESULTS_GLOBAL_SETUP "Global setup"
#define UT_RESULTS_GLOBAL_TEARDOWN "Global teardown"

/**
 * @brief Sets the common results file to write (-r / --results).
 *
 * @param szPath The file to write, or NULL to write none.
 */
extern void UT_results_set_filename(const char *szPath);

/**
 * @brief Chooses the default results file when -r gave none.
 *
 * $XTS_RUN_DIR when set, otherwise the log file's folder (/tmp/ unless -l
 * moved it), as <program>-results.yaml. A folder that can't be written
 * gives one warning and no file; a default file that later fails to write
 * warns without failing the run.
 *
 * @param szLogFile The log file's full path.
 * @return The path chosen, or NULL when none was (or -r already set one).
 */
extern const char *UT_results_use_default(const char *szLogFile);

/**
 * @brief Returns true when a results file was requested.
 */
extern bool UT_results_enabled(void);

/**
 * @brief Records a profile loaded with -p, for run.profile.
 */
extern void UT_results_add_profile(const char *szPath);

/**
 * @brief Records the program name, used in run.id.
 */
extern void UT_results_set_program(const char *szArgv0);

/**
 * @brief Starts a results run: clears earlier results and records the start time.
 *
 * @param szBackend Backend name for run.producer.backend ("cunit" or "gtest").
 */
extern void UT_results_begin(const char *szBackend);

/**
 * @brief Starts a new suite; following UT_results_add_test() calls belong to it.
 */
extern void UT_results_add_suite(const char *szName, UT_groupID_t level);

/**
 * @brief Adds a test to the current suite.
 *
 * @param szMessage Failure text, or NULL.
 * @param szLocation file:line of the first failure, or NULL.
 */
extern void UT_results_add_test(const char *szName, UT_result_status_t status, double duration_s,
                                const char *szMessage, const char *szLocation);

/**
 * @brief Writes the results file (if one was requested) and releases the results.
 *
 * @return UT_STATUS_OK when written or not requested, UT_STATUS_FAILURE if the file can't be written.
 */
extern UT_status_t UT_results_write(void);

/**
 * @brief Monotonic time in seconds, for test durations.
 */
extern double UT_results_now(void);

#endif  /*  __UT_INTERNAL_H  */
/** @} */ // End of UT group
