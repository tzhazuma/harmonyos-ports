# 重型 C/Fortran 依赖在 OpenHarmony 5.0 NDK 上的交叉编译实测报告

（由 GitHub Actions workflow `probe-heavy-deps.yml` 实际交叉编译生成；SDK 为 OpenHarmony 5.0.0 API 12 NDK Clang 15。）

## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测

- Host build python: /home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/host-build/python
- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): `/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/bin/ohos-cc`
- 交叉编译缓存变量：`ac_cv_file__dev_ptmx=yes ac_cv_file__dev_ptc=no ac_cv_buggy_getaddrinfo=no`（Autoconf 无法在宿主机执行目标程序所需）
- cross configure exit code: `0`
- cross make exit code: `2`
- **CPython 3.11.9 交叉编译未通过**，首条编译/链接错误与日志尾部：
```
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:643:35: error: call to undeclared function 'gettext'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:643:35: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const char *' [-Wint-conversion]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:662:35: error: call to undeclared function 'dgettext'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:662:35: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const char *' [-Wint-conversion]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:681:35: error: call to undeclared function 'dcgettext'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:681:35: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const char *' [-Wint-conversion]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:697:14: error: call to undeclared function 'textdomain'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:697:12: error: incompatible integer to pointer conversion assigning to 'const char *' from 'int' [-Wint-conversion]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:736:23: error: call to undeclared function 'bindtextdomain'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:736:21: error: incompatible integer to pointer conversion assigning to 'const char *' from 'int' [-Wint-conversion]
make: *** [Makefile:2772: Modules/_localemodule.o] Error 1
--- tail ---
                ^
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:681:35: error: call to undeclared function 'dcgettext'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
    return PyUnicode_DecodeLocale(dcgettext(domain,msgid,category), NULL);
                                  ^
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:681:35: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const char *' [-Wint-conversion]
    return PyUnicode_DecodeLocale(dcgettext(domain,msgid,category), NULL);
                                  ^~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Include/unicodeobject.h:745:17: note: passing argument to parameter 'str' here
    const char *str,
                ^
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:697:14: error: call to undeclared function 'textdomain'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
    domain = textdomain(domain);
             ^
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:697:12: error: incompatible integer to pointer conversion assigning to 'const char *' from 'int' [-Wint-conversion]
    domain = textdomain(domain);
           ^ ~~~~~~~~~~~~~~~~~~
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:736:23: error: call to undeclared function 'bindtextdomain'; ISO C99 and later do not support implicit function declarations [-Werror,-Wimplicit-function-declaration]
    current_dirname = bindtextdomain(domain, dirname);
                      ^
/home/runner/work/harmonyos-ports/harmonyos-ports/probe-cpython-work/src/Python-3.11.9/Modules/_localemodule.c:736:21: error: incompatible integer to pointer conversion assigning to 'const char *' from 'int' [-Wint-conversion]
    current_dirname = bindtextdomain(domain, dirname);
                    ^ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
10 errors generated.
make: *** [Makefile:2772: Modules/_localemodule.o] Error 1
make: *** Waiting for unfinished jobs....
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
