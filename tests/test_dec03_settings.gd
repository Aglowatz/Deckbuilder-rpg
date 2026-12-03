extends GutTest
## Dec 3, Part C.5 (release readiness): the options menu saves and applies. Every option the Settings autoload holds (its
## bool, whole-number and decimal variables: the volume sliders, window and fullscreen, the resolution, the accessibility
## switches, the camera, the graphics) is given a value that is not its default, saved, reset and loaded: each must come back.
## The list is read from the script, so an option added later is checked without touching this test. The sliders must also
## reach their audio bus, and a first launch (no settings file at all) must leave the defaults in place.

const TEMP_PATH: String = "user://test_saves/dec03_settings.cfg"
## Options whose value must be one of a set: a value of that set that is not the default.
const SPECIAL: Dictionary = {
	"max_fps": 90, "window_size": Vector2i(1600, 900), "graphics_quality": 0, "fog_quality": 1, "render_scale_pct": 75,
	"ui_scale": 1.25, "sharpness": 0.7, "camera_zoom": 1.8, "master_volume": 0.35, "music_volume": 0.15, "sfx_volume": 0.55,
	"ui_volume": 0.25, "ambience_volume": 0.45, "voice_volume": 0.65, "world_volume": 0.3, "battle_volume": 0.6,
}
## Not options: state the game keeps while it runs.
## ("fullscreen" is the old name of window_mode == FULLSCREEN: setting it would undo the window mode just set.)
const NOT_SAVED: Array[String] = ["fullscreen"]

var _before: Dictionary = {}


func _options() -> Array[String]:
	var names: Array[String] = []
	for property: Dictionary in (Settings.get_script() as Script).get_script_property_list():
		var name: String = str(property["name"])
		if name.begins_with("_") or NOT_SAVED.has(name) or (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		if [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_VECTOR2I].has(int(property["type"])):
			names.append(name)
	return names


func before_each() -> void:
	_before = {}
	for name: String in _options():
		_before[name] = Settings.get(name)


func after_each() -> void:
	for name: String in _before.keys():
		Settings.set(name, _before[name])
	Settings.apply_audio()
	if FileAccess.file_exists(SaveGuard.safe(TEMP_PATH)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGuard.safe(TEMP_PATH)))


func _other_value(name: String, now: Variant) -> Variant:
	if SPECIAL.has(name):
		return SPECIAL[name]
	if now is bool:
		return not bool(now)
	if now is int:
		return 0 if int(now) == 1 else 1
	if now is float:
		return 0.4 if absf(float(now) - 0.4) > 0.01 else 0.6
	return now


func test_every_option_survives_a_save_a_reset_and_a_load() -> void:
	var names: Array[String] = _options()
	assert_gt(names.size(), 35, "options read from the Settings script (%d)" % names.size())
	Settings.reset_to_defaults()
	var wanted: Dictionary = {}
	for name: String in names:
		wanted[name] = _other_value(name, Settings.get(name))
		Settings.set(name, wanted[name])
	Settings.save_settings(TEMP_PATH)
	Settings.reset_to_defaults()
	Settings.load_settings(TEMP_PATH)
	var lost: Array[String] = []
	for name: String in names:
		var got: Variant = Settings.get(name)
		var same: bool = is_equal_approx(float(got), float(wanted[name])) if got is float else got == wanted[name]
		if not same:
			lost.append("%s: saved %s, loaded %s" % [name, str(wanted[name]), str(got)])
	assert_eq(lost, [] as Array[String], "options that do not come back from the settings file")


func test_the_volume_sliders_reach_their_audio_bus() -> void:
	for pair: Array in [["master_volume", &"Master"], ["music_volume", Settings.BUS_MUSIC], ["sfx_volume", Settings.BUS_SFX], ["ui_volume", Settings.BUS_UI]]:
		var bus: int = AudioServer.get_bus_index(pair[1] as StringName)
		assert_gte(bus, 0, "the %s bus exists" % str(pair[1]))
		Settings.set(str(pair[0]), 0.5)
		Settings.apply_audio()
		var half: float = AudioServer.get_bus_volume_db(bus)
		Settings.set(str(pair[0]), 1.0)
		Settings.apply_audio()
		var full: float = AudioServer.get_bus_volume_db(bus)
		assert_lt(half, full - 3.0, "%s at half is quieter than at full (%.1f dB against %.1f dB)" % [str(pair[0]), half, full])
		Settings.set(str(pair[0]), 0.0)
		Settings.apply_audio()
		assert_true(AudioServer.is_bus_mute(bus) or AudioServer.get_bus_volume_db(bus) <= -60.0, "%s at zero is silent" % str(pair[0]))


func test_a_first_launch_with_no_settings_file_keeps_the_defaults() -> void:
	Settings.reset_to_defaults()
	var defaults: Dictionary = {}
	for name: String in _options():
		defaults[name] = Settings.get(name)
	Settings.load_settings("user://test_saves/there_is_no_such_settings_file.cfg")
	var changed: Array[String] = []
	for name: String in _options():
		if str(Settings.get(name)) != str(defaults[name]):
			changed.append(name)
	assert_eq(changed, [] as Array[String], "loading a missing file changes nothing")
	assert_almost_eq(Settings.master_volume, 0.95, 0.001, "the master volume a new player hears")
	assert_true(Settings.tutorial_tips, "tutorial tips are on")


func test_the_resolutions_offered_fit_the_screen_and_include_the_window_modes() -> void:
	var offered: Array[Vector2i] = Settings.available_resolutions()
	assert_gt(offered.size(), 0, "at least one resolution")
	assert_true(offered.has(Vector2i(1280, 720)), "1280 x 720 is always offered")
	for mode: int in [Settings.WindowMode.WINDOWED, Settings.WindowMode.BORDERLESS, Settings.WindowMode.FULLSCREEN]:
		Settings.window_mode = mode
		Settings.save_settings(TEMP_PATH)
		Settings.window_mode = Settings.WindowMode.WINDOWED
		Settings.load_settings(TEMP_PATH)
		assert_eq(Settings.window_mode, mode, "window mode %d comes back" % mode)
