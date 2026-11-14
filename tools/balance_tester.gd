extends SceneTree

## Headless balance tester (spec docs/specs/balance_loader.md section 6).
## Loads balance/*.csv, brute-forces every level with the game's domain code
## and writes two committed reports next to the CSVs.
## Run:
##   godot --headless --path . --script res://tools/balance_tester.gd -- [options]
## Options:
##   --validate-only       load and validate, run no level, write no report
##   --level <id>          run one level; prints only, writes no report
##   --balance-dir <path>  res:// path or absolute OS path (default res://balance/);
##                         reports are written into that same folder
##   --verify-symmetry     also evaluate every raw arrangement (levels up to 8
##                         seats) and compare with the symmetry shortcut
## Exit code: 1 on load errors (nothing is run or written), else 0
## (failing levels are reported, not fatal).
##
## level_report.csv columns (one row per level, levels.csv order):
##   level_id, host, seats, wrap_around, arrangements (raw), unique (after
##   symmetry), pass (raw), pass_unique, best_total, worst_total,
##   best_total_no_critical (empty if every arrangement has a critical pair),
##   min_critical, max_critical, uses_non_approved (1 = a creature is not
##   `approved`), result = ok | unsolvable | too_easy (pass_unique >= 50% of
##   unique) | error (more than 10 seats; numeric columns empty).
## roster_report.csv columns (one row per creature, creatures.csv order):
##   creature_id, category, status, friends (other creatures whose score
##   creature -> other before traits is >= +2, D-032), critical_enemies (other
##   creatures forming a critical pair with it in either direction),
##   meets_target (1 if friends >= 2 and critical_enemies >= 1).

const ARG_VALIDATE_ONLY: String = "--validate-only"
const ARG_BALANCE_DIR: String = "--balance-dir"
const ARG_LEVEL: String = "--level"
const ARG_VERIFY_SYMMETRY: String = "--verify-symmetry"
const MAX_VERIFY_SEATS: int = 8


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var validate_only: bool = false
	var verify_symmetry: bool = false
	var only_level: String = ""
	var balance_dir: String = BalanceLoader.DEFAULT_DIR
	var index: int = 0
	while index < args.size():
		var arg: String = args[index]
		if arg == ARG_VALIDATE_ONLY:
			validate_only = true
		elif arg == ARG_VERIFY_SYMMETRY:
			verify_symmetry = true
		elif arg == ARG_BALANCE_DIR and index + 1 < args.size():
			index += 1
			balance_dir = args[index]
		elif arg == ARG_LEVEL and index + 1 < args.size():
			index += 1
			only_level = args[index]
		else:
			printerr("balance_tester: unknown or incomplete argument '%s'" % arg)
			quit(1)
			return
		index += 1

	var result: BalanceLoadResult = BalanceLoader.new().load_balance(balance_dir)
	print("Balance dir: %s" % result.balance_dir)
	print("Loaded: %d creatures, %d traits, %d levels" % [
		result.creatures.size(), result.traits.size(), result.levels.size(),
	])
	print("Errors: %d" % result.errors.size())
	for error: String in result.errors:
		print("  " + error)
	# Critic requirement: no level runs and no report on a broken balance.
	if result.has_errors():
		quit(1)
		return
	if validate_only:
		quit(0)
		return
	if only_level != "" and _find_level(result, only_level) == null:
		printerr("balance_tester: no level '%s' in levels.csv" % only_level)
		quit(1)
		return
	quit(_run(result, only_level, verify_symmetry))


func _find_level(result: BalanceLoadResult, level_id: String) -> LevelData:
	for level: LevelData in result.levels:
		if level.id == level_id:
			return level
	return null


## Returns the exit code.
func _run(result: BalanceLoadResult, only_level: String, verify_symmetry: bool) -> int:
	var started: int = Time.get_ticks_msec()
	var evaluator: BalanceLevelEvaluator = BalanceLevelEvaluator.new(result.config)
	var all_stats: Array[BalanceLevelStats] = []
	for level: LevelData in result.levels:
		if only_level != "" and level.id != only_level:
			continue
		var check_raw: bool = verify_symmetry and level.creatures.size() <= MAX_VERIFY_SEATS
		var level_started: int = Time.get_ticks_msec()
		var stats: BalanceLevelStats = evaluator.evaluate(level, check_raw)
		print("  %s: %d s" % [level.id, (Time.get_ticks_msec() - level_started) / 1000])
		all_stats.append(stats)
	_print_table(all_stats)
	if verify_symmetry:
		for stats: BalanceLevelStats in all_stats:
			if not stats.symmetry_ok:
				printerr("balance_tester: symmetry check FAILED for %s" % stats.level.id)
				return 1
		print("Symmetry check: raw brute force matches the shortcut (levels up to %d seats)" % MAX_VERIFY_SEATS)
	if only_level == "":
		var failure: String = _write_reports(result, all_stats)
		if failure != "":
			printerr("balance_tester: " + failure)
			return 1
	else:
		print("--level given: reports not written")
	print("Done in %.1f s" % [(Time.get_ticks_msec() - started) / 1000.0])
	return 0


func _write_reports(result: BalanceLoadResult, all_stats: Array[BalanceLevelStats]) -> String:
	var writer: BalanceReportWriter = BalanceReportWriter.new()
	var directory: String = result.balance_dir
	var failure: String = writer.write(directory, BalanceReportWriter.LEVEL_REPORT, writer.level_report_text(all_stats))
	if failure == "":
		failure = writer.write(
			directory, BalanceReportWriter.ROSTER_REPORT,
			writer.roster_report_text(result.creatures, result.config)
		)
	if failure == "":
		print("Reports written to %s" % directory)
	return failure


func _print_table(all_stats: Array[BalanceLevelStats]) -> void:
	print("")
	print("%-10s %-15s %5s %4s %9s %8s %9s %11s %6s %6s %6s %7s  %s" % [
		"level", "host", "seats", "wrap", "raw", "unique", "pass_raw", "pass_unique",
		"best", "worst", "bestNC", "crit", "result",
	])
	for stats: BalanceLevelStats in all_stats:
		var level: LevelData = stats.level
		if stats.result == "error":
			print("%-10s %-15s %5d %4d  error: %s" % [
				level.id, level.host.id, level.seat_count, 1 if level.wrap_around else 0, stats.note,
			])
			continue
		print("%-10s %-15s %5d %4d %9d %8d %9d %11d %6d %6d %6s %3d-%-3d  %s%s" % [
			level.id, level.host.id, level.seat_count, 1 if level.wrap_around else 0,
			stats.raw, stats.unique, stats.pass_raw, stats.pass_unique,
			stats.best_total, stats.worst_total,
			"-" if stats.best_total_no_critical == null else str(stats.best_total_no_critical),
			stats.min_critical, stats.max_critical, stats.result,
			"  (non-approved creatures)" if stats.uses_non_approved else "",
		])
	print("")
