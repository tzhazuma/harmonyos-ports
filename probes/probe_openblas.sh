#!/usr/bin/env bash
# Cross-build OpenBLAS C-only / NO_FORTRAN BLAS to OpenHarmony musl NDK as a feasibility probe.
set -uo pipefail
TC_ROOT="$1"
OUT_MD="$2"
N="$TC_ROOT/ohos-sdk/12/native"
LLVM="$N/llvm/bin"
WORK="$(pwd)/probe-openblas-work"
rm -rf "$WORK"; mkdir -p "$WORK"
cd "$WORK"

{
  echo "## OpenBLAS (NO_FORTRAN=1, BLAS) 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测"
  echo ""
} > "$OUT_MD"

curl -sSfL -L --retry 3 --connect-timeout 15 --max-time 300 -o openblas.tar.gz \
  https://github.com/OpenMathLib/OpenBLAS/archive/refs/tags/v0.3.26.tar.gz
rc=$?
if [ $rc -ne 0 ]; then
  # fallback mirror archive URL on github.com
  curl -sSfL --retry 3 --connect-timeout 15 --max-time 300 -o openblas.tar.gz \
    https://codeload.github.com/OpenMathLib/OpenBLAS/tar.gz/refs/tags/v0.3.26
  rc=$?
fi
if [ $rc -ne 0 ]; then
  echo "OpenBLAS 源码下载失败 (curl rc=$rc)。" >> "$OUT_MD"
  exit 0
fi
tar -xzf openblas.tar.gz
cd OpenBLAS-0.3.26

export CC="$LLVM/aarch64-unknown-linux-ohos-clang"
export HOSTCC=gcc
export AR="$LLVM/llvm-ar"
export RANLIB="$LLVM/llvm-ranlib"
export STRIP="$LLVM/llvm-strip"
export CFLAGS="-O2 -fPIC"

make -j4 CROSS=1 TARGET=ARMV8 NO_FORTRAN=1 USE_THREAD=0 NO_SHARED=0 libs > make.log 2>&1
MRC=$?
echo "- make (\`CROSS=1 TARGET=ARMV8 NO_FORTRAN=1 USE_THREAD=0 libs\`) exit code: \`$MRC\`" >> "$OUT_MD"
if [ $MRC -eq 0 ]; then
  LIBS=$(find . -maxdepth 2 \( -name "libopenblas*.so*" -o -name "libopenblas*.a" \) -type f | head -8)
  echo "- **OpenBLAS 纯 C BLAS 交叉编译成功**，产物：" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
  echo "$LIBS" >> "$OUT_MD"
  for L in $LIBS; do
    if echo "$L" | grep -q "\.so"; then
      echo "readelf -h $L:" >> "$OUT_MD"
      readelf -h "$L" | grep -E "Class:|Machine:" >> "$OUT_MD" || true
      break
    fi
  done
  # verify archive member architecture if only .a produced
  A=$(find . -maxdepth 2 -name "libopenblas*.a" -type f | head -1)
  if [ -n "$A" ]; then
    mkdir -p arc-check && cd arc-check
    member=$(ar t "../$A" | head -1)
    ar x "../$A" "$member" 2>/dev/null || ar x "../$A"
    OBJ=$(ls *.o 2>/dev/null | head -1)
    if [ -n "$OBJ" ]; then
      echo "archive member $member ELF header:" >> "$OUT_MD"
      readelf -h "$OBJ" | grep -E "Class:|Machine:" >> "$OUT_MD" || true
    fi
    cd ..
  fi
  echo '```' >> "$OUT_MD"
else
  echo "- **OpenBLAS 交叉编译未通过**，错误与日志尾部：" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
  grep -m 15 -E "error:|Error [0-9]|ld.lld" make.log >> "$OUT_MD" || true
  echo "--- tail ---" >> "$OUT_MD"
  tail -25 make.log >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
fi
exit 0
