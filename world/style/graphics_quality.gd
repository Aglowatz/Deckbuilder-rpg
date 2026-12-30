class_name GraphicsQuality
extends RefCounted
## Low / Medium / High: which expensive parts of the look are on (docs/art/style_guide.md, docs/art/graphics_tier1.md). `Settings.graphics_quality` stores the
## choice, `StyleRig` reads it. Medium is the 60 fps target on the development PC (an AMD integrated GPU); Low is the Safe Mode base and must never get heavier.
## Graphics Tier 1 (Oct 2026) added the upscaler choice, the FSR sharpness, the shadow filter per level and the knobs every new technique plugs into
## (cloud shadows, sprite normal maps, height fog, light shafts, effect lights). Every knob is a function of the level so the preset table stays in one place.

enum Level { LOW, MEDIUM, HIGH }

const NAMES: Array[String] = ["Low", "Medium", "High"]

## The upscaler setting (`Settings.upscaling_mode`): Auto picks per level (FSR 1 wherever the render scale is below native, plain bilinear at native).
enum Upscaler { AUTO, NATIVE, FSR1, FSR2 }
const UPSCALER_NAMES: Array[String] = ["Auto (per quality level)", "Off (native resolution)", "FSR 1 (spatial, cheapest)", "FSR 2 (temporal, sharper)"]
## The render scale setting (`Settings.render_scale_pct`, 0 = the level's own value).
const RENDER_SCALE_CHOICES: Array[int] = [0, 50, 62, 75, 85, 100]

## Overnight Oct 20 (playtest stability): the High-only passes an Iris Xe crashed on (tester 2: default High crashed before the intro,
## Medium ran) - volumetric fog and SSAO (compute passes) and MSAA - stay off on Intel integrated GPUs even on High (Settings sets this
## from GpuInfo at start). High keeps its full resolution, shadows and outline normals there. Tier 1: FSR 2 and shadow-casting effect lights too.
static var heavy_passes_allowed: bool = true
## Graphics Tier 2: a discrete GPU (by name, `GpuInfo.current_kind`; Settings sets it at start) gets FSR 2 as the Medium default under Auto - it costs
## 6 ms on the development iGPU (Tier 1, D1) but a GTX-class card has that to spare and the temporal upscale is sharper. Integrated GPUs keep FSR 1.
static var discrete_gpu: bool = false
## Size pass Nov 3 (Part 6): the Low-end preset (a 2018 laptop: Intel UHD 620, 4 GB) is Low plus the memory and fill-rate savers below:
## a sharper mipmap bias (smaller texture levels), a quarter of the decorative foliage and particles, fewer dressing lights, a shorter
## cull distance, the smallest 2D art cache (ArtCache), no parked world scene during fights (RAM over speed) and a 30 fps cap by default.
## Low's render scale (0.5, FSR 1) is kept: at a third of the development iGPU's shading rate, 0.5 is what holds 30 fps (0.67 measured too slow).
## `Settings.low_end` owns the choice; Settings sets this at start and when the preset changes.
static var low_end: bool = false
const LOW_END_NAME: String = "Low-end (old laptops)"
## Mipmap bias on Low-end: +0.5 picks the next smaller texture level a little earlier (less texture bandwidth, less shimmer on an iGPU).
const LOW_END_MIPMAP_BIAS: float = 1.0  # Overnight Nov 7-8, Part 7: a real cut (was 0.5): textures a mip level smaller
## Machines with this much physical memory or less get the Low-end preset on their first launch.
const LOW_END_RAM_MB: int = 4608


static func preset_name(level: int, low_end_preset: bool) -> String:
	return LOW_END_NAME if low_end_preset else display_name(level)


## First-launch rule for the Low-end preset. Dec 30 (Part G): Medium is the default, and a new install starts lower only on a
## machine that clearly cannot hold 30 fps on Medium (`weak_machine_reason`): a software renderer, an older Intel integrated GPU
## (HD / UHD / Iris Plus), 4 GB of RAM, or the Compatibility renderer (no FSR, no normal-roughness pass). A current integrated
## GPU (Radeon Graphics, Iris Xe, Arc) starts on Medium: the critic's Ryzen 4500U laptop was given Low-end (50 % render scale,
## 30 fps cap) and holds 49 fps or more on Medium. The player can change it afterwards.
static func recommended_low_end() -> bool:
	return not low_end_reason().is_empty()


static func low_end_reason() -> String:
	return weak_machine_reason(GpuInfo.current_kind(), int(OS.get_memory_info().get("physical", 0)) / 1048576, forward_plus())


