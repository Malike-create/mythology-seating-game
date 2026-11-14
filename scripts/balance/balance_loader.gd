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
func load_balance(balance_dir: String = DEFAULT_DIR) -> BalanceLoadResult:
	var directory: String = balance_dir.replace("\\", "/")
	var result: BalanceLoadResult = BalanceLoadResult.new()
	result.balance_dir = directory

	var config_reader: BalanceCsvReader = _read(directory, CONFIG_FILE)
	result.config = BalanceConfigParser.new().parse(config_reader)

	var traits_reader: BalanceCsvReader = _read(directory, TRAITS_FILE)
	result.traits = BalanceTraitsParser.new().parse(traits_reader)

	var creatures_reader: BalanceCsvReader = _read(directory, CREATURES_FILE)
	result.creatures = BalanceCreaturesParser.new().parse(creatures_reader, result.traits)

	var relationships_reader: BalanceCsvReader = _read(directory, RELATIONSHIPS_FILE)
	BalanceRelationshipsParser.new().parse(relationships_reader, result.creatures, result.config)

	var levels_reader: BalanceCsvReader = _read(directory, LEVELS_FILE)
	var levels_parser: BalanceLevelsParser = BalanceLevelsParser.new()
	result.levels = levels_parser.parse(levels_reader, result.creatures)
	result.level_statuses = levels_parser.level_statuses

	for reader: BalanceCsvReader in [
		config_reader, traits_reader, creatures_reader,
		relationships_reader, levels_reader,
	]:
		result.errors.append_array(_sorted_by_line(reader.errors))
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


func _read(directory: String, file_name: String) -> BalanceCsvReader:
	var reader: BalanceCsvReader = BalanceCsvReader.new()
	reader.read(directory.path_join(file_name), file_name)
	return reader
