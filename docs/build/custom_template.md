# The smaller game executable: a custom Windows release template (Dec 6)

The game's `TheWaywardPath.exe` is Godot's export template with the game's icon and version stamped in. The stock 4.7.2
template is 109 MB because it carries every engine feature. This template is built from the same Godot 4.7.2 source with the
features the game never uses left out and size-optimised compiler settings: **62.9 MB instead of 109.3 MB on disk (60.0 against 104.2 MiB), and 19 MB instead of 36 MB inside the zip**.

The checks it went through, the frame-time comparison with the stock template and what differs are in `docs/perf/dec06.md`.
**As of Dec 6 it is built and checked but not approved for use** (no `tools/custom_template.sha256`): the owner decides.

## What you need (all outside the repo, nothing is installed)

Everything lives in one folder, `C:\Tools\godot-build` (`BUILD_ROOT`). No installer, no change to PATH or the system.

| What | File | SHA-256 |
|---|---|---|
| Godot 4.7.2 source | `godot-4.7.2-stable.tar.xz` from `github.com/godotengine/godot/releases/tag/4.7.2-stable` (checked against the release's own `.sha256`) | `a18ce0ccec3ecc40b0dd6c4f5132ca934e9fb7c2979717940ff32aee1eb35481` |
| The compiler (LLVM/Clang for Windows, a zip) | `llvm-mingw-20261202-ucrt-x86_64.zip` from `github.com/mstorsjo/llvm-mingw/releases/tag/20261202` | `89853ceeae5863c9e69b13576d0da910b586aff5b250a3a4c2951cd71b497158` |
| Direct3D 12 shader library (Mesa NIR 25.3.1-3) | `godot-nir-static-x86_64-llvm-release.zip` from `github.com/godotengine/godot-nir-static` | `2029b6a5f21572473f9e545e089d8949bedc6c806a41f9e4a38f34496ddab110` |
| ANGLE (OpenGL on Direct3D 11, chromium/7219) | `godot-angle-static-x86_64-llvm-release.zip` from `github.com/godotengine/godot-angle-static` | `786233bccfcde4a0167dac19d883613451ed1e8d9473fd857999d2f7e24d3e6d` |
| AccessKit 0.22.3 (screen reader support) | `accesskit-c-0.22.3.zip` from `github.com/godotengine/godot-accesskit-c-static` | `41b30b1382d03b225b6f7e8721269a32557a68065804f3797bdffc34a3273498` |
| SCons (the build tool) | `python -m pip install scons` (4.11.1 used) | |

The three libraries are the same prebuilt ones Godot's own install scripts fetch (`misc/scripts/install_d3d12_sdk_windows.py`,
`install_angle.py`, `install_accesskit.py`; the versions are the ones those scripts name for 4.7.2). They are unpacked to:

```
C:\Tools\godot-build\
  godot-4.7.2-stable\                 the source
  llvm-mingw-20261202-ucrt-x86_64\    the compiler
  deps\mesa-x86_64-llvm\              the NIR zip's contents (bin\, godot-mesa\)
  deps\angle-x86_64-llvm\             the ANGLE zip's contents (three .a files)
  deps\accesskit\                     the AccessKit zip's folder, renamed from accesskit-c-0.22.3
  out\                                what the build script writes
```

