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
 * @file ut_results.c
 * @brief Writes the common test results file (test-results/1 YAML) for -r.
 *
 * Backend neutral: the CUnit and GoogleTest backends report each suite and
 * test through UT_results_add_suite() and UT_results_add_test(), then call
 * UT_results_write(). Compiled as C (CUnit build) and as C++ (GTest build).
 * The schema is in tools/results and docs/results-schema.md.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
#include <errno.h>
#include <time.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/utsname.h>
#include <limits.h>

#include <ut.h>
#include <ut_log.h>
#include <ut_internal.h>

#ifndef UT_VERSION
#define UT_VERSION "Not Defined"
#endif

#define UT_RESULTS_MAX_PROFILES (16)

typedef struct
{
    char *name;
    UT_result_status_t status;
    double duration_s;
    char *message;
    char *location;
} UT_result_test_t;

typedef struct
{
    char *name;
    UT_groupID_t level;
    UT_result_test_t *tests;
    int count;
    int capacity;
} UT_result_suite_t;

static char *gResultsPath = NULL;
static bool gResultsDefault = false; /* chosen by ut-core, not -r: a failed write only warns */
static char *gProfiles[UT_RESULTS_MAX_PROFILES];
static int gProfileCount = 0;
static char gProgram[64] = "ut-core";
static char gBackend[16] = "";
static char gStarted[32] = "";
static double gStartedMono = 0.0;
static UT_result_suite_t *gSuites = NULL;
static int gSuiteCount = 0;
static int gSuiteCapacity = 0;
static bool gCollectFailed = false; /* a suite or test couldn't be recorded: never publish the file */

static const char *gLevelNames[] = {
    "UNKNOWN", /* 0 is not a valid group */
    "L1", "L2", "L3", "L4", "HUMAN_L2", "HUMAN_L3", "HUMAN_L4", "VDEVICE", "UNKNOWN"
};

static const char *gStatusNames[] = { "passed", "failed", "skipped", "error" };

static char *copyString(const char *szText)
{
    char *pCopy;
    size_t length;

    if (szText == NULL)
    {
        return NULL;
    }
    length = strlen(szText) + 1;
    pCopy = (char *)malloc(length);
    if (pCopy != NULL)
    {
        memcpy(pCopy, szText, length);
    }
    return pCopy;
}

static void releaseResults(void)
{
    for (int i = 0; i < gSuiteCount; i++)
    {
        for (int j = 0; j < gSuites[i].count; j++)
        {
            free(gSuites[i].tests[j].name);
            free(gSuites[i].tests[j].message);
            free(gSuites[i].tests[j].location);
        }
        free(gSuites[i].tests);
        free(gSuites[i].name);
    }
    free(gSuites);
    gSuites = NULL;
    gSuiteCount = 0;
    gSuiteCapacity = 0;
    gCollectFailed = false;
}

/* Out of memory recording a suite or test: stop collecting, so later tests
 * are not filed under the wrong suite, and refuse to write a partial file. */
static void collectFailed(void)
{
    if (!gCollectFailed)
    {
        UT_LOG_ERROR("Results: out of memory, so the results are incomplete");
    }
    gCollectFailed = true;
}

/* copyString() for text that must not be lost: a failed copy fails collection. */
static char *copyRequired(const char *szText)
{
    char *pCopy = copyString(szText);

    if (pCopy == NULL && szText != NULL)
    {
        collectFailed();
    }
    return pCopy;
}

void UT_results_set_filename(const char *szPath)
{
    free(gResultsPath);
    gResultsPath = copyString(szPath);
    gResultsDefault = false;
}

