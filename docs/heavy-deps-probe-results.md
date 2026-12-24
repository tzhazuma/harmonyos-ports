# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): `/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/bin/ohos-cc`
- cross configure exit code: `1`
configure 失败尾部日志：
```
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
checking for multiarch... aarch64-linux-gnu
checking for PEP 11 support tier... configure: WARNING: aarch64-unknown-linux-musl/clang is not supported
checking for -Wl,--no-as-needed... no
checking for the Android API level... not Android
checking for --with-emscripten-target... 
checking for --enable-wasm-dynamic-linking... missing
checking for --enable-wasm-pthreads... missing
checking for --with-suffix... 
checking for case-insensitive build directory... no
checking LIBRARY... libpython$(VERSION)$(ABIFLAGS).a
checking LINKCC... $(PURIFY) $(MAINCC)
checking EXPORTSYMS... 
checking for GNU ld... yes
checking for --enable-shared... yes
checking for --with-static-libpython... yes
checking for --enable-profiling... no
checking LDLIBRARY... checking HOSTRUNNER... 
libpython$(LDVERSION).so
checking for aarch64-unknown-linux-musl-ar... /home/runner/work/harmonyos-ports/harmonyos-ports/.ohos-toolchain/ohos-sdk/12/native/llvm/bin/llvm-ar
checking for aarch64-unknown-linux-musl-readelf... no
checking for readelf... readelf
configure: error: readelf for the host is required for cross builds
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
