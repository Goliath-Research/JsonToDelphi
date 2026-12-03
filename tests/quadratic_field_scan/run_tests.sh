#!/usr/bin/env bash
# Compile and run the quadratic field-scan tests against this checkout.
# The program exits non-zero while the vulnerability is present.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="${BUILD_DIR:-/tmp/jsontodelphi-field-scan-tests}"
FPC_ROOT="${FPC_ROOT:-/tmp/fpcroot}"
PPC="${FPC_PPC:-$FPC_ROOT/lib/fpc/3.3.1/ppcx64}"

if [[ ! -x "$PPC" ]]; then
  echo "Free Pascal 3.3.1 compiler not found at $PPC" >&2
  echo "Download https://downloads.freepascal.org/fpc/snapshot/trunk/x86_64-linux/fpc-3.3.1.x86_64-linux.tar.gz" >&2
  echo "and extract it so lib/fpc/3.3.1/ppcx64 is under FPC_ROOT." >&2
  exit 2
fi

RTL="$FPC_ROOT/lib/fpc/3.3.1/units/x86_64-linux"
rm -rf "$BUILD"
mkdir -p "$BUILD"
python3 "$HERE/prepare_sources.py" "$BUILD"

cd "$BUILD"
"$PPC" -n -Mdelphi -Un \
  -Fu"$RTL/rtl" \
  -Fu"$RTL/rtl-objpas" \
  -Fu"$RTL/rtl-generics" \
  -Fu"$RTL/vcl-compat" \
  -Fu"$RTL/fcl-base" \
  -Fu"$RTL/fcl-json" \
  -Fu"$HERE/shims" \
  -Fu"$BUILD" \
  -Fi"$BUILD" \
  -FE"$BUILD" \
  -o"$BUILD/TestQuadraticFieldScan" \
  "$HERE/TestQuadraticFieldScan.pas"

exec "$BUILD/TestQuadraticFieldScan" "$@"
