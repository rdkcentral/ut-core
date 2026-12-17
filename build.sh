#!/usr/bin/env bash

# *
# * If not stated otherwise in this file or this component's LICENSE file the
# * following copyright and licenses apply:
# *
# * Copyright 2023 RDK Management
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

set -e # error out if required
SCRIPT_EXEC="$(realpath $0)"
MY_DIR="$(dirname $SCRIPT_EXEC)"

FRAMEWORK_DIR=${MY_DIR}/framework
UT_CONTROL_LIB_DIR=${FRAMEWORK_DIR}/ut-control

if [[ "$*" == *"VARIANT=CPP"* ]]; then
    VARIANT="CPP"
else
    VARIANT="C"
fi

if [[ "$*" == *"TARGET=arm"* ]]; then
    TARGET="arm"
else
    TARGET="linux"
fi
echo "TARGET= [$TARGET] from [$0]"
echo "VARIANT= [$VARIANT] from [$0]"

# Allow the git transport to be overridden via UT_CONTROL_REPO_ENDPOINT.
# Accepted values: 'ssh' or 'https' (e.g., UT_CONTROL_REPO_ENDPOINT=ssh from Makefile)
if [[ "$*" == *"UT_CONTROL_REPO_ENDPOINT="* ]]; then
    UT_CONTROL_REPO_ENDPOINT=$(echo "$*" | sed 's/.*UT_CONTROL_REPO_ENDPOINT=\([^ ]*\).*/\1/')
    echo "UT_CONTROL_REPO_ENDPOINT= [${UT_CONTROL_REPO_ENDPOINT}] from args"
fi

THIRD_PARTY_LIB_DIR=${FRAMEWORK_DIR}/ut-control/build/${TARGET}
GTEST_DIR=${FRAMEWORK_DIR}/gtest/${TARGET}
GTEST_LIB_DIR=${MY_DIR}/build/${TARGET}/cpp_libs
GTEST_VERSION=1.15.2
CUNIT_ARCHIVE=CUnit-2.1-3.tar.bz2
CUNIT_DOWNLOAD_URL="https://downloads.sourceforge.net/project/cunit/CUnit/2.1-3/${CUNIT_ARCHIVE}"
# FFF (Fake Function Framework, MIT) gives the C variant its mocking
# (include/ut_mock.h). One header, pinned to a release and checked by hash.
FFF_VERSION=v1.1
FFF_SHA256=61daabe2b8897b5b84a2486d295f7401009f7b805f7031fe3c8b174dd7646d40
FFF_DIR=${FRAMEWORK_DIR}/fff
FFF_BASE_URL="https://raw.githubusercontent.com/meekrosoft/fff/${FFF_VERSION}"

# download_file <url> <output path>: curl, falling back to wget
download_file()
{
    local url="$1" output="$2"

    mkdir -p "$(dirname "${output}")"
    rm -f "${output}"
    echo "Downloading ${url}"

    if command -v curl > /dev/null 2>&1 && \
       curl --fail --insecure --location --retry 3 --connect-timeout 20 \
           --output "${output}" "${url}"; then
        return 0
    fi

    rm -f "${output}"
    if command -v wget > /dev/null 2>&1 && \
       wget --no-check-certificate --tries=3 --timeout=20 \
           --output-document="${output}" "${url}"; then
        return 0
    fi

    rm -f "${output}"
    echo "Unable to download ${url}. Install curl or wget and check network access." >&2
    return 1
}

download_cunit()
{
    download_file "${CUNIT_DOWNLOAD_URL}" "${FRAMEWORK_DIR}/${CUNIT_ARCHIVE}"
}

# Fetch fff.h and its licence into framework/fff, and refuse a header whose
# hash does not match the pinned release.
download_fff()
{
    if ! command -v sha256sum > /dev/null 2>&1; then
        echo "ERROR: sha256sum is required to verify FFF (fff.h). Install coreutils." >&2
        return 1
    fi
    if ! download_file "${FFF_BASE_URL}/fff.h" "${FFF_DIR}/fff.h.download" || \
       ! download_file "${FFF_BASE_URL}/LICENSE" "${FFF_DIR}/LICENSE"; then
        echo "ERROR: could not fetch FFF ${FFF_VERSION}; C mocking (ut_mock.h) needs it." >&2
        return 1
    fi
    if ! echo "${FFF_SHA256}  ${FFF_DIR}/fff.h.download" | sha256sum --check --status; then
        rm -f "${FFF_DIR}/fff.h.download"
        echo "ERROR: fff.h ${FFF_VERSION} does not match its pinned SHA-256; refusing it." >&2
        return 1
    fi
    mv "${FFF_DIR}/fff.h.download" "${FFF_DIR}/fff.h"
    echo "FFF ${FFF_VERSION} installed in ${FFF_DIR}"
}

