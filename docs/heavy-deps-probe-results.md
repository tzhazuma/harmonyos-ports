# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): `/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/bin/ohos-cc`
- cross configure exit code: `1`
configure 失败尾部日志：
```
checking SOABI... cpython-311-aarch64-linux-gnu
checking LDVERSION... $(VERSION)$(ABIFLAGS)
checking for --with-platlibdir... no
checking for --with-wheel-pkg-dir... no
checking whether right shift extends the sign bit... yes
checking for getc_unlocked() and friends... yes
checking how to link readline libs... none
checking for broken nice()... no
checking for broken poll()... no
checking for working tzset()... no
checking for tv_nsec in struct stat... yes
checking for tv_nsec2 in struct stat... no
checking curses.h usability... no
checking curses.h presence... no
checking for curses.h... no
checking ncurses.h usability... no
checking ncurses.h presence... no
checking for ncurses.h... no
checking for term.h... no
checking whether mvwdelch is an expression... no
checking whether WINDOW has _flags... no
checking for curses function is_pad... no
checking for curses function is_term_resized... no
checking for curses function resize_term... no
checking for curses function resizeterm... no
checking for curses function immedok... no
checking for curses function syncok... no
checking for curses function wchgat... no
checking for curses function filter... no
checking for curses function has_key... no
checking for curses function typeahead... no
checking for curses function use_env... no
configure: checking for device files
checking for /dev/ptmx... not set
configure: error: set ac_cv_file__dev_ptmx to yes/no in your CONFIG_SITE file when cross compiling
```

## OpenBLAS (NO_FORTRAN=1, BLAS) 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- make (`CROSS=1 TARGET=ARMV8 NO_FORTRAN=1 USE_THREAD=0 libs`) exit code: `0`
- **OpenBLAS 纯 C BLAS 交叉编译成功**，产物：
```
./libopenblas_armv8-r0.3.26.a
archive member saxpy.o ELF header:
  Class:                             ELF64
  Machine:                           AArch64
```

## 对上层移植的结论解读
- 若 CPython 交叉通过，说明 FreeCAD/Blender 嵌入 Python 的底层运行时可在 musl 鸿蒙构建（后续仍需处理 Python C 扩展交叉编译与标准库打包）。
- OpenBLAS `NO_FORTRAN=1` 仅产出纯 C BLAS 核心（不含完整 LAPACK  Fortran 例程），若通过只能支撑纯 C BLAS 场景；完整 Octave 仍需可用 Fortran 编译器（OHOS NDK 未内置 flang）。
