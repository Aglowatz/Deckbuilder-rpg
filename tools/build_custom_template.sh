#!/usr/bin/env bash
# Dec 6 (Part C): builds a smaller Windows release export template for The Wayward Path from the Godot 4.7.2 source, with the
# engine features the game never uses left out. The recipe and the reasons are in docs/build/custom_template.md.
#
#   bash tools/build_custom_template.sh            the shipping template (needs the D3D12 / ANGLE / AccessKit libraries in BUILD_ROOT/deps, see the doc)
#   bash tools/build_custom_template.sh proof      the same without D3D12, ANGLE and the screen reader: checks the toolchain and
#                                                  shows the size; NOT for shipping (the game's default driver is D3D12)
#   JOBS=2 bash tools/build_custom_template.sh     fewer compile jobs (default 4; the PC stays usable at 2)
#
# Needs, all outside the repo (BUILD_ROOT, default C:/Tools/godot-build):
#   godot-4.7.2-stable/            the source (godot-4.7.2-stable.tar.xz from the Godot release page; sha256 checked)
#   llvm-mingw-*-ucrt-x86_64/      the compiler (a zip from github.com/mstorsjo/llvm-mingw, unpacked; no installer)
#   python -m pip install scons
# Output: BUILD_ROOT/out/wayward_windows_release_x86_64.exe (+ a console wrapper is not built: the game ships one .exe).
set -u
BUILD_ROOT="${BUILD_ROOT:-/c/Tools/godot-build}"
SRC="$BUILD_ROOT/godot-4.7.2-stable"
MINGW="$(ls -d "$BUILD_ROOT"/llvm-mingw-*-ucrt-x86_64 2>/dev/null | head -1)"
JOBS="${JOBS:-4}"
kind="${1:-ship}"
[ -d "$SRC" ] || { echo "no Godot source at $SRC (see docs/build/custom_template.md)"; exit 2; }
[ -n "$MINGW" ] || { echo "no llvm-mingw under $BUILD_ROOT (see docs/build/custom_template.md)"; exit 2; }
export PATH="$MINGW/bin:$PATH"

# What is left out, and why it is safe: docs/build/custom_template.md, "What is left out".
MODULES_OFF="openxr mobile_vr webxr webrtc websocket upnp enet multiplayer jsonrpc mbedtls camera csg gridmap navigation_2d navigation_3d \
jolt_physics lightmapper_rd xatlas_unwrap raycast vhacd fbx gltf theora mp3 interactive_music \
visual_shader text_server_fb basis_universal betsy cvtt etcpak ktx dds tga bmp hdr tinyexr objectdb_profiler mono"
# OPTIMIZE=speed builds the same trimmed template with the stock speed optimisation (bigger; a fallback, suffix wayward_speed)
OPTIMIZE="${OPTIMIZE:-size}"
flags="platform=windows target=template_release arch=x86_64 use_llvm=yes production=yes lto=thin optimize=$OPTIMIZE debug_symbols=no \
winrt=no disable_xr=yes disable_navigation_2d=yes disable_navigation_3d=yes brotli=no graphite=no"
for module in $MODULES_OFF; do flags="$flags module_${module}_enabled=no"; done
suffix="wayward"
[ "$OPTIMIZE" = "size" ] || suffix="wayward_$OPTIMIZE"
if [ "$kind" = "proof" ]; then
	flags="$flags d3d12=no angle=no accesskit=no"
	suffix="wayward_proof"
else
	# the three prebuilt static libraries the engine needs for these drivers (official Godot builds of Mesa NIR, ANGLE and
	# AccessKit; the doc lists the files), unpacked under BUILD_ROOT/deps
	deps="$(cygpath -m "$BUILD_ROOT")/deps"
	[ -d "$deps/mesa-x86_64-llvm" ] || { echo "the D3D12 (Mesa NIR) libraries are missing: $deps/mesa-x86_64-llvm (see docs/build/custom_template.md)"; exit 2; }
	[ -d "$deps/angle-x86_64-llvm" ] || { echo "the ANGLE libraries are missing: $deps/angle-x86_64-llvm (see the doc)"; exit 2; }
	[ -d "$deps/accesskit" ] || { echo "the AccessKit libraries are missing: $deps/accesskit (see the doc)"; exit 2; }
	flags="$flags d3d12=yes angle=yes accesskit=yes mesa_libs=$deps/mesa angle_libs=$deps/angle accesskit_sdk_path=$deps/accesskit agility_sdk_path= pix_path="
fi
cd "$SRC" || exit 2
mkdir -p "$BUILD_ROOT/out"
echo "build_custom_template: $kind, $JOBS jobs, $(date +%H:%M)"
# low priority: the owner may be playing on this PC
nice -n 15 python -m SCons -j"$JOBS" $flags extra_suffix="$suffix" progress=no 2>&1 | tail -40
code=${PIPESTATUS[0]}
built="$(ls -t bin/godot.windows.template_release.x86_64.llvm.${suffix}.exe 2>/dev/null | head -1)"
if [ "$code" -ne 0 ] || [ -z "$built" ]; then echo "build_custom_template: FAILED (exit $code)"; exit 1; fi
out="$BUILD_ROOT/out/${suffix}_windows_release_x86_64.exe"
cp "$built" "$out"
"$MINGW/bin/llvm-strip" "$out" 2>/dev/null
echo "build_custom_template: OK $out $(stat -c %s "$out") bytes, $(date +%H:%M)"
