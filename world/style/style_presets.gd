class_name StylePresets
extends RefCounted
## The per-zone presets (docs/art/style_guide.md, section 11). Values are starting points tuned by screenshots.

const TOWN: StringName = &"town"
const START: StringName = &"start"
const DNA: StringName = &"dna"
const GAINLANDS: StringName = &"gainlands"
const BUFFET: StringName = &"buffet"
const HEAP: StringName = &"heap"
const CAPITAL_FACADE: StringName = &"capital_facade"
const CAPITAL_OUTSKIRTS: StringName = &"capital_outskirts"
const CAPITAL_DARK: StringName = &"capital_dark"
const CAPITAL_FREED: StringName = &"capital_freed"
const CAPITAL_INSIDE: StringName = &"capital_inside"
const CAPITAL_INSIDE_DARK: StringName = &"capital_inside_dark"
const BATTLE: StringName = &"battle"
const DUNGEON: StringName = &"dungeon"
const ARENA: StringName = &"arena"


static func ids() -> Array[StringName]:
	return [TOWN, START, DNA, GAINLANDS, BUFFET, HEAP, CAPITAL_FACADE, CAPITAL_OUTSKIRTS, CAPITAL_DARK, CAPITAL_FREED, CAPITAL_INSIDE, CAPITAL_INSIDE_DARK, BATTLE, DUNGEON, ARENA]


## The preset for a zone id (`DnaZone.ID` etc.) - the Capital resolves its own variant, see `capital`.
static func for_zone(zone_id: String) -> StringName:
	match zone_id:
		"necrocrat":
			return DNA
		"beefcake":
			return GAINLANDS
		"gourmand":
			return BUFFET
		"refusemancer":
			return HEAP
		"final":
			return CAPITAL_OUTSKIRTS
	return TOWN


## Inside the walls the Capital is bright and idyllic (unless the service is down); outside is the wasteland.
static func capital_inside(dark: bool, freed: bool) -> StringName:
	if freed:
		return CAPITAL_FREED
	return CAPITAL_INSIDE_DARK if dark else CAPITAL_INSIDE


static func capital(dark: bool, freed: bool) -> StringName:
	if freed:
		return CAPITAL_FREED
	return CAPITAL_DARK if dark else CAPITAL_OUTSKIRTS


static func get_preset(id: StringName) -> ZonePreset:
	var built: ZonePreset = _build_preset(id)
	ZoneStyles.apply_to_preset(built, id)
	return built


