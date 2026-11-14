extends SceneTree

## Headless balance tester. Step 1 stub: load + validate only.
## Run:
##   godot --headless --path . --script res://tools/balance_tester.gd -- [--validate-only] [--balance-dir <path>]
## <path> = res:// path or absolute OS path. Exit code 1 on load errors.

const ARG_VALIDATE_ONLY: String = "--validate-only"
const ARG_BALANCE_DIR: String = "--balance-dir"


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var validate_only: bool = false
	var balance_dir: String = BalanceLoader.DEFAULT_DIR
	var index: int = 0
	while index < args.size():
		var arg: String = args[index]
		if arg == ARG_VALIDATE_ONLY:
			validate_only = true
		elif arg == ARG_BALANCE_DIR and index + 1 < args.size():
			index += 1
			balance_dir = args[index]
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
	if result.has_errors():
		quit(1)
		return
	if not validate_only:
		print("level evaluation not implemented yet (step 5)")
	quit(0)
