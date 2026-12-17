#!/usr/bin/env bash
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail
cd "$(dirname "$0")"
TMP="$(mktemp -d "${XTS_RUN_DIR:-${TMPDIR:-/tmp}}/ut-core-emulators.XXXXXX")"
trap 'rm -rf "${TMP}"' EXIT
checks=0
if [[ "$(uname -s)" == Darwin ]]; then
    export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-$(sw_vers -productVersion)}"
fi

check()
{
    local description="$1"
    shift
    if ! "$@"; then
        echo "FAIL: ${description}" >&2
        [[ ! -f "${TMP}/build.log" ]] || tail -50 "${TMP}/build.log" >&2
        exit 1
    fi
    checks=$((checks + 1))
}

reject()
{
    if bash ./autogenerate_emulator.sh "$@" > "${TMP}/rejected.log" 2>&1; then
        echo "Unexpected generation success: $*" >&2
        return 1
    fi
}

build()
{
    cmake -S "$1" -B "$1/build" -DEMULATOR_API_INCLUDE_DIR="${TMP}" \
        "-DCMAKE_C_FLAGS=-Wall -Wextra -Werror" \
        "-DCMAKE_CXX_FLAGS=-Wall -Wextra -Werror" > "${TMP}/build.log" 2>&1 &&
        cmake --build "$1/build" >> "${TMP}/build.log" 2>&1
}

library()
{
    find "$1/build" -maxdepth 1 \( -name 'libemulator_*.so' -o -name 'libemulator_*.dylib' \) -print
}

aborts()
{
    local status=0
    (ulimit -c 0; "$1" trigger > /dev/null 2>&1) 2>/dev/null || status=$?
    [[ "${status}" -eq 134 ]]
}

cat > "${TMP}/common_api.h" <<'HDR'
typedef int sensor_value_t;
HDR
cat > "${TMP}/sensor.h" <<'HDR'
#ifndef SENSOR_H
#define SENSOR_H
#include "common_api.h"
#ifdef __cplusplus
extern "C" {
#endif
sensor_value_t sensor_tick(int step);
static inline int sensor_valid(int value) { return value > 0; }
#ifdef SENSOR_EXTENDED
int sensor_extra(void);
#endif
#ifdef __cplusplus
}
#endif
#endif
HDR

check "generate a C project" bash ./autogenerate_emulator.sh -f "${TMP}/sensor.h" -o "${TMP}/c"
check "build the unedited C scaffold" build "${TMP}/c"
C_LIB="$(library "${TMP}/c")"
check "produce a C shared library" test -f "${C_LIB}"
cat > "${TMP}/c_controls.c" <<'SRC'
#include "emulator_sensor.h"
int main(int argc, char **argv)
{
    (void)argv;
    if (argc > 1)
    {
        return sensor_tick(1);
    }
    emulator_sensor_state_t *state = emulator_sensor_get_state();
    if (state->calls != 0) return 1;
    state->calls = 9;
    emulator_sensor_reset();
    return state->calls != 0;
}
SRC
check "link a C control client" cc -Wall -Wextra -Werror -I"${TMP}/c" -I"${TMP}" \
    "${TMP}/c_controls.c" "${C_LIB}" "-Wl,-rpath,${TMP}/c/build" -o "${TMP}/c_controls"
check "reset persistent C state" "${TMP}/c_controls"
check "fail fast in an unimplemented C handler" aborts "${TMP}/c_controls"
cp "${TMP}/c/emulator_sensor.c" "${TMP}/saved.c"
check "reject overwriting edited projects" reject -f "${TMP}/sensor.h" -o "${TMP}/c"
check "preserve existing output on rejection" cmp "${TMP}/saved.c" "${TMP}/c/emulator_sensor.c"

# Supply a tiny, explicit counter specification; it is not inferred by generation.
perl -pi -e 's/abort\(\);/return (int)emulator_state.calls;/' "${TMP}/c/emulator_sensor.c"
check "build edited C behaviour" build "${TMP}/c"
cat > "${TMP}/c_contract.c" <<'SRC'
#include "sensor.h"
int main(void)
{
    return sensor_tick(1) != 1 || sensor_tick(1) != 2;
}
SRC
cat > "${TMP}/real_sensor.c" <<'SRC'
#include "sensor.h"
static int value;
int sensor_tick(int step) { value += step; return value; }
SRC
check "build an alternative C provider" cc -fPIC -shared -I"${TMP}" \
    "${TMP}/real_sensor.c" -o "${TMP}/real_sensor.so"