const char *UT_results_use_default(const char *szLogFile)
{
    char dir[PATH_MAX];
    char path[PATH_MAX];
    const char *szRunDir = getenv("XTS_RUN_DIR");
    const char *pSlash = szLogFile ? strrchr(szLogFile, '/') : NULL;

    if (gResultsPath != NULL)
    {
        return NULL;
    }
    if (szRunDir != NULL && szRunDir[0] != '\0')
    {
        snprintf(dir, sizeof(dir), "%s", szRunDir);
    }
    else if (pSlash != NULL && pSlash != szLogFile)
    {
        snprintf(dir, sizeof(dir), "%.*s", (int)(pSlash - szLogFile), szLogFile);
    }
    else
    {
        snprintf(dir, sizeof(dir), "%s", pSlash ? "/" : "/tmp");
    }
    if (access(dir, W_OK) != 0)
    {
        UT_LOG(UT_LOG_ASCII_YELLOW "Results: can't write to [%s], so no results file (-r <file> to choose one)" UT_LOG_ASCII_NC, dir);
        return NULL;
    }
    if (snprintf(path, sizeof(path), "%s/%s-results.yaml", dir, gProgram) >= (int)sizeof(path))
    {
        UT_LOG(UT_LOG_ASCII_YELLOW "Results: path too long under [%s], so no results file" UT_LOG_ASCII_NC, dir);
        return NULL;
    }
    gResultsPath = copyString(path);
    gResultsDefault = (gResultsPath != NULL);
    return gResultsPath;
}

/* A default file that can't be written warns; one asked for with -r fails the run. */
static UT_status_t writeFailed(void)
{
    if (gResultsDefault)
    {
        UT_LOG(UT_LOG_ASCII_YELLOW "Results: can't write [%s], so no results file" UT_LOG_ASCII_NC, gResultsPath);
        releaseResults();
        return UT_STATUS_OK;
    }
    UT_LOG_ERROR("Results: can't write [%s]", gResultsPath);
    releaseResults();
    return UT_STATUS_FAILURE;
}

bool UT_results_enabled(void)
{
    return gResultsPath != NULL;
}

void UT_results_add_profile(const char *szPath)
{
    if (szPath == NULL)
    {
        return;
    }
    if (gProfileCount == UT_RESULTS_MAX_PROFILES)
    {
        UT_LOG_ERROR("Results: more than %d profiles, [%s] not recorded", UT_RESULTS_MAX_PROFILES, szPath);
        return;
    }
    gProfiles[gProfileCount] = copyString(szPath);
    if (gProfiles[gProfileCount] != NULL)
    {
        gProfileCount++;
    }
}

void UT_results_set_program(const char *szArgv0)
{
    const char *pSlash;

    if (szArgv0 == NULL)
    {
        return;
    }
    pSlash = strrchr(szArgv0, '/');
    snprintf(gProgram, sizeof(gProgram), "%s", pSlash ? pSlash + 1 : szArgv0);
}

double UT_results_now(void)
{
    struct timespec now;

    clock_gettime(CLOCK_MONOTONIC, &now);
    return (double)now.tv_sec + (double)now.tv_nsec / 1e9;
}

void UT_results_begin(const char *szBackend)
{
    time_t now = time(NULL);
    struct tm utc;

    releaseResults();
    snprintf(gBackend, sizeof(gBackend), "%s", szBackend ? szBackend : "");
    gmtime_r(&now, &utc);
    strftime(gStarted, sizeof(gStarted), "%Y-%m-%dT%H:%M:%SZ", &utc);
    gStartedMono = UT_results_now();
}

void UT_results_add_suite(const char *szName, UT_groupID_t level)
{
    UT_result_suite_t *pSuite;

    if (gCollectFailed)
    {
        return;
    }
    if (gSuiteCount == gSuiteCapacity)
    {
        int capacity = gSuiteCapacity ? gSuiteCapacity * 2 : 16;
        UT_result_suite_t *pGrown = (UT_result_suite_t *)realloc(gSuites, capacity * sizeof(UT_result_suite_t));
        if (pGrown == NULL)
        {
            collectFailed();
            return;
        }
        gSuites = pGrown;
        gSuiteCapacity = capacity;
    }
    pSuite = &gSuites[gSuiteCount++];
    memset(pSuite, 0, sizeof(*pSuite));
    pSuite->name = copyRequired(szName ? szName : "");
    pSuite->level = level;
}

