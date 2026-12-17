#!/usr/bin/env bash
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0

# Shared, side-effect-free helpers for the mock and emulator entry points.
AGT_SCRIPTS_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${AGT_SCRIPTS_HOME}/autogenerate_fff.sh"
source "${AGT_SCRIPTS_HOME}/autogenerate_gmock.sh"

AGT_generator_options()
{
    AGT_HEADER=""
    AGT_CLASS=""
    AGT_LANGUAGE="auto"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -f|-o|-c|--language)
                if [[ $# -lt 2 || -z "$2" ]]; then
                    echo "Error: $1 requires a value." >&2
                    return 1
                fi
                case "$1" in
                    -f) AGT_HEADER="$2" ;;
                    -o) AGT_OUTDIR="$2" ;;
                    -c) AGT_CLASS="$2" ;;
                    --language) AGT_LANGUAGE="$2" ;;
                esac
                shift 2 ;;
            --language=*) AGT_LANGUAGE="${1#*=}"; shift ;;
            -h|--help) AGT_generator_usage; exit 0 ;;
            *) echo "Error: unknown argument '$1'." >&2; return 1 ;;
        esac
    done
    if [[ ! -f "${AGT_HEADER}" ]]; then
        echo "Error: a valid header (-f) is required." >&2
        return 1
    fi
    case "${AGT_LANGUAGE}" in
        auto|c|cpp) ;;
        *) echo "Error: --language must be c or cpp." >&2; return 1 ;;
    esac
    if ! command -v perl >/dev/null 2>&1; then
        echo "Error: Perl is required to parse headers." >&2
        return 1
    fi
    if [[ "${AGT_LANGUAGE}" == auto ]]; then
        local cpp=0 c=0 parsed
        if perl -0777 -e '
            local $/; my $s = <>;
            $s =~ s{/\*.*?\*/|//[^\n]*}{}gs;
            $s =~ s/extern\s*"C"//g;
            $s =~ s/"(?:\\.|[^"\\])*"//g;
            exit($s =~ /
                \bclass\s+[A-Za-z_]\w*\s*(?:final\s*)?[{:;]
                | \bnamespace\s*(?:[A-Za-z_]\w*(?:::\w+)*\s*)?[{=]
                | \btemplate\s*<
                | ::
            /x ? 0 : 1);
        ' "${AGT_HEADER}"; then
            cpp=1
        fi
        parsed="$(AGT_fff_parse "${AGT_HEADER}")"
        if grep -q '^OK|' <<< "${parsed}"; then
            c=1
        fi
        if [[ "$cpp" -eq 1 && "$c" -eq 0 ]]; then
            AGT_LANGUAGE=cpp
        elif [[ "$c" -eq 1 && "$cpp" -eq 0 ]]; then
            AGT_LANGUAGE=c
        else
            echo "Error: cannot determine the language of '${AGT_HEADER}' (ambiguous or mixed declarations)." >&2
            echo "Re-run with --language c or --language cpp." >&2
            return 1
        fi
    fi
    if [[ "${AGT_LANGUAGE}" == c && -n "${AGT_CLASS}" ]]; then
        echo "Error: -c selects a class and is only valid with --language cpp." >&2
        return 1
    fi
}
