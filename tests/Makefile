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
ROOT_DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
BIN_DIR := $(ROOT_DIR)/build/bin
#TOP_DIR := $(ROOT_DIR)
ECHOE = /bin/echo -e
TARGET_EXEC = ut-test
PYTHON_SCRIPT = $(ROOT_DIR)/check_macros_usage.py
FLAGS_SCRIPT = $(ROOT_DIR)/check_makefile_flags.py

# Switch on Linux & disable asserts for the testing suites
CFLAGS += -DNDEBUG
BUILD_WEAK_STUBS_SRC = $(ROOT_DIR)/src_weak
ifneq ($(VARIANT),CPP)
VARIANT = C
XCFLAGS += -DUT_CUNIT
SRC_DIRS = $(ROOT_DIR)/src/c_source $(ROOT_DIR)/src
MOCK_GEN_DIR = $(ROOT_DIR)/build/generated_mocks
SRC_DIRS += $(MOCK_GEN_DIR)
INC_DIRS := $(ROOT_DIR)/include
INC_DIRS += $(ROOT_DIR)/../include
INC_DIRS += $(MOCK_GEN_DIR)
HEADER_FILE=$(ROOT_DIR)/../include/ut_cunit.h
USAGE_FILE=$(ROOT_DIR)/../tests/src/c_source/ut_test_assert.c
# Every ut_mock.h macro must be used by the FFF example or its generated fakes
MOCK_HEADER_FILE=$(ROOT_DIR)/../include/ut_mock.h
MOCK_USAGE_FILES=$(ROOT_DIR)/src/c_source/ut_test_mock.c $(wildcard $(MOCK_GEN_DIR)/mock_*)
else
VARIANT = CPP
SRC_DIRS = $(ROOT_DIR)/src/cpp_source $(ROOT_DIR)/src
INC_DIRS := $(ROOT_DIR)/include
HEADER_FILE=$(ROOT_DIR)/../include/ut_gtest.h
USAGE_FILE=$(ROOT_DIR)/../tests/src/cpp_source/ut_test_gtest_asserts.cpp
endif

ifneq ($(TARGET),arm)
TARGET = linux
# arm takes its compiler from the SDK, so only linux has flags of our own to assert
EXPECTED_FLAGS = --expect COMPILER=-ggdb,-O0,-Wall --expect UT_CONTROL_COMPILER=-ggdb,-O0,-Wall
endif
BUILD_DIR := $(ROOT_DIR)/build/${TARGET}/obj

$(info TARGET [$(TARGET)])

# Here is a list of exports from this makefile to the next
export BIN_DIR
export SRC_DIRS
export INC_DIRS
export BUILD_DIR
#export TOP_DIR
export TARGET
export TARGET_EXEC
export CFLAGS
export LDFLAGS
export BUILD_WEAK_STUBS_SRC

GREEN='\033[0;32m'
NC='\033[0m'

# Every target in this makefile is recipe-only, so declare them all phony in one
# place: a stray file or directory sharing a target name must not stop the recipe
# from running.
.PHONY: all build run rebuild framework list clean cleanall \
        check_macros check_makefile_flags generate-mocks

# check_makefile_flags runs first: it is static, and a flag typo is cheaper to
# hear about now than after a full framework build
all: check_makefile_flags framework check_macros

build: generate-mocks
	@${ECHOE} ${GREEN}Build [$@] ${NC}
	@make -C ../ test TARGET=$(TARGET) VARIANT=${VARIANT}

run: build
	@${ECHOE} ${GREEN}Running [$@]${NC}
	@mkdir -p ${ROOT_DIR}/logs
	@bash -c "cd ${ROOT_DIR}/bin; ./ut-test -a -p ./assets/test_kvp.yaml -l ${ROOT_DIR}/logs/"

rebuild: clean build

framework: generate-mocks
	make -C ../ framework TARGET=$(TARGET) VARIANT=${VARIANT}
	@${ECHOE} ${GREEN}Copy Assets to [${BIN_DIR}/assets] ${NC}
	@mkdir -p ${BIN_DIR}/assets
	@cp -r ${ROOT_DIR}/src/assets/* ${BIN_DIR}/assets
	@cp ${ROOT_DIR}/src/*.sh ${BIN_DIR}/.
	@${ECHOE} ${GREEN}Build Complete${NC}

list:
	@${ECHOE} ${GREEN}List [$@]${NC}
	@${ECHOE} INC_DIRS: ${INC_DIRS}
	@${ECHOE} SRC_DIRS: ${SRC_DIRS}
	@${ECHOE} CFLAGS: ${CFLAGS}
	@${ECHOE} LDFLAGS: ${LDFLAGS}
	@make -C ../ list TARGET=$(TARGET) VARIANT=${VARIANT}

clean:
	@${ECHOE} ${GREEN}Clean [$@]${NC}
	@$(RM) -rf ${BIN_DIR}
	@make -C ../ clean TARGET=$(TARGET) VARIANT=${VARIANT}

cleanall:
	@${ECHOE} ${GREEN}Clean [$@]${NC}
	@make -C ../ cleanall TARGET=$(TARGET) VARIANT=${VARIANT}

# Target to check macro usage using Python script
generate-mocks:
ifneq ($(VARIANT),CPP)
	@bash $(ROOT_DIR)/../scripts/autogenerate_mock.sh \
		-f $(ROOT_DIR)/src/c_source/mock_example/example_hal.h -o $(MOCK_GEN_DIR)
endif

check_macros: generate-mocks
	@echo "Running macro usage check..."
	@$(PYTHON_SCRIPT) $(HEADER_FILE) $(USAGE_FILE)
ifneq ($(MOCK_HEADER_FILE),)
	@$(PYTHON_SCRIPT) $(MOCK_HEADER_FILE) $(MOCK_USAGE_FILES)
endif

# Target to check the build files for mistyped or missing compiler flags
check_makefile_flags:
	@echo "Running makefile flag check..."
	@$(FLAGS_SCRIPT) $(ROOT_DIR)/.. --make-arg TARGET=$(TARGET) --make-arg VARIANT=$(VARIANT) $(EXPECTED_FLAGS)
