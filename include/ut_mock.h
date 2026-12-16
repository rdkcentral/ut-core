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

/** @brief
 * UT wrapper to the Fake Function Framework (FFF) for the C / CUnit path.
 *
 * The C counterpart of ut_gmock.h: lets a C test replace a C dependency with
 * a fake, program what the fake returns or does, and then check how it was
 * called. Every check fails through the ut-core CUnit assertions
 * (UT_ASSERT_*), never through a second framework, so an unmet expectation
 * fails its test like any other CUnit assertion, and is reported in the log
 * and the results file.
 *
 * FFF is fetched at a pinned version by build.sh (framework/fff/fff.h).
 * Include this header explicitly; ut.h does not pull it in, so projects that
 * do not mock never see FFF's macros.
 *
 * FFF records calls rather than pre-programming them, so the UT_MOCK_EXPECT_*
 * checks are written after the code under test has run:
 *
 * @code
 * #include <ut.h>
 * #include <ut_mock.h>
 *
 * UT_MOCK_VALUE_FUNC(int, hal_open, const char *);   // fake int hal_open(const char *)
 * UT_MOCK_VOID_FUNC(hal_close, int);                  // fake void hal_close(int)
 *
 * void test_open_close(void)
 * {
 *     UT_MOCK_RESET(hal_open);
 *     UT_MOCK_RESET(hal_close);
 *     UT_MOCK_RESET_HISTORY();
 *     UT_MOCK_RETURN(hal_open, 7);
 *
 *     code_under_test();
 *
 *     UT_MOCK_EXPECT_CALL_COUNT(hal_open, 1);
 *     UT_MOCK_EXPECT_ARG_STRING_EQUAL(hal_open, 0, "/dev/sensor");
 *     UT_MOCK_EXPECT_ARG_EQUAL(hal_close, 0, 7);
 *     UT_MOCK_EXPECT_CALL_ORDER(0, hal_open);
 *     UT_MOCK_EXPECT_CALL_ORDER(1, hal_close);
 * }
 * @endcode
 *
 * Arguments are numbered from 0, as in FFF (arg0 is the first argument).
 * Calls are numbered from 0 in the order they happened.
 *
 * ut-core defines FFF's globals (src/c_source/ut_mock.c). To change
 * FFF_ARG_HISTORY_LEN or FFF_CALL_HISTORY_LEN, set them for the whole build
 * (CFLAGS / XCFLAGS), never in a single file, so every object agrees on the
 * size of the history.
 */
/** @addtogroup UT_MOCK
 * @{
 */

#ifndef __UT_MOCK_H
#define __UT_MOCK_H

#if defined(__has_include)
#if !__has_include(<fff.h>)
#error "ut_mock.h needs FFF (fff.h). Run ut-core's build.sh for VARIANT=C to fetch it into framework/fff, and make sure that directory is on the include path."
#endif
#endif

#include <fff.h>
#include <ut.h>

/* ---- Declaring and defining fakes ------------------------------------- */

/**
 * @brief Declares and defines a fake of a value-returning C function.
 *
 * Use in one .c file when the fake is only needed there. Pass the argument
 * types only, without names; pass none for a function taking (void).
 *
 * @code
 * UT_MOCK_VALUE_FUNC(int, hal_read, int, int *);   // int hal_read(int, int *)
 * UT_MOCK_VALUE_FUNC(int, hal_version);            // int hal_version(void)
 * @endcode
 */
#define UT_MOCK_VALUE_FUNC(...) FAKE_VALUE_FUNC(__VA_ARGS__)

/**
 * @brief Declares and defines a fake of a void C function.
 *
 * @code
 * UT_MOCK_VOID_FUNC(hal_close, int);               // void hal_close(int)
 * @endcode
 */
#define UT_MOCK_VOID_FUNC(...) FAKE_VOID_FUNC(__VA_ARGS__)

/**
 * @brief Declares a fake of a value-returning function, for a shared header.
 *
 * Pair with UT_MOCK_DEFINE_VALUE_FUNC in exactly one .c file when several
 * test files use the same fake (this is what scripts/autogenerate_fff.sh
 * emits).
 */
#define UT_MOCK_DECLARE_VALUE_FUNC(...) DECLARE_FAKE_VALUE_FUNC(__VA_ARGS__)

/**
 * @brief Defines a fake declared with UT_MOCK_DECLARE_VALUE_FUNC.
 */
