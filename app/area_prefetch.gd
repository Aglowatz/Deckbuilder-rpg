class_name AreaPrefetch
extends RefCounted
## Dec 31 (Part D, load times): the files an area's build reads (pictures, models, sounds, shaders) are asked for on loader threads
## the moment the journey there starts, while the picture is still fading, so the build's own `load()` calls find them in memory
## instead of reading them one by one on the main thread. The lists are data: `data/loading/prefetch.json`, {area key: [paths]},
## recorded from a real load by `bash tools/prefetch_record.sh` (re-run it after an art import; a path that no longer exists is
## skipped). Nothing is asked for in Safe Mode or with WAYWARD_NO_THREAD_LOADS (`SceneWarmup.threads_allowed`).
## The loaded files are held until the scene has been revealed (it then holds what it uses) and let go a moment later.

const PATH: String = "res://data/loading/prefetch.json"
## Only plain asset files are read on threads: no scripts, no scenes with scripts.
const EXTENSIONS: PackedStringArray = ["png", "webp", "jpg", "jpeg", "glb", "gltf", "ogg", "wav", "mp3", "gdshader", "ctex"]
## How long after the reveal the held files are kept (the first seconds' late loads still find them).
const HOLD_SECONDS: float = 3.0
## A request list is cut here: more threads' work than a load lasts helps nobody.
const MAX_FILES: int = 2500

static var _lists: Dictionary = {}
static var _read: bool = false
static var _pending: Array[String] = []
static var _held: Array[Resource] = []
static var _area: String = ""
static var _asked: int = 0
static var _started_usec: int = 0
## For tests: what the last `start` asked for.
static var last_asked: int = 0
static var last_area: String = ""


static func lists() -> Dictionary:
	if not _read:
		_read = true
		if FileAccess.file_exists(PATH):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
			if parsed is Dictionary:
				_lists = parsed as Dictionary
	return _lists


## The paths recorded for `area` ("" or an unknown area: none).
static func paths_for(area: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for path: Variant in lists().get(area, []) as Array:
		result.append(str(path))
	return result


static func allowed(path: String) -> bool:
	return path.begins_with("res://") and EXTENSIONS.has(path.get_extension().to_lower())


## Asks the loader threads for `area`'s files. Returns how many were asked for (the rest are in memory already, or gone).
static func start(area: String) -> int:
	last_area = area
	last_asked = 0
	if area.is_empty() or not SceneWarmup.threads_allowed() or OS.get_environment("WAYWARD_NO_PREFETCH") != "":
		return 0
	_collect(true)  # a journey that starts before the last one's files were handed over: take what has arrived, drop the rest
	_area = area
	_asked = 0
	_started_usec = Time.get_ticks_usec()
	for path: String in paths_for(area):
		if _asked >= MAX_FILES:
			break
		if not allowed(path) or ResourceLoader.has_cached(path) or not ResourceLoader.exists(path):
			continue
		if ResourceLoader.load_threaded_request(path) == OK:
			_pending.append(path)
			_asked += 1
	last_asked = _asked
	if _asked > 0:
		GameLog.info("load", "prefetch: %d file(s) of %s asked for on loader threads" % [_asked, area])
	return _asked


## Takes over every file that has arrived (they stay in memory while held). With `all`, the ones still loading are waited for by
## nobody: their request is finished when they are next looked at.
static func _collect(all: bool = false) -> void:
	for index: int in range(_pending.size() - 1, -1, -1):
		var path: String = _pending[index]
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS and not all:
			continue
		if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			var resource: Resource = ResourceLoader.load_threaded_get(path)  # in progress: waits for this one file
			if resource != null:
				_held.append(resource)
		_pending.remove_at(index)


## Called every frame by SceneManager while files are pending or held.
static func tick() -> void:
	if not _pending.is_empty():
		_collect()
		if _pending.is_empty() and _asked > 0:
			GameLog.info("load", "prefetch: the %d file(s) of %s arrived in %.0f ms" % [_asked, _area, float(Time.get_ticks_usec() - _started_usec) / 1000.0])


static func pending() -> int:
	return _pending.size()


static func held() -> int:
	return _held.size()


static func busy() -> bool:
	return not _pending.is_empty() or not _held.is_empty()


## The scene is up and holds what it uses: the prefetch lets go of its copies.
static func release() -> void:
	_collect(true)
	_held.clear()