## Why a machine cannot be trusted with Medium at 30 fps ("" when it can): the GPU kind, the RAM in MB (0 = unknown) and whether
## the Forward+ renderer runs.
static func weak_machine_reason(kind: GpuInfo.Kind, physical_mb: int, forward: bool) -> String:
	if kind == GpuInfo.Kind.CPU:
		return "software renderer"
	if kind == GpuInfo.Kind.INTEGRATED_LOW:
		return "older integrated GPU"
	if physical_mb > 0 and physical_mb <= LOW_END_RAM_MB:
		return "%d MB of RAM" % physical_mb
	if not forward:
		return "Compatibility renderer"
	return ""


## The level a new install starts on: never below Medium unless the machine is weak (then Low, with the Low-end preset); a
## discrete GPU still starts on High (the auto-detect is kept).
static func first_launch_level(kind: GpuInfo.Kind, physical_mb: int, forward: bool) -> int:
	if not weak_machine_reason(kind, physical_mb, forward).is_empty():
		return Level.LOW
	return maxi(Level.MEDIUM, GpuInfo.recommended_level(kind))


## Mipmap bias for the viewport (0 = the engine default).
static func texture_mipmap_bias(_level: int) -> float:
	return LOW_END_MIPMAP_BIAS if low_end else 0.0


## Whether a fight may keep the world scene parked in memory for a quick return (Overnight Nov 2-3, Part 3): not on Low-end (RAM first).
static func parks_scene() -> bool:
	return not low_end


static func display_name(level: int) -> String:
	return NAMES[clampi(level, 0, NAMES.size() - 1)]


static func outlines(level: int) -> bool:
	return level >= Level.MEDIUM


## The outline also reads the normal buffer for crease lines on High; Medium keeps depth edges only (cheaper: no normal-roughness pass).
static func outline_normals(level: int) -> bool:
	return level >= Level.HIGH and forward_plus()


## Phase 2 (stability): the normal-roughness buffer and FSR exist on Forward+ only (the Compatibility renderer, a last-resort launcher,
## runs the same game without them).
static func forward_plus() -> bool:
	var method: String = RenderingServer.get_current_rendering_method()
	return method.is_empty() or method == "forward_plus"


static func volumetric_fog(level: int) -> bool:
	return level >= Level.HIGH and heavy_passes_allowed


static func ssao(level: int) -> bool:
	return level >= Level.HIGH and heavy_passes_allowed


## 0 = no shadows, 1 = a single soft cascade, 2 = full.
static func shadow_detail(level: int) -> int:
	return clampi(level, 0, 2)


## Fixes Oct 26, Part 1: how far the sun's shadow reaches. `area_reach` is the area's measured view depth (`StyleRig.SHADOW_REACH`: everything the game
## camera sees at its farthest zoom and every angle, plus a margin; `tools/shadow_reach_probe.gd`), 0 for scenes without one (battle and dungeon backdrops).
## Medium and High reach it; an Intel iGPU and scenes without a measured reach keep the old 26 m (Medium) / 48 m (High); Low has no sun shadow.
static func sun_shadow_reach(level: int, area_reach: float) -> float:
	var legacy: float = 26.0 if level < Level.HIGH else 48.0
	if level < Level.MEDIUM or area_reach <= 0.0 or not heavy_passes_allowed:
		return legacy
	return maxf(area_reach, legacy)


## The directional shadow atlas: High 4096, Medium and Low 1024 (Low has no sun shadow). Oct 26: a 2048 atlas on Medium was measured and kept
## out - it cost 0.5 ms of GPU in the Capital (57.6 vs 60 fps) and the near cascade at 1024 (34 m) was as crisp round the hero in the crops
## (docs/perf/report.md, "Shadow reach").
static func sun_shadow_atlas(level: int) -> int:
	return 4096 if level >= Level.HIGH else 1024


## Shadow cascades for a reach: one orthogonal map for the short legacy reach, two splits for the long one on Medium, four on High.
static func sun_shadow_splits(level: int, reach: float) -> int:
	if level >= Level.HIGH:
		return 4 if heavy_passes_allowed and reach > 48.0 else 2
	return 2 if reach > 26.0 else 1


## Tier 1: the sun shadow's blur in shadow-map texels and its PCF filter. The old Medium (blur 2.4, soft low) cost about 2.5 ms of GPU on the
## development iGPU (tools/fps_toggles.gd: blur 0 was +7.6 fps, the hard filter +5); crisp readable shadows suit the painted style better anyway.
static func shadow_blur(level: int) -> float:
	return [1.0, 1.2, 1.8][clampi(level, 0, 2)]


static func shadow_filter(level: int) -> int:
	return [RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][clampi(level, 0, 2)]


