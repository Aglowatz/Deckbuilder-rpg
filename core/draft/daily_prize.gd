class_name DailyPrize
extends RefCounted
## Nov 29 (the owner): the Draft of the Day pays its prize once per day (better than a Classic Draft: `DraftRules.daily_percent`,
## `daily_extra_pack`). Nov 29 night (the owner): the prize is paid only for a WINNING run (three wins), and only that run claims
## the day; a run that falls short keeps the purse of its wins and the player may try again that day. After the claim, every run
## that day can be played and pays nothing.
##
## "A day" is the local calendar day of the system clock, as a day number (days since 1970). The game has no other daily system and
## no server, so the guard is the simplest safe rule:
##   - the record lives in an account file beside the saves (`path`), one entry per campaign, so loading an older save of the same
##     campaign cannot bring the prize back; the campaign's own save keeps the day too (`save_day`), so deleting the file cannot;
##   - the file also remembers the LATEST day any prize was ever claimed on (`high_day`). A prize is due only when today is after
##     the campaign's last claim AND not before that latest day. Setting the clock back therefore pays nothing, and setting it
##     forward to claim early locks every campaign's prize until the real date has passed the day that was claimed.
## What it cannot stop: a player who moves the clock forward one more day for every prize and never comes back.
## Tests redirect `path`; writing is skipped when the session's saving is off, like FeatAccount.

const VERSION: int = 1
const SECONDS_PER_DAY: int = 86400

static var path: String = "user://daily_account.json"
static var _loaded: bool = false
static var _claims: Dictionary = {}
static var _high_day: int = 0


## Forgets the in-memory record (tests; a changed `path`).
static func reset() -> void:
	_loaded = false
	_claims = {}
	_high_day = 0


## The day number of a calendar date ({"year", "month", "day"}; empty: today by the system clock).
static func day_number(date: Dictionary = {}) -> int:
	var day: Dictionary = date if not date.is_empty() else Time.get_date_dict_from_system()
	var midnight: Dictionary = {"year": int(day.get("year", 1970)), "month": int(day.get("month", 1)), "day": int(day.get("day", 1)), "hour": 0, "minute": 0, "second": 0}
	return int(Time.get_unix_time_from_datetime_dict(midnight) / SECONDS_PER_DAY)


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_claims = {}
	_high_day = 0
	if not FileAccess.file_exists(SaveGuard.safe(path)):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveGuard.safe(path)))
	if not (parsed is Dictionary):
		return
	_high_day = int((parsed as Dictionary).get("high_day", 0))
	if (parsed as Dictionary).get("claims") is Dictionary:
		for key: Variant in ((parsed as Dictionary)["claims"] as Dictionary).keys():
			_claims[str(key)] = int(((parsed as Dictionary)["claims"] as Dictionary)[key])


## The last day `campaign` was paid (0: never): the later of the account file's entry and the day its own save remembers.
static func last_claim(campaign: int, save_day: int = 0) -> int:
	_load()
	return maxi(int(_claims.get(str(campaign), 0)), save_day)


## The latest day any campaign was paid on.
static func high_day() -> int:
	_load()
	return _high_day


## True when today's prize is still due for `campaign`.
static func available(campaign: int, today: int, save_day: int = 0) -> bool:
	_load()
	return today > last_claim(campaign, save_day) and today >= maxi(_high_day, save_day)


## True when today's prize was paid, or is locked by the clock rule (the menu shows "Today's prize claimed").
static func claimed(campaign: int, today: int, save_day: int = 0) -> bool:
	return not available(campaign, today, save_day)


## Marks today's prize as paid for `campaign`. False (and nothing recorded) when it is not due. `enabled` false keeps the record in
## memory only (a session with saving off).
static func claim(campaign: int, today: int, save_day: int = 0, enabled: bool = true) -> bool:
	if not available(campaign, today, save_day):
		return false
	_claims[str(campaign)] = today
	_high_day = maxi(_high_day, today)
	if enabled:
		_save()
	return true


static func _save() -> void:
	var dir: String = SaveGuard.safe(path).get_base_dir()
	if not dir.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var file: FileAccess = FileAccess.open(SaveGuard.safe(path), FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({"version": VERSION, "high_day": _high_day, "claims": _claims}, "\t"))
	file.close()
