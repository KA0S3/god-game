class_name WorldClock
extends RefCounted

signal tick(minute: int)

const REAL_SECONDS_PER_MINUTE := 0.625
const MINUTES_PER_DAY := 1440
const DAYS_PER_SEASON := 30
const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]
const MAX_TICKS_PER_STEP := 32

var minute: int = 8 * 60
var speed: int = 1
var _accumulator: float

func advance(seconds: float) -> void:
	_accumulator += seconds * speed
	var steps := 0
	while speed > 0 and _accumulator >= REAL_SECONDS_PER_MINUTE and steps < MAX_TICKS_PER_STEP:
		_accumulator -= REAL_SECONDS_PER_MINUTE
		minute += 1
		steps += 1
		tick.emit(minute)

func reset(to_minute: int) -> void:
	minute = to_minute
	speed = 1
	_accumulator = 0.0

func display() -> String:
	var day := floori(float(minute) / MINUTES_PER_DAY)
	var season := floori(float(day) / DAYS_PER_SEASON)
	var year := floori(float(season) / SEASONS.size()) + 1
	var day_minute := minute % MINUTES_PER_DAY
	return "Year %d · %s %d · %02d:%02d" % [
		year, SEASONS[season % SEASONS.size()], day % DAYS_PER_SEASON + 1,
		floori(float(day_minute) / 60), day_minute % 60]
