class_name BalanceLevelEvaluator
extends RefCounted

## Brute-forces one level with the game's own domain code
## (HappinessCalculator built from the loaded config + HostObjectiveEvaluator).
## Results are per distinct arrangement; raw counts are multiplied by the
## symmetry factor (a mirror / rotation never changes score or conflicts).

var _calculator: HappinessCalculator
var _objective: HostObjectiveEvaluator = HostObjectiveEvaluator.new()


func _init(config: BalanceConfig) -> void:
	_calculator = HappinessCalculator.new(config)


## `check_raw` also evaluates every raw arrangement and compares its pass
## count with the symmetry shortcut (`stats.symmetry_ok`).
func evaluate(level: LevelData, check_raw: bool) -> BalanceLevelStats:
	var stats: BalanceLevelStats = BalanceLevelStats.new(level)
	stats.uses_non_approved = _uses_non_approved(level)
	var seats: int = level.creatures.size()
	if seats > ArrangementEnumerator.MAX_SEATS or seats != level.seat_count:
		stats.result = "error"
		stats.note = "%d seats: exhaustive search is limited to %d" % [seats, ArrangementEnumerator.MAX_SEATS]
		return stats
	stats.raw = ArrangementEnumerator.raw_count(seats)
	stats.unique = ArrangementEnumerator.unique_count(seats, level.wrap_around)
	var enumerator: ArrangementEnumerator = ArrangementEnumerator.new()
	enumerator.reset(seats, level.wrap_around)
	var table: Array[CreatureData] = []
	table.resize(seats)
	while enumerator.next():
		_fill(table, level, enumerator.current)
		stats.add(_evaluate(level, table))
	stats.finish(ArrangementEnumerator.symmetry_factor(seats, level.wrap_around))
	if check_raw:
		stats.symmetry_ok = _raw_pass_count(level, seats) == stats.pass_raw
	return stats


## [total happiness, critical pairs, passed 0/1]
func _evaluate(level: LevelData, table: Array[CreatureData]) -> Array[int]:
	var happiness: TableHappinessResult = _calculator.evaluate_table(table, level.wrap_around)
	var objective: HostObjectiveResult = _objective.evaluate(level, happiness)
	return [happiness.total_score, happiness.critical_pair_count, 1 if objective.passed else 0]


func _fill(table: Array[CreatureData], level: LevelData, order: PackedInt32Array) -> void:
	for seat: int in order.size():
		table[seat] = level.creatures[order[seat]]


## Every raw arrangement, no symmetry shortcut (verification only).
func _raw_pass_count(level: LevelData, seats: int) -> int:
	var order: PackedInt32Array = PackedInt32Array()
	order.resize(seats)
	for index: int in seats:
		order[index] = index
	var table: Array[CreatureData] = []
	table.resize(seats)
	var passed: int = 0
	for _step: int in ArrangementEnumerator.raw_count(seats):
		_fill(table, level, order)
		passed += _evaluate(level, table)[2]
		_next_permutation(order)
	return passed


func _next_permutation(order: PackedInt32Array) -> void:
	var pivot: int = order.size() - 2
	while pivot >= 0 and order[pivot] >= order[pivot + 1]:
		pivot -= 1
	if pivot < 0:
		return
	var swap_with: int = order.size() - 1
	while order[swap_with] <= order[pivot]:
		swap_with -= 1
	var held: int = order[pivot]
	order[pivot] = order[swap_with]
	order[swap_with] = held
	var low: int = pivot + 1
	var high: int = order.size() - 1
	while low < high:
		held = order[low]
		order[low] = order[high]
		order[high] = held
		low += 1
		high -= 1


func _uses_non_approved(level: LevelData) -> bool:
	for creature: CreatureData in level.creatures:
		var roster: RosterCreatureData = creature as RosterCreatureData
		if roster != null and roster.status != &"approved":
			return true
	return false
