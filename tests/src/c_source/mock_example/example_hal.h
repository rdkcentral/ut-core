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
 * @file example_hal.h
 * @brief A small C dependency (a sensor interface) that ut_test_mock.c fakes with
 * FFF. The example build generates mock_example_hal.h/.c and a starter
 * test into tests/build/generated_mocks with scripts/autogenerate_mock.sh.
 */

#ifndef EXAMPLE_HAL_H
#define EXAMPLE_HAL_H

#ifdef __cplusplus
extern "C" {
#endif

typedef enum
{
    EXAMPLE_HAL_OK = 0,
    EXAMPLE_HAL_ERROR
} exampleHal_status_t;

/* Open the named sensor; the handle is written to pHandle. */
exampleHal_status_t exampleHal_open(const char *pDeviceName, int *pHandle);

/* Read one sample from an open sensor into pValue. */
exampleHal_status_t exampleHal_read(int handle, int *pValue);

/* Close a sensor opened with exampleHal_open(). */
void exampleHal_close(int handle);

/* Version of the interface. */
int exampleHal_getVersion(void);

#ifdef __cplusplus
}
#endif

#endif /* EXAMPLE_HAL_H */
