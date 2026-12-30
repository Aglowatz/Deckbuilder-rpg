extends GutTest
## Dec 30 (Part G): Medium is the default graphics preset. A new install starts on Medium (a discrete GPU on High: the auto-detect
## stays) and goes lower only on a machine that clearly cannot hold 30 fps on Medium. A settings file where the old first launch
## chose Low-end by itself, and the player never changed it, moves to the default once; whatever the player chose stays.

const K := GpuInfo.Kind
const L := GraphicsQuality.Level
const PATH: String = "user://test_dec30_default_mid.cfg"

var _saved: Dictionary = {}


func before_each() -> void:
	_saved = {"low_end": Settings.low_end, "quality": Settings.graphics_quality, "cap": Settings.max_fps, "scale": Settings.render_scale_pct, "fog": Settings.fog_quality, "dof": Settings.depth_of_field, "bloom": Settings.bloom, "dynamic": Settings.dynamic_resolution}


func after_each() -> void:
	Settings.low_end = bool(_saved["low_end"])
	Settings.graphics_quality = int(_saved["quality"])
	Settings.max_fps = int(_saved["cap"])
	Settings.render_scale_pct = int(_saved["scale"])
	Settings.fog_quality = int(_saved["fog"])
	Settings.depth_of_field = bool(_saved["dof"])
	Settings.bloom = bool(_saved["bloom"])
	Settings.dynamic_resolution = int(_saved["dynamic"])
	GraphicsQuality.low_end = Settings.low_end
	Settings.apply_performance()
	for path: String in [PATH, SaveGuard.safe(PATH)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_a_new_install_starts_on_medium_or_better_unless_the_machine_is_weak() -> void:
	# the critic's laptop: a current integrated GPU, 7.4 GB, Forward+ -> Medium (it was given Low-end)
	assert_eq(GraphicsQuality.weak_machine_reason(K.INTEGRATED, 7578, true), "")
	assert_eq(GraphicsQuality.first_launch_level(K.INTEGRATED, 7578, true), L.MEDIUM, "Medium, not Low-end")
	assert_eq(GraphicsQuality.first_launch_level(K.UNKNOWN, 16000, true), L.MEDIUM, "an unknown GPU starts on Medium")
	assert_eq(GraphicsQuality.first_launch_level(K.UNKNOWN, 0, true), L.MEDIUM, "unknown RAM is no reason to go lower")
	assert_eq(GraphicsQuality.first_launch_level(K.DISCRETE, 16000, true), L.HIGH, "the auto-detect still gives a discrete GPU High")
	# only a machine that clearly cannot hold 30 fps on Medium starts lower
	assert_eq(GraphicsQuality.first_launch_level(K.CPU, 16000, true), L.LOW, "a software renderer")
	assert_eq(GraphicsQuality.first_launch_level(K.INTEGRATED_LOW, 8000, true), L.LOW, "an older Intel integrated GPU")
	assert_eq(GraphicsQuality.first_launch_level(K.INTEGRATED, 4000, true), L.LOW, "4 GB of RAM")
	assert_eq(GraphicsQuality.first_launch_level(K.DISCRETE, 16000, false), L.LOW, "the Compatibility renderer")
	for reason: String in [GraphicsQuality.weak_machine_reason(K.CPU, 16000, true), GraphicsQuality.weak_machine_reason(K.INTEGRATED_LOW, 8000, true), GraphicsQuality.weak_machine_reason(K.INTEGRATED, 4000, true), GraphicsQuality.weak_machine_reason(K.DISCRETE, 16000, false)]:
		assert_false(reason.is_empty(), "each has its reason for the log")
	# never below Medium on any machine that is not weak
	for kind: int in [K.UNKNOWN, K.INTEGRATED, K.DISCRETE]:
		assert_gte(GraphicsQuality.first_launch_level(kind as K, 8000, true), L.MEDIUM)


func test_the_first_launch_on_this_machine_follows_the_rule() -> void:
	var weak: String = GraphicsQuality.low_end_reason()
	Settings.low_end = true
	Settings.graphics_quality = L.LOW
	Settings.max_fps = 30
	Settings.load_settings("user://no_such_settings_file_dec30.cfg")  # no file: a new install
	if weak.is_empty():
		assert_false(Settings.low_end, "no Low-end on a machine that holds Medium")
		assert_gte(Settings.graphics_quality, L.MEDIUM, "Medium or better")
		assert_eq(Settings.max_fps, 30, "no frame cap is set by the first launch (the value before stays)")
		if Settings.graphics_quality == L.MEDIUM:
			assert_eq(Settings.fog_quality, 1, "the Medium preset as Settings sets it")
	else:
		assert_true(Settings.low_end, "this machine keeps Low-end (%s)" % weak)
		assert_eq(Settings.graphics_quality, L.LOW)
	assert_eq(Settings.graphics_quality, L.LOW if Settings.low_end else GraphicsQuality.recommended())


func test_only_an_untouched_auto_low_end_is_lifted() -> void:
	var old: int = Settings.DEFAULT_MID_VERSION - 1
	assert_true(Settings.auto_low_end_to_lift(old, true, Settings.LOW_END_FRAME_CAP, 0, ""), "the old first launch's own choice, never changed")
	assert_false(Settings.auto_low_end_to_lift(old, true, Settings.LOW_END_FRAME_CAP, 75, ""), "Low-end picked in Settings (it sets 75 % render scale) is the player's")
	assert_false(Settings.auto_low_end_to_lift(old, true, 60, 0, ""), "a frame cap the player changed")
	assert_false(Settings.auto_low_end_to_lift(old, false, Settings.LOW_END_FRAME_CAP, 0, ""), "no Low-end, nothing to lift")
	assert_false(Settings.auto_low_end_to_lift(old, true, Settings.LOW_END_FRAME_CAP, 0, "4000 MB of RAM"), "a weak machine keeps it")
	assert_false(Settings.auto_low_end_to_lift(Settings.DEFAULT_MID_VERSION, true, Settings.LOW_END_FRAME_CAP, 0, ""), "a file written since: never again")


func _write(version: int, low_end: bool, quality: int, cap: int, scale: int) -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("meta", "version", version)
	config.set_value("video", "quality", quality)
	config.set_value("video", "low_end", low_end)
	config.set_value("video", "max_fps", cap)
	config.set_value("video", "render_scale", scale)
	config.save(SaveGuard.safe(PATH))


func test_an_old_file_with_the_auto_low_end_loads_as_the_default_once() -> void:
	_write(3, true, L.LOW, Settings.LOW_END_FRAME_CAP, 0)
	Settings.load_settings(PATH)
	if GraphicsQuality.low_end_reason().is_empty():
		assert_false(Settings.low_end, "lifted: the player never chose it")
		assert_gte(Settings.graphics_quality, L.MEDIUM)
		assert_eq(Settings.max_fps, 0, "the 30 fps cap goes with it")
		assert_eq(Settings.render_scale_pct, 0, "the level's own render scale (100 % on Medium)")
	else:
		assert_true(Settings.low_end, "this machine keeps Low-end")
	await wait_process_frames(2)  # the deferred save writes the file at today's version


func test_what_the_player_chose_stays() -> void:
	# Low-end chosen in Settings (75 % render scale with it)
	_write(3, true, L.LOW, Settings.LOW_END_FRAME_CAP, 75)
	Settings.load_settings(PATH)
	assert_true(Settings.low_end, "a chosen Low-end stays")
	assert_eq(Settings.graphics_quality, L.LOW)
	assert_eq(Settings.max_fps, Settings.LOW_END_FRAME_CAP)
	# plain Low chosen
	_write(3, false, L.LOW, 0, 0)
	Settings.load_settings(PATH)
	assert_false(Settings.low_end)
	assert_eq(Settings.graphics_quality, L.LOW, "a chosen Low stays")
	# High chosen
	_write(3, false, L.HIGH, 0, 0)
	Settings.load_settings(PATH)
	if not GpuInfo.is_integrated(GpuInfo.current_kind()):
		assert_eq(Settings.graphics_quality, L.HIGH, "a chosen High stays")
	# a file written since the change: Low-end is the player's, whatever it looks like
	_write(Settings.SETTINGS_VERSION, true, L.LOW, Settings.LOW_END_FRAME_CAP, 0)
	Settings.load_settings(PATH)
	assert_true(Settings.low_end, "Low-end saved after Dec 30 stays")