static func glow(level: int) -> bool:
	return level >= Level.MEDIUM


## The most ambient particles alive at once (all emitters of a preset together).
static func ambient_particle_budget(level: int) -> int:
	if low_end:
		return 30  # Overnight Nov 7-8 (was 60)
	return [120, 260, 400][clampi(level, 0, 2)]


static func ambient_particles_scale(level: int) -> float:
	if low_end:
		return 0.1  # Overnight Nov 7-8 (was 0.2)
	return [0.35, 0.8, 1.0][clampi(level, 0, 2)]


## Share of decorative foliage kept (grass tufts, bushes, flowers): scatter code keeps an item when `keep_item` says so. Low-end keeps a quarter.
static func foliage_density(level: int) -> float:
	if low_end:
		return 0.12  # Overnight Nov 7-8 (was 0.25): a visible drop, accepted for old computers
	return [0.4, 0.75, 1.0][clampi(level, 0, 2)]


## A stable per-item decision so the same items stay or go every run (no flicker when the setting changes).
static func keep_item(level: int, index: int) -> bool:
	var hash_value: int = (index * 2654435761) & 0xFFFF
	return float(hash_value) / 65535.0 < foliage_density(level)


## Depth of field is optional on top of the level (a settings toggle) and never on Low.
static func dof_allowed(level: int) -> bool:
	return level >= Level.MEDIUM


## Internal 3D resolution (the dev PC is an integrated GPU, so fill rate is the budget): the upscaler fills in anything below 1.0.
## Tier 1: Medium went from 0.62 to 0.58 (about 1 ms of GPU at 1600x900) with a crisper default sharpness; at 0.5 the paintings go blocky.
static func render_scale(level: int) -> float:
	return [0.5, 0.58, 1.0][clampi(level, 0, 2)]


## The render scale in use: the player's percentage (`Settings.render_scale_pct`) when set, else the level's.
static func effective_render_scale(level: int) -> float:
	if Settings.upscaling_mode == Upscaler.NATIVE:
		return 1.0
	var pct: int = Settings.render_scale_pct
	if pct >= 50 and pct <= 100:
		return float(pct) / 100.0
	return render_scale(level)


## The viewport scaling mode for a level and the player's upscaler choice. FSR 2 (temporal) needs Forward+ and is never chosen for an Intel iGPU
## (`heavy_passes_allowed`); at native scale every upscaler is plain bilinear (nothing to upscale).
static func upscaler_mode(_level: int, choice: int, scale_value: float) -> int:
	if scale_value > 0.999 or not forward_plus():
		return Viewport.SCALING_3D_MODE_BILINEAR
	match choice:
		Upscaler.NATIVE:
			return Viewport.SCALING_3D_MODE_BILINEAR
		Upscaler.FSR2:
			return Viewport.SCALING_3D_MODE_FSR2 if heavy_passes_allowed else Viewport.SCALING_3D_MODE_FSR
	# Tier 2: Auto picks FSR 2 for Medium on a discrete GPU only (never for an integrated one, never on Low: Low and Safe Mode never get heavier).
	if choice == Upscaler.AUTO and _level == Level.MEDIUM and discrete_gpu and heavy_passes_allowed:
		return Viewport.SCALING_3D_MODE_FSR2
	return Viewport.SCALING_3D_MODE_FSR


## FSR sharpening (0 = sharpest, 2 = softest; the engine default is 0.2): the player's "Sharpness" slider (0 soft .. 1 crisp) maps onto it.
## Painted textures and sprites keep their brush edges at the crisp end; the default sits at 0.8 (tuned by screenshots, docs/art/graphics_tier1.md).
static func fsr_sharpness(sharpness_setting: float) -> float:
	return lerpf(0.8, 0.0, clampf(sharpness_setting, 0.0, 1.0))


## MSAA only on High (it costs about 12 ms at 1600x900 here); Medium uses FXAA + the upscaler, Low uses neither. Never with FSR 2 (unsupported together).
static func msaa(level: int) -> int:
	return Viewport.MSAA_2X if level >= Level.HIGH and heavy_passes_allowed and Settings.upscaling_mode != Upscaler.FSR2 else Viewport.MSAA_DISABLED


## FXAA on Medium, and on High where MSAA is not allowed (an Intel iGPU). FSR 2 is temporal anti-aliasing already: no FXAA on top.
static func fxaa(level: int) -> bool:
	return level == Level.MEDIUM or (level >= Level.HIGH and not heavy_passes_allowed)