void UT_results_add_test(const char *szName, UT_result_status_t status, double duration_s,
                         const char *szMessage, const char *szLocation)
{
    UT_result_suite_t *pSuite;
    UT_result_test_t *pTest;

    if (gSuiteCount == 0)
    {
        UT_results_add_suite("", UT_TESTS_UNKNOWN);
    }
    if (gCollectFailed)
    {
        return;
    }
    pSuite = &gSuites[gSuiteCount - 1];
    if (pSuite->count == pSuite->capacity)
    {
        int capacity = pSuite->capacity ? pSuite->capacity * 2 : 16;
        UT_result_test_t *pGrown = (UT_result_test_t *)realloc(pSuite->tests, capacity * sizeof(UT_result_test_t));
        if (pGrown == NULL)
        {
            collectFailed();
            return;
        }
        pSuite->tests = pGrown;
        pSuite->capacity = capacity;
    }
    pTest = &pSuite->tests[pSuite->count++];
    pTest->name = copyRequired(szName ? szName : "");
    pTest->status = status;
    pTest->duration_s = duration_s < 0 ? 0 : duration_s;
    pTest->message = (szMessage && *szMessage) ? copyRequired(szMessage) : NULL;
    pTest->location = (szLocation && *szLocation) ? copyRequired(szLocation) : NULL;
}

/* Write a YAML double-quoted scalar, escaping anything YAML or a reader could misread. */
static void writeString(FILE *pFile, const char *szText)
{
    const unsigned char *p = (const unsigned char *)(szText ? szText : "");

    fputc('"', pFile);
    for (; *p; p++)
    {
        switch (*p)
        {
            case '"':  fputs("\\\"", pFile); break;
            case '\\': fputs("\\\\", pFile); break;
            case '\n': fputs("\\n", pFile); break;
            case '\r': fputs("\\r", pFile); break;
            case '\t': fputs("\\t", pFile); break;
            default:
                if (*p < 0x20 || *p == 0x7f)
                {
                    fprintf(pFile, "\\x%02x", *p);
                }
                else
                {
                    fputc(*p, pFile);
                }
                break;
        }
    }
    fputc('"', pFile);
}

static const char *levelName(UT_groupID_t level)
{
    if ((int)level < 0 || level >= UT_TESTS_MAX)
    {
        return "UNKNOWN";
    }
    return gLevelNames[level];
}

/* The file is written beside its final name and renamed over it, so a
 * symlink (or anything else) already at that name is replaced, never
 * followed or truncated; a run that dies part way leaves no half file.
 * Created 0644 less the umask, not fopen's 0666. The temporary name is
 * made here rather than by mkstemp(), whose 0600 would need the umask to
 * widen, and umask() can only be read by changing it for every thread. */
static char gTempPath[PATH_MAX];

#define UT_RESULTS_TEMP_TRIES (100)

static FILE *openResultsFile(const char *szPath)
{
    FILE *pFile;
    int fd = -1;
    unsigned int seed = (unsigned int)getpid() ^ (unsigned int)(UT_results_now() * 1e6);

    for (int i = 0; i < UT_RESULTS_TEMP_TRIES && fd < 0; i++)
    {
        seed = seed * 1103515245u + 12345u;
        if (snprintf(gTempPath, sizeof(gTempPath), "%s.%ld.%08x", szPath, (long)getpid(), seed)
            >= (int)sizeof(gTempPath))
        {
            break;
        }
        fd = open(gTempPath, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC,
                  S_IRUSR | S_IWUSR | S_IRGRP | S_IROTH);
        if (fd < 0 && errno != EEXIST)
        {
            break;
        }
    }
    if (fd < 0)
    {
        gTempPath[0] = '\0';
        return NULL;
    }
    pFile = fdopen(fd, "w");
    if (pFile == NULL)
    {
        close(fd);
        unlink(gTempPath);
        gTempPath[0] = '\0';
        return NULL;
    }
    return pFile;
}

/* Close the temporary file and move it to szPath; false on any failure.
 * ferror() catches an earlier write that failed: stdio can drop the data
 * it couldn't write, so a later fflush() may still succeed on what's left
 * and the file would be published short. */
static bool closeResultsFile(FILE *pFile, const char *szPath)
{
    bool ok = (fflush(pFile) == 0) && (ferror(pFile) == 0) && (fsync(fileno(pFile)) == 0);

    ok = (fclose(pFile) == 0) && ok;
    ok = ok && (rename(gTempPath, szPath) == 0);
    if (!ok)
    {
        unlink(gTempPath);
    }
    gTempPath[0] = '\0';
    return ok;
}

