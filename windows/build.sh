#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
toolchain=llvm-mingw-20261215-ucrt-ubuntu-22.04-x86_64
sha=7f4e94c4c3a22644d55d161c15c3c0cb4aae2373a83af87e460bb8c0af7058be
cache=${LLVM_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/irodori-cpu}
mkdir -p "$cache"
archive="$cache/$toolchain.tar.xz"
if [[ ! -f "$archive" ]]; then
    curl -fsSL --retry 3 "https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/$toolchain.tar.xz" -o "$archive.part"
    mv "$archive.part" "$archive"
fi
echo "$sha  $archive" | sha256sum --check
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
tar -xJf "$archive" -C "$work"
export PATH="$work/$toolchain/bin:$PATH"
cmake -G Ninja -B "$work/build" -DCMAKE_SYSTEM_NAME=Windows -DCMAKE_SYSTEM_PROCESSOR=x86_64 \
    -DCMAKE_CXX_COMPILER=x86_64-w64-mingw32-clang++ \
    -DCMAKE_RC_COMPILER=x86_64-w64-mingw32-windres -DCMAKE_BUILD_TYPE=Release
cmake --build "$work/build" -j "${JOBS:-4}" --target irodori-cpu gguf-check
mkdir -p build/windows
for name in irodori-cpu gguf-check; do
    llvm-strip -o "build/windows/$name.exe" "$work/build/$name.exe"
done
cp LICENSE windows/NOTICE.txt build/windows/
cd build/windows
python3 - <<'PY'
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from pathlib import Path
with ZipFile("irodori-cpu-windows-x64.zip", "w") as archive:
    for name in ["irodori-cpu.exe", "LICENSE", "NOTICE.txt"]:
        archive.writestr(ZipInfo(name), Path(name).read_bytes(), compress_type=ZIP_DEFLATED)
PY
sha256sum irodori-cpu-windows-x64.zip > SHA256SUMS
sha256sum irodori-cpu.exe