for provider in "${C_LIB}" "${TMP}/real_sensor.so"; do
    check "link the same public C contract test" cc -Wall -Wextra -Werror -I"${TMP}" \
        "${TMP}/c_contract.c" "${provider}" "-Wl,-rpath,${TMP}/c/build" -o "${TMP}/c_contract"
    check "run the C contract against either provider" "${TMP}/c_contract"
done
check "configure conditional C declarations" cmake -S "${TMP}/c" -B "${TMP}/c/extended" \
    -DEMULATOR_API_INCLUDE_DIR="${TMP}" -DCMAKE_C_FLAGS=-DSENSOR_EXTENDED
check "build conditional C declarations" cmake --build "${TMP}/c/extended"

cat > "${TMP}/sensor_interface.h" <<'HDR'
#ifndef SENSOR_INTERFACE_H
#define SENSOR_INTERFACE_H
#include <utility>
#include <vector>
class ISensor
{
public:
    static constexpr int default_value = 0;
    /* A comment with braces { } and a fake virtual int ignored() = 0; */
    virtual ~ISensor() = default;
    virtual int tick(int step) = 0;
    virtual int state() const noexcept = 0;
    virtual int inspect(const std::vector<std::pair<int, int>> &values, int) const = 0;
};
#endif
HDR
check "generate a C++ project" bash ./autogenerate_emulator.sh -f "${TMP}/sensor_interface.h" -o "${TMP}/cpp"
check "build the unedited C++ scaffold" build "${TMP}/cpp"
CPP_LIB="$(library "${TMP}/cpp")"
check "produce a C++ shared library" test -f "${CPP_LIB}"
cat > "${TMP}/cpp_controls.cpp" <<'SRC'
#include "emulator_sensor_interface.h"
int main(int argc, char **)
{
    ISensor *a = create_ISensor();
    ISensor *b = create_ISensor();
    if (argc > 1) return a->tick(1);
    auto *state = emulator_sensor_interface_get_state(a);
    if (state->calls != 0) return 1;
    state->calls = 9;
    if (emulator_sensor_interface_get_state(b)->calls != 0) return 2;
    emulator_sensor_interface_reset(a);
    if (state->calls != 0) return 3;
    if (emulator_sensor_interface_get_state(nullptr) != nullptr) return 4;
    emulator_sensor_interface_reset(nullptr);
    destroy_ISensor(a);
    destroy_ISensor(b);
    destroy_ISensor(nullptr);
    return 0;
}
SRC
check "link a C++ control client" c++ -std=c++17 -Wall -Wextra -Werror -I"${TMP}/cpp" \
    "${TMP}/cpp_controls.cpp" "${CPP_LIB}" "-Wl,-rpath,${TMP}/cpp/build" -o "${TMP}/cpp_controls"
check "isolate and reset C++ instance state" "${TMP}/cpp_controls"
check "fail fast in an unimplemented C++ handler" aborts "${TMP}/cpp_controls"
perl -pi -e 's/std::abort\(\);/return static_cast<int>(emulator_state_.calls);/' "${TMP}/cpp/emulator_sensor_interface.cpp"
check "build edited C++ behaviour" build "${TMP}/cpp"
cat > "${TMP}/cpp_contract.cpp" <<'SRC'
#include "factory_sensor_interface.h"
int main()
{
    ISensor *sensor = create_ISensor();
    const bool ok = sensor->tick(1) == 1 && sensor->tick(1) == 2;
    destroy_ISensor(sensor);
    return ok ? 0 : 1;
}
SRC
cat > "${TMP}/real_sensor.cpp" <<'SRC'
#include "factory_sensor_interface.h"
class Sensor final : public ISensor
{
    int current = 0;
public:
    int tick(int step) override { current += step; return current; }
    int state() const noexcept override { return current; }
    int inspect(const std::vector<std::pair<int, int>> &, int) const override { return 0; }
};
extern "C" ISensor *create_ISensor() { return new Sensor; }
extern "C" void destroy_ISensor(ISensor *sensor) { delete sensor; }
SRC
check "build an alternative C++ provider" c++ -std=c++17 -fPIC -shared -I"${TMP}/cpp" \
    "${TMP}/real_sensor.cpp" -o "${TMP}/real_sensor_cpp.so"
for provider in "${CPP_LIB}" "${TMP}/real_sensor_cpp.so"; do
    check "link the same factory-only C++ contract test" c++ -std=c++17 -Wall -Wextra -Werror -I"${TMP}/cpp" \
        "${TMP}/cpp_contract.cpp" "${provider}" "-Wl,-rpath,${TMP}/cpp/build" -o "${TMP}/cpp_contract"
    check "run the C++ contract against either provider" "${TMP}/cpp_contract"
