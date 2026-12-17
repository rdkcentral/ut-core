/**
*  If not stated otherwise in this file or this component's LICENSE
*  file the following copyright and licenses apply:
*
*  Copyright 2023 RDK Management
*
*  Licensed under the Apache License, Version 2.0 (the License);
*  you may not use this file except in compliance with the License.
*  You may obtain a copy of the License at
*
*  http://www.apache.org/licenses/LICENSE-2.0
*
*  Unless required by applicable law or agreed to in writing, software
*  distributed under the License is distributed on an AS IS BASIS,
*  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
*  See the License for the specific language governing permissions and
*  limitations under the License.
*/
/* Auto-generated FFF fakes for example_hal.h by autogenerate_fff.sh. */
#include "mock_example_hal.h"

/* A fake of a deprecated function must still refer to it. */
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"

UT_MOCK_DEFINE_VALUE_FUNC(exampleHal_status_t, exampleHal_open, const char *, int *);
UT_MOCK_DEFINE_VALUE_FUNC(exampleHal_status_t, exampleHal_read, int, int *);
UT_MOCK_DEFINE_VOID_FUNC(exampleHal_close, int);
UT_MOCK_DEFINE_VALUE_FUNC(int, exampleHal_getVersion);

void mock_example_hal_reset_all(void)
{
    UT_MOCK_RESET(exampleHal_open);
    UT_MOCK_RESET(exampleHal_read);
    UT_MOCK_RESET(exampleHal_close);
    UT_MOCK_RESET(exampleHal_getVersion);
    UT_MOCK_RESET_HISTORY();
}
