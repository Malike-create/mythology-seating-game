class_name BalanceLoader
extends RefCounted

## Loads and validates the balance CSVs of one directory (docs/balance.md
## sections 2-3). Plain class: does not depend on the BalanceDB autoload.
## Every error of every file is collected in one run.

const DEFAULT_DIR: String = "res://balance/"
const CONFIG_FILE: String = "config.csv"
const TRAITS_FILE: String = "traits.csv"
const CREATURES_FILE: String = "creatures.csv"
const RELATIONSHIPS_FILE: String = "relationships.csv"
const LEVELS_FILE: String = "levels.csv"
## `balance_dir` may be a res:// path or an absolute OS path.
## A file that fails structurally (missing, empty, bad header) makes the files
## that depend on it unverifiable: they are skipped with one summary line
## instead of producing a cascade of follow-up errors.
func load_balance(balance_dir: String = DEFAULT_DIR) -> BalanceLoadResult:
	var directory: String = balance_dir.replace("\\", "/")
	var result: BalanceLoadResult = BalanceLoadResult.new()
	result.balance_dir = directory
	var readers: Array[BalanceCsvReader] = []

	var config_reader: BalanceCsvReader = _read(directory, CONFIG_FILE, readers)
	result.config = BalanceConfigParser.new().parse(config_reader)

	var traits_reader: BalanceCsvReader = _read(directory, TRAITS_FILE, readers)
	result.traits = BalanceTraitsParser.new().parse(traits_reader)

	var creatures_reader: BalanceCsvReader = _read(directory, CREATURES_FILE, readers)
	result.creatures = BalanceCreaturesParser.new().parse(
		creatures_reader, result.traits, traits_reader.is_usable
	)

	var skipped: PackedStringArray = PackedStringArray()
	if not traits_reader.is_usable:
		skipped.append("trait cross-checks in " + CREATURES_FILE)
	if creatures_reader.is_usable:
		var relationships_reader: BalanceCsvReader = _read(directory, RELATIONSHIPS_FILE, readers)
		BalanceRelationshipsParser.new().parse(relationships_reader, result.creatures, result.config)
		var levels_reader: BalanceCsvReader = _read(directory, LEVELS_FILE, readers)
		var levels_parser: BalanceLevelsParser = BalanceLevelsParser.new()
		result.levels = levels_parser.parse(levels_reader, result.creatures)
		result.level_statuses = levels_parser.level_statuses
	else:
		skipped.append_array([RELATIONSHIPS_FILE, LEVELS_FILE])

	for reader: BalanceCsvReader in readers:
		result.errors.append_array(_sorted_by_line(reader.errors))
	if not skipped.is_empty():
		result.errors.append("balance: skipped %s because an upstream file has structural errors" % ", ".join(skipped))
	return result


## Orders one file's errors by line, keeping discovery order within a line.
func _sorted_by_line(errors: PackedStringArray) -> PackedStringArray:
	var entries: Array[Array] = []
	for index: int in errors.size():
		entries.append([errors[index].get_slice(":", 1).to_int(), index, errors[index]])
	entries.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var sorted: PackedStringArray = PackedStringArray()
	for entry: Array in entries:
		sorted.append(entry[2])
	return sorted


func _read(directory: String, file_name: String, readers: Array[BalanceCsvReader]) -> BalanceCsvReader:
	var reader: BalanceCsvReader = BalanceCsvReader.new()
	reader.read(directory.path_join(file_name), file_name)
	readers.append(reader)
	return reader
