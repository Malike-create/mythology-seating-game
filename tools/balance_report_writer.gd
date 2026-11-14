class_name BalanceReportWriter
extends RefCounted

## Builds and writes level_report.csv and roster_report.csv (ASCII, `,`).
## Columns are documented at the top of tools/balance_tester.gd.

const LEVEL_REPORT: String = "level_report.csv"
const ROSTER_REPORT: String = "roster_report.csv"
const LEVEL_COLUMNS: String = "level_id,host,seats,wrap_around,arrangements,unique,pass,pass_unique,best_total,worst_total,best_total_no_critical,min_critical,max_critical,uses_non_approved,result"
const ROSTER_COLUMNS: String = "creature_id,category,status,friends,critical_enemies,meets_target"
## D-032: friend = score before traits >= this toward the other creature.
const FRIEND_MIN_SCORE: int = 2
const TARGET_FRIENDS: int = 2
const TARGET_CRITICAL_ENEMIES: int = 1


func level_report_text(all_stats: Array[BalanceLevelStats]) -> String:
	var lines: PackedStringArray = PackedStringArray([LEVEL_COLUMNS])
	for stats: BalanceLevelStats in all_stats:
		var level: LevelData = stats.level
		if stats.result == "error":
			lines.append(",".join([
				level.id, level.host.id, level.seat_count, 1 if level.wrap_around else 0,
				"", "", "", "", "", "", "", "", "", 1 if stats.uses_non_approved else 0, "error",
			]))
			continue
		var no_critical: String = "" if stats.best_total_no_critical == null else str(stats.best_total_no_critical)
		lines.append(",".join([
			level.id, level.host.id, level.seat_count, 1 if level.wrap_around else 0,
			stats.raw, stats.unique, stats.pass_raw, stats.pass_unique,
			stats.best_total, stats.worst_total, no_critical,
			stats.min_critical, stats.max_critical,
			1 if stats.uses_non_approved else 0, stats.result,
		]))
	return "\n".join(lines) + "\n"


func roster_report_text(creatures: Dictionary[String, RosterCreatureData], config: BalanceConfig) -> String:
	var calculator: RelationshipCalculator = RelationshipCalculator.new(config)
	var lines: PackedStringArray = PackedStringArray([ROSTER_COLUMNS])
	for id: String in creatures:
		var creature: RosterCreatureData = creatures[id]
		var friends: int = 0
		var enemies: int = 0
		for other_id: String in creatures:
			if other_id == id:
				continue
			var pair: RelationshipPairResult = calculator.evaluate_pair(creature, creatures[other_id])
			if pair.first_to_second.score_before_abilities >= FRIEND_MIN_SCORE:
				friends += 1
			if pair.has_critical_conflict():
				enemies += 1
		var meets: bool = friends >= TARGET_FRIENDS and enemies >= TARGET_CRITICAL_ENEMIES
		lines.append(",".join([
			id, BalanceConfig.CATEGORY_NAMES[creature.category], creature.status,
			friends, enemies, 1 if meets else 0,
		]))
	return "\n".join(lines) + "\n"


## Returns an error text, or "" on success.
func write(directory: String, file_name: String, text: String) -> String:
	var path: String = directory.path_join(file_name)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "cannot write %s (error %d)" % [path, FileAccess.get_open_error()]
	file.store_string(text)
	file.close()
	return ""
