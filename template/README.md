# Template Configuration

|Version|Comment|
|-----|------|
|0.1.0|Draft Revisions|

## Overview

This document is to describe the template framework that can be used to populate a sample test framework for the module you wish to operate on.

## References

| Reference | Description |
| --- | --- |
| [rdkcentral](https://github.com/rdkcentral) | Opensource codebase in github |
| [FFF](https://github.com/meekrosoft/fff) | C function fakes, wrapped by ut-core |
| [GoogleMock](https://github.com/google/googletest/tree/main/googlemock) | C++ interface mocks; both backends use `autogenerate_mock.sh` |

## Acronyms

| Acronym | Meaning |
| --- | --- |
| `ut` | Unit test is a software development process in which the smallest testable parts of an application, called units, are individually and independently scrutinized for proper operation.|
| `ut-core` | Unit Test Core Common Framework  |
| `FFF` | Fake Function Framework; replaces C dependency functions and records calls for assertions through ut-core. |
| `component` | A software component is a unit of composition with contractually specified interfaces and explicit context dependencies only. A software component can be deployed independently and is subject to composition by third parties. |

## Framework overview

Repositories required

|Link|Description|
|----|-----------|
|[https://github.com/rdkcentral/ut-core]| Unit testing Code |
|[https://github.com/rdkcentral/rdkb-wifi-haltest]|Example HAL Test suite using `ut-core`|

The basic `UT` Unit Test framework, has a `ut-core`.

### Git/code repo relationships

```mermaid
erDiagram
    hal-module-headers }|..|{ haltest-module: "uses & clones"
    haltest-module }|--o{ ut-core: "uses & clones"
```

## Expectations for Unit Tests

The same consistent layout is expected for all the `HAL` interfaces, this is the directory layout with the relevant .git repositories.

The following layout is defined from the TOP Level HAL Interface,

```bash
rdk-components-hal-xxx.git
├── docs            (-> Documentation for the HAL interface)
├── include         (-> hal-xxx header files)
└── ut              (-> [rdk-components-haltest-xxx.git] `component` specific unit test )
    ├── docs        (-> `component` testing documentation )
    ├── mocks       (-> generated dependency mocks and starter tests)
    ├── skeletons   (-> `component` interface skeleton files, used to build `linux` )
    ├── src         (-> `component` src for testing for this )
    └── ut-core     (-> [rdk-components-ut-core.git], core common framework )
```

## Template files are available for use

`build_ut.sh` - from the ut-core/template copied to the root directory of the `HAL` Headers directory, this will triggered the clone of the unit testing framework from github.
`build.sh` - this will be used for the HAL specific unit framework to build, and also clone the core `ut-core` git repository.

Every unit test for the HAL should have the same requirements :-

- ut/mocks - Dependency mocks and starter tests generated explicitly from interface headers
- ut/skeletons/src

### Generating mocks and starter tests

The [mock-generation walkthrough](../docs/pages/mock_generation.md) includes actual
C/C++ output, runner integration and commands for the working examples.

From the downstream `ut` directory, generate C mocks and a test skeleton with:

```bash
./ut-core/scripts/autogenerate_mock.sh -f ../include/hal-xxx.h -o mocks
```

The generator requires Bash 4 or newer and Perl. It writes `mock_hal_xxx.h`, `mock_hal_xxx.c`, `test_hal_xxx.c`, and a copy of the input header. The output stem replaces punctuation such as `-` with `_`.

Add `$(ROOT_DIR)/mocks` to `SRC_DIRS` and `INC_DIRS` in your downstream Makefile. Use the C variant, and declare and call `int register_hal_xxx_tests(void)` in your runner after `UT_init()` and before `UT_run_tests()`. Registration returns 0 on success or -1 on failure. Link your code under test against the generated fakes, not the real implementations of those dependency functions.

The test skeleton contains one L1 placeholder per fakeable function. Each resets the mocks and fails with a TODO until you supply fake behaviour, exercise your code, and assert the results and calls. Generation is fixed template expansion; no AI is needed. It preserves conditional declarations and skips unsupported declarations with warnings.

For a C++ pure-virtual interface, use:

```bash
./ut-core/scripts/autogenerate_mock.sh -f ../include/interface.h -c Interface -o mocks
```

That writes `mock_interface.h`, `test_interface.cpp`, and a copy of the input header. The test skeleton uses ut-core's C++ registration macros; build it with `VARIANT=CPP` and your existing runner.

Language is detected from declarations, not extensions. For ambiguous or mixed headers, generation stops and asks for `--language c` or `--language cpp`; either option also explicitly overrides detection.

Mock generation creates neither a Makefile nor `main()`, and does not run automatically during a normal framework build. It overwrites its output files, so move or back up handwritten changes before regenerating. The ut-core C self-test example explicitly regenerates its mocks into `tests/build/generated_mocks` before compiling; generated mocks are not checked in. See the [ut-core README](../README.md#mocking-c-dependencies-fff) for the example and framework prerequisites.

<style>
red {
    color: red;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
}
orange {
    color: orange;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
}
green {
    color: green;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
}
blue {
    color: blue;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
}
redButton {
    color: white;
    border-radius: 4px;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
    background: rgb(202, 60, 60);
}
blueButton {
    color: white;
    border-radius: 4px;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
    background: rgb(50,100, 255);
}
orangeButton {
    color: white;
    border-radius: 4px;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
    background: rgb(223, 117, 20);
}
greenButton {
    color: white;
    border-radius: 4px;
    text-shadow: 0 1px 1px rgba(0, 0, 0, 0.2);
    background: rgb(28, 184, 65);
}
</style>
