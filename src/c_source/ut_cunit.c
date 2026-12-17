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

/* stdlib */
#include <string.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <getopt.h>
#include <assert.h>

/* CUnit functions */
#include <CUnit.h>
#include <Basic.h>
#include <Console.h>
#include <Automated.h>
#include <MyMem.h>

#include <ut.h>
#include "ut_internal.h"
#include "ut_cunit_internal.h"

typedef struct
{
    CU_pSuite pSuite;
    UT_groupID_t groupId;
} UT_test_group_t;

/** Every registered suite and its group; grows as suites are added, no fixed limit. */
typedef struct
{
    UT_test_group_t **groups;
    int count;
    int capacity;
} UT_group_list_t;

UT_group_list_t group_list = {.groups = NULL, .count = 0, .capacity = 0};

/** Pointer to the currently running suite. */
static int gRegisterFailed;     /*!< Global Registration failed counter */
static TestMode_t  gTestMode;
static groupFlag_t gGroupFlag;

/** Results of one test, recorded by the run interfaces' handlers. */
typedef struct
{
    CU_pTest pTest;
    bool ran;
    UT_result_status_t status;
    double start;
    double duration;
    char *message;
    char *location;
} UT_test_record_t;

static UT_test_record_t *gRecords;
static int gRecordCount;
static int gRecordCapacity;
/** A list of suites that grows as needed, so no failure is ever dropped. */
typedef struct
{
    CU_pSuite *suites;
    int count;
    int capacity;
} UT_suite_list_t;

static UT_suite_list_t gInitFailed;    /*!< Suites whose init failed on their latest run */
static UT_suite_list_t gCleanupFailed; /*!< Suites whose cleanup failed on their latest run */
static bool gFailureLost;              /*!< Out of memory recording a failure: the run still fails */

static int internalInit( void );
static int internalClean( void );
static void releaseGroups( void );
static UT_status_t collectResults( void );

/**
 * @brief Startup the system
 * 
 * This function will startup the system based on the CUNIT requirements
 * 
 */
UT_status_t startup_system( void )
{
    /* initialize the CUnit test registry */
    if (CUE_SUCCESS != CU_initialize_registry())
    {
        int result;
        result = CU_get_error();

        // @FIXME: Check the return status and return a corrected error code
        result = result;
        return UT_STATUS_FAILURE;
    }
    return UT_STATUS_OK;
}

/**
 * @brief sets the test mode from ut_main
 * 
 */
void UT_set_test_mode(TestMode_t  mode)
{
    gTestMode = mode;
}

/**
 * @brief gets the test mode
 *
 */
static TestMode_t get_test_mode( void )
{
    return gTestMode;
}

void UT_Manage_Suite_Activation(int groupID, bool enable_disable)
{
    if(gGroupFlag.group_flag_count > MAX_OPTIONS)
    {
        UT_LOG_ERROR("Too many -d or -e options\n");
        return;
    }

    int i = gGroupFlag.group_flag_count;
    gGroupFlag.group_value[i] = groupID;
    gGroupFlag.switch_value[i] = enable_disable;
    gGroupFlag.group_flag_count++;
}

/**
 * @brief run the registered tests as required
 * 
 * For the moment this function will currently output the cunit
 * result format, this will move to xUnit format as required
 * or an UT internal format
 */
UT_status_t UT_run_tests( void )
{
    CU_ErrorCode error;
    UT_status_t resultsStatus;
    
    /* If any registration failed then stop here: no test ran, so the run failed */
    if ( gRegisterFailed != 0 )
    {
        UT_LOG_ERROR( "%d suite or test registration(s) failed, so no tests were run", gRegisterFailed );
        CU_cleanup_registry();
        releaseGroups();
        return UT_STATUS_FAILURE;
    }

    if(gGroupFlag.group_flag_count)
    {
        for(int i = 0; i < gGroupFlag.group_flag_count; i++)
        {
            UT_toggle_suite_activation_based_on_groupID(gGroupFlag.group_value[i], gGroupFlag.switch_value[i]);
        }
    }

    UT_results_begin( "cunit" );

    UT_LOG( UT_LOG_ASCII_GREEN"---- start of test run ----"UT_LOG_ASCII_NC );
    switch( get_test_mode() )
    {
        case UT_MODE_BASIC:
        {
            /* Run all tests using the Basic interface */
            UT_basic_run_tests();
        }
        break;

        case UT_MODE_CONSOLE:
        {
            UT_console_run_tests();
        }
        break;

        case UT_MODE_AUTOMATED:
        {
            UT_automated_enable_junit_xml( CU_TRUE );
            UT_automated_run_tests();
        }
        break;
    }

    resultsStatus = collectResults();

    CU_cleanup_registry();
    releaseGroups();
    error = CU_get_error();

    /* #BUG: There's a bug here to be investigated, the suites are not counting as failed when tests fail.*/
    /* #TODO: Should display message PASS / FAIL depending on the flag state */
    UT_LOG( UT_LOG_ASCII_GREEN"Logfile"UT_LOG_ASCII_NC":["UT_LOG_ASCII_YELLOW"%s"UT_LOG_ASCII_NC"]",UT_log_getLogFilename() );
    if ( error != CUE_SUCCESS )
    {
        // #TODO: Latest date to upgrade to add a translate error function
        UT_LOG( UT_LOG_ASCII_GREEN"---- end of test run ----\n"UT_LOG_ASCII_NC ); 
        return UT_STATUS_FAILURE;
    }

    UT_LOG( UT_LOG_ASCII_GREEN"---- end of test run ----\n"UT_LOG_ASCII_NC );

    UT_exit();

    return resultsStatus;
}

