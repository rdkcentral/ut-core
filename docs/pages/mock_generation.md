# Generating mocks and starter tests

Run commands from the ut-core repository root unless a block explicitly changes
directory. Generation needs Bash 4 or newer and Perl, but no built test framework.
The files below are actual generated output, with copyright headers and repetitive
bodies omitted where noted.

## C: generate from a header file

The existing sample input is
[`example_hal.h`](../../tests/src/c_source/mock_example/example_hal.h).
Its filename and identifiers are retained here to match the checked-in file;
the generator works with supported C header files, not a particular component
type. These are its guards, type and function declarations (file comments omitted):

```c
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

exampleHal_status_t exampleHal_open(const char *pDeviceName, int *pHandle);
exampleHal_status_t exampleHal_read(int handle, int *pValue);
void exampleHal_close(int handle);
int exampleHal_getVersion(void);

#ifdef __cplusplus
}
#endif

#endif /* EXAMPLE_HAL_H */
```

```bash
# Generate C mocks and starter tests from the sample header file.
# -f selects the input header; -o selects the output directory.
./scripts/autogenerate_mock.sh \
    -f tests/src/c_source/mock_example/example_hal.h \
    -o generated_mocks/c
```

The command reports four faked functions and no skipped declarations. Its output is:

```text
generated_mocks/c/
  example_hal.h
  mock_example_hal.h
  mock_example_hal.c
  test_example_hal.c
```

`example_hal.h` is a copy of the input. The mock header includes that API and
`ut_mock.h`, then declares the fakes:

```c
UT_MOCK_DECLARE_VALUE_FUNC(exampleHal_status_t, exampleHal_open, const char *, int *);
UT_MOCK_DECLARE_VALUE_FUNC(exampleHal_status_t, exampleHal_read, int, int *);
UT_MOCK_DECLARE_VOID_FUNC(exampleHal_close, int);
UT_MOCK_DECLARE_VALUE_FUNC(int, exampleHal_getVersion);

/* Reset every fake above and the call order. */
void mock_example_hal_reset_all(void);
```

The matching `.c` file defines each fake and the reset helper. The starter test
file contains one test per function; here is its first test:

```c
/* Auto-generated CUnit skeleton for example_hal.h. */
#include <ut.h>
#include "mock_example_hal.h"

static void test_exampleHal_open_L1(void)
{
    mock_example_hal_reset_all();
    /* TODO: configure fake return values or custom handlers. */
    /* TODO: call the code under test, then check results and recorded calls. */
    UT_FAIL("TODO: implement test_exampleHal_open_L1");
}
```

The file also defines `int register_example_hal_tests(void)`. It creates an L1
suite and registers all four tests, returning 0 on success or -1 on a registration
failure.

To integrate this generated skeleton into your own C test project:

1. Add the output directory to its include paths, and compile
   `mock_example_hal.c` and `test_example_hal.c` with the C variant (`UT_CUNIT`).
2. Declare `extern int register_example_hal_tests(void);` in your runner. Call it
   after `UT_init()` and before `UT_run_tests()`, checking the return value.
3. Replace each TODO body with mock setup, a call to your code under test, and
   assertions about results and recorded calls. Do not link the real dependency
   implementations alongside their generated fakes.

The TODO tests deliberately fail. Generating them is not the same as implementing
meaningful tests, and a completed ut-core run can exit 0 even when assertions fail;
read its test results as well.

## C++: generate from an interface

Create `generated_mocks/input`, then save the following as
`generated_mocks/input/ISensor.h`:

```bash
# Create an ignored directory for the sample input header file.
mkdir -p generated_mocks/input
```

```cpp
#ifndef ISENSOR_H
#define ISENSOR_H

class ISensor
{
public:
    virtual ~ISensor() = default;
    virtual int read(const char *name) = 0;
    virtual bool calibrate(int channel, int value) = 0;
    virtual void reset() = 0;
};

#endif
```

Generate its mock and starter tests:

```bash
# Generate C++ mocks and starter tests from the interface header file.
# -f selects the input header; -o selects the output directory.
./scripts/autogenerate_mock.sh \
    -f generated_mocks/input/ISensor.h \
    -o generated_mocks/cpp
```

The output is:

```text
generated_mocks/cpp/
  ISensor.h
  mock_isensor.h
  test_isensor.cpp
```

The mock header includes the input interface and defines:

```cpp
class MockISensor : public ISensor
{
public:
    UT_MOCK_METHOD(int, read, (const char *name), (override));
    UT_MOCK_METHOD(bool, calibrate, (int channel, int value), (override));
    UT_MOCK_METHOD(void, reset, (), (override));
};
```

The starter file contains this fixture and test, followed by placeholders for the
other two methods:

