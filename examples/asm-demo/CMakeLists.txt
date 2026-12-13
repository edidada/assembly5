# Shared build script for the three assembler dialects used by asm-demo:
#   MASM (ml64, Windows) / NASM (nasm, Linux) / GAS (as through the C compiler, Linux)
#
# Each variant assembles the same program and is expected to print identical
# output; the tests below check exactly that. Toolchains that are not present on
# the host are skipped instead of failing the configure step, so the same file
# works on Linux (GAS + NASM) and on Windows (MASM).

cmake_minimum_required(VERSION 3.20)

project(asm_demo LANGUAGES C)

include(CheckLanguage)

if(MSVC)
  check_language(ASM_MASM)
  if(CMAKE_ASM_MASM_COMPILER)
    enable_language(ASM_MASM)
  endif()
else()
  check_language(ASM)
  if(CMAKE_ASM_COMPILER)
    enable_language(ASM)
  endif()

  check_language(ASM_NASM)
  if(CMAKE_ASM_NASM_COMPILER)
    enable_language(ASM_NASM)
  endif()
endif()

set(ASM_DEMO_TARGETS)

# The Linux variants talk to the kernel through syscalls, so they only make
# sense on Linux.
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_ASM_COMPILER)
  add_executable(asm_demo_gas src/gas/demo.S)
  set_source_files_properties(src/gas/demo.S PROPERTIES LANGUAGE ASM)
  set_target_properties(asm_demo_gas PROPERTIES LINKER_LANGUAGE C)
  list(APPEND ASM_DEMO_TARGETS asm_demo_gas)
  message(STATUS "asm-demo: GAS variant enabled (${CMAKE_ASM_COMPILER})")
endif()

if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_ASM_NASM_COMPILER)
  add_executable(asm_demo_nasm src/nasm/demo.asm)
  set_source_files_properties(src/nasm/demo.asm PROPERTIES LANGUAGE ASM_NASM)
  set_target_properties(asm_demo_nasm PROPERTIES LINKER_LANGUAGE C)
  list(APPEND ASM_DEMO_TARGETS asm_demo_nasm)
  message(STATUS "asm-demo: NASM variant enabled (${CMAKE_ASM_NASM_COMPILER})")
endif()

if(WIN32 AND CMAKE_ASM_MASM_COMPILER)
  add_executable(asm_demo_masm src/masm/demo.asm)
  set_source_files_properties(src/masm/demo.asm PROPERTIES LANGUAGE ASM_MASM)
  set_target_properties(asm_demo_masm PROPERTIES
    LINKER_LANGUAGE C
    LINK_FLAGS "/ENTRY:main /SUBSYSTEM:CONSOLE")
  target_link_libraries(asm_demo_masm PRIVATE kernel32)
  list(APPEND ASM_DEMO_TARGETS asm_demo_masm)
  message(STATUS "asm-demo: MASM variant enabled (${CMAKE_ASM_MASM_COMPILER})")
endif()

if(NOT ASM_DEMO_TARGETS)
  message(FATAL_ERROR "asm-demo: no assembler found (need NASM, a GNU toolchain, or MSVC).")
endif()

enable_testing()

find_package(Python3 COMPONENTS Interpreter QUIET)

if(Python3_Interpreter_FOUND)
  foreach(target IN LISTS ASM_DEMO_TARGETS)
    add_test(NAME ${target}
      COMMAND ${Python3_EXECUTABLE}
              ${CMAKE_CURRENT_SOURCE_DIR}/tests/run_test.py
              $<TARGET_FILE:${target}>
              ${CMAKE_CURRENT_SOURCE_DIR}/tests/expected.txt)
  endforeach()
else()
  message(WARNING "asm-demo: Python 3 not found, tests are disabled.")
endif()
