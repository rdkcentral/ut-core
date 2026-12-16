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
 * @file stream_error.c
 * @brief LD_PRELOAD shim: a results file whose earlier write failed.
 *
 * When a stdio write fails, the stream's error indicator is set and the
 * data that couldn't be written may be dropped, so a later fflush() can
 * still succeed. This shim gives the results writer that stream: before
 * fflush() on a file whose path starts with $UT_STREAM_ERROR_PATH, it sets
 * the stream's error indicator (by reading from the write-only stream) and
 * prints "stream_error: ..." to stderr. The writer must then refuse to
 * publish the file. run_results_tests.sh builds and uses it.
 */

#define _GNU_SOURCE
#include <dlfcn.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int fflush(FILE *pFile)
{
    static int (*realFflush)(FILE *);
    const char *szMatch = getenv("UT_STREAM_ERROR_PATH");

    if (realFflush == NULL)
    {
        realFflush = (int (*)(FILE *))dlsym(RTLD_NEXT, "fflush");
    }
    if (pFile != NULL && szMatch != NULL && *szMatch != '\0')
    {
        char link[64];
        char path[PATH_MAX];
        ssize_t len;

        snprintf(link, sizeof(link), "/proc/self/fd/%d", fileno(pFile));
        len = readlink(link, path, sizeof(path) - 1);
        if (len > 0)
        {
            path[len] = '\0';
            if (strncmp(path, szMatch, strlen(szMatch)) == 0 && !ferror(pFile))
            {
                (void)fgetc(pFile); /* write-only stream: sets the error indicator */
                fprintf(stderr, "stream_error: error set on %s (ferror %d)\n", path, ferror(pFile) != 0);
            }
        }
    }
    return realFflush(pFile);
}