```cpp
class TestISensor : public UTCore
{
public:
    TestISensor() : UTCore() {}
    ~TestISensor() override = default;
};

UT_ADD_TEST_TO_GROUP(TestISensor, UT_TESTS_L1)

UT_ADD_TEST(TestISensor, read_L1)
{
    MockISensor mock;
    // TODO: set expectations, e.g.
    // UT_MOCK_EXPECT_CALL(mock, read(UT_MOCK_ANY)).WillOnce(UT_MOCK_RETURN(/* value */));
    // TODO: drive the code under test with 'mock' and assert the result.
    (void)mock;
}
```

Add the output directory to your C++ project's includes and compile
`test_isensor.cpp` with `VARIANT=CPP` and your runner. The registration macros
register the tests; there is no C-style registration function to call.

The existing C++ generator emits TODO-only stubs, not failing TODO assertions.
An empty stub passing does not demonstrate tested behaviour. Replace the
illustrative expectation comments with correctly typed expectations for each
method, exercise the code under test, and assert its results.

## Build and run the working repository examples

The generated skeletons above are unfinished. The repository separately supplies
handwritten, working examples:

| Backend | Working example |
| --- | --- |
| C / FFF | `tests/src/c_source/ut_test_mock.c` |
| C++ / GoogleMock | `tests/src/cpp_source/ut_test_gmock.cpp` |

On a Linux host with the repository's build prerequisites, build and run the C
example as part of the self-tests:

```bash
# Build the C self-tests and regenerate the example's mocks.
make -C tests VARIANT=C

# Run the handwritten examples in basic reporting mode (-b).
./tests/build/bin/run.sh -b

# Check that met and unmet mock expectations are reported correctly.
./tests/build/bin/test_ut_mock.sh
```

The build regenerates the C example's mocks in `tests/build/generated_mocks`.
Its handwritten tests register their own suite, not the generated TODO tests.
`test_ut_mock.sh` checks both successful expectations and intentionally unmet
expectations, including their reported failures.

To switch to and run the C++ example, clean the previous variant's build products
first:

```bash
# Remove the previous variant's build products before switching backends.
make -C tests clean

# Build the C++ self-tests using GoogleTest and GoogleMock.
make -C tests VARIANT=CPP

# Run the handwritten examples in basic reporting mode (-b).
./tests/build/bin/run.sh -b
```

These commands run the working examples, not the generated TODO skeletons.
The C++ example includes a disabled unmet-expectation demonstration; do not
interpret a disabled test as validation of that failure case.

## Run the generator regression checks

These checks generate fresh output, compile the C/C++ skeletons and working
examples, and verify language selection and conditional C declarations. They
require both variants' downloaded headers: FFF, CUnit, ut-control, and
googletest/GoogleMock 1.15.2. The normal C and C++ builds above fetch those
dependencies. The checks do not run the unfinished generated tests.

Install xts as described in its documentation if it is not already available.
Register this alias once; on subsequent runs refresh it after changes to the card:

```bash
# Enter the directory containing the generator test card.
cd scripts

# Register the local test card under a machine-wide alias (once).
xts alias add ./test.xts --name ut-core-generators

# Allocate an isolated directory for this run's outputs.
export XTS_RUN_DIR=$(mktemp -d)

# Keep temporary files within this run directory.
export TMPDIR="$XTS_RUN_DIR/tmp"

# Create the temporary-file directory before running checks.
mkdir -p "$TMPDIR"

# List the suites and generator checks available through the alias.
xts ut-core-generators test list

# Run the generator regression checks.
xts ut-core-generators test core
```

If the checkout also includes the emulator generator, append `--mocks` to the last
command to select only the mock checks. The core suite on the mock-only branch
already runs just those checks. Each new run needs a fresh exported run directory.

## Options, limitations and regeneration

`--language c` or `--language cpp` explicitly selects the input language.
Otherwise the script inspects declarations, not the header extension. For mixed
or ambiguous input it stops before writing files and asks for that override.
Use `-c <Class>` to select a C++ interface other than the first class.

C emits fakes for the supported plain-function subset, up to 20 arguments, and
preserves conditional declarations. Unsupported declarations are skipped with
warnings. C++ supports standard single-line pure-virtual declarations, including
`const` and plain `noexcept`; comma-bearing return types need a typedef.

Generation is fixed template expansion, with no AI required. It does not emit a
Makefile, CMake project or `main()`. Regeneration overwrites its output files:
move or back up edited starter tests first. The default `generated_mocks`
directory is ignored by Git.

These are mock-specific tests. Configuration and call-count checks do not work
unchanged against a real provider. Provider-independent contract tests should use
only the public API, with provider-specific setup outside the shared test body.

For a standalone provider instead, see
[Generating and running emulator scaffolds](emulator_generation.md).
