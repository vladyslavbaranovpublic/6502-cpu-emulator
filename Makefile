# Canonical build definition for command-line, Visual Studio, and VS Code builds.
# Windows examples:
#   mingw32-make CONFIG=Debug TOOLCHAIN=mingw
#   powershell -ExecutionPolicy Bypass -File scripts/build.ps1 -Configuration Debug

APP := 6502_cpu_emulator
CONFIG ?= Debug
TOOLCHAIN ?= mingw

VALID_CONFIGS := Debug Release
VALID_TOOLCHAINS := mingw msvc

ifeq ($(filter $(CONFIG),$(VALID_CONFIGS)),)
$(error CONFIG must be one of: $(VALID_CONFIGS))
endif
ifeq ($(filter $(TOOLCHAIN),$(VALID_TOOLCHAINS)),)
$(error TOOLCHAIN must be one of: $(VALID_TOOLCHAINS))
endif

BUILD_DIR := build/$(TOOLCHAIN)/$(CONFIG)
OBJ_DIR := $(BUILD_DIR)/obj
TARGET := $(BUILD_DIR)/$(APP).exe
SOURCES := $(wildcard src/*.cpp)
HEADERS := $(wildcard include/*.h include/*.hpp src/*.h src/*.hpp)
OBJECTS := $(patsubst src/%.cpp,$(OBJ_DIR)/%.obj,$(SOURCES))

CPPFLAGS := -Iinclude

ifeq ($(TOOLCHAIN),msvc)
  CXX := cl
  ifeq ($(CONFIG),Debug)
    CXXFLAGS := /nologo /std:c++20 /EHsc /W4 /permissive- /Zi /Od /MDd /FS
    LDFLAGS := /DEBUG
  else
    CXXFLAGS := /nologo /std:c++20 /EHsc /W4 /permissive- /O2 /DNDEBUG /MD
    LDFLAGS :=
  endif
  MSVC_INCLUDES := $(patsubst -I%,/I%,$(CPPFLAGS))
else
  CXX := g++
  ifeq ($(CONFIG),Debug)
    CXXFLAGS := -std=c++20 -Wall -Wextra -Wpedantic -g3 -O0
  else
    CXXFLAGS := -std=c++20 -Wall -Wextra -Wpedantic -O2 -DNDEBUG
  endif
  LDFLAGS :=
endif

.PHONY: all clean rebuild run help

all: $(TARGET)

ifeq ($(TOOLCHAIN),msvc)
$(TARGET): $(OBJECTS)
	@if not exist "$(@D)" mkdir "$(@D)"
	$(CXX) /nologo $(OBJECTS) /Fe:"$@" /link $(LDFLAGS) /PDB:"$(BUILD_DIR)/$(APP).pdb"

$(OBJ_DIR)/%.obj: src/%.cpp $(HEADERS)
	@if not exist "$(@D)" mkdir "$(@D)"
	$(CXX) $(CXXFLAGS) $(MSVC_INCLUDES) /Fo:"$@" /Fd:"$(OBJ_DIR)/compiler.pdb" /c "$<"
else
$(TARGET): $(OBJECTS)
	@if not exist "$(@D)" mkdir "$(@D)"
	$(CXX) $(OBJECTS) $(LDFLAGS) -o "$@"

$(OBJ_DIR)/%.obj: src/%.cpp
	@if not exist "$(@D)" mkdir "$(@D)"
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -MMD -MP -c "$<" -o "$@"

-include $(OBJECTS:.obj=.d)
endif

clean:
	@if exist "$(BUILD_DIR)" rmdir /S /Q "$(BUILD_DIR)"

rebuild: clean all

run: all
	"$(TARGET)"

help:
	@echo Usage: mingw32-make [all^|clean^|rebuild^|run] CONFIG=Debug^|Release TOOLCHAIN=mingw^|msvc
