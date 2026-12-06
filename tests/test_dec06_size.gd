extends GutTest
## Dec 6, Part C: the smaller game executable (a custom export template), the export's fallback to the stock template, the two
## stray dev files kept out of the pack, and the music left exactly as it is.


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


## The modules the build script leaves out (the MODULES_OFF list, three continued lines).
func _modules_off() -> PackedStringArray:
	var script: String = _text("res://tools/build_custom_template.sh")
	var start: int = script.find("MODULES_OFF=\"")
	assert_gt(start, 0, "the build script lists what it leaves out")
	var end: int = script.find("\"", start + 13)
	return script.substr(start + 13, end - start - 13).replace("\\\n", " ").split(" ", false)


func test_the_committed_export_preset_names_no_template_path() -> void:
	var preset: String = _text("res://export_presets.cfg")
	assert_eq(preset.count("custom_template/release=\"\""), 2, "both presets export with the stock template unless the export script says otherwise")
	assert_false(preset.contains("godot-build"), "no path of one PC in the preset")
	assert_false(FileAccess.file_exists("res://export_presets.cfg.template_backup"), "no half-finished export left its backup behind")


func test_the_export_uses_the_custom_template_only_when_it_is_the_approved_file() -> void:
	var script: String = _text("res://tools/export_windows.sh")
	assert_string_contains(script, "tools/custom_template.sha256", "the approved hash is asked")
	assert_string_contains(script, "[ \"$want_sha\" = \"$have_sha\" ]", "and must match the file")
	assert_string_contains(script, "STOCK_TEMPLATE", "the stock template can be forced")
	assert_string_contains(script, "exporting with the stock template", "a template that is not the approved one falls back, and says so")
	assert_eq(script.count("mv -f export_presets.cfg.template_backup export_presets.cfg"), 2, "the preset is put back after the export and when a run stops")
	if FileAccess.file_exists("res://tools/custom_template.sha256"):
		var approved: String = ""
		for line: String in _text("res://tools/custom_template.sha256").split("\n"):
			if not line.strip_edges().is_empty() and not line.begins_with("#"):
				approved = line.strip_edges().split(" ")[0]
				break
		assert_eq(approved.length(), 64, "a SHA-256")
		assert_true(approved.is_valid_hex_number(), "in hex")


func test_the_template_keeps_every_graphics_driver_and_what_the_game_uses() -> void:
	var script: String = _text("res://tools/build_custom_template.sh")
	assert_string_contains(script, "d3d12=yes angle=yes accesskit=yes", "Direct3D 12 (the default driver), ANGLE and the screen reader stay")
	for off: String in ["vulkan=no", "opengl3=no", "disable_3d=yes", "disable_advanced_gui=yes", "build_profile="]:
		assert_false(script.contains(off), "%s is not passed" % off)
	var left_out: PackedStringArray = _modules_off()
	assert_gt(left_out.size(), 30)
	# what the game uses must never be on the list: text, scripts, audio, images, the bug report's zip, noise, regular expressions
	for needed: String in ["gdscript", "text_server_adv", "freetype", "ogg", "vorbis", "webp", "jpg", "svg", "zip", "noise", "regex", "bcdec", "astcenc", "glslang", "godot_physics_2d", "godot_physics_3d", "msdfgen", "meshoptimizer"]:
		assert_does_not_have(left_out, needed, "%s stays in the template" % needed)


func test_the_recipe_explains_every_module_that_is_left_out() -> void:
	var doc: String = _text("res://docs/build/custom_template.md")
	assert_false(doc.is_empty(), "docs/build/custom_template.md exists")
	for module: String in _modules_off():
		assert_string_contains(doc, "`%s`" % module, "the recipe says why %s can go" % module)
	for file_name: String in ["godot-4.7.2-stable.tar.xz", "llvm-mingw-20261202-ucrt-x86_64.zip", "godot-nir-static-x86_64-llvm-release.zip", "godot-angle-static-x86_64-llvm-release.zip", "accesskit-c-0.22.3.zip"]:
		assert_string_contains(doc, file_name, "the recipe names %s" % file_name)


func test_what_the_left_out_modules_offer_is_used_nowhere_in_the_game() -> void:
	# the classes that would be missing from the smaller executable; a script that starts using one must fail here, not at a player's PC
	var gone: Array[String] = ["NavigationAgent", "NavigationRegion", "NavigationServer", "CSGBox", "CSGMesh", "CSGPolygon", "CSGCombiner", "GridMap", "HTTPRequest", "HTTPClient",
		"WebSocketPeer", "ENetConnection", "ENetMultiplayerPeer", "MultiplayerSpawner", "MultiplayerSynchronizer", "WebRTCPeerConnection", "UPNP", "StreamPeerTLS", "TLSOptions", "Crypto.new",
		"XRInterface", "XRServer", "XROrigin3D", "XRCamera3D", "OpenXR", "VideoStreamPlayer", "VideoStreamTheora", "AudioStreamMP3", "AudioStreamInteractive", "AudioStreamPlaylist",
		"AudioStreamSynchronized", "VisualShader", "GLTFDocument", "GLTFState", "FBXDocument", "CameraFeed", "CameraServer", "LightmapGI.new", "OccluderInstance3D", "JSONRPC", "tts_speak",
		"load_tga_from_buffer", "load_bmp_from_buffer", "load_ktx_from_buffer", "load_dds_from_buffer"]
	var hits: PackedStringArray = []
	var open: Array[String] = ["res://app", "res://core", "res://ui", "res://world", "res://scenes"]
	while not open.is_empty():
		var dir_path: String = open.pop_back()
		var dir: DirAccess = DirAccess.open(dir_path)
		if dir == null:
			continue
		for sub: String in dir.get_directories():
			if sub != "dev":
				open.append(dir_path.path_join(sub))
		for file_name: String in dir.get_files():
			if not (file_name.ends_with(".gd") or file_name.ends_with(".tscn") or file_name.ends_with(".tres") or file_name.ends_with(".gdshader")):
				continue
			var text: String = _text(dir_path.path_join(file_name))
			for word: String in gone:
				var at: int = text.find(word)
				while at >= 0:
					# a mention in a comment is not a use
					var line_start: int = text.rfind("\n", at) + 1
					if not text.substr(line_start, at - line_start).contains("#"):
						hits.append("%s uses %s" % [dir_path.path_join(file_name), word])
						break
					at = text.find(word, at + 1)
	assert_eq(hits.size(), 0, "\n".join(hits))


func test_the_stray_dev_files_stay_out_of_the_pack() -> void:
	var tool: String = _text("res://tools/update_export_excludes.js")
	assert_string_contains(tool, "\"_probe/*\", \".gutconfig.json\"")
	var preset: String = _text("res://export_presets.cfg")
	assert_string_contains(preset, "_probe/*, .gutconfig.json")


func test_the_music_is_untouched() -> void:
	assert_string_contains(_text("res://tools/music/lib/render.py"), "VORBIS_Q = 6", "the game's music stays at the quality the owner chose by ear")
	var size_test: String = _text("res://tools/music/size_test_dec06.py")
	assert_false(size_test.contains("open(os.path.join(MUSIC"), "the size test never writes into the music folder")
	assert_string_contains(size_test, "tempfile.gettempdir()", "its encodes go to a scratch folder")
	assert_string_contains(size_test, "Size test Dec 6", "and its samples to the review folder on the Drive")
