#!/usr/bin/env bash
# Cross-build CPython 3.11.9 to OpenHarmony musl NDK as a dependency feasibility probe.
set -uo pipefail
TC_ROOT="$1"
OUT_MD="$2"
N="$TC_ROOT/ohos-sdk/12/native"
LLVM="$N/llvm/bin"
WORK="$(pwd)/probe-cpython-work"
rm -rf "$WORK"; mkdir -p "$WORK/dl" "$WORK/src" "$WORK/host-build" "$WORK/cross-build"
cd "$WORK/dl"

{
  echo "## CPython 3.11.9 交叉编译到 OpenHarmony 5.0 NDK (aarch64-linux-ohos) 实测"
  echo ""
} > "$OUT_MD"

curl -sSfL --retry 3 --connect-timeout 15 --max-time 300 -o Python-3.11.9.tgz https://www.python.org/ftp/python/3.11.9/Python-3.11.9.tgz
rc=$?
if [ $rc -ne 0 ]; then
  echo "源码下载失败 (curl rc=$rc)。" >> "$OUT_MD"
  exit 0
fi
tar -xzf Python-3.11.9.tgz -C "$WORK/src"
SRC="$WORK/src/Python-3.11.9"

# 1. Host build python binary (minimal)
cd "$WORK/host-build"
../src/dummy 2>/dev/null || true
"$SRC/configure" --without-ensurepip --disable-test-modules > host-conf.log 2>&1
make -j4 python > host-make.log 2>&1
HOSTPY="$WORK/host-build/python"
if [ ! -x "$HOSTPY" ]; then
  HOSTPY=$(command -v python3.11 || true)
fi
echo "- Host build python: $HOSTPY" >> "$OUT_MD"
if [ -z "$HOSTPY" ] || [ ! -x "$HOSTPY" ]; then
  echo "- 宿主机 Python 3.11 构建失败（见下方 host make 尾部），交叉配置无法执行。" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"; tail -30 host-make.log >> "$OUT_MD"; echo '```' >> "$OUT_MD"
  exit 0
fi

# 2. Cross configure using NDK wrapper clang with config.sub-friendly host triple linux-musl
cd "$WORK/cross-build"
mkdir -p "$WORK/bin"
cat > "$WORK/bin/ohos-cc" <<EOF
#!/usr/bin/env bash
if [ "\$#" -eq 1 ] && [ "\$1" = "--print-multiarch" ]; then
  echo "aarch64-linux-gnu"
  exit 0
fi
exec "$LLVM/aarch64-unknown-linux-ohos-clang" "\$@"
EOF
chmod +x "$WORK/bin/ohos-cc"
echo "- CC wrapper (normalizes --print-multiarch label only; invokes OHOS NDK clang for all compile/link): \`$WORK/bin/ohos-cc\`" >> "$OUT_MD"
export CC="$WORK/bin/ohos-cc"
export CXX="$LLVM/aarch64-unknown-linux-ohos-clang++"
export AR="$LLVM/llvm-ar"
export RANLIB="$LLVM/llvm-ranlib"
export STRIP="$LLVM/llvm-strip"
export READELF="$LLVM/llvm-readelf"
export NM="$LLVM/llvm-nm"
export OBJDUMP="$LLVM/llvm-objdump"
# Standard cross-compile autoconf cache answers for musl /dev/ptmx presence (cannot run target conftest)
export ac_cv_file__dev_ptmx=yes ac_cv_file__dev_ptc=no ac_cv_buggy_getaddrinfo=no ac_cv_lib_intl_textdomain=no
export ac_cv_header_libintl_h=no
echo "Cross cache overrides: dev_ptmx=yes, dev_ptc=no, buggy_getaddrinfo=no, lib_intl_textdomain=no, header_libintl_h=no (OHOS sysroot has stub libintl.h with no prototypes)" >> "$OUT_MD"
export CFLAGS="-O2 -fPIC"
export LDFLAGS="-Wl,-z,max-page-size=16384"

"$SRC/configure" \
  --host=aarch64-unknown-linux-musl --build=x86_64-pc-linux-gnu \
  --prefix="$WORK/install" \
  --with-build-python="$HOSTPY" \
  --enable-shared --without-ensurepip --disable-test-modules \
  --disable-ipv6 > cross-conf.log 2>&1
CRC=$?
echo "- cross configure exit code: \`$CRC\`" >> "$OUT_MD"
if [ $CRC -ne 0 ]; then
  echo "configure 失败尾部日志：" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"; tail -35 cross-conf.log >> "$OUT_MD"; echo '```' >> "$OUT_MD"
  exit 0
fi

make -j4 > cross-make.log 2>&1
MRC=$?
echo "- cross make exit code: \`$MRC\`" >> "$OUT_MD"
if [ $MRC -eq 0 ]; then
  LIB=$(find . -maxdepth 1 -name "libpython3.11.so*" | head -1)
  echo "- **CPython 3.11.9 交叉编译成功**：产物 \`$LIB\`" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"; file "$LIB" 2>/dev/null || readelf -h "$LIB" | head -8 >> "$OUT_MD"; echo '```' >> "$OUT_MD"
else
  echo "- **CPython 3.11.9 交叉编译未通过**，首条编译/链接错误与日志尾部：" >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
  grep -m 15 -E "error:|Error [0-9]|ld.lld" cross-make.log >> "$OUT_MD" || true
  echo "--- tail ---" >> "$OUT_MD"
  tail -25 cross-make.log >> "$OUT_MD"
  echo '```' >> "$OUT_MD"
fi
exit 0
