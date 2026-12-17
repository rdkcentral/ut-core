#!/usr/bin/env bash

# *
# * If not stated otherwise in this file or this component's LICENSE file the
# * following copyright and licenses apply:
# *
# * Copyright 2026 RDK Management
# *
# * Licensed under the Apache License, Version 2.0 (the "License");
# * you may not use this file except in compliance with the License.
# * You may obtain a copy of the License at
# *
# * http://www.apache.org/licenses/LICENSE-2.0
# *
# * Unless required by applicable law or agreed to in writing, software
# * distributed under the License is distributed on an "AS IS" BASIS,
# * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# * See the License for the specific language governing permissions and
# * limitations under the License.
# *

#* ************************************************************************
#*
#*   ** Project      : Unit Test Script
#*   ** @addtogroup  : ut
#*   ** @file        : autogenerate_fff.sh
#*   ** @date        : 2026
#*   **
#*   ** @brief : Generate FFF fakes for every function declared in a C
#*   **          header, using the ut-core UT_MOCK_* wrappers (ut_mock.h).
#*   **          C/CUnit analogue of autogenerate_gmock.sh.
#*   **
#*   ** @note  : Emits mock_<header>.h (one UT_MOCK_DECLARE_* per function)
#*   **          and mock_<header>.c (the matching UT_MOCK_DEFINE_* and a
#*   **          mock_<header>_reset_all() helper), plus test_<header>.c
#*   **          with a CUnit test skeleton and suite registration.
#*   **          A declaration under
#*   **          #if/#ifdef/#else keeps those conditions in every line made
#*   **          for it. Comments, other preprocessor lines (and the
#*   **          include guard), typedefs, struct/enum bodies and static or inline
#*   **          functions are ignored. Declarations it cannot express as a
#*   **          fake (variadic, array or function-pointer parameters,
#*   **          function-pointer returns, more than 20 arguments) are
#*   **          skipped with a warning.
#*   **
#* ************************************************************************

set -euo pipefail

AGT_SCRIPTS_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGT_COPYRGT_TEMPLATE="${AGT_SCRIPTS_HOME}/templates/AGT_copywrite_template.txt"
# autogenerate_shared.sh is not sourced: it runs workspace set-up for
# autogenerate.sh as it loads. Only its colour scheme is mirrored here.
function AGT_WARNING() { echo -e "\e[1;35m$*\e[39m"; }
function AGT_ERROR()   { echo -e "\e[1;31m$*\e[39m"; }
function AGT_SUCCESS() { echo -e "\e[1;36m$*\e[39m"; }

function AGT_fff_usage()
{
    echo "Usage: ./autogenerate_fff.sh -f <header.h> [-o <out_dir>]"
    echo "  -f  Path to the C header whose functions are to be faked (required)"
    echo "  -o  Output directory (default: ./generated_mocks)"
    echo "  Generates mock_<header>.h/.c and test_<header>.c (overwrites existing files)"
    echo "  -h  Show this usage"
}

# Emit the shared Apache copyright header into $1
function AGT_fff_copyright()
{
    if [ -f "${AGT_COPYRGT_TEMPLATE}" ]; then
        cat "${AGT_COPYRGT_TEMPLATE}" > "$1"
        echo "" >> "$1"
    else
        : > "$1"
    fi
}