The DirectX Agility SDK and PIX (optional parts of Godot's D3D12 script) are not used: the stock template ships without them too
(there is no `D3D12Core.dll` beside the stock game).

## Building it

```
bash tools/build_custom_template.sh            # the shipping template, about 20 minutes the first time on this laptop
bash tools/build_custom_template.sh proof      # the same without D3D12, ANGLE and the screen reader: only checks the toolchain
JOBS=2 bash tools/build_custom_template.sh     # fewer compile jobs (the default is 4); it runs at low priority either way
```

It writes `C:\Tools\godot-build\out\wayward_windows_release_x86_64.exe` (stripped). A second run only rebuilds what changed.

The command the script runs, in full:

```
scons platform=windows target=template_release arch=x86_64 use_llvm=yes production=yes lto=thin optimize=size
      debug_symbols=no winrt=no disable_xr=yes disable_navigation_2d=yes disable_navigation_3d=yes brotli=no graphite=no
      d3d12=yes angle=yes accesskit=yes mesa_libs=<deps>/mesa angle_libs=<deps>/angle accesskit_sdk_path=<deps>/accesskit
      module_<name>_enabled=no  (for every module in the table below)
      extra_suffix=wayward
```

## What is left out, and how each was checked

"Checked" means a search of every script, scene, resource and shader of the game (not the tests or tools) and of the import
settings. Nothing was left out on a guess.

| Left out | What it is | Why the game does not need it |
|---|---|---|
| `openxr`, `mobile_vr`, `webxr`, `disable_xr=yes` | VR / AR | no XR class is used anywhere |
| `webrtc`, `websocket`, `upnp`, `enet`, `multiplayer`, `jsonrpc`, `mbedtls` | networking and TLS | the game makes no network call (a test already enforces it for the bug report); no `HTTPRequest`, socket, `Crypto` or multiplayer class is used. Hashing (MD5 / SHA-256) is in the engine core and stays |
| `navigation_2d`, `navigation_3d` (and the two flags) | path-finding servers | no `Navigation*` class is used: the game walks on its own walkability maps |
| `jolt_physics` | the Jolt 3D physics engine | no physics body, area, ray or shape is used anywhere (0 hits). The project names Jolt as its 3D physics engine; without it the engine falls back, silently, to its built-in physics server, which then idles as Jolt did |
| `csg`, `gridmap` | CSG shapes, grid maps | not used |
| `camera` | webcam feeds | not used |
| `lightmapper_rd`, `xatlas_unwrap`, `raycast`, `vhacd` | light baking, occlusion baking, collision-shape generation | editor-time tools; no `LightmapGI` or `OccluderInstance3D` in the game |
| `gltf`, `fbx` | loading 3D model files at run time | the game's models are imported by the editor into the pack; nothing loads a `.glb` at run time |
| `theora`, `mp3`, `interactive_music` | video, MP3, the interactive music stream types | no video; all music and sound is Ogg Vorbis or WAV; the game's own `MusicDirector` does the transitions |
| `visual_shader` | node-graph shaders | every shader is written as text |
| `text_server_fb` | the fallback text engine | the full one (`text_server_adv`) is kept |
| `basis_universal`, `betsy`, `cvtt`, `etcpak` | texture compressors | used by the editor when importing; the pack holds finished textures (lossless, lossy WebP, BC1 / BC7; none is Basis) |
| `ktx`, `dds`, `tga`, `bmp`, `hdr`, `tinyexr` | loaders for image files of those kinds | the game reads PNG, JPEG and WebP only (the save-slot thumbnail; the art importers run in the editor) |
| `objectdb_profiler`, `mono` | a debugging aid, C# | not used |
| `winrt=no` | Windows text-to-speech | no TTS call |
| `brotli=no`, `graphite=no` | WOFF2 fonts, Graphite font shaping | the game's fonts are TrueType files with ordinary OpenType shaping |

**Kept on purpose:** all three graphics drivers (Direct3D 12, the default; Vulkan, the fall-back the game switches to by itself
and `Start (Vulkan).bat`; OpenGL with ANGLE for `Start (Compatibility).bat`), the screen-reader driver, the built-in 2D and 3D
physics (small; leaving them out made the engine print two warnings at start), `astcenc` (ANGLE needs it), `bcdec` (the game
decompresses BC textures in a few UI places), `noise`, `regex`, `zip` (the bug report), `svg`, `jpg`, `webp`, `ogg` / `vorbis`,
`msdfgen`, `meshoptimizer`, `glslang`, `freetype`, `text_server_adv`, `gdscript`, and every 3D, 2D and GUI node (no class-level
build profile was used: only whole modules).

## How the export uses it

`tools/export_windows.sh` exports with the custom template when **both** hold:

1. the file `builds/templates/wayward_windows_release_x86_64.exe` exists (copy it there from `out\`; `builds/` is not in git);
2. its SHA-256 is the one in `tools/custom_template.sha256` (in git): the hash of the binary that passed the checks.

Otherwise it exports with the stock template, exactly as before. `STOCK_TEMPLATE=1 bash tools/export_windows.sh 1.0.0` forces
the stock one. The path is written into `export_presets.cfg` only while the export runs and the file is put back afterwards,
so the committed preset stays the same on every PC.

**To stop using it:** delete `tools/custom_template.sha256` (or the file in `builds/templates/`).

## Checking a template (do this again after any rebuild)

A release template refuses `--main-pack`, a scene path and `-s`, which is why the exported checks have always run on the stock
*editor* binary. `tools/run_on_template.sh` runs the test pack on a template itself, the way a player's game starts (the binary
finds the pack beside it; the tool scene is chosen with an `override.cfg`), so the stock and the custom template go through the
same runs:

```
T=C:/Tools/godot-build/out/wayward_windows_release_x86_64.exe
S="$APPDATA/Godot/export_templates/4.7.2.stable/windows_release_x86_64.exe"
# the measured flow (frame times and load times)
WAYWARD_AS_EXPORT=1 LOAD_TIMING=1 bash tools/run_on_template.sh "$T" custom_flow res://tools/perf_flow_launcher.tscn 700 -- \
    --no-save --script=C:/Dev/Deckbuilder-rpg/docs/perf/flows/dec05n_flow.txt --out=res://_screenshots/play/custom_flow --limit=700
# a play check
bash tools/run_on_template.sh "$T" custom_a res://tools/play_script_launcher.tscn 600 -- \
    --no-save --script=C:/Dev/Deckbuilder-rpg/docs/review/play_scripts/exported_rc1_a.txt --out=res://_screenshots/play/custom_a --limit=600
# the exported smoke
TEMPLATE_COPY="tools/template_smoke_launcher.gd tools/template_smoke_launcher.tscn" \
    bash tools/run_on_template.sh "$T" custom_smoke res://tools/template_smoke_launcher.tscn 240
# another driver: TEMPLATE_DRIVER=vulkan, or TEMPLATE_DRIVER=opengl3 TEMPLATE_ENGINE_ARGS="--rendering-method gl_compatibility"
```

Then run the same on `$S` and compare. After approving a build: `sha256sum` it, put the hash in `tools/custom_template.sha256`,
copy the file to `builds/templates/`.

## When Godot is updated

A template only works with the editor version it was built from. For a new Godot version: download that version's source, read
the three version numbers in its `misc/scripts/install_*.py`, fetch those library zips, build, run the checks above, and replace
the hash. Until then the export falls back to the stock template by itself (the hash will not match a missing file).

## Licences

Leaving modules out adds nothing to the game. Mesa, ANGLE and AccessKit are in the stock template as well, under the notices
Godot already carries (`docs/release/THIRD_PARTY_LICENSES.md`). Godot's own Windows builds are made with mingw-w64 too; the one
difference in what is linked in is the C++ runtime (LLVM's libc++ and compiler-rt, Apache 2.0 with the LLVM exception, which
asks for no notice in a compiled program, in place of GCC's). The build reports itself as `4.7.2.stable.custom_build` where the
stock one says `4.7.2.stable.official` (the first line of the log, and the engine version in a bug report's `system.txt`).
