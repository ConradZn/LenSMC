#!/bin/bash
set -euo pipefail

KEXT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$KEXT_DIR/.." && pwd)"
SDK_DIR="$KEXT_DIR/.sdk"
BUILD_DIR="$ROOT_DIR/build"
OBJ_DIR="$BUILD_DIR/kext_obj"
KEXT_BUNDLE="$BUILD_DIR/LenSMC.kext"
MODULE_VERSION="1.1.0"

# 1. Bootstrap locked MacKernelSDK, Lilu & VirtualSMC headers into Kext/.sdk (gitignored)
mkdir -p "$SDK_DIR"
MKSDK_REV="3f750085caa17ec3a7880f11c11bf4f48cd6a164"
if [[ ! -d "$SDK_DIR/MacKernelSDK/Headers" ]]; then
    echo "==> Fetching MacKernelSDK ($MKSDK_REV)..."
    rm -rf "$SDK_DIR/MacKernelSDK"
    git clone --no-checkout https://github.com/acidanthera/MacKernelSDK.git "$SDK_DIR/MacKernelSDK"
    git -C "$SDK_DIR/MacKernelSDK" checkout --detach "$MKSDK_REV"
fi

if [[ ! -d "$SDK_DIR/Lilu.kext/Contents/Resources/Headers" ]]; then
    echo "==> Fetching Lilu 1.7.2 SDK headers..."
    TMP_LILU="$(mktemp -d)"
    curl -fsSL "https://github.com/acidanthera/Lilu/releases/download/1.7.2/Lilu-1.7.2-DEBUG.zip" -o "$TMP_LILU/Lilu.zip"
    unzip -q "$TMP_LILU/Lilu.zip" -d "$TMP_LILU/out"
    rm -rf "$SDK_DIR/Lilu.kext"
    cp -R "$TMP_LILU/out/Lilu.kext" "$SDK_DIR/"
    rm -rf "$TMP_LILU"
fi

if [[ ! -d "$SDK_DIR/VirtualSMC.kext/Contents/Resources/Headers" ]]; then
    echo "==> Fetching VirtualSMC 1.3.8 SDK headers..."
    TMP_VSMC="$(mktemp -d)"
    curl -fsSL "https://github.com/acidanthera/VirtualSMC/releases/download/1.3.8/VirtualSMC-1.3.8-DEBUG.zip" -o "$TMP_VSMC/VSMC.zip"
    unzip -q "$TMP_VSMC/VSMC.zip" -d "$TMP_VSMC/out"
    rm -rf "$SDK_DIR/VirtualSMC.kext"
    cp -R "$TMP_VSMC/out/Kexts/VirtualSMC.kext" "$SDK_DIR/"
    rm -rf "$TMP_VSMC"
fi

# 2. Pick macOS SDK with libkmod.a / libkmodc++.a
SYSROOT="$(xcrun --show-sdk-path)"
if [[ ! -f "$SYSROOT/usr/lib/libkmodc++.a" ]]; then
    echo "Error: libkmodc++.a not found in $SYSROOT" >&2
    exit 1
fi

echo "==> Compiling LenSMC.kext ($MODULE_VERSION) using $SYSROOT..."
rm -rf "$OBJ_DIR" "$KEXT_BUNDLE"
mkdir -p "$OBJ_DIR" "$KEXT_BUNDLE/Contents/MacOS"

COMMON_FLAGS=(
    -arch x86_64
    -mmacosx-version-min=11.0
    -isysroot "$SYSROOT"
    -mkernel
    -fno-builtin
    -fno-common
    -Os
    -Wall
    -Wno-unused-parameter
    -Wno-sign-compare
    -DKERNEL
    -DKERNEL_PRIVATE
    -DDRIVER_PRIVATE
    -DAPPLE
    -DNeXT
    -DPRODUCT_NAME=LenSMC
    -DMODULE_VERSION="$MODULE_VERSION"
    -DAPPLE_KEXT_OVERRIDE=override
    -I"$SDK_DIR/MacKernelSDK/Headers"
    -I"$SDK_DIR/Lilu.kext/Contents/Resources"
    -I"$SDK_DIR/Lilu.kext/Contents/Resources/Headers"
    -I"$SDK_DIR/VirtualSMC.kext/Contents/Resources"
    -I"$SDK_DIR/VirtualSMC.kext/Contents/Resources/Headers"
    -I"$KEXT_DIR/Sources"
    -I"$KEXT_DIR/Sources/SMC"
    -I"$KEXT_DIR/Sources/Platform"
    -I"$KEXT_DIR/Sources/WMI"
)

CXX_FLAGS=(
    "${COMMON_FLAGS[@]}"
    -std=gnu++14
    -fapple-kext
    -fno-exceptions
    -fno-rtti
    -fcheck-new
    -fno-threadsafe-statics
)

OBJS=()

# Compile kmod_info.c
clang "${COMMON_FLAGS[@]}" -c "$KEXT_DIR/kmod_info.c" -o "$OBJ_DIR/kmod_info.o"
OBJS+=("$OBJ_DIR/kmod_info.o")

# Compile all .c sources
while IFS= read -r -d '' cfile; do
    rel="${cfile#$KEXT_DIR/Sources/}"
    out="$OBJ_DIR/${rel//\//_}.o"
    clang "${COMMON_FLAGS[@]}" -c "$cfile" -o "$out"
    OBJS+=("$out")
done < <(find "$KEXT_DIR/Sources" -type f -name "*.c" -print0 | sort -z)

# Compile all .cpp sources
while IFS= read -r -d '' cppfile; do
    rel="${cppfile#$KEXT_DIR/Sources/}"
    out="$OBJ_DIR/${rel//\//_}.o"
    clang++ "${CXX_FLAGS[@]}" -c "$cppfile" -o "$out"
    OBJS+=("$out")
done < <(find "$KEXT_DIR/Sources" -type f -name "*.cpp" -print0 | sort -z)

echo "==> Linking ${#OBJS[@]} object files into $KEXT_BUNDLE/Contents/MacOS/LenSMC..."
clang++ \
    -arch x86_64 \
    -mmacosx-version-min=11.0 \
    -isysroot "$SYSROOT" \
    -Xlinker -kext \
    -nostdlib \
    -lkmodc++ \
    -lkmod \
    -lcc_kext \
    "${OBJS[@]}" \
    -o "$KEXT_BUNDLE/Contents/MacOS/LenSMC"

cp "$KEXT_DIR/Info.plist" "$KEXT_BUNDLE/Contents/Info.plist"
chmod +x "$KEXT_BUNDLE/Contents/MacOS/LenSMC"

echo "==> Verifying Mach-O KEXT binary..."
file "$KEXT_BUNDLE/Contents/MacOS/LenSMC"
otool -hv "$KEXT_BUNDLE/Contents/MacOS/LenSMC" | head -n 6
echo "==> Built successfully: $KEXT_BUNDLE"