done

cp "${TMP}/sensor_interface.h" "${TMP}/large_interface.h"
printf '%1048576s\n' '' >> "${TMP}/large_interface.h"
check "extract a class without SIGPIPE from a large header" bash ./autogenerate_emulator.sh \
    -f "${TMP}/large_interface.h" -o "${TMP}/large"
check "build a scaffold from a large header" build "${TMP}/large"

cat > "${TMP}/selected_interface.h" <<'HDR'
class ISelected;
namespace helpers
{
    class Base {};
    class Derived : public Base {};
    class ISelected
    {
    public:
        virtual ~ISelected() = 0;
        virtual void check() noexcept(false) = 0;
    };
}
class ISelected
{
public:
    virtual ~ISelected() = default;
    virtual int read() const = 0;
};
HDR
check "ignore unrelated unsupported helpers when selecting a global interface" bash ./autogenerate_emulator.sh \
    -f "${TMP}/selected_interface.h" -c ISelected -o "${TMP}/selected"
check "build only the selected global interface" build "${TMP}/selected"

cat > "${TMP}/variadic_interface.h" <<'HDR'
class ILogger
{
public:
    virtual ~ILogger() = default;
    virtual void log(const char *format, ...) = 0;
    virtual void notify(...) = 0;
    virtual void reset(void) = 0;
};
HDR
check "generate variadic C++ methods" bash ./autogenerate_emulator.sh \
    -f "${TMP}/variadic_interface.h" -o "${TMP}/variadic"
check "compile variadic and void parameter lists without invalid attributes" build "${TMP}/variadic"

cat > "${TMP}/default_arguments.h" <<'HDR'
#include <vector>
class IDefaults
{
public:
    virtual ~IDefaults() = default;
    virtual void connect(const char *url = "http://localhost") = 0;
    virtual void set(std::vector<int> values = {}) = 0;
    virtual void set_limit(int limit = (1 + 2)) = 0;
    virtual int fallback() { return 0; }
};
HDR
check "generate methods with literal, braced and parenthesized defaults" bash ./autogenerate_emulator.sh \
    -f "${TMP}/default_arguments.h" -o "${TMP}/defaults"
check "compile overrides without corrupting default arguments" build "${TMP}/defaults"

printf 'int variadic(const char *format, ...);\n' > "${TMP}/unsupported.h"
check "reject unsupported C exports" reject -f "${TMP}/unsupported.h" -o "${TMP}/unsupported"
check "leave no partial C project" test ! -e "${TMP}/unsupported"
cat > "${TMP}/namespace.h" <<'HDR'
namespace device
{
class ISensor
{
public:
    virtual ~ISensor() = default;
    virtual int read() = 0;
};
}
HDR
check "reject unsupported namespaced interfaces" reject --language cpp -f "${TMP}/namespace.h" -c ISensor -o "${TMP}/namespace"
check "leave no partial C++ project" test ! -e "${TMP}/namespace"
cat > "${TMP}/derived_interface.h" <<'HDR'
class Base {};
class IDerived : public Base
{
public:
    virtual ~IDerived() = default;
    virtual int read() = 0;
};
HDR
check "reject selecting a derived interface" reject -f "${TMP}/derived_interface.h" \
    -c IDerived -o "${TMP}/derived"
check "leave no derived-interface project" test ! -e "${TMP}/derived"
for method in 'virtual void read() noexcept(false) = 0;' 'virtual ~IUnsupported() = 0;'; do
    printf 'class IUnsupported\n{\npublic:\n    %s\n    virtual int state() = 0;\n};\n' "${method}" \
        > "${TMP}/unsupported_interface.h"
    check "reject unsupported signatures on the selected interface" reject \
        -f "${TMP}/unsupported_interface.h" -o "${TMP}/unsupported-cpp"
    check "leave no unsupported-signature project" test ! -e "${TMP}/unsupported-cpp"
done
cat > "${TMP}/multiline.h" <<'HDR'
class IMultiline
{
public:
    virtual int supported() = 0;
    virtual int missing(
        int value) = 0;
};
HDR
check "reject partially parsed C++ interfaces" reject -f "${TMP}/multiline.h" -o "${TMP}/multiline"
check "leave no incomplete C++ project" test ! -e "${TMP}/multiline"

check "generate the public C++ example" bash ./autogenerate_emulator.sh \
    -f ../tests/src/cpp_source/mock_example/example_sensor.h -o "${TMP}/example"
check "build the public C++ example" build "${TMP}/example"
echo "Emulator generator: ${checks} checks passed."
