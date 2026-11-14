class_name BalanceLevelStats
extends RefCounted

## Aggregated brute-force numbers of one level (a row of level_report.csv).

const TOO_EASY_SHARE: float = 0.5

var level: LevelData
var raw: int = 0
var unique: int = 0
var pass_raw: int = 0
var pass_unique: int = 0
var best_total: int = 0
var worst_total: int = 0
## Highest total among arrangements without critical pairs; null if none.
var best_total_no_critical: Variant = null
var min_critical: int = 0
var max_critical: int = 0
var uses_non_approved: bool = false
## ok | unsolvable | too_easy | error
var result: String = "ok"
var note: String = ""
## Set only by --verify-symmetry.
var symmetry_ok: bool = true

var _seen: int = 0


func _init(level_data: LevelData) -> void:
	level = level_data


## One distinct arrangement: [total, critical pairs, passed 0/1].
func add(evaluated: Array[int]) -> void:
	var total: int = evaluated[0]
	var critical: int = evaluated[1]
	if _seen == 0:
		best_total = total
		worst_total = total
		min_critical = critical
		max_critical = critical
	best_total = maxi(best_total, total)
	worst_total = mini(worst_total, total)
	min_critical = mini(min_critical, critical)
	max_critical = maxi(max_critical, critical)
	if critical == 0 and (best_total_no_critical == null or total > best_total_no_critical):
		best_total_no_critical = total
	pass_unique += evaluated[2]
	_seen += 1


func finish(symmetry_factor: int) -> void:
	pass_raw = pass_unique * symmetry_factor
	if pass_unique == 0:
		result = "unsolvable"
	elif float(pass_unique) >= TOO_EASY_SHARE * float(unique):
		result = "too_easy"