#define UT_MOCK_DEFINE_VALUE_FUNC(...) DEFINE_FAKE_VALUE_FUNC(__VA_ARGS__)

/**
 * @brief Declares a fake of a void function, for a shared header.
 */
#define UT_MOCK_DECLARE_VOID_FUNC(...) DECLARE_FAKE_VOID_FUNC(__VA_ARGS__)

/**
 * @brief Defines a fake declared with UT_MOCK_DECLARE_VOID_FUNC.
 */
#define UT_MOCK_DEFINE_VOID_FUNC(...) DEFINE_FAKE_VOID_FUNC(__VA_ARGS__)

/* ---- Resetting --------------------------------------------------------- */

/**
 * @brief Clears a fake: call count, recorded arguments, return values and
 * custom functions. Call at the start of every test that uses the fake.
 */
#define UT_MOCK_RESET(name) RESET_FAKE(name)

/**
 * @brief Clears the global call order used by UT_MOCK_EXPECT_CALL_ORDER.
 */
#define UT_MOCK_RESET_HISTORY() \
    do                          \
    {                           \
        FFF_RESET_HISTORY();    \
    } while (0)

/* ---- Programming behaviour --------------------------------------------- */

/**
 * @brief Makes every call to the fake return @p value.
 */
#define UT_MOCK_RETURN(name, value)       \
    do                                    \
    {                                     \
        name##_fake.return_val = (value); \
    } while (0)

/**
 * @brief Makes successive calls return the elements of @p array in turn;
 * once the sequence runs out, the last element is returned again.
 *
 * @p array must outlive the calls (use a static or test-scope array).
 */
#define UT_MOCK_RETURN_SEQ(name, array, len)   \
    do                                         \
    {                                          \
        SET_RETURN_SEQ(name, (array), (len));  \
    } while (0)

/**
 * @brief Runs @p function in place of the fake on every call. The function
 * has the faked function's signature; its return value is what the fake
 * returns. Use it to fill out-parameters or check arguments as they arrive.
 */
#define UT_MOCK_INVOKE(name, function)       \
    do                                       \
    {                                        \
        name##_fake.custom_fake = (function); \
    } while (0)

/**
 * @brief Runs the functions in @p array on successive calls; once the
 * sequence runs out, the last function runs again.
 */
#define UT_MOCK_INVOKE_SEQ(name, array, len)       \
    do                                             \
    {                                              \
        SET_CUSTOM_FAKE_SEQ(name, (array), (len)); \
    } while (0)

/* ---- Reading what happened --------------------------------------------- */

/**
 * @brief Number of times the fake has been called since it was reset.
 */
#define UT_MOCK_CALL_COUNT(name) (name##_fake.call_count)

/**
 * @brief Argument @p n (from 0) of the most recent call.
 */
#define UT_MOCK_ARG(name, n) (name##_fake.arg##n##_val)

/**
 * @brief Argument @p n (from 0) of call @p call (from 0). Only the first
 * FFF_ARG_HISTORY_LEN calls are recorded.
 */
#define UT_MOCK_ARG_HISTORY(name, n, call) (name##_fake.arg##n##_history[(call)])

/* ---- Expectations: each fails through CUnit ---------------------------- */

/**
 * @brief Expects the fake to have been called exactly @p count times.
 */
#define UT_MOCK_EXPECT_CALL_COUNT(name, count)                \
    do                                                        \
    {                                                         \
        UT_ASSERT_EQUAL((int)UT_MOCK_CALL_COUNT(name), (int)(count)); \
    } while (0)

/**
 * @brief Expects the fake not to have been called.
 */
#define UT_MOCK_EXPECT_NOT_CALLED(name)                 \
    do                                                  \
    {                                                   \
        UT_ASSERT_EQUAL((int)UT_MOCK_CALL_COUNT(name), 0); \
    } while (0)

/**
 * @brief Expects the fake to have been called at least @p count times.
 */
#define UT_MOCK_EXPECT_CALLED_AT_LEAST(name, count)                   \
    do                                                                \
    {                                                                 \
        UT_ASSERT_TRUE(UT_MOCK_CALL_COUNT(name) >= (unsigned int)(count)); \
    } while (0)

/**
 * @brief Expects the fake to have been called at most @p count times.
 */
#define UT_MOCK_EXPECT_CALLED_AT_MOST(name, count)                    \
    do                                                                \
    {                                                                 \
        UT_ASSERT_TRUE(UT_MOCK_CALL_COUNT(name) <= (unsigned int)(count)); \
    } while (0)

