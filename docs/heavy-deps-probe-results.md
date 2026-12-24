# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): `/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/bin/ohos-cc`
Cross cache overrides: dev_ptmx=yes, dev_ptc=no, buggy_getaddrinfo=no, lib_intl_textdomain=no, header_libintl_h=no (OHOS sysroot has stub libintl.h with no prototypes)
- cross configure exit code: `0`
- cross make exit code: `0`
- **CPython 3.11.9 交叉编译成功**：产物 `./libpython3.11.so.1.0`
```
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