static func _build_preset(id: StringName) -> ZonePreset:
	var p: ZonePreset = ZonePreset.new()
	match id:
		TOWN:
			p.with_id(id, "Main town: warm, cozy, golden")
			p.sky_top = Color("5f8fd8")
			p.sky_horizon = Color("ffd7a0")
			p.ground_horizon = Color("f0c690")
			p.sun_color = Color("ffd9a0")
			p.sun_energy = 1.05
			p.sun_pitch = -30.0
			p.sun_yaw = 70.0
			p.ambient_color = Color("9684c8")
			p.ambient_energy = 0.86
			p.fog_color = Color("f6c9a0")
			p.fog_density = 0.0028
			p.volumetric_density = 0.012
			p.volumetric_color = Color("ffc98a")
			p.saturation = 1.06
			p.ground_sat = 0.76
			p.shadow_opacity = 0.5
			p.contrast = 1.0
			p.glow_intensity = 0.2
			p.glow_threshold = 1.15
			p.exposure = 0.79
			p.rim_color = Color("ffe0b8")
			p.particles = [{"kind": "motes", "color": Color(1.0, 0.86, 0.55, 0.8), "amount": 60}, {"kind": "leaves", "color": Color("d8b050"), "amount": 14}, {"kind": "fireflies", "color": Color(1.0, 0.9, 0.5, 1.0), "amount": 10}]
		START:
			# Opening Forest (docs/art/opening_forest.md, OF-01): the paint-over's deep teal-blue dusk; a dim cool moon key, teal ambient and fog, bloom for
			# the lantern and the glowing mushrooms, a cool rim so the characters separate from the dark.
			p.with_id(id, "Opening Forest: teal dusk, lantern-lit")
			p.sky_top = Color("0a1c26")
			p.sky_horizon = Color("2a5866")
			p.ground_horizon = Color("1e4450")
			p.ground_bottom = Color("0e2228")
			p.sun_color = Color("a8c0c0")
			p.sun_energy = 0.6  # Nov 9-10 (RC1 critic #4: near-black forest): 0.42 -> 0.6, ambient 0.62 -> 0.9, exposure 1.0 -> 1.28
			p.sun_pitch = -52.0
			p.sun_yaw = -32.0
			p.ambient_color = Color("4e6a66")
			p.ambient_energy = 0.9
			p.cloud_color = Color("2a4a58")
			p.cloud_cover = 0.5
			p.star_amount = 0.5
			p.fog_color = Color("283c3a")
			p.fog_density = 0.012
			p.volumetric_density = 0.022
			p.volumetric_color = Color("3a5450")
			p.saturation = 1.0
			p.contrast = 1.08
			p.exposure = 1.28
			p.glow_intensity = 0.7
			p.glow_threshold = 0.8
			p.rim_color = Color("9fd8e8")
			p.highlight = Vector3(0.96, 1.02, 1.06)
			p.particles = [{"kind": "fireflies", "color": Color(1.0, 0.85, 0.42, 1.0), "amount": 22}, {"kind": "motes", "color": Color(0.62, 0.85, 0.92, 0.55), "amount": 36}, {"kind": "leaves", "color": Color("5a7038"), "amount": 8}]
		DNA:
			p.with_id(id, "D.N.A.: near-monochrome, red accent")
			p.use_sky = false
			p.background_color = Color("120e0b")
			p.sun_color = Color("e8f0ff")
			p.sun_energy = 0.95
			p.sun_pitch = -58.0
			p.ambient_color = Color("465c7a")
			p.ambient_energy = 0.6
			p.fog_color = Color("2e3a4a")
			p.fog_density = 0.02
			p.fog_sky_affect = 1.0
			p.volumetric_density = 0.02
			p.volumetric_color = Color("8a96a2")
			p.exposure = 0.95
			p.saturation = 0.92
			p.contrast = 1.14
			p.glow_threshold = 0.9
			p.outline_color = Color("0a0c10")
			p.outline_strength = 0.7
			p.rim_color = Color("b8c4d0")
			p.highlight = Vector3(1.0, 1.0, 1.02)
			p.desaturate = 0.18  # Overnight Nov 18 (the grand hall): warm gold, red runners and ghost green carry the zone now (was 0.45, DN-11)
			p.wind = 0.2
			p.accent = Color("e0221a")
			p.particles = [{"kind": "motes", "color": Color(0.8, 0.85, 0.9, 0.6), "amount": 50}, {"kind": "paper", "color": Color(0.85, 0.85, 0.85, 1.0), "amount": 12}, {"kind": "steam", "color": Color(0.8, 0.86, 0.92, 0.35), "amount": 10}]
		GAINLANDS:
			p.with_id(id, "Gainlands: bright, sunny, big skies")
			p.sky_top = Color("2f86e8")
			p.sky_horizon = Color("b8e4ff")
			p.ground_horizon = Color("d8f0ff")
			p.ground_bottom = Color("6aa0d8")
			p.sun_color = Color("fff0c8")
			p.sun_energy = 1.0
			p.sun_pitch = -52.0
			p.sun_yaw = -25.0
			p.ambient_color = Color("6aa8d0")
			p.ambient_energy = 0.42
			p.fog_color = Color("cfeaff")
			p.fog_density = 0.0028
			p.fog_sky_affect = 0.3
			p.saturation = 1.04
			p.ground_sat = 0.7
			p.exposure = 0.62
			p.contrast = 1.12
			p.glow_intensity = 0.3
			p.outline_color = Color("1c2a5a")
			p.outline_strength = 0.55
			p.rim_color = Color("fff0c0")
			p.highlight = Vector3(1.06, 1.03, 0.92)
			p.wind = 1.5
			p.particles = [{"kind": "petals", "color": Color("ff9ac8"), "amount": 32}, {"kind": "sparkles", "color": Color(1.0, 1.0, 0.8, 1.0), "amount": 26}]
		BUFFET:
			# Nov 28 (Part B.1, the owner): bright, fun, alive - the brown dinner-time cast lifted: a candy-blue sky, clear whites, saturated food colours
			p.with_id(id, "Endless Buffet: bright, candy-coloured, appetizing")
			p.sky_top = Color("5cb2ec")
			p.sky_horizon = Color("ffe8f2")
			p.ground_horizon = Color("ffe2d4")
			p.ground_bottom = Color("b07a5a")
			p.sun_color = Color("ffc878")
			p.sun_energy = 0.72
			p.sun_pitch = -40.0
			p.sun_yaw = -40.0
			p.ambient_color = Color("c0507c")
			p.ambient_energy = 0.55
			p.fog_color = Color("ffd8a0")
			p.fog_density = 0.003
			p.volumetric_density = 0.0
			p.volumetric_color = Color("ffd29a")
			p.saturation = 1.08
			p.contrast = 1.14
			p.ground_sat = 0.95
			p.exposure = 0.5
			p.glow_intensity = 0.2
			p.outline_color = Color("5a1a2a")
			p.rim_color = Color("fff4dc")
			p.highlight = Vector3(1.04, 1.03, 1.0)
			p.particles = [{"kind": "steam", "color": Color(1.0, 0.95, 0.85, 0.5), "amount": 20}, {"kind": "sparkles", "color": Color(1.0, 0.9, 0.5, 1.0), "amount": 18}]
		HEAP:
			p.with_id(id, "Verdant Dump: earthy, rust, golden hour")
			p.sky_top = Color("6a8cc0")
			p.sky_horizon = Color("ffc47a")
			p.ground_horizon = Color("e8b070")
			p.ground_bottom = Color("8a6a3a")
			p.sun_color = Color("ffc884")
			p.sun_energy = 1.0
			p.sun_pitch = -22.0
			p.sun_yaw = -50.0
			p.ambient_color = Color("6a6e8a")
			p.ambient_energy = 0.62
			p.fog_color = Color("f0c890")
			p.fog_density = 0.004
			p.volumetric_density = 0.0
			p.volumetric_color = Color("ffc47a")
			p.saturation = 1.1
			p.contrast = 1.12
			p.ground_sat = 0.85
			p.exposure = 0.58
			p.glow_intensity = 0.2
			p.outline_color = Color("3a2a14")
			p.rim_color = Color("ffd08a")
			p.highlight = Vector3(1.08, 1.0, 0.88)
			p.particles = [{"kind": "motes", "color": Color(1.0, 0.8, 0.45, 0.8), "amount": 50}, {"kind": "flies", "color": Color(0.08, 0.07, 0.05, 0.9), "amount": 14}, {"kind": "spores", "color": Color(0.7, 0.9, 0.3, 0.7), "amount": 18}]
		CAPITAL_FACADE:
			p.with_id(id, "Capital facade: unnaturally clean pastel")
			p.sky_top = Color("a8d8f0")
			p.sky_horizon = Color("ffe8f0")
			p.ground_horizon = Color("f8e8f0")
			p.ground_bottom = Color("d8c8e0")
			p.sun_color = Color("fff0f4")
			p.sun_energy = 1.0
			p.sun_pitch = -55.0
			p.ambient_color = Color("b8f0d8")
			p.ambient_energy = 0.5
			p.fog_color = Color("fff0f6")
			p.fog_density = 0.0015
			p.saturation = 0.9
			p.brightness = 1.0
			p.exposure = 0.78
			p.contrast = 1.1
			p.outline_color = Color("8a6a9a")
			p.outline_strength = 0.4
			p.rim_color = Color("ffffff")
			p.particles = [{"kind": "sparkles", "color": Color(1.0, 0.95, 1.0, 1.0), "amount": 30}]
		CAPITAL_OUTSKIRTS:
			p.with_id(id, "Capital outskirts: a gray, sickly wasteland")
			p.sky_top = Color("6c7266")
			p.sky_horizon = Color("b8b296")
			p.ground_horizon = Color("a49e86")
			p.ground_bottom = Color("4a4840")
			p.sun_color = Color("e0d0c0")
			p.sun_energy = 0.7
			p.sun_pitch = -40.0
			p.ambient_color = Color("8a80a8")
			p.ambient_energy = 0.9
			p.exposure = 0.88
			p.fog_color = Color("7e6e78")
			p.fog_density = 0.009
			p.volumetric_density = 0.015
			p.volumetric_color = Color("a8988e")
			p.saturation = 0.78
			p.contrast = 1.05
			p.glow_intensity = 0.5
			p.outline_color = Color("1c1a16")
			p.outline_strength = 0.7
			p.rim_color = Color("e060ff")
			# the art pass: the outside paint-overs are a mauve-brown overcast dusk at mid tone (median luma about 100, saturation 0.23), not the near-grey
			# the layout pass shot; the rifts' violet stays the strongest colour
			p.desaturate = 0.22
			p.wind = 0.6
			p.accent = Color("ff3aa8")
			p.particles = [{"kind": "ash", "color": Color(0.7, 0.68, 0.62, 0.8), "amount": 80}, {"kind": "motes", "color": Color(0.8, 0.76, 0.62, 0.6), "amount": 40}, {"kind": "rift", "color": Color("ff50d0"), "amount": 12}, {"kind": "rift", "color": Color("40e0ff"), "amount": 8}]
		CAPITAL_DARK:
			p = get_preset(CAPITAL_OUTSKIRTS)
			p.with_id(id, "Capital outskirts, service down: dark")
			p.sky_top = Color("4a4e48")
			p.sky_horizon = Color("8a8670")
			p.ground_horizon = Color("6a6652")
			p.sun_energy = 0.45
			p.ambient_color = Color("847a88")
			p.ambient_energy = 0.8
			p.exposure = 0.82
			p.fog_color = Color("76666e")
			p.fog_density = 0.011
		CAPITAL_INSIDE:
			p.with_id(id, "Capital inside the walls: idyllic, bright, blue sky")
			p.sky_top = Color("3f8fe6")
			p.sky_horizon = Color("cfeaff")
			p.ground_horizon = Color("e8f4ff")
			p.ground_bottom = Color("a8d0f0")
			p.sun_color = Color("ffe8c0")
			p.sun_energy = 0.8
			p.sun_pitch = -46.0
			p.sun_yaw = -30.0
			p.ambient_color = Color("9a90d8")
			p.ambient_energy = 0.5
			p.exposure = 0.5
			p.fog_color = Color("d8ecff")
			p.fog_density = 0.0016
			p.saturation = 1.02
			p.ground_sat = 0.8
			p.contrast = 1.2
			p.glow_intensity = 0.25
			p.outline_color = Color("5a6aa0")
			p.outline_strength = 0.4
			p.rim_color = Color("fff6d8")
			p.highlight = Vector3(1.05, 1.02, 0.94)
			# the art pass: a flat, nearly shadowless noon (the inside paint-overs): faint shadows, the coloured ambient shows through
			p.shadow_opacity = 0.3
			p.particles = [{"kind": "sparkles", "color": Color(1.0, 0.95, 0.7, 1.0), "amount": 22}, {"kind": "petals", "color": Color("ffb0d0"), "amount": 16}]
		CAPITAL_INSIDE_DARK:
			p = get_preset(CAPITAL_INSIDE)
			p.with_id(id, "Capital inside, service down: the idyll at dusk")
			p.sky_top = Color("3a74c8")
			p.sky_horizon = Color("b8d0f0")
			p.sun_energy = 0.75
			p.ambient_energy = 0.5
			p.exposure = 0.56
			p.fog_color = Color("c0d4f0")
		CAPITAL_FREED:
			# Fable Nov 12 (art critic #2: "blown out to white ... looks like an exposure bug"): the freed city is the inside's own look (its AgX
			# grade and exposure, from data/zone_styles/capital_inside.json) turned to a golden afternoon - a lower, warmer sun with real shadows
			# (the "perfect" noon had almost none), a violet shadow colour, a honey sky - instead of the old ACES preset at exposure 0.58.
			p = get_preset(CAPITAL_INSIDE)
			p.with_id(id, "Capital freed: a golden afternoon")
			p.sky_top = Color("5f9ad8")
			p.sky_horizon = Color("ffd9a0")
			p.ground_horizon = Color("e8cfa0")
			p.ground_bottom = Color("9a8a6a")
			p.sun_color = Color("ffd9a0")
			p.sun_energy = 1.0
			p.sun_pitch = -34.0
			p.ambient_color = Color("a99ad8")
			p.ambient_energy = 0.42
			p.shadow_opacity = 0.62
			p.fog_color = Color("f0dcc0")
			p.fog_density = 0.0012
			p.exposure = 0.46
			p.glow_intensity = 0.22
			p.rim_color = Color("ffe0b8")
			p.particles = [{"kind": "sparkles", "color": Color(1.0, 0.95, 0.7, 1.0), "amount": 30}, {"kind": "petals", "color": Color("ffb0d0"), "amount": 26}]
		BATTLE:
			p.with_id(id, "Battle backdrop: warm key, rich shadows")
			p.sun_energy = 0.9
			p.sun_color = Color("ffdca8")
			p.ambient_color = Color("6a5cb0")
			p.ambient_energy = 0.38
			p.fog_density = 0.01
			p.volumetric_density = 0.015
			p.particles = [{"kind": "motes", "color": Color(1.0, 0.85, 0.6, 0.8), "amount": 50}, {"kind": "leaves", "color": Color("b4d060"), "amount": 10}, {"kind": "fireflies", "color": Color(1.0, 0.9, 0.5, 1.0), "amount": 12}]
		DUNGEON:
			p.with_id(id, "Dungeon map diorama: cool cave with warm lamps")
			p.sky_top = Color("1b1230")
			p.sky_horizon = Color("5a3550")
			p.ground_horizon = Color("4a2c48")
			p.ground_bottom = Color("1a1024")
			p.sun_color = Color("c8a0ff")
			p.sun_energy = 0.75
			p.ambient_color = Color("6a5aa8")
			p.ambient_energy = 0.9
			p.fog_color = Color("3c2544")
			p.fog_density = 0.012
			p.volumetric_density = 0.02
			p.volumetric_color = Color("8a60c8")
			p.saturation = 1.05
			p.particles = [{"kind": "motes", "color": Color(0.8, 0.7, 1.0, 0.7), "amount": 40}]
		ARENA:
			p.with_id(id, "Arena: dusk crowd light")
			p.sky_top = Color("241a44")
			p.sky_horizon = Color("a05a5a")
			p.ground_horizon = Color("7a4a52")
			p.ground_bottom = Color("1c1230")
			p.sun_color = Color("ffc890")
			p.sun_energy = 1.0
			p.ambient_color = Color("8a6aa8")
			p.fog_color = Color("5a3a52")
			p.fog_density = 0.01
			p.particles = [{"kind": "sparkles", "color": Color(1.0, 0.85, 0.5, 1.0), "amount": 20}]
		_:
			p = get_preset(TOWN)
	return p
