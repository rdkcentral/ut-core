#!/usr/bin/env bash
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/autogenerate_mock_common.sh"

AGT_generator_usage()
{
    echo "Usage: autogenerate_emulator.sh -f <header> [-o <dir>] [--language c|cpp] [-c <Class>]"
    echo "Generate an editable C/C++ shared-library scaffold, not inferred API behaviour."
    echo "  -o          Output directory (default: ./generated_emulators)"
    echo "  --language  Override detection for ambiguous/mixed headers"
    echo "  -c          C++ interface class (default: first class)"
    echo "Includes state/reset controls and CMake; C++ includes a provider factory."
    echo "Unimplemented API handlers abort. Existing output files are never overwritten."
}

AGT_OUTDIR="./generated_emulators"
AGT_generator_options "$@"
HEADER_BASENAME="$(basename "${AGT_HEADER}")"
STEM="$(printf '%s' "${HEADER_BASENAME%.*}" | sed -E 's/[^A-Za-z0-9_]/_/g')"
[[ "${STEM}" =~ ^[A-Za-z_] ]] || STEM="_${STEM}"
CONDS=()
DECLS=()
METHODS=()

if [[ "${AGT_LANGUAGE}" == c ]]; then
    parsed="$(AGT_fff_parse "${AGT_HEADER}")"
    while IFS= read -r line; do
        case "${line}" in
            OK\|*) DECLS+=("${line#OK|}"); CONDS+=("0|") ;;
            CC\|*) CONDS[${#CONDS[@]}-1]="${line#CC|}" ;;
            SKIP\|static\ or\ inline\ function\|*) ;;
            SKIP\|*) echo "Error: unsupported C declaration: ${line#SKIP|}" >&2; exit 1 ;;
        esac
    done <<< "${parsed}"
    if [[ ${#DECLS[@]} -eq 0 ]]; then
        echo "Error: no supported C API functions found." >&2
        exit 1
    fi
    EXT=c
    CMAKE_LANGUAGE=C
    STANDARD=c_std_11
else
    [[ -n "${AGT_CLASS}" ]] || AGT_CLASS="$(AGT_gmock_first_class "${AGT_HEADER}")"
    if [[ ! "${AGT_CLASS}" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
        echo "Error: -c must name a plain C++ interface class." >&2
        exit 1
    fi
    body="$(AGT_gmock_class_body "${AGT_HEADER}" "${AGT_CLASS}" global)"
    # Validate the selected interface, not unrelated helpers in its header.
    if perl -0777 -e '
        local $/; my $s = <>;
        exit($s =~ /noexcept\s*\(|virtual\s*~\w+\s*\([^)]*\)\s*=\s*0/ ? 0 : 1);
    ' <<< "${body}"; then
        echo "Error: selected emulator interface has conditional noexcept or a pure-virtual destructor." >&2
        exit 1
    fi
    if grep -qE '^[[:space:]]*#' <<< "${body}"; then
        echo "Error: conditional C++ interface members are not supported." >&2
        exit 1
    fi
    while IFS= read -r decl; do
        [[ "${decl}" =~ ^[[:space:]]*virtual[[:space:]] ]] || continue
        [[ "${decl}" =~ =[[:space:]]*0[[:space:]]*\; ]] || continue
        if [[ ! "${decl}" =~ ^[[:space:]]*virtual[[:space:]].*\)[[:space:]]*(const[[:space:]]*)?(noexcept[[:space:]]*)?=[[:space:]]*0[[:space:]]*\; ]]; then
            echo "Error: unsupported C++ method (use a single-line virtual declaration): ${decl}" >&2
            exit 1
        fi
        if ! method="$(AGT_gmock_method_line "${decl}" | perl -ne '
            if (/^\s*UT_MOCK_METHOD\(([^,]+), (\w+), \((.*)\), \(([^)]*)\)\);$/) {
                my ($ret, $name, $args, $specs) = ($1, $2, $3, $4);
                my @args;
                my ($part, $depth) = ("", 0);
                # Split only top-level commas, retaining templates and callbacks.
                for my $ch (split //, $args) {
                    if ($ch eq "," && !$depth) { push @args, $part; $part = ""; next; }
                    $depth++ if $ch =~ /[<([{]/;
                    $depth-- if $ch =~ /[>)\]}]/;
                    $part .= $ch;
                }
                push @args, $part if $part =~ /\S/;
                @args = map { s/^\s+|\s+$//g; /^(?:void|\.\.\.)$/ ? $_ : "[[maybe_unused]] $_" } @args;
                $specs =~ s/, / /g;
                print "    $ret $name(" . join(", ", @args) . ") $specs\n";
            } else { exit 1; }
        ')"; then
            echo "Error: unsupported C++ method signature: ${decl}" >&2
            exit 1
        fi
        METHODS+=("${method}")
    done <<< "${body}"
    # Balance parameter lists so braced defaults do not hide declarations.
    expected="$(perl -0777 -ne '
        s{"(?:\\.|[^"\\])*"|\x27(?:\\.|[^\x27\\])*\x27}{" " x length($&)}ge;
        my $n = () = /\bvirtual\b[^;{}()]*
            (\((?:[^()]++|(?1))*\))\s*
            (?:const\s*)?(?:noexcept\s*)?=\s*0\s*;/gx;
        print $n;
    ' <<< "${body}")"
    if [[ ${#METHODS[@]} -ne "${expected}" ]]; then
        echo "Error: list each pure-virtual method on its own complete line." >&2
        exit 1
    fi
    if [[ ${#METHODS[@]} -eq 0 ]]; then
        echo "Error: no supported pure-virtual methods found in ${AGT_CLASS}." >&2
        exit 1
    fi
    EXT=cpp
    CMAKE_LANGUAGE=CXX
    STANDARD=cxx_std_17
fi

CONTROL="emulator_${STEM}.h"
SOURCE="emulator_${STEM}.${EXT}"
files=("${HEADER_BASENAME}" "${CONTROL}" "${SOURCE}" CMakeLists.txt)
if [[ "${AGT_LANGUAGE}" == cpp ]]; then
    files+=("factory_${STEM}.h")
fi
for file in "${files[@]}"; do
    if [[ -e "${AGT_OUTDIR}/${file}" || -L "${AGT_OUTDIR}/${file}" ]]; then
        echo "Error: refusing to overwrite '${AGT_OUTDIR}/${file}'; use a new output directory." >&2
        exit 1
    fi
done
mkdir -p "${AGT_OUTDIR}"
cp "${AGT_HEADER}" "${AGT_OUTDIR}/${HEADER_BASENAME}"

AGT_fff_copyright "${AGT_OUTDIR}/${CONTROL}"
{
    echo "#ifndef EMULATOR_${STEM^^}_H"
    echo "#define EMULATOR_${STEM^^}_H"
    if [[ "${AGT_LANGUAGE}" == cpp ]]; then
        echo "#include \"factory_${STEM}.h\""
    else
        echo "#include \"${HEADER_BASENAME}\""
    fi
    cat <<EOF

typedef struct
{
    unsigned long calls;
    /* TODO: add API-specific handles, values and lifecycle state. */
} emulator_${STEM}_state_t;

#ifdef __cplusplus
extern "C" {
#endif
EOF
    if [[ "${AGT_LANGUAGE}" == c ]]; then
        echo "void emulator_${STEM}_reset(void);"
        echo "emulator_${STEM}_state_t *emulator_${STEM}_get_state(void);"
    else
        echo "void emulator_${STEM}_reset(${AGT_CLASS} *instance);"
        echo "emulator_${STEM}_state_t *emulator_${STEM}_get_state(${AGT_CLASS} *instance);"
    fi
    cat <<EOF
#ifdef __cplusplus
}
#endif
#endif
EOF
} >> "${AGT_OUTDIR}/${CONTROL}"

AGT_fff_copyright "${AGT_OUTDIR}/${SOURCE}"
{
    echo "#include \"${CONTROL}\""
    if [[ "${AGT_LANGUAGE}" == c ]]; then
        cat <<EOF
#include <stdlib.h>

static emulator_${STEM}_state_t emulator_state;

void emulator_${STEM}_reset(void)
{
    emulator_state = (emulator_${STEM}_state_t){0};
}

emulator_${STEM}_state_t *emulator_${STEM}_get_state(void)
{
    return &emulator_state;
}
EOF
        for i in "${!DECLS[@]}"; do
            IFS='|' read -r ret name args <<< "${DECLS[$i]}"
            params=""
            uses=""
            types=()
            IFS=',' read -r -a types <<< "${args}"
            for n in "${!types[@]}"; do
                params+="${params:+, }${types[$n]} arg${n}"
                uses+="    (void)arg${n};"$'\n'
            done
            AGT_fff_wrap "${i}" "
${ret} ${name}(${params:-void})
{
${uses}    ++emulator_state.calls;
    /* TODO: implement behaviour and state transitions before using this API. */
    abort();
}"
        done
    else
        cat <<EOF
#include <cstdlib>

class Emulator${AGT_CLASS} final : public ${AGT_CLASS}
{
public:
    mutable emulator_${STEM}_state_t emulator_state_{};
EOF
        for method in "${METHODS[@]}"; do
            cat <<EOF
${method}
    {
        ++emulator_state_.calls;
        // TODO: implement behaviour and state transitions before using this API.
        std::abort();
    }
EOF
        done
        cat <<EOF
};

extern "C" ${AGT_CLASS} *create_${AGT_CLASS}(void)
{
    return new Emulator${AGT_CLASS};
}

extern "C" void destroy_${AGT_CLASS}(${AGT_CLASS} *instance)
{
    delete static_cast<Emulator${AGT_CLASS} *>(instance);
}

extern "C" void emulator_${STEM}_reset(${AGT_CLASS} *instance)
{
    if (instance != nullptr)
    {
        static_cast<Emulator${AGT_CLASS} *>(instance)->emulator_state_ = {};
    }
}

extern "C" emulator_${STEM}_state_t *emulator_${STEM}_get_state(${AGT_CLASS} *instance)
{
    return instance == nullptr ? nullptr : &static_cast<Emulator${AGT_CLASS} *>(instance)->emulator_state_;
}
EOF
    fi
} >> "${AGT_OUTDIR}/${SOURCE}"

if [[ "${AGT_LANGUAGE}" == cpp ]]; then
    AGT_fff_copyright "${AGT_OUTDIR}/factory_${STEM}.h"
    cat >> "${AGT_OUTDIR}/factory_${STEM}.h" <<EOF
#ifndef FACTORY_${STEM^^}_H
#define FACTORY_${STEM^^}_H
#include "${HEADER_BASENAME}"

/* Both real and emulated providers must implement this factory contract. */
extern "C" ${AGT_CLASS} *create_${AGT_CLASS}(void);
extern "C" void destroy_${AGT_CLASS}(${AGT_CLASS} *instance);
#endif
EOF
fi

cat > "${AGT_OUTDIR}/CMakeLists.txt" <<EOF
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0
cmake_minimum_required(VERSION 3.12)
project(emulator_${STEM} LANGUAGES ${CMAKE_LANGUAGE})

set(EMULATOR_API_INCLUDE_DIR "" CACHE PATH "Additional directory for API header dependencies")
add_library(emulator_${STEM} SHARED "${SOURCE}")
target_compile_features(emulator_${STEM} PRIVATE ${STANDARD})
target_include_directories(emulator_${STEM} PUBLIC
    "\${CMAKE_CURRENT_SOURCE_DIR}" "\${EMULATOR_API_INCLUDE_DIR}")
EOF

printf 'Generated editable %s emulator scaffold in %s\n' "${AGT_LANGUAGE}" "${AGT_OUTDIR}"
echo "API handlers abort until implemented; add behaviour to the generated source and state."
echo "Build: cmake -S \"${AGT_OUTDIR}\" -B \"${AGT_OUTDIR}/build\" && cmake --build \"${AGT_OUTDIR}/build\""
