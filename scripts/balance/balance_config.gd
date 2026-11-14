class_name BalanceConfig
extends RefCounted

## Formula numbers from balance/config.csv (docs/balance.md section 3.1).
## defaults() returns the numbers that are hard-coded in the domain today,
## so code without a loaded balance behaves exactly as before.

## Index == CreatureData.Category (GOOD, NEUTRAL, EVIL).
const CATEGORY_NAMES: PackedStringArray = ["good", "neutral", "evil"]

const KEY_CATEGORY_PREFIX: String = "category_score."
const KEY_LIKE: String = "attitude.like"
const KEY_DISLIKE: String = "attitude.dislike"
const KEY_TOLERATE: String = "attitude.tolerate"
const KEY_CRITICAL: String = "critical.threshold"
const KEY_HAPPY_MIN: String = "emotion.happy_min"
const KEY_CONTENT_MIN: String = "emotion.content_min"
const KEY_NEUTRAL_MIN: String = "emotion.neutral_min"

## Directed category scores, index = observer * 3 + target.
var category_scores: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var attitude_like: int = 0
var attitude_dislike: int = 0
## For TOLERATE the score before abilities is set to this value.
var attitude_tolerate: int = 0
## A direction is critical if score before abilities <= this (D-003).
var critical_threshold: int = 0
var emotion_happy_min: int = 0
var emotion_content_min: int = 0
var emotion_neutral_min: int = 0


## Today's hard-coded numbers (relationship_calculator.gd, seat_slot.gd).
static func defaults() -> BalanceConfig:
	var config: BalanceConfig = BalanceConfig.new()
	config.category_scores = [2, 1, -2, 1, 1, 0, -2, 0, 2]
	config.attitude_like = 1
	config.attitude_dislike = -2
	config.attitude_tolerate = 0
	config.critical_threshold = -4
	config.emotion_happy_min = 3
	config.emotion_content_min = 1
	config.emotion_neutral_min = 0
	return config


## Every key config.csv must contain, in file order.
static func required_keys() -> PackedStringArray:
	var keys: PackedStringArray = PackedStringArray()
	for observer: String in CATEGORY_NAMES:
		for target: String in CATEGORY_NAMES:
			keys.append(KEY_CATEGORY_PREFIX + observer + "." + target)
	keys.append_array([
		KEY_LIKE, KEY_DISLIKE, KEY_TOLERATE, KEY_CRITICAL,
		KEY_HAPPY_MIN, KEY_CONTENT_MIN, KEY_NEUTRAL_MIN,
	])
	return keys


func get_category_score(observer_category: int, target_category: int) -> int:
	return category_scores[observer_category * 3 + target_category]


## Returns false for an unknown key.
func set_value(key: String, value: int) -> bool:
	if key.begins_with(KEY_CATEGORY_PREFIX):
		var parts: PackedStringArray = key.trim_prefix(KEY_CATEGORY_PREFIX).split(".")
		if parts.size() != 2:
			return false
		var observer: int = CATEGORY_NAMES.find(parts[0])
		var target: int = CATEGORY_NAMES.find(parts[1])
		if observer < 0 or target < 0:
			return false
		category_scores[observer * 3 + target] = value
		return true
	match key:
		KEY_LIKE:
			attitude_like = value
		KEY_DISLIKE:
			attitude_dislike = value
		KEY_TOLERATE:
			attitude_tolerate = value
		KEY_CRITICAL:
			critical_threshold = value
		KEY_HAPPY_MIN:
			emotion_happy_min = value
		KEY_CONTENT_MIN:
			emotion_content_min = value
		KEY_NEUTRAL_MIN:
			emotion_neutral_min = value
		_:
			return false
	return true
