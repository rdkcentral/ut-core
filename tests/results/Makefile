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

# Builds ut-results-test, the paired backend test for -r (see
# run_results_tests.sh). The framework for VARIANT must already be built
# (make -C tests framework VARIANT=...).

ROOT_DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
BIN_DIR := $(ROOT_DIR)/build/bin
TARGET_EXEC = ut-results-test
SRC_DIRS = $(ROOT_DIR)/src
BUILD_WEAK_STUBS_SRC =

ifneq ($(VARIANT),CPP)
VARIANT = C
endif

ifneq ($(TARGET),arm)
TARGET = linux
endif

BUILD_DIR := $(ROOT_DIR)/build/$(TARGET)/obj

export BIN_DIR
export SRC_DIRS
export BUILD_DIR
export TARGET
export TARGET_EXEC
export BUILD_WEAK_STUBS_SRC

.PHONY: build clean

build:
	@mkdir -p $(BIN_DIR)
	@make -C ../../ test TARGET=$(TARGET) VARIANT=$(VARIANT)

clean:
	@$(RM) -rf $(ROOT_DIR)/build
