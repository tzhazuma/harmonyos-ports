# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- cross configure exit code: `1`
configure 失败尾部日志：
```
checking for --enable-universalsdk... no
checking for --with-universal-archs... no
checking MACHDEP... "linux"
checking for aarch64-unknown-linux-musl-gcc... /home/runner/work/harmonyos-ports/harmonyos-ports/.ohos-toolchain/ohos-sdk/12/native/llvm/bin/aarch64-unknown-linux-ohos-clang
checking whether the C compiler works... yes
checking for C compiler default output file name... a.out
checking for suffix of executables... 
checking whether we are cross compiling... yes
checking for suffix of object files... o
checking whether we are using the GNU C compiler... yes
checking whether /home/runner/work/harmonyos-ports/harmonyos-ports/.ohos-toolchain/ohos-sdk/12/native/llvm/bin/aarch64-unknown-linux-ohos-clang accepts -g... yes
checking for /home/runner/work/harmonyos-ports/harmonyos-ports/.ohos-toolchain/ohos-sdk/12/native/llvm/bin/aarch64-unknown-linux-ohos-clang option to accept ISO C89... none needed
checking how to run the C preprocessor... /home/runner/work/harmonyos-ports/harmonyos-ports/.ohos-toolchain/ohos-sdk/12/native/llvm/bin/aarch64-unknown-linux-ohos-clang -E
checking for grep that handles long lines and -e... /usr/bin/grep
checking for a sed that does not truncate output... /usr/bin/sed
checking for egrep... /usr/bin/grep -E
checking for CC compiler name... clang
checking for ANSI C header files... yes
checking for sys/types.h... yes
checking for sys/stat.h... yes
checking for stdlib.h... yes
checking for string.h... yes
checking for memory.h... yes
checking for strings.h... yes
checking for inttypes.h... yes
checking for stdint.h... yes
checking for unistd.h... yes
checking minix/config.h usability... no
checking minix/config.h presence... no
checking for minix/config.h... no
checking whether it is safe to define __EXTENSIONS__... yes
checking for --with-cxx-main=<compiler>... no
checking for the platform triplet based on compiler characteristics... aarch64-linux-gnu
checking for multiarch... aarch64-linux-ohos
configure: error: internal configure error for the platform triplet, please file a bug report
```

## OpenBLAS (NO_FORTRAN=1, BLAS) 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- make (`CROSS=1 TARGET=ARMV8 NO_FORTRAN=1 USE_THREAD=0 libs`) exit code: `0`
- **OpenBLAS 纯 C BLAS 交叉编译成功**：产物 ``
```
```

## 对上层移植的结论解读
- 若 CPython 交叉通过，说明 FreeCAD/Blender 嵌入 Python 的底层运行时可在 musl 鸿蒙构建（后续仍需处理 Python C 扩展交叉编译与标准库打包）。
- OpenBLAS `NO_FORTRAN=1` 仅产出纯 C BLAS 核心（不含完整 LAPACK  Fortran 例程），若通过只能支撑纯 C BLAS 场景；完整 Octave 仍需可用 Fortran 编译器（OHOS NDK 未内置 flang）。
