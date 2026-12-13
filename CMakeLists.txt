cmake_minimum_required(VERSION 3.20)

# 一本书一章一个工程：顶层这一份脚本负责把每章目录里的三个汇编器方言
# （MASM / NASM / GAS）都编成 512 字节的引导镜像，再交给 CTest 在 QEMU 里跑。
project(assembly5 LANGUAGES NONE)

find_program(NASM_EXE nasm)
find_program(JWASM_EXE jwasm)
find_program(AS_EXE as)
find_program(LD_EXE ld)
find_program(QEMU_EXE qemu-system-i386)
find_package(Python3 COMPONENTS Interpreter)

set(IMG_DIR ${CMAKE_BINARY_DIR}/img)

message(STATUS "nasm   : ${NASM_EXE}")
message(STATUS "jwasm  : ${JWASM_EXE}")
message(STATUS "as/ld  : ${AS_EXE} ${LD_EXE}")
message(STATUS "qemu   : ${QEMU_EXE}")

enable_testing()

# 每章一个工程。<id> 用于目标名，<dir> 是章节目录。
set(CHAPTERS
  "wangshuang-ch02|《汇编语言》（第 4 版）/ch02"
  "wangshuang-ch03|《汇编语言》（第 4 版）/ch03"
  "wangshuang-ch04|《汇编语言》（第 4 版）/ch04"
  "wangshuang-ch05|《汇编语言》（第 4 版）/ch05"
  "wangshuang-ch06|《汇编语言》（第 4 版）/ch06"
  "wangshuang-ch07|《汇编语言》（第 4 版）/ch07"
  "wangshuang-ch08|《汇编语言》（第 4 版）/ch08"
  "wangshuang-ch09|《汇编语言》（第 4 版）/ch09"
  "wangshuang-ch10|《汇编语言》（第 4 版）/ch10"
  "wangshuang-ch11|《汇编语言》（第 4 版）/ch11"
  "wangshuang-ch12|《汇编语言》（第 4 版）/ch12"
  "wangshuang-ch13|《汇编语言》（第 4 版）/ch13"
  "wangshuang-ch14|《汇编语言》（第 4 版）/ch14"
  "wangshuang-ch15|《汇编语言》（第 4 版）/ch15"
  "wangshuang-ch16|《汇编语言》（第 4 版）/ch16"
  "wangshuang-ch17|《汇编语言》（第 4 版）/ch17"
  "lizhong-ch05|《x86 汇编语言：从实模式到保护模式》（第二版）/ch05"
  "lizhong-ch06|《x86 汇编语言：从实模式到保护模式》（第二版）/ch06"
  "lizhong-ch07|《x86 汇编语言：从实模式到保护模式》（第二版）/ch07"
)

# 纯理论章节：检测点只有换算与选择题，没有可汇编的代码。
set(CHAPTERS_THEORY
  "王爽 ch01（进制换算、地址总线）"
  "李忠 ch01（进制换算）"
  "李忠 ch02（地址范围）"
  "李忠 ch03（寄存器、逻辑地址）"
  "李忠 ch04（Nasmide 与源文件偏移）"
  "李忠 ch08（位运算、栈）"
)

function(add_boot_test name img expected)
  if(NOT Python3_Interpreter_FOUND)
    return()
  endif()
  if(NOT QEMU_EXE)
    message(WARNING "找不到 qemu-system-i386，跳过 ${name} 的运行测试")
    return()
  endif()
  add_test(NAME ${name}
    COMMAND ${Python3_EXECUTABLE}
            ${CMAKE_CURRENT_SOURCE_DIR}/tests/run_boot.py
            ${img}
            ${expected})
  set_tests_properties(${name} PROPERTIES ENVIRONMENT "QEMU=${QEMU_EXE}")
endfunction()