UT_test_suite_t *UT_add_suite(const char *pTitle, UT_InitialiseFunction_t pInitFunction, UT_CleanupFunction_t pCleanupFunction)
{
    return UT_add_suite_withGroupID(pTitle, pInitFunction, pCleanupFunction, UT_TESTS_UNKNOWN);
}

UT_test_suite_t *UT_add_suite_withGroupID( const char *pTitle, UT_InitialiseFunction_t pInitFunction, UT_CleanupFunction_t pCleanupFunction,  UT_groupID_t groupId )
{
    CU_pSuite pSuite;

    if ( pInitFunction == NULL )
    {
        pInitFunction = &internalInit;
    }

    if ( pCleanupFunction == NULL )
    {
        pCleanupFunction = &internalClean;
    }

    if ( pTitle == NULL )
    {
        gRegisterFailed++;
        return NULL;
    }

    if (group_list.count == group_list.capacity)
    {
        int capacity = group_list.capacity ? group_list.capacity * 2 : 64;
        UT_test_group_t **pGrown = (UT_test_group_t **)realloc(group_list.groups, capacity * sizeof(UT_test_group_t *));
        if (pGrown == NULL)
        {
            gRegisterFailed++;
            return NULL;
        }
        group_list.groups = pGrown;
        group_list.capacity = capacity;
    }

    pSuite = CU_add_suite(pTitle, (CU_InitializeFunc)pInitFunction, (CU_CleanupFunc)pCleanupFunction);

    if ( pSuite == NULL )
    {
        gRegisterFailed++;
    }

    UT_test_group_t* newGroup = (UT_test_group_t*)malloc(sizeof(UT_test_group_t));
    if (newGroup == NULL) {
        gRegisterFailed++;
        return NULL;
    }

    newGroup->pSuite = pSuite;
    newGroup->groupId = groupId;

    group_list.groups[group_list.count++]=newGroup;

    return (UT_test_suite_t *)pSuite;

}

void UT_toggle_suite_activation_based_on_groupID(UT_groupID_t groupId, bool enable_disable)
{
    if (groupId >= UT_TESTS_MAX)
    {
        return;
    }

    for (int i = 0; i < group_list.count; ++i)
    {
        if (group_list.groups[i]->groupId == groupId)
        {
            CU_set_suite_active(group_list.groups[i]->pSuite, (CU_BOOL)enable_disable);
        }
    }
}

void UT_toggle_all_suites(bool enable_disable)
{
    for (int i = 0; i < group_list.count; ++i)
    {
        CU_set_suite_active(group_list.groups[i]->pSuite, (CU_BOOL) enable_disable);
    }
}

UT_test_t *UT_add_test(UT_test_suite_t *pSuite, const char *pTitle, UT_TestFunction_t pTestFunction)
{
    CU_pTest pTest;
    
    pTest = CU_add_test((CU_pSuite)pSuite, pTitle, (CU_TestFunc)pTestFunction);
    /* In our case this should never happen */
    assert( pTest != NULL );
    if ( pTest == NULL )
    {
        gRegisterFailed++;
    }

    return (UT_test_t *)pTest;
}

const char *UT_getTestSuiteTitle( UT_test_suite_t *pSuite )
{
    CU_pTest pTest;

    pTest = (CU_pTest)pSuite;

    return pTest->pName;
}

static int internalInit( void )
{
    return 0;
}

static int internalClean( void )
{
    return 0;
}

static void releaseGroups( void )
{
    for (int i = 0; i < group_list.count; ++i)
    {
        free(group_list.groups[i]);
    }
    free(group_list.groups);
    group_list.groups = NULL;
    group_list.count = 0;
    group_list.capacity = 0;
}



