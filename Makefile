# SPDX-License-Identifier: GPL-3.0-or-later
# Preserve the original 'make && ./fb' shortcut. CMake owns the source lists.
CMAKE ?= cmake
BUILD_DIR := build/make
CMAKE_ARGS ?= -DCMAKE_BUILD_TYPE=Release

.PHONY: all fb editor configure clean
.NOTPARALLEL:

all: fb

configure:
	$(CMAKE) -S . -B "$(BUILD_DIR)" -DBUILD_TESTING=OFF $(CMAKE_ARGS)

fb: configure
	+$(CMAKE) --build "$(BUILD_DIR)" --target reminiscence2
	$(CMAKE) -E copy_if_different "$(BUILD_DIR)/reminiscence2" ./fb

editor: configure
	+$(CMAKE) --build "$(BUILD_DIR)" --target reminiscence2-editor

clean:
	@if test -f "$(BUILD_DIR)/CMakeCache.txt"; then $(CMAKE) --build "$(BUILD_DIR)" --target clean; fi
	$(CMAKE) -E rm -f ./fb
