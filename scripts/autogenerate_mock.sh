#!/usr/bin/env bash
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/autogenerate_mock_common.sh"

AGT_generator_usage()
{
    echo "Usage: autogenerate_mock.sh -f <header> [-o <dir>] [--language c|cpp] [-c <Class>]"
    echo "Generates mocks and a ut-core test skeleton; language is detected from declarations."
    echo "  -o          Output directory (default: ./generated_mocks)"
    echo "  --language  Override detection for ambiguous/mixed headers"
    echo "  -c          C++ interface class (default: first class)"
    echo "Existing generated files are overwritten; preserve edited test skeletons first."
}

AGT_OUTDIR="./generated_mocks"
AGT_generator_options "$@"
args=(-f "${AGT_HEADER}" -o "${AGT_OUTDIR}")
if [[ "${AGT_LANGUAGE}" == c ]]; then
    exec "${BASH}" "${AGT_SCRIPTS_HOME}/autogenerate_fff.sh" "${args[@]}"
fi
if [[ -n "${AGT_CLASS}" ]]; then
    args+=(-c "${AGT_CLASS}")
fi
exec "${BASH}" "${AGT_SCRIPTS_HOME}/autogenerate_gmock.sh" "${args[@]}"