pushd ${MY_DIR} > /dev/null
# Clone CUnit
if [[ ! -d "${FRAMEWORK_DIR}/CUnit-2.1-3" && "${VARIANT}" == "C" ]]; then
    echo "Clone Framework"
    download_cunit
    tar xvfj "${FRAMEWORK_DIR}/${CUNIT_ARCHIVE}" -C ${FRAMEWORK_DIR}
    cp ${FRAMEWORK_DIR}/CUnit-2.1-3/CUnit/Headers/CUnit.h.in ${FRAMEWORK_DIR}/CUnit-2.1-3/CUnit/Headers/CUnit.h
    echo "Patching Framework"
    cd ${FRAMEWORK_DIR}
    cp ../src/c_source/cunit_lgpl/patches/CorrectBuildWarningsInCunit.patch  .
    patch -u CUnit-2.1-3/CUnit/Sources/Framework/TestRun.c -i CorrectBuildWarningsInCunit.patch
    echo "Patching Complete"
else
    mkdir -p ${FRAMEWORK_DIR}
fi
# Fetch FFF for C mocking
if [[ ! -f "${FFF_DIR}/fff.h" && "${VARIANT}" == "C" ]]; then
    download_fff
fi
popd > /dev/null # ${MY_DIR}

# The purpose of this script is on a clean environement, is to give you the latest binary compatible version for testing
# When the major version changes in the ut-control, what that signals is that the testings will have to be upgraded to support that version
# Therefore in that case it warns you but doesnt' chnage to that version, which could cause your tests to break.
# Change this to upgrade your ut-control Major versions. Non ABI Changes 1.x.x are supported, between major revisions

UT_CONTROL_PROJECT_VERSION="${UT_CONTROL_PROJECT_VERSION:-2.1.1}"  # Fixed version

# Resolve the best available git endpoint for ut-control.
# Priority: SSH github.com -> SSH code.rdkcentral.com -> HTTPS fallback.
# Can be overridden by setting UT_CONTROL_REPO_ENDPOINT=ssh or UT_CONTROL_REPO_ENDPOINT=https
# in the environment or by passing it as a script argument (or Makefile variable).
resolve_ut_control_repo()
{
    local SSH_OPTS="-T -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=accept-new"
    local GITHUB_SSH="git@github.com:rdkcentral/ut-control.git"
    local RDKCENTRAL_SSH="git@code.rdkcentral.com:rdkcentral/ut-control.git"
    local HTTPS_URL="https://github.com/rdkcentral/ut-control.git"

    if [ "${UT_CONTROL_REPO_ENDPOINT}" == "https" ]; then
        echo "UT_CONTROL_REPO_ENDPOINT override: HTTPS requested, using: ${HTTPS_URL}"
        UT_CONTROL_REPO="${HTTPS_URL}"
        return 0
    fi

    if [ "${UT_CONTROL_REPO_ENDPOINT}" == "ssh" ]; then
        echo "UT_CONTROL_REPO_ENDPOINT override: SSH requested, probing endpoints..."
        if ssh ${SSH_OPTS} git@github.com 2>&1 | grep -qiE "successfully authenticated|Hi "; then
            echo "SSH access to github.com confirmed, using: ${GITHUB_SSH}"
            UT_CONTROL_REPO="${GITHUB_SSH}"
            return 0
        fi
        if ssh ${SSH_OPTS} git@code.rdkcentral.com 2>&1 | grep -qiE "successfully authenticated|Hi |welcome"; then
            echo "SSH access to code.rdkcentral.com confirmed, using: ${RDKCENTRAL_SSH}"
            UT_CONTROL_REPO="${RDKCENTRAL_SSH}"
            return 0
        fi
        echo "SSH override requested but no SSH endpoint is reachable, falling back to HTTPS: ${HTTPS_URL}"
        UT_CONTROL_REPO="${HTTPS_URL}"
        return 0
    fi

    if [ -n "${UT_CONTROL_REPO_ENDPOINT}" ]; then
        echo "WARNING: UT_CONTROL_REPO_ENDPOINT value '${UT_CONTROL_REPO_ENDPOINT}' is not recognised (expected 'ssh' or 'https'), ignoring override."
    fi

    echo "Resolving git endpoint for ut-control..."

    # Short-circuit: skip SSH probes when no keys are loaded in the agent and
    # no private key files exist in ~/.ssh.  This avoids 2 × ConnectTimeout
    # latency on CI images that have no SSH credentials at all.
    if ! ssh-add -l >/dev/null 2>&1 && \
       ! ls ~/.ssh/id_* >/dev/null 2>&1; then
        echo "No SSH keys found (agent empty, no ~/.ssh/id_* files), skipping SSH probes, using HTTPS: ${HTTPS_URL}"
        UT_CONTROL_REPO="${HTTPS_URL}"
        return 0
    fi

    if ssh ${SSH_OPTS} git@github.com 2>&1 | grep -qiE "successfully authenticated|Hi "; then
        echo "SSH access to github.com confirmed, using: ${GITHUB_SSH}"
        UT_CONTROL_REPO="${GITHUB_SSH}"
        return 0
    fi

    if ssh ${SSH_OPTS} git@code.rdkcentral.com 2>&1 | grep -qiE "successfully authenticated|Hi |welcome"; then
        echo "SSH access to code.rdkcentral.com confirmed, using: ${RDKCENTRAL_SSH}"
        UT_CONTROL_REPO="${RDKCENTRAL_SSH}"
        return 0
    fi

    echo "No SSH access available, falling back to HTTPS: ${HTTPS_URL}"
    UT_CONTROL_REPO="${HTTPS_URL}"
}

