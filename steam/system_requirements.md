# System requirements: what was measured

The text to paste is in `store_text.md`, section 6. This file says where each number comes from.

## The one PC everything was measured on

AMD Ryzen 5 4500U (6 cores, 6 threads, 2.3 GHz base, a 2020 laptop chip), its built-in Radeon Graphics, 7.4 GB of usable memory (8 GB fitted, shared with the graphics), Windows 11, a 1920x1080 screen. Driver 31.0.21925.1001.

That PC is the **minimum** line, because it is the weakest PC the game is known to run on. No weaker and no stronger PC was measured.

## Numbers

| What | Number | When and how |
|---|---|---|
| Size on disk (the Steam build) | **1.04 GB** (1,040 MB; Windows shows it as 992 MB): exe 109 MB, pack 931 MB, licences 20 KB | today, `builds/steam_content/` |
| Download (zipped, as on itch) | 836 MB normal, 818 MB slim | today's zips; Steam compresses by itself and will show its own number |
| User data after long play | saves 1.7 MB; shader cache about 200 MB; logs under 1 MB | the real folder on this PC, today |
| Storage line | **1.5 GB** | 1.04 GB + about 0.2 GB of shader cache, with room for updates |
| Memory, title screen | 685 MB (process) | today, the Steam build's first launch |
| Memory, heaviest places | **about 2.0 to 2.2 GB** (process): the Capital 2.1 GB, Crosspath after a full tour 2.16 GB | Dec 6 2026 performance pass, exported build, Medium preset, 1080p (`docs/perf/dec06.md`). **Not measured again today**; the game has gained art since, so allow a little more. |
| Graphics memory | up to about 1.1 GB | Dec 6, same run |
| Memory line | **8 GB** | the measured PC has 7.4 GB usable and shares it with graphics; 2.2 GB + 1.1 GB fits with Windows running |
| Frame rate on the minimum PC | 54 to 70 fps walking, 190+ in duels, Medium preset at 1080p | Dec 6 |
| What a new player on that PC gets | the game picks its **Low-end preset** on first launch for an integrated GPU: render scale 0.5, capped at 30 fps | today's first-launch log |
| Graphics API | Direct3D 12 (feature level 12_0) by default; Vulkan and an OpenGL 3 compatibility start are fallbacks | today's log: `renderer: d3d12 / forward_plus, API 12_0` |
| OS | Windows 10 or 11, 64-bit | built for 64-bit Windows; **only Windows 11 was run** |

## What was not measured

- **Any PC with a dedicated graphics card.** The recommended line (6 cores, 16 GB, GTX 1650 / RX 570 class) is an estimate from the game's load on the integrated chip, not a test.
- **Windows 10.** Godot 4.7 supports it and D3D12 exists there; nobody ran it.
- **A PC with 4 GB of memory, or an older integrated GPU (Intel HD/UHD).** Likely to struggle or need the compatibility start. Do not promise them.
- **Intel and NVIDIA drivers.** Only AMD.
- **Linux, Steam Deck, macOS.** No builds. See `deck_readiness.md`.
- **Today's memory peak.** The 2.2 GB figure is from Dec 6.

If a playtester with a different PC sends a bug report, its `system.txt` gives the hardware and the log gives the frame rate, which is a cheap way to fill these gaps before release.
