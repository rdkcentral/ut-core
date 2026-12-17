#!/usr/bin/env bash
# Copyright 2026 RDK Management
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail
cd "$(dirname "$0")"
if [[ $# -gt 1 ]]; then
    echo "Usage: test_generators.sh [--mocks|--emulators]" >&2
    exit 1
fi
case "${1:-all}" in
    all) bash ./test_autogenerate_fff.sh; bash ./test_autogenerate_emulator.sh ;;
    --mocks) bash ./test_autogenerate_fff.sh ;;
    --emulators) bash ./test_autogenerate_emulator.sh ;;
    *) echo "Usage: test_generators.sh [--mocks|--emulators]" >&2; exit 1 ;;
esac
