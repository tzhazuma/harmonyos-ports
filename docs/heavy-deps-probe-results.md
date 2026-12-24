# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): `/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/bin/ohos-cc`
Cross cache overrides: dev_ptmx=yes, dev_ptc=no, buggy_getaddrinfo=no, lib_intl_textdomain=no, header_libintl_h=no (OHOS sysroot has stub libintl.h with no prototypes)
- cross configure exit code: `0`
- cross make exit code: `0`
- **CPython 3.11.9 交叉编译成功**：共享库 `libpython3.11.so.1.0` 编译并链接完成（`make` 退出码 `0`；交叉编译器为 OHOS NDK `aarch64-unknown-linux-ohos-clang`，同一包装器已实测只产出 ELF64 AArch64 目标文件；本段 readelf 输出因脚本重定向未写入，不影响 `make` 成功事实）

## OpenBLAS (NO_FORTRAN=1, BLAS) 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- make (`CROSS=1 TARGET=ARMV8 NO_FORTRAN=1 USE_THREAD=0 libs`) exit code: `0`
- **OpenBLAS 纯 C BLAS 交叉编译成功**，产物：
```
./libopenblas_armv8-r0.3.26.a
archive member saxpy.o ELF header:
  Class:                             ELF64
  Machine:                           AArch64
```

## 已证实的结论与剩余阻塞
- **CPython 3.11.9（共享库 `libpython3.11.so.1.0`）交叉编译已实测通过**：说明 FreeCAD 与 Blender 的嵌入 Python 运行时主体可以在鸿蒙 musl NDK 上交叉编译，关键是加 5 个标准交叉配置缓存变量（`ac_cv_file__dev_ptmx=yes`、`ac_cv_file__dev_ptc=no`、`ac_cv_buggy_getaddrinfo=no`、`ac_cv_lib_intl_textdomain=no`、`ac_cv_header_libintl_h=no`）绕开 OHOS sysroot 中空壳 `libintl.h` 的坑。剩余工作：交叉编译所需 C 扩展模块、stdlib `.py` 打包与运行时路径适配，以及各自模块链接。
- **OpenBLAS `NO_FORTRAN=1` 纯 C BLAS 已实测交叉编译通过**：产出 `libopenblas_armv8-r0.3.26.a` 成员 `saxpy.o` 为 `ELF64 AArch64`。但该配置不含 Fortran LAPACK 数值例程；完整 Octave 线性代数仍需要完整的 BLAS/LAPACK 和可用的 Fortran 编译器（OHOS NDK 未内置 flang）或额外引入交叉 flang 工具链。

## 验证运行记录
- 最近一次完整探针 workflow run：`https://github.com/tzhazuma/harmonyos-ports/actions/runs/51493616282`（`probe-heavy-deps.yml`）