static UT_test_record_t *findRecord( const CU_pTest pTest, bool create )
{
    for (int i = 0; i < gRecordCount; i++)
    {
        if (gRecords[i].pTest == pTest)
        {
            return &gRecords[i];
        }
    }
    if (!create)
    {
        return NULL;
    }
    if (gRecordCount == gRecordCapacity)
    {
        int capacity = gRecordCapacity ? gRecordCapacity * 2 : 64;
        UT_test_record_t *pGrown = (UT_test_record_t *)realloc(gRecords, capacity * sizeof(UT_test_record_t));
        if (pGrown == NULL)
        {
            return NULL;
        }
        gRecords = pGrown;
        gRecordCapacity = capacity;
    }
    memset(&gRecords[gRecordCount], 0, sizeof(UT_test_record_t));
    gRecords[gRecordCount].pTest = pTest;
    return &gRecords[gRecordCount++];
}

/* Drop pSuite from a list of suites (init or cleanup failed). */
static void removeSuite( UT_suite_list_t *pList, const CU_pSuite pSuite )
{
    for (int i = 0; i < pList->count; i++)
    {
        if (pList->suites[i] == pSuite)
        {
            pList->suites[i] = pList->suites[--pList->count];
            return;
        }
    }
}

static bool hasSuite( const UT_suite_list_t *pList, const CU_pSuite pSuite )
{
    for (int i = 0; i < pList->count; i++)
    {
        if (pList->suites[i] == pSuite)
        {
            return true;
        }
    }
    return false;
}

/* Add pSuite to a list once, growing it as needed. */
static void addSuite( UT_suite_list_t *pList, const CU_pSuite pSuite )
{
    if (hasSuite(pList, pSuite))
    {
        return;
    }
    if (pList->count == pList->capacity)
    {
        int capacity = pList->capacity ? pList->capacity * 2 : 16;
        CU_pSuite *pGrown = (CU_pSuite *)realloc(pList->suites, capacity * sizeof(CU_pSuite));
        if (pGrown == NULL)
        {
            gFailureLost = true;
            return;
        }
        pList->suites = pGrown;
        pList->capacity = capacity;
    }
    pList->suites[pList->count++] = pSuite;
}

static void releaseSuiteList( UT_suite_list_t *pList )
{
    free(pList->suites);
    pList->suites = NULL;
    pList->count = 0;
    pList->capacity = 0;
}

/* The suite initialised this time: drop it from the failed list. Its
 * cleanup has not run yet on this pass, so forget any earlier failure. */
static void clearInitFailed( const CU_pSuite pSuite )
{
    removeSuite(&gInitFailed, pSuite);
    removeSuite(&gCleanupFailed, pSuite);
}

void UT_cunit_results_test_start( const CU_pTest pTest )
{
    UT_test_record_t *pRecord = findRecord(pTest, true);

    if (pRecord != NULL)
    {
        pRecord->start = UT_results_now();
    }
}

/* Append text to a heap string, separating entries with a newline. */
static char *appendLine( char *szText, const char *szLine )
{
    size_t used = szText ? strlen(szText) : 0;
    size_t extra = strlen(szLine) + 2;
    char *pGrown = (char *)realloc(szText, used + extra);

    if (pGrown == NULL)
    {
        return szText;
    }
    snprintf(pGrown + used, extra, "%s%s", used ? "\n" : "", szLine);
    return pGrown;
}

void UT_cunit_results_test_complete( const CU_pTest pTest, const CU_pFailureRecord pFailureList )
{
    UT_test_record_t *pRecord = findRecord(pTest, true);
    CU_pFailureRecord pFailure;
    bool failed = false;
    bool inactive = false;

    if (pRecord == NULL)
    {
        /* The outcome can't be recorded, so it can't be shown to have passed. */
        gFailureLost = true;
        return;
    }
    pRecord->duration = UT_results_now() - pRecord->start;
    pRecord->ran = true;
    clearInitFailed(CU_get_current_suite());
    free(pRecord->message);
    free(pRecord->location);
    pRecord->message = NULL;
    pRecord->location = NULL;

    for (pFailure = pFailureList; pFailure != NULL; pFailure = pFailure->pNext)
    {
        if (pFailure->pTest != pTest)
        {
            continue;
        }
        if (pFailure->type == CUF_TestInactive)
        {
            inactive = true;
            continue;
        }
        failed = true;
        pRecord->message = appendLine(pRecord->message, pFailure->strCondition ? pFailure->strCondition : "");
        if (pRecord->location == NULL && pFailure->strFileName != NULL)
        {
            char location[512];
            snprintf(location, sizeof(location), "%s:%u", pFailure->strFileName, pFailure->uiLineNumber);
            pRecord->location = strdup(location);
        }
    }

    if (failed)
    {
        pRecord->status = UT_RESULT_FAILED;
    }
    else if (inactive)
    {
        pRecord->status = UT_RESULT_SKIPPED;
        pRecord->duration = 0;
    }
    else
    {
        pRecord->status = UT_RESULT_PASSED;
    }
}

