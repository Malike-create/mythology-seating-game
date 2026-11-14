class_name BalanceLoadResult
extends RefCounted

## Output of BalanceLoader.load_balance(). Content is only trustworthy when
## has_errors() is false (all-or-nothing is applied by the consumer).

var balance_dir: String = ""
var config: BalanceConfig = BalanceConfig.defaults()
var traits: Dictionary[String, TraitData] = {}
var creatures: Dictionary[String, RosterCreatureData] = {}
## Sorted by the `order` column.
var levels: Array[LevelData] = []
## Level id -> unverified | verified | rejected.
var level_statuses: Dictionary[String, StringName] = {}
## Every error as "file:line: message".
var errors: PackedStringArray = PackedStringArray()


func has_errors() -> bool:
	return not errors.is_empty()
