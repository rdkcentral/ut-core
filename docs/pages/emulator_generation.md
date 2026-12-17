# Generating and running emulator scaffolds

The emulator generator creates an editable provider behind a public API, not
test-configured mocks. Its output includes state, API handlers and a CMake
shared-library build. It does **not** infer behaviour from function signatures.

Run commands from the ut-core repository root. Generation needs Bash 4+ and Perl;
building needs CMake 3.12+ and a C/C++ compiler. No ut-core, CUnit, FFF or GoogleMock
runtime dependency is needed by these libraries.

The generated excerpts below omit copyright headers and repetitive handlers.
The smoke programs and `add_executable` lines are explicitly handwritten examples,
not generator output.

## C: generate and build from a header file

The sample input is the checked-in
[`example_hal.h`](../../tests/src/c_source/mock_example/example_hal.h).
The filename and identifiers below match that existing example; they are not a
restriction on the kind of component being tested. The header's guards, type and
function declarations are shown here with file comments omitted:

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
# Generate an editable C provider scaffold from the public header.
# -f selects the input header; -o selects the output directory.
./scripts/autogenerate_emulator.sh \
    -f tests/src/c_source/mock_example/example_hal.h \
    -o generated_emulators/c

# Configure the generated project (-S) in the build directory (-B).
cmake -S generated_emulators/c -B generated_emulators/c/build

# Compile the provider as a shared library.
cmake --build generated_emulators/c/build
```

Output:

```text
generated_emulators/c/
  example_hal.h
  emulator_example_hal.h
  emulator_example_hal.c
  CMakeLists.txt
```

The public API header is copied, not changed. The control header adds editable
state and reset/access functions:

```c
typedef struct
{
    unsigned long calls;
    /* TODO: add API-specific handles, values and lifecycle state. */
} emulator_example_hal_state_t;
```

```c
void emulator_example_hal_reset(void);
emulator_example_hal_state_t *emulator_example_hal_get_state(void);
```

The implementation has persistent library state. Here are its controls and first
API handler:

```c
static emulator_example_hal_state_t emulator_state;

void emulator_example_hal_reset(void)
{
    emulator_state = (emulator_example_hal_state_t){0};
}

emulator_example_hal_state_t *emulator_example_hal_get_state(void)
{
    return &emulator_state;
}

exampleHal_status_t exampleHal_open(const char * arg0, int * arg1)
{
    (void)arg0;
    (void)arg1;
    ++emulator_state.calls;
    /* TODO: implement behaviour and state transitions before using this API. */
    abort();
}
```

The other API handlers use the same fail-fast pattern. The generated CMake file
builds them into a shared library:

```cmake
cmake_minimum_required(VERSION 3.12)
project(emulator_example_hal LANGUAGES C)

set(EMULATOR_API_INCLUDE_DIR "" CACHE PATH "Additional directory for API header dependencies")
add_library(emulator_example_hal SHARED "emulator_example_hal.c")
target_compile_features(emulator_example_hal PRIVATE c_std_11)
target_include_directories(emulator_example_hal PUBLIC
    "${CMAKE_CURRENT_SOURCE_DIR}" "${EMULATOR_API_INCLUDE_DIR}")
```

The native output is `libemulator_example_hal.so` on Linux or
`libemulator_example_hal.dylib` on macOS, under the build directory.

### Run a C state/reset smoke example

Save this **handwritten** program as `generated_emulators/c/state_smoke.c`:

```c
#include "emulator_example_hal.h"
#include <stdio.h>

int main(void)
{
    emulator_example_hal_state_t *state = emulator_example_hal_get_state();
    if (state->calls != 0)
    {
        return 1;
    }
    state->calls = 7;
    emulator_example_hal_reset();
    if (state->calls != 0)
    {
        return 1;
    }
    puts("C provider state/reset: OK");
    return 0;
}
```

Append these **handwritten** lines to `generated_emulators/c/CMakeLists.txt`:

```cmake
add_executable(state_smoke state_smoke.c)
target_link_libraries(state_smoke PRIVATE emulator_example_hal)
```

Configure again, build and run:

```bash
# Reconfigure after adding the handwritten smoke-program target.
# -S selects the project directory; -B selects its build directory.
cmake -S generated_emulators/c -B generated_emulators/c/build

# Build the shared library and smoke executable.
cmake --build generated_emulators/c/build

# Check state/reset controls without calling the unfinished API handlers.
./generated_emulators/c/build/state_smoke
```

Expected output: `C provider state/reset: OK`.

This validates shared-library linking and state/reset controls. It deliberately
does not call `exampleHal_open()` or the other public handlers: those still abort
until you implement their behaviour.

## C++: generate and build the interface provider

The checked-in interface is `ISensor`, with `read`, `calibrate` and `reset` methods:

```bash
# Generate an editable C++ provider scaffold and interface factory.
# -f selects the input header; -o selects the output directory.
./scripts/autogenerate_emulator.sh \
    -f tests/src/cpp_source/mock_example/example_sensor.h \
    -o generated_emulators/cpp

# Configure the generated project (-S) in the build directory (-B).
cmake -S generated_emulators/cpp -B generated_emulators/cpp/build

# Compile the provider as a shared library.
cmake --build generated_emulators/cpp/build
```

Output:

```text
generated_emulators/cpp/
  example_sensor.h
  emulator_example_sensor.h
  emulator_example_sensor.cpp
  factory_example_sensor.h
  CMakeLists.txt