static bool suiteInitFailed( const CU_pSuite pSuite );

void UT_cunit_results_suite_init_failed( const CU_pSuite pSuite )
{
    /* In console mode a suite can run, then fail to initialise on a later
     * attempt: forget its earlier outcomes so the failure is what's reported. */
    for (CU_pTest pTest = pSuite->pTest; pTest != NULL; pTest = pTest->pNext)
    {
        UT_test_record_t *pRecord = findRecord(pTest, false);

        if (pRecord != NULL)
        {
            pRecord->ran = false;
        }
    }
    addSuite(&gInitFailed, pSuite);
    /* Cleanup doesn't run after a failed init: no earlier cleanup failure stands. */
    removeSuite(&gCleanupFailed, pSuite);
}

/* The suite's cleanup returned nonzero: its tests may all have passed, but
 * the run did not, so the results file gets a "Suite cleanup" error. */
void UT_cunit_results_suite_cleanup_failed( const CU_pSuite pSuite )
{
    addSuite(&gCleanupFailed, pSuite);
}

double UT_cunit_results_test_duration( const CU_pTest pTest )
{
    UT_test_record_t *pRecord = findRecord(pTest, false);

    return (pRecord != NULL && pRecord->ran) ? pRecord->duration : 0.0;
}

static UT_groupID_t suiteGroup( const CU_pSuite pSuite )
{
    for (int i = 0; i < group_list.count; ++i)
    {
        if (group_list.groups[i]->pSuite == pSuite)
        {
            return group_list.groups[i]->groupId;
        }
    }
    return UT_TESTS_UNKNOWN;
}

static bool suiteInitFailed( const CU_pSuite pSuite )
{
    return hasSuite(&gInitFailed, pSuite);
}

/**
 * @brief True when a test failed or could not run, or a suite's init or
 * cleanup failed, in each test's and suite's latest run.
 */
static bool runFailed( void )
{
    if (gInitFailed.count > 0 || gCleanupFailed.count > 0 || gFailureLost)
    {
        return true;
    }
    for (int i = 0; i < gRecordCount; i++)
    {
        if (gRecords[i].ran && gRecords[i].status == UT_RESULT_FAILED)
        {
            return true;
        }
    }
    return false;
}

/**
 * @brief Hand every registered test to the results writer, then release the records.
 *
 * Returns UT_STATUS_FAILURE when the run failed (see runFailed()) or the
 * results file couldn't be written, so the binary exits nonzero.
 *
 * A test that ran reports what its handler recorded. A test that didn't run
 * is an error when its suite failed to initialise, otherwise skipped
 * (its suite or the test was inactive). A suite whose cleanup failed gets
 * one more entry, "Suite cleanup", as an error.
 */
static UT_status_t collectResults( void )
{
    CU_pTestRegistry pRegistry = CU_get_registry();
    UT_status_t status = UT_STATUS_OK;
    bool failed = runFailed();

    if (UT_results_enabled() && pRegistry != NULL)
    {
        for (CU_pSuite pSuite = pRegistry->pSuite; pSuite != NULL; pSuite = pSuite->pNext)
        {
            UT_results_add_suite(pSuite->pName, suiteGroup(pSuite));
            for (CU_pTest pTest = pSuite->pTest; pTest != NULL; pTest = pTest->pNext)
            {
                UT_test_record_t *pRecord = findRecord(pTest, false);

                if (pRecord != NULL && pRecord->ran)
                {
                    UT_results_add_test(pTest->pName, pRecord->status, pRecord->duration,
                                        pRecord->message, pRecord->location);
                }
                else if (suiteInitFailed(pSuite))
                {
                    UT_results_add_test(pTest->pName, UT_RESULT_ERROR, 0, "Suite initialisation failed", NULL);
                }
                else
                {
                    UT_results_add_test(pTest->pName, UT_RESULT_SKIPPED, 0, NULL, NULL);
                }
            }
            if (hasSuite(&gCleanupFailed, pSuite))
            {
                UT_results_add_test(UT_RESULTS_SUITE_CLEANUP, UT_RESULT_ERROR, 0, "Suite cleanup failed", NULL);
            }
        }
        status = UT_results_write();
    }

    for (int i = 0; i < gRecordCount; i++)
    {
        free(gRecords[i].message);
        free(gRecords[i].location);
    }
    free(gRecords);
    gRecords = NULL;
    gRecordCount = 0;
    gRecordCapacity = 0;
    releaseSuiteList(&gInitFailed);
    releaseSuiteList(&gCleanupFailed);
    gFailureLost = false;
    return failed ? UT_STATUS_FAILURE : status;
}