UT_status_t UT_results_write(void)
{
    FILE *pFile;
    struct utsname host;
    bool haveHost;
    int totals[4] = { 0, 0, 0, 0 };
    double duration = UT_results_now() - gStartedMono;

    if (gResultsPath == NULL)
    {
        releaseResults();
        return UT_STATUS_OK;
    }
    if (gCollectFailed)
    {
        return writeFailed();
    }

    pFile = openResultsFile(gResultsPath);
    if (pFile == NULL)
    {
        return writeFailed();
    }

    for (int i = 0; i < gSuiteCount; i++)
    {
        for (int j = 0; j < gSuites[i].count; j++)
        {
            totals[gSuites[i].tests[j].status]++;
        }
    }

    fprintf(pFile, "schema: test-results/1\n");
    haveHost = (uname(&host) == 0);
    fprintf(pFile, "run:\n  id: ");
    {
        /* Host and pid keep runs started in the same second apart. */
        char id[256];
        snprintf(id, sizeof(id), "%s-%s-%s-%ld", gStarted, gProgram,
                 haveHost ? host.nodename : "unknown", (long)getpid());
        writeString(pFile, id);
    }
    fprintf(pFile, "\n  started: ");
    writeString(pFile, gStarted);
    fprintf(pFile, "\n  duration_s: %.6f\n", duration < 0 ? 0.0 : duration);
    fprintf(pFile, "  producer:\n    name: \"ut-core\"\n    version: ");
    writeString(pFile, UT_VERSION);
    fprintf(pFile, "\n    backend: ");
    writeString(pFile, gBackend);
    fprintf(pFile, "\n");
    if (haveHost)
    {
        fprintf(pFile, "  target:\n    arch: ");
        writeString(pFile, host.machine);
        fprintf(pFile, "\n    hostname: ");
        writeString(pFile, host.nodename);
        fprintf(pFile, "\n");
    }
    if (gProfileCount > 0)
    {
        fprintf(pFile, "  profile:\n");
        for (int i = 0; i < gProfileCount; i++)
        {
            fprintf(pFile, "    - ");
            writeString(pFile, gProfiles[i]);
            fprintf(pFile, "\n");
        }
    }
    fprintf(pFile, "totals:\n  passed: %d\n  failed: %d\n  skipped: %d\n  errors: %d\n",
            totals[UT_RESULT_PASSED], totals[UT_RESULT_FAILED], totals[UT_RESULT_SKIPPED], totals[UT_RESULT_ERROR]);
    fprintf(pFile, "suites:%s\n", gSuiteCount ? "" : " []");
    for (int i = 0; i < gSuiteCount; i++)
    {
        UT_result_suite_t *pSuite = &gSuites[i];

        fprintf(pFile, "  - name: ");
        writeString(pFile, pSuite->name);
        fprintf(pFile, "\n    level: %s\n    tests:%s\n", levelName(pSuite->level), pSuite->count ? "" : " []");
        for (int j = 0; j < pSuite->count; j++)
        {
            UT_result_test_t *pTest = &pSuite->tests[j];

            fprintf(pFile, "      - name: ");
            writeString(pFile, pTest->name);
            fprintf(pFile, "\n        status: %s\n        duration_s: %.6f\n",
                    gStatusNames[pTest->status], pTest->duration_s);
            if (pTest->message)
            {
                fprintf(pFile, "        message: ");
                writeString(pFile, pTest->message);
                fprintf(pFile, "\n");
            }
            if (pTest->location)
            {
                fprintf(pFile, "        location: ");
                writeString(pFile, pTest->location);
                fprintf(pFile, "\n");
            }
        }
    }

    if (!closeResultsFile(pFile, gResultsPath))
    {
        return writeFailed();
    }
    UT_LOG(UT_LOG_ASCII_GREEN "Results" UT_LOG_ASCII_NC ":[" UT_LOG_ASCII_YELLOW "%s" UT_LOG_ASCII_NC "]", gResultsPath);
    releaseResults();
    return UT_STATUS_OK;
}