resolve_ut_control_repo

# This function checks the latest version of UT core and recommends an upgrade if reuqired
function check_ut_control_revision()
{
    pushd ${UT_CONTROL_LIB_DIR} > /dev/null
    # Set default UT_CONTROL_PROJECT_VERSION to next revision, if it's set then we don't need to tell you again
    if [ -v ${UT_CONTROL_PROJECT_VERSION} ]; then
        UT_CONTROL_PROJECT_VERSION=$(git tag | grep ^${UT_CONTROL_PROJECT_CURRENT_VERSION} | sort -r | head -n1)
        UT_NEXT_VERSION=$(git tag | sort -r | head -n1)
        echo -e ${YELLOW}ut-control version selected:[${UT_CONTROL_PROJECT_VERSION}]${NC}
        if [ "${UT_NEXT_VERSION}" != "${UT_CONTROL_PROJECT_VERSION}" ]; then
            echo -e ${RED}--- New Version of ut-control released [${UT_NEXT_VERSION}] consider upgrading ---${NC}
        fi
    fi
    echo -e ${YELLOW}ut-control version selected:[${UT_CONTROL_PROJECT_VERSION}]${NC}
    popd > /dev/null
}

# Check if the common document configuration is present, if not clone it
pushd ${FRAMEWORK_DIR} > /dev/null

# This function sets up ut-control requrements based on target
configure_ut_control()
{
    pushd ${UT_CONTROL_LIB_DIR} > /dev/null
    ./configure.sh ${TARGET}
    popd > /dev/null
}

if [ -d "${UT_CONTROL_LIB_DIR}" ]; then
    echo "Framework ut-control already exists"
    # ut-control exists so run the makefile from ut, but warn the user that they could update
    check_ut_control_revision
    if [ -d "${THIRD_PARTY_LIB_DIR}" ]; then
        echo "Third party libraries are built for ${TARGET}"
    else
        echo "Third party libraries needs to be built for ${TARGET}"
        configure_ut_control
    fi
else
    if [ "$1" != "no_ut_control" ]; then
        echo "Clone ut_control in ${UT_CONTROL_LIB_DIR}"
        git clone ${UT_CONTROL_REPO} ut-control
        check_ut_control_revision
        # Check out the version required based on control_revision
        pushd ${UT_CONTROL_LIB_DIR} > /dev/null
        git checkout ${UT_CONTROL_PROJECT_VERSION} # MARKER: Version=${UT_CONTROL_PROJECT_VERSION}
        # Note: The above line can be modified by release test scripts to checkout a specific version or branch
        popd > /dev/null
        configure_ut_control
    else
        echo "$1 requested, hence ut-control is not required to be cloned"
    fi
fi
popd > /dev/null # ${FRAMEWORK_DIR}

pushd ${MY_DIR} > /dev/null
#Clone GTEST
if [[ ! -d "${GTEST_DIR}/googletest-${GTEST_VERSION}" && "${VARIANT}" == "CPP" ]]; then
    wget "https://github.com/google/googletest/archive/refs/tags/v${GTEST_VERSION}.zip" --no-check-certificate -P "${GTEST_DIR}"
    cd ${GTEST_DIR}/
    if [ -f "v${GTEST_VERSION}.zip" ]; then
        unzip "v${GTEST_VERSION}.zip"
        if [ -d "googletest-${GTEST_VERSION}" ]; then
            cd "googletest-${GTEST_VERSION}/"
        else
            echo "Directory googletest-${GTEST_VERSION} not found!"
        fi
    else
        echo "File v${GTEST_VERSION}.zip not found!"
    fi
    mkdir -p ${GTEST_LIB_DIR}
    cd ${GTEST_LIB_DIR}

    # Prefer system cmake if version is > 3.12
    if command -v cmake &> /dev/null && [ "$(cmake --version | head -n1 | awk '{print $3}')" \> "3.12" ]; then
        cmake "${GTEST_DIR}/googletest-${GTEST_VERSION}/"
    else
        CMAKE_BIN=$(find ${UT_CONTROL_LIB_DIR} -name cmake -type f | grep '/bin/')
        if [ -x "${CMAKE_BIN}" ]; then
            if [ -d "${GTEST_DIR}/googletest-${GTEST_VERSION}/" ]; then
                "${CMAKE_BIN}" "${GTEST_DIR}/googletest-${GTEST_VERSION}/"
            else
                echo "Directory ${GTEST_DIR}/googletest-${GTEST_VERSION}/ not found!"
            fi
        else
            echo "CMake binary ${CMAKE_BIN} not found or is not executable!"
        fi
    fi
    make
fi
popd > /dev/null # ${MY_DIR}