```

Filenames and state/control names follow the header basename; factory names follow
the interface class. The factory header declares:

```cpp
/* Both real and emulated providers must implement this factory contract. */
extern "C" ISensor *create_ISensor(void);
extern "C" void destroy_ISensor(ISensor *instance);
```

Inside the generated `EmulatorISensor` class, each instance has its own state.
Here is the state field and first handler:

```cpp
    mutable emulator_example_sensor_state_t emulator_state_{};
    int read([[maybe_unused]] const char *name) override
    {
        ++emulator_state_.calls;
        // TODO: implement behaviour and state transitions before using this API.
        std::abort();
    }
```

The factory implementation creates and destroys that concrete provider:

```cpp
extern "C" ISensor *create_ISensor(void)
{
    return new EmulatorISensor;
}

extern "C" void destroy_ISensor(ISensor *instance)
{
    delete static_cast<EmulatorISensor *>(instance);
}
```

Its CMake project selects `LANGUAGES CXX`, builds the
`emulator_example_sensor` shared-library target and requires `cxx_std_17`.

### Run a C++ instance-state smoke example

Save this **handwritten** program as `generated_emulators/cpp/state_smoke.cpp`:

```cpp
#include "emulator_example_sensor.h"
#include <cstdio>

int main()
{
    ISensor *first = create_ISensor();
    ISensor *second = create_ISensor();
    auto *first_state = emulator_example_sensor_get_state(first);
    auto *second_state = emulator_example_sensor_get_state(second);
    bool ok = first_state->calls == 0 && second_state->calls == 0;
    first_state->calls = 7;
    ok = ok && second_state->calls == 0;
    emulator_example_sensor_reset(first);
    ok = ok && first_state->calls == 0;
    destroy_ISensor(first);
    destroy_ISensor(second);
    if (!ok)
    {
        return 1;
    }
    std::puts("C++ provider instance state/reset: OK");
    return 0;
}
```

Append these **handwritten** lines to `generated_emulators/cpp/CMakeLists.txt`:

```cmake
add_executable(state_smoke state_smoke.cpp)
target_link_libraries(state_smoke PRIVATE emulator_example_sensor)
target_compile_features(state_smoke PRIVATE cxx_std_17)
```

Configure again, build and run:

```bash
# Reconfigure after adding the handwritten smoke-program target.
# -S selects the project directory; -B selects its build directory.
cmake -S generated_emulators/cpp -B generated_emulators/cpp/build

# Build the shared library and smoke executable.
cmake --build generated_emulators/cpp/build

# Check instance state/reset without calling the unfinished API handlers.
./generated_emulators/cpp/build/state_smoke
```

Expected output: `C++ provider instance state/reset: OK`.

As with C, this checks the scaffold's linking, lifecycle and state controls, not
the unfinished public API behaviour. Only pass instances created by this provider
to its emulator-specific helpers, and destroy them through the same provider.

## Implement behaviour and share tests with a real provider

Extend the state structure and replace the aborting handlers using the API's
behaviour specification. Handles, outputs, error conditions, ownership, lifecycle
transitions, persistence and synchronization must be implemented explicitly.
The initial state controls are not thread-safe, and reset merely zeroes state;
adapt it if added resources require cleanup.

For provider-independent contract tests:

1. Include only `example_hal.h` in C, or the public interface/factory header in
   C++. Do not include emulator control headers in the shared test body.
2. Link the same test source against either the real or emulated provider.
   Keep provider-specific setup outside the shared test body.
3. Have the real C++ provider implement the same factory/destructor contract, or
   supply an adapter, using compatible compiler and runtime ABIs.

The smoke programs above are emulator-specific diagnostics, not those shared
contract tests. The generator regression suite includes a separate, explicitly
implemented counter example that runs the same contract against alternative
providers.

## Run the focused regression suite

This suite requires xts, Bash 4+, Perl, CMake and C/C++ compilers, but no mocking
framework. Register the alias once, or refresh it after the card changes:

```bash
# Enter the directory containing the generator test card.
cd scripts

# Register the local test card under a reusable alias (once).
xts alias add ./test.xts --name ut-core-generators

# Allocate an isolated directory for this run's outputs.
export XTS_RUN_DIR=$(mktemp -d)

# Keep temporary files within the run directory.
export TMPDIR="$XTS_RUN_DIR/tmp"

# Create that directory before running checks.
mkdir -p "$TMPDIR"

# List the available suites and generator checks.
xts ut-core-generators test list

# Run only the emulator generator regression checks.
xts ut-core-generators test core --emulators
```

The suite builds both providers and checks state isolation/reset, fail-fast
handlers, conditional C exports, overwrite protection and contract tests linked
against edited emulators and alternative providers. Each new run needs a fresh
exported run directory.

## Options, dependencies and maintaining the result

Use `--language c|cpp` when input is mixed/ambiguous, and `-c <Class>` to select a
C++ interface other than the first class. Detection uses declarations, not the
file extension.

Only the input header is copied. If it includes sibling headers, configure with
`-DEMULATOR_API_INCLUDE_DIR=/path/to/api/includes`; add any required library
dependencies to the generated CMake project.

The generator refuses to overwrite existing output. After editing a scaffold,
reconfigure/build it rather than rerunning generation over it. For maintained
implementations, choose a tracked provider directory with `-o` or move the project
there; the default `generated_emulators` directory is ignored.

C supports the mock parser's plain-function subset, up to 20 arguments, including
conditional declarations. Static/inline helpers are ignored; unsupported external
signatures are rejected. C++ supports global, non-derived classes with separately
listed single-line pure-virtual methods, including `const` and plain `noexcept`.
Namespace/inheritance, conditional members/noexcept, pure-virtual destructors and
comma-bearing return types are unsupported; use a typedef for the latter.

For mock-specific tests instead of a provider library, see
[Generating mocks and starter tests](mock_generation.md).
