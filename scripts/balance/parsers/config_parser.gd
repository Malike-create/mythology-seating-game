class_name BalanceConfigParser
extends RefCounted

## config.csv -> BalanceConfig (docs/balance.md section 3.1).

const COLUMNS: PackedStringArray = ["key", "value"]


func parse(reader: BalanceCsvReader) -> BalanceConfig:
	var config: BalanceConfig = BalanceConfig.defaults()
	if not reader.is_readable or not reader.require_columns(COLUMNS):
		return config
	var required: PackedStringArray = BalanceConfig.required_keys()
	var key_lines: Dictionary[String, int] = {}
	for row: int in reader.rows.size():
		var key: String = reader.get_key(row, "key", true)
		var value: Variant = reader.get_int(row, "value", true)
		if key == "":
			continue
		if key_lines.has(key):
			reader.row_error(row, "duplicate key '%s' (first on line %d)" % [key, key_lines[key]])
			continue
		key_lines[key] = reader.row_lines[row]
		if not required.has(key):
			reader.row_error(row, "unknown key '%s'" % key)
		elif value != null:
			config.set_value(key, value)
	for key: String in required:
		if not key_lines.has(key):
			reader.add_error(BalanceCsvReader.LINE_FILE, "missing key '%s'" % key)
	_check_emotion_order(reader, config, key_lines)
	return config


## happy_min > content_min > neutral_min.
func _check_emotion_order(
	reader: BalanceCsvReader,
	config: BalanceConfig,
	key_lines: Dictionary[String, int]
) -> void:
	if config.emotion_happy_min <= config.emotion_content_min:
		reader.add_error(
			key_lines.get(BalanceConfig.KEY_HAPPY_MIN, BalanceCsvReader.LINE_FILE),
			"%s (%d) must be greater than %s (%d)" % [
				BalanceConfig.KEY_HAPPY_MIN, config.emotion_happy_min,
				BalanceConfig.KEY_CONTENT_MIN, config.emotion_content_min,
			]
		)
	if config.emotion_content_min <= config.emotion_neutral_min:
		reader.add_error(
			key_lines.get(BalanceConfig.KEY_CONTENT_MIN, BalanceCsvReader.LINE_FILE),
			"%s (%d) must be greater than %s (%d)" % [
				BalanceConfig.KEY_CONTENT_MIN, config.emotion_content_min,
				BalanceConfig.KEY_NEUTRAL_MIN, config.emotion_neutral_min,
			]
		)