# Parse header $1 and print one line per fakeable function:
#   OK|<return type>|<name>|<arg type>,<arg type>,...
# and one line per declaration that was skipped:
#   SKIP|<reason>|<declaration>
function AGT_fff_parse()
{
    perl -0777 -ne '
        my $s = $_;
        $s =~ s{/\*.*?\*/}{ }gs;                 # block comments
        $s =~ s{//[^\n]*}{}g;                    # line comments
        $s =~ s{\\\n}{ }g;                       # line continuations
        # Conditional directives (#if, #ifdef, #ifndef, #elif, #else,
        # #endif) become markers, so each fake keeps the conditions its
        # declaration sits under; the include guard is not a condition.
        # The guard may be spelt #ifndef X, #if !defined(X) or #if !defined X.
        my $notdef = qr/#\s*(?:ifndef\s+(\w+)|if\s*!\s*defined\s*(?:\(\s*(\w+)\s*\)|\s+(\w+)))\s*$/m;
        my $guard = "";
        if ($s =~ /\A(?:\s*#\s*(?:pragma|define\s+\S+\s*$)[^\n]*\n)*\s*($notdef)\s*\n\s*#\s*define\s+(\w+)\b/m) {
            my $name = $2 // $3 // $4;
            $guard = $name if $name eq $5;
        }
        my @pp;
        $s =~ s{^[ \t]*(#[ \t]*(?:if|ifdef|ifndef|elif|else|endif)\b[^\n]*)}{push @pp, $1; ";\x01" . $#pp . "\x01;"}gme;
        $s =~ s{^[ \t]*#[^\n]*}{}gm;             # other preprocessor lines
        $s =~ s{extern\s*"C"\s*\{}{ }g;          # C++ guards
        # Replace every brace block (struct/enum bodies, inline bodies) with
        # a statement end; a stray closing brace (from extern "C") is dropped.
        my ($out, $depth) = ("", 0);
        for my $c (split //, $s) {
            if ($c eq "{") { $depth++; next; }
            if ($c eq "}") { if ($depth > 0) { $depth--; $out .= ";" if $depth == 0; } next; }
            $out .= $c if $depth == 0;
        }
        my %qual = map { $_ => 1 } qw(const volatile restrict __restrict __restrict__ register);
        my %kw   = map { $_ => 1 } qw(void char short int long float double signed unsigned
                                     _Bool bool const volatile restrict __restrict __restrict__
                                     struct enum union register);
        my @frames;   # open conditionals: [is the include guard, directive lines]
        for my $d (split /;/, $out) {
            if ($d =~ /^\s*\x01(\d+)\x01\s*$/) {
                my $dir = $pp[$1]; $dir =~ s/\s+$//;
                if ($dir =~ /^#\s*if/) {
                    my $is_guard = ($guard ne "" && !@frames && $dir =~ /^$notdef/ && ($1 // $2 // $3) eq $guard) ? 1 : 0;
                    push @frames, [$is_guard, [$dir]];
                } elsif ($dir =~ /^#\s*(?:elif|else)/) {
                    push @{$frames[-1][1]}, $dir if @frames;
                } elsif ($dir =~ /^#\s*endif/) {
                    pop @frames;
                }
                next;
            }
            my @open = grep { !$_->[0] } @frames;
            my $cond = scalar(@open) . "|" . join("\x02", map { @{$_->[1]} } @open);
            $d =~ s/\s+/ /g; $d =~ s/^ //; $d =~ s/ $//;
            next if $d eq "" || $d !~ /\(/;
            next if $d =~ /^typedef\b/;
            my $orig = $d;
            $d =~ s/__attribute__\s*(\((?:[^()]++|(?1))*\))//g;
            $d =~ s/\b(extern|__extension__)\b//g;
            $d =~ s/\s+/ /g; $d =~ s/^ //; $d =~ s/ $//;
            if ($d =~ /\b(static|inline|__inline|__inline__)\b/) {
                print "SKIP|static or inline function|$orig\n"; next;
            }
            unless ($d =~ /^([^()]*?[\s*])([A-Za-z_]\w*)\s*\(([^()]*)\)$/) {
                print "SKIP|not a plain function declaration (function pointer?)|$orig\n"; next;
            }
            my ($ret, $name, $params) = ($1, $2, $3);
            $ret =~ s/\s*\*\s*/ */g; $ret =~ s/\s+/ /g; $ret =~ s/^ //; $ret =~ s/ $//;
            1 while $ret =~ s/\* \*/**/;
            $ret =~ s/^(?:const|volatile) // if $ret !~ /\*/;  # top-level const
            if ($ret eq "") { print "SKIP|no return type|$orig\n"; next; }
            $params =~ s/^\s+|\s+$//g;
            my @types;
            my $bad = "";
            if ($params ne "" && $params ne "void") {
                for my $p (split /,/, $params) {
                    $p =~ s/^\s+|\s+$//g;
                    if ($p eq "...") { $bad = "variadic"; last; }
                    # An array parameter has no FFF-storable type, and a
                    # pointer redeclaration trips -Warray-parameter.
                    if ($p =~ /\[/) { $bad = "array parameter (fake it by hand with a pointer)"; last; }
                    $p =~ s/\*/ * /g;
                    my @t = grep { $_ ne "" } split /\s+/, $p;
                    # Drop the parameter name: a trailing identifier that is
                    # not a type keyword, not after struct/enum/union, and
                    # leaves a real type behind.
                    if (@t > 1 && $t[-1] =~ /^[A-Za-z_]\w*$/ && !$kw{$t[-1]}
                        && $t[-2] !~ /^(struct|enum|union)$/) {
                        my @rest = @t[0..$#t-1];
                        @t = @rest if grep { $_ ne "*" && !$qual{$_} } @rest;
                    }
                    # A const on the pointer itself (int * const) or on a
                    # non-pointer value is top-level: drop it.
                    pop @t while (@t > 1 && $qual{$t[-1]});
                    @t = grep { !$qual{$_} } @t unless grep { $_ eq "*" } @t;
                    my $ty = join " ", @t;
                    1 while $ty =~ s/\* \*/**/;
                    if ($ty eq "") { $bad = "empty parameter"; last; }
                    push @types, $ty;
                }
            }
            if ($bad ne "") { print "SKIP|$bad|$orig\n"; next; }
            if (@types > 20) { print "SKIP|more than 20 arguments|$orig\n"; next; }
            print "OK|$ret|$name|" . join(",", @types) . "\n";
            print "CC|$cond\n";
        }
    ' "$1"
}

# Emit generated lines under the declaration's original conditions.
function AGT_fff_wrap()
{
    local cond="${CONDS[$1]}" n lines i
    n="${cond%%|*}"; lines="${cond#*|}"
    if [ "${n}" -gt 0 ]; then
        printf '%s\n' "${lines//$'\x02'/$'\n'}"
    fi
    echo "$2"
    for ((i = 0; i < n; i++)); do echo "#endif"; done
}

if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
    return 0
fi

AGT_HEADER=""; AGT_OUTDIR="./generated_mocks"
while getopts ":f:o:h" opt; do
    case "$opt" in
        f) AGT_HEADER="$OPTARG" ;;
        o) AGT_OUTDIR="$OPTARG" ;;
        h) AGT_fff_usage; exit 0 ;;
        *) AGT_fff_usage; exit 1 ;;
    esac
done

if [ -z "${AGT_HEADER}" ] || [ ! -f "${AGT_HEADER}" ]; then
    AGT_ERROR "Error: a valid C header (-f) is required." >&2
    AGT_fff_usage
    exit 1
fi
if ! command -v perl > /dev/null 2>&1; then
    AGT_ERROR "Error: perl is required to parse the header." >&2
    exit 1
fi

HEADER_BASENAME="$(basename "${AGT_HEADER}")"
# File and identifier stem: header name without .h, made a C identifier.
STEM="$(echo "${HEADER_BASENAME%.*}" | sed -E 's/[^A-Za-z0-9_]/_/g')"
if ! echo "${STEM}" | grep -qE '^[A-Za-z_][A-Za-z0-9_]*$'; then
    STEM="_${STEM}"
fi
GUARD="MOCK_${STEM^^}_H"
MOCK_HEADER="${AGT_OUTDIR}/mock_${STEM}.h"
MOCK_SOURCE="${AGT_OUTDIR}/mock_${STEM}.c"
TEST_SOURCE="${AGT_OUTDIR}/test_${STEM}.c"

mapfile -t PARSED < <(AGT_fff_parse "${AGT_HEADER}")

FAKES=()
CONDS=()   # per fake: "<number of #endif>|<directive lines, \x02 between>"
SKIPPED=0
for line in "${PARSED[@]}"; do
    case "${line}" in
        OK\|*) FAKES+=("${line#OK|}"); CONDS+=("0|") ;;
        CC\|*) CONDS[${#CONDS[@]}-1]="${line#CC|}" ;;
        SKIP\|*)
            rest="${line#SKIP|}"
            AGT_WARNING "Warning: skipped [${rest#*|}] (${rest%%|*})" >&2
            SKIPPED=$((SKIPPED + 1))
            ;;
    esac
done

if [ "${#FAKES[@]}" -eq 0 ]; then
    AGT_WARNING "Warning: no fakeable functions found in ${AGT_HEADER}." >&2
fi

mkdir -p "${AGT_OUTDIR}"
# Copy the header alongside the generated files so the emitted mock (which
# includes it by basename) compiles regardless of where -o points.
if [ "$(cd "$(dirname "${AGT_HEADER}")" && pwd)" != "$(cd "${AGT_OUTDIR}" && pwd)" ]; then
    cp "${AGT_HEADER}" "${AGT_OUTDIR}/${HEADER_BASENAME}"
fi

# fake_macro_args <ret>|<name>|<args>: prints "DECLARE|DEFINE suffix" args,
# e.g. "VALUE_FUNC(int, open, const char *)" or "VOID_FUNC(close, int)"
function AGT_fff_fake()
{
    local ret="${1%%|*}" rest="${1#*|}"
    local name="${rest%%|*}" args="${rest#*|}"
    args="${args//,/, }"
    if [ "${ret}" = "void" ]; then
        echo "VOID_FUNC(${name}${args:+, ${args}})"
    else
        echo "VALUE_FUNC(${ret}, ${name}${args:+, ${args}})"
    fi
}

# ---- Emit the fake declarations ------------------------------------------
AGT_fff_copyright "${MOCK_HEADER}"
{
    echo "/* Auto-generated FFF fakes for ${HEADER_BASENAME} by autogenerate_fff.sh. */"
    echo "#ifndef ${GUARD}"
    echo "#define ${GUARD}"
    echo ""
    echo "#include <ut_mock.h>"
    echo "#include \"${HEADER_BASENAME}\""
    echo ""
    for i in "${!FAKES[@]}"; do
        AGT_fff_wrap "${i}" "UT_MOCK_DECLARE_$(AGT_fff_fake "${FAKES[$i]}");"
    done
    echo ""
    echo "/* Reset every fake above and the call order. */"
    echo "void mock_${STEM}_reset_all(void);"
    echo ""
    echo "#endif /* ${GUARD} */"
} >> "${MOCK_HEADER}"

# ---- Emit the fake definitions -------------------------------------------
AGT_fff_copyright "${MOCK_SOURCE}"
{
    echo "/* Auto-generated FFF fakes for ${HEADER_BASENAME} by autogenerate_fff.sh. */"
    echo "#include \"mock_${STEM}.h\""
    echo ""
    echo "/* A fake of a deprecated function must still refer to it. */"
    echo "#pragma GCC diagnostic ignored \"-Wdeprecated-declarations\""
    echo ""
    for i in "${!FAKES[@]}"; do
        AGT_fff_wrap "${i}" "UT_MOCK_DEFINE_$(AGT_fff_fake "${FAKES[$i]}");"
    done
    echo ""
    echo "void mock_${STEM}_reset_all(void)"
    echo "{"
    for i in "${!FAKES[@]}"; do
        rest="${FAKES[$i]#*|}"
        AGT_fff_wrap "${i}" "    UT_MOCK_RESET(${rest%%|*});"
    done
    echo "    UT_MOCK_RESET_HISTORY();"
    echo "}"
} >> "${MOCK_SOURCE}"

# ---- Emit the CUnit test skeleton ----------------------------------------
AGT_fff_copyright "${TEST_SOURCE}"
{
    echo "/* Auto-generated CUnit skeleton for ${HEADER_BASENAME}. */"
    echo "#include <ut.h>"
    echo "#include \"mock_${STEM}.h\""
    echo ""
    for i in "${!FAKES[@]}"; do
        rest="${FAKES[$i]#*|}"
        name="${rest%%|*}"
        AGT_fff_wrap "${i}" "$(cat <<EOF
static void test_${name}_L1(void)
{
    mock_${STEM}_reset_all();
    /* TODO: configure fake return values or custom handlers. */
    /* TODO: call the code under test, then check results and recorded calls. */
    UT_FAIL("TODO: implement test_${name}_L1");
}
EOF
)"
        echo ""
    done
    echo "/* Call this after UT_init() and before UT_run_tests() in your main(). */"
    echo "int register_${STEM}_tests(void)"
    echo "{"
    echo "    UT_test_suite_t *pSuite;"
    echo ""
    echo "    pSuite = UT_add_suite_withGroupID(\"[L1 ${STEM} mock]\", NULL, NULL, UT_TESTS_L1);"
    echo "    if (pSuite == NULL)"
    echo "    {"
    echo "        return -1;"
    echo "    }"
    for i in "${!FAKES[@]}"; do
        rest="${FAKES[$i]#*|}"
        name="${rest%%|*}"
        AGT_fff_wrap "${i}" "$(cat <<EOF
    if (UT_add_test(pSuite, "${name}_L1", test_${name}_L1) == NULL)
    {
        return -1;
    }
EOF
)"
    done
    echo "    return 0;"
    echo "}"
} >> "${TEST_SOURCE}"

AGT_SUCCESS "Generated:"
echo "  fakes    : ${MOCK_HEADER}"
echo "  defines  : ${MOCK_SOURCE}"
echo "  test stub: ${TEST_SOURCE}"
echo "  functions: ${#FAKES[@]} faked, ${SKIPPED} skipped"
