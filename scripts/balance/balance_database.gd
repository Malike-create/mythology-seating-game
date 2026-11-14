extends Node

## Autoload `BalanceDB`: loads res://balance/ once at startup.
## All-or-nothing: if any error exists, no roster content is exposed, every
## error is reported with push_error, and the game continues with prototype
## content and BalanceConfig.defaults().

var _result: BalanceLoadResult = null
var _errors: PackedStringArray = PackedStringArray()
var _default_config: BalanceConfig = null


func _ready() -> void:
	var result: BalanceLoadResult = BalanceLoader.new().load_balance(BalanceLoader.DEFAULT_DIR)
	_errors = result.errors
	if result.has_errors():
		for error: String in _errors:
			push_error("BalanceDB: " + error)
		_result = null
		return
	_result = result


func is_loaded() -> bool:
	return _result != null


func get_config() -> BalanceConfig:
	if _result != null:
		return _result.config
	if _default_config == null:
		_default_config = BalanceConfig.defaults()
	return _default_config


## Null when the id is unknown or nothing is loaded.
func get_creature(id: StringName) -> RosterCreatureData:
	if _result == null:
		return null
	return _result.creatures.get(String(id), null) as RosterCreatureData


## Levels sorted by `order`; empty when nothing is loaded.
func get_levels() -> Array[LevelData]:
	if _result == null:
		return []
	return _result.levels.duplicate()


func has_errors() -> bool:
	return not _errors.is_empty()


func get_errors() -> PackedStringArray:
	return _errors.duplicate()
