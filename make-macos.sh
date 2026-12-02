# Official Mac release: zig cross-compile -> zip in release/dist
# NOTE: Cross-compiling to macOS from Linux requires the macOS SDK.
# If you're on a Mac, just run this natively (zig + clang from Xcode CLT).
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
VER="$(cat VERSION)"
ZIGVER="0.15.1"
ZIG="release/toolchain/zig-x86_64-linux-$ZIGVER/zig"

if [ ! -x "$ZIG" ]; then
  echo "Downloading zig $ZIGVER ..."
  mkdir -p release/toolchain /tmp/opencode
  curl -L -o /tmp/opencode/zig.tar.xz "https://ziglang.org/download/$ZIGVER/zig-x86_64-linux-$ZIGVER.tar.xz"
  tar -xJf /tmp/opencode/zig.tar.xz -C release/toolchain
fi

echo "== DynaDuck $VER macOS-x86_64 =="

"$ZIG" c++ -target x86_64-macos -OReleaseFast \
  main.cpp third_party/glad/src/gl.c pybridge.o \
  -Ithird_party -Ithird_party/glad/include -Irelease/toolchain/luau/VM/include -Irelease/toolchain/luau/Compiler/include \
  -framework OpenGL -framework Cocoa -framework IOKit \
  release/toolchain/luau-libs/libLuau.VM.a release/toolchain/luau-libs/libLuau.Compiler.a \
  release/toolchain/luau-libs/libLuau.Ast.a release/toolchain/luau-libs/libLuau.Bytecode.a \
  release/toolchain/luau-libs/libLuau.Common.a \
  -o "release/dist/DynaDuck-macos" 2>/dev/null || {
  echo "NOTE: Cross-compiling to macOS from Linux requires the macOS SDK."
  echo "If you're on a Mac, install zig and run:"
  echo "  zig c++ -target x86_64-macos -OReleaseFast main.cpp third_party/glad/src/gl.c pybridge.o \\"
  echo "    -Ithird_party -Ithird_party/glad/include -Irelease/toolchain/luau/VM/include -Irelease/toolchain/luau/Compiler/include \\"
  echo "    -framework OpenGL -framework Cocoa -framework IOKit \\"
  echo "    release/toolchain/luau-libs/libLuau.VM.a release/toolchain/luau-libs/libLuau.Compiler.a \\"
  echo "    release/toolchain/luau-libs/libLuau.Ast.a release/toolchain/luau-libs/libLuau.Bytecode.a \\"
  echo "    release/toolchain/luau-libs/libLuau.Common.a -o DynaDuck"
  exit 1
}

"$ZIG" c++ -target x86_64-macos -OReleaseFast -DDYNA_NO_PYTHON \
  engine.cpp third_party/glad/src/gl.c pybridge.o \
  -Ithird_party -Ithird_party/glad/include -Irelease/toolchain/luau/VM/include -Irelease/toolchain/luau/Compiler/include \
  -framework OpenGL -framework Cocoa -framework IOKit \
  release/toolchain/luau-libs/libLuau.VM.a release/toolchain/luau-libs/libLuau.Compiler.a \
  release/toolchain/luau-libs/libLuau.Ast.a release/toolchain/luau-libs/libLuau.Bytecode.a \
  release/toolchain/luau-libs/libLuau.Common.a \
  -o "release/dist/DynaEngine-macos" 2>/dev/null || {
  echo "NOTE: DynaEngine (studio) build failed - you may need the macOS SDK."
}

STAGE="release/dist/DynaDuck-${VER}-macos-x86_64"
rm -rf "$STAGE"; mkdir -p "$STAGE"
cp "release/dist/DynaDuck-macos" "$STAGE/DynaDuck"
cp "release/dist/DynaEngine-macos" "$STAGE/DynaEngine"
cp VERSION head.glb face.png logo.png "$STAGE/"
cp -r sky texture "$STAGE/"
cp third_party/font_atlas.png third_party/arial.ttf "$STAGE/third_party/"
mkdir -p "$STAGE/third_party/icons"
cp third_party/icons/*.png "$STAGE/third_party/icons/"
mkdir -p "$STAGE/material"
for d in material/*/; do
  n=$(basename "$d")
  mkdir -p "$STAGE/material/$n"
  cp "$d/color.png" "$STAGE/material/$n/" 2>/dev/null || true
done

cd release/dist
zip -r "DynaDuck-${VER}-macos-x86_64.zip" "DynaDuck-${VER}-macos-x86_64"
cd ..

echo "OK: release/dist/DynaDuck-${VER}-macos-x86_64.zip"