/**
 * @brief Expects argument @p n of the most recent call to equal the integer
 * @p expected, compared at the argument's own width (a uint64_t is not
 * cut to int first). Fails if the fake was never called.
 */
#define UT_MOCK_EXPECT_ARG_EQUAL(name, n, expected)                        \
    do                                                                     \
    {                                                                      \
        if (UT_MOCK_CALL_COUNT(name) == 0)                                 \
        {                                                                  \
            UT_FAIL("UT_MOCK_EXPECT_ARG_EQUAL: " #name " was never called"); \
        }                                                                  \
        else                                                               \
        {                                                                  \
            UT_ASSERT_TRUE(UT_MOCK_ARG(name, n) == (expected));            \
        }                                                                  \
    } while (0)

/**
 * @brief Expects pointer argument @p n of the most recent call to equal
 * @p expected. Fails if the fake was never called.
 */
#define UT_MOCK_EXPECT_ARG_PTR_EQUAL(name, n, expected)                        \
    do                                                                         \
    {                                                                          \
        if (UT_MOCK_CALL_COUNT(name) == 0)                                     \
        {                                                                      \
            UT_FAIL("UT_MOCK_EXPECT_ARG_PTR_EQUAL: " #name " was never called"); \
        }                                                                      \
        else                                                                   \
        {                                                                      \
            UT_ASSERT_PTR_EQUAL(UT_MOCK_ARG(name, n), (expected));             \
        }                                                                      \
    } while (0)

/**
 * @brief Expects string argument @p n of the most recent call to equal
 * @p expected. Only the pointer is recorded, so the string must still be
 * valid when this check runs. Fails if the fake was never called or the
 * argument was NULL.
 */
#define UT_MOCK_EXPECT_ARG_STRING_EQUAL(name, n, expected)                        \
    do                                                                            \
    {                                                                             \
        if (UT_MOCK_CALL_COUNT(name) == 0)                                        \
        {                                                                         \
            UT_FAIL("UT_MOCK_EXPECT_ARG_STRING_EQUAL: " #name " was never called"); \
        }                                                                         \
        else if (UT_MOCK_ARG(name, n) == NULL)                                    \
        {                                                                         \
            UT_FAIL("UT_MOCK_EXPECT_ARG_STRING_EQUAL: " #name " argument was NULL"); \
        }                                                                         \
        else                                                                      \
        {                                                                         \
            UT_ASSERT_STRING_EQUAL((expected), UT_MOCK_ARG(name, n));             \
        }                                                                         \
    } while (0)

/**
 * @brief Expects argument @p n of call @p call (both from 0) to equal the
 * integer @p expected. Fails if that call did not happen or was not
 * recorded (beyond FFF_ARG_HISTORY_LEN).
 */
#define UT_MOCK_EXPECT_NTH_ARG_EQUAL(name, call, n, expected)                         \
    do                                                                                \
    {                                                                                 \
        if ((unsigned int)(call) >= UT_MOCK_CALL_COUNT(name) ||                       \
            (unsigned int)(call) >= FFF_ARG_HISTORY_LEN)                              \
        {                                                                             \
            UT_FAIL("UT_MOCK_EXPECT_NTH_ARG_EQUAL: " #name " call " #call " not recorded"); \
        }                                                                             \
        else                                                                          \
        {                                                                             \
            UT_ASSERT_TRUE(UT_MOCK_ARG_HISTORY(name, n, call) == (expected));         \
        }                                                                             \
    } while (0)

/**
 * @brief Expects the fake @p name to have been call number @p index (from 0)
 * among all fakes since UT_MOCK_RESET_HISTORY(). Use to check call order
 * across several fakes.
 */
#define UT_MOCK_EXPECT_CALL_ORDER(index, name)                                         \
    do                                                                                 \
    {                                                                                  \
        if ((unsigned int)(index) >= fff.call_history_idx)                             \
        {                                                                              \
            UT_FAIL("UT_MOCK_EXPECT_CALL_ORDER: call " #index " (" #name ") never happened"); \
        }                                                                              \
        else                                                                           \
        {                                                                              \
            UT_ASSERT_PTR_EQUAL((void *)fff.call_history[(index)], (void *)(name));    \
        }                                                                              \
    } while (0)

/** @} */ // End of UT_MOCK

#endif /* __UT_MOCK_H */