static func apply_to_viewport(viewport: Viewport, level: int) -> void:
	var scale_value: float = effective_render_scale(level)
	var mode: int = upscaler_mode(level, Settings.upscaling_mode, scale_value)
	viewport.scaling_3d_mode = mode as Viewport.Scaling3DMode
	viewport.scaling_3d_scale = scale_value
	viewport.fsr_sharpness = fsr_sharpness(Settings.sharpness)
	viewport.msaa_3d = msaa(level) as Viewport.MSAA
	var ssaa_ok: bool = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	var temporal: bool = mode == Viewport.SCALING_3D_MODE_FSR2
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if fxaa(level) and ssaa_ok and not temporal else Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.texture_mipmap_bias = texture_mipmap_bias(level)


## How many dressing lights (lanterns, fires) stay on at once: the nearest ones to the hero (lights beyond the budget are switched off).
static func light_budget(level: int) -> int:
	if low_end:
		return 1  # Overnight Nov 7-8 (was 2)
	return [3, 6, 12][clampi(level, 0, 2)]


## Tier 1: the mesh visibility range of a zone (`StyleRig.cull_distance`) is scaled down on Low, where the CPU side (draw calls) is the limit.
static func cull_scale(level: int) -> float:
	if low_end:
		return 0.5  # Overnight Nov 7-8, Part 7: a shorter draw distance (was 0.7)
	return [0.8, 1.0, 1.0][clampi(level, 0, 2)]


# ---- Tier 1 techniques (docs/art/graphics_tier1.md) -------------------------------------------------------------------------------------------


## Soft cloud shadows sliding over the ground (one unlit noise plane): Medium and up (Low never gets heavier).
static func cloud_shadows(level: int) -> bool:
	return level >= Level.MEDIUM


## Painted character cards shade with a generated normal map (lanterns, the sun and effect lights shape them): Medium and up.
static func sprite_normals(level: int) -> bool:
	return level >= Level.MEDIUM


## Low height fog cards in hollows and fake god-ray cards through canopies: Medium a few, High more (volumetric fog stays High-only, see `volumetric_fog`).
static func haze_cards(level: int) -> int:
	return [0, 6, 10][clampi(level, 0, 2)]


## Short-lived effect lights (card plays, hits, spells, level-ups, chests) alive at once.
static func effect_lights(level: int) -> int:
	return [1, 3, 6][clampi(level, 0, 2)]


## Effect lights cast shadows on High only (never on an Intel iGPU).
static func effect_light_shadows(level: int) -> bool:
	return level >= Level.HIGH and heavy_passes_allowed


# ---- Tier 2 techniques (docs/art/graphics_tier2.md) -------------------------------------------------------------------------------------------


## Water refraction (the bed through the shallows): Medium and up (a screen copy and a depth read).
static func water_refraction(level: int) -> bool:
	return level >= Level.MEDIUM


## How many of the nearest dressing lanterns cast shadows in a night scene (StyleRig gates it on the preset's sun energy): none on Low, one on Medium, two on High.
static func lantern_shadows(level: int) -> int:
	return [0, 1, 2][clampi(level, 0, 2)]


## The default level for this machine: a discrete GPU gets High, an integrated or unknown one Medium, an older Intel iGPU or a software
## renderer Low. Overnight Oct 20: decided from the GPU's name (`GpuInfo`) - on D3D12 the engine reports every iGPU as discrete, so v0.4.0
## put integrated GPUs on High (the Iris Xe tester's crash before the intro, fixed by choosing Medium).
static func recommended() -> int:
	return first_launch_level(GpuInfo.current_kind(), int(OS.get_memory_info().get("physical", 0)) / 1048576, forward_plus())


## The preset table (one row per level) for the settings screen and docs/art/graphics_tier1.md: every knob in one place.
static func table() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for level: int in range(NAMES.size()):
		rows.append({
			"name": NAMES[level],
			"render_scale": render_scale(level),
			"msaa": level >= Level.HIGH and heavy_passes_allowed,
			"fxaa": fxaa(level),
			"shadows": shadow_detail(level),
			"shadow_blur": shadow_blur(level),
			"ssao": ssao(level),
			"outlines": outlines(level),
			"outline_normals": outline_normals(level),
			"bloom": glow(level),
			"volumetric_fog": volumetric_fog(level),
			"foliage_density": foliage_density(level),
			"ambient_particles": ambient_particles_scale(level),
			"ambient_particle_budget": ambient_particle_budget(level),
			"light_budget": light_budget(level),
			"decal_budget": GroundDecals.BUDGETS[level],
			"cull_scale": cull_scale(level),
			"cloud_shadows": cloud_shadows(level),
			"sprite_normals": sprite_normals(level),
			"haze_cards": haze_cards(level),
			"effect_lights": effect_lights(level),
			"effect_light_shadows": effect_light_shadows(level),
		})
	return rows