# 一个章节工程：把目录下 *.nasm.asm / *.masm.asm / *.gas.S 分别编成镜像，
# 每个镜像对应同名 .expected 文本，在 QEMU 里跑一遍比对输出。
function(add_chapter_project id dir)
  set(srcdir ${CMAKE_CURRENT_SOURCE_DIR}/${dir})
  if(NOT IS_DIRECTORY ${srcdir})
    message(WARNING "章节目录不存在：${dir}")
    return()
  endif()

  set(images)
  set(outdir ${IMG_DIR}/${id})

  # NASM
  file(GLOB nasm_srcs ${srcdir}/*.nasm.asm)
  foreach(src IN LISTS nasm_srcs)
    get_filename_component(fname ${src} NAME)
    string(REPLACE ".nasm.asm" "" base ${fname})
    set(out ${outdir}/${base}.nasm.img)
    if(NOT NASM_EXE)
      message(WARNING "找不到 nasm，跳过 ${base}")
    else()
      add_custom_command(OUTPUT ${out}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${outdir}
        COMMAND ${NASM_EXE} -f bin -o ${out} ${src}
        DEPENDS ${src}
        COMMENT "nasm  ${id}/${base}")
      list(APPEND images ${out})
      add_boot_test(${id}.${base}.nasm ${out} ${srcdir}/${base}.expected)
    endif()
  endforeach()

  # MASM（jwasm 兼容 MASM 语法，-bin 直接出平面二进制）
  file(GLOB masm_srcs ${srcdir}/*.masm.asm)
  foreach(src IN LISTS masm_srcs)
    get_filename_component(fname ${src} NAME)
    string(REPLACE ".masm.asm" "" base ${fname})
    set(out ${outdir}/${base}.masm.img)
    if(NOT JWASM_EXE)
      message(WARNING "找不到 jwasm，跳过 ${base}")
    else()
      add_custom_command(OUTPUT ${out}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${outdir}
        COMMAND ${JWASM_EXE} -bin -nologo -q -Fo${out} ${src}
        DEPENDS ${src}
        COMMENT "jwasm ${id}/${base}")
      list(APPEND images ${out})
      add_boot_test(${id}.${base}.masm ${out} ${srcdir}/${base}.expected)
    endif()
  endforeach()

  # GAS（.code16，as --32 汇编后用 ld 输出平面二进制）
  file(GLOB gas_srcs ${srcdir}/*.gas.S)
  foreach(src IN LISTS gas_srcs)
    get_filename_component(fname ${src} NAME)
    string(REPLACE ".gas.S" "" base ${fname})
    set(obj ${outdir}/${base}.gas.o)
    set(out ${outdir}/${base}.gas.img)
    if(NOT AS_EXE OR NOT LD_EXE)
      message(WARNING "找不到 as/ld，跳过 ${base}")
    else()
      add_custom_command(OUTPUT ${out}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${outdir}
        COMMAND ${AS_EXE} --32 -o ${obj} ${src}
        COMMAND ${LD_EXE} -m elf_i386 -Ttext 0x7c00 --oformat binary -o ${out} ${obj}
        DEPENDS ${src}
        COMMENT "gas   ${id}/${base}")
      list(APPEND images ${out})
      add_boot_test(${id}.${base}.gas ${out} ${srcdir}/${base}.expected)
    endif()
  endforeach()

  if(images)
    add_custom_target(${id} ALL DEPENDS ${images})
    message(STATUS "工程 ${id}：${dir}")
  else()
    message(STATUS "工程 ${id}：${dir}（暂无源码）")
  endif()
endfunction()

foreach(entry IN LISTS CHAPTERS)
  string(REPLACE "|" ";" parts "${entry}")
  list(GET parts 0 id)
  list(GET parts 1 dir)
  add_chapter_project(${id} "${dir}")
endforeach()

foreach(entry IN LISTS CHAPTERS_THEORY)
  message(STATUS "纯理论章节（无汇编代码）：${entry}")
endforeach()
