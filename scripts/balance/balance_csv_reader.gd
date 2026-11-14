class_name BalanceCsvReader
extends RefCounted

## Reads one balance CSV following the contract in docs/balance.md section 2
## and offers typed cell getters that validate and record errors.
## Errors are "file:line: message"; line = 1-based physical line,
## LINE_FILE (0) = the error concerns the whole file.

const LINE_FILE: int = 0

var file_name: String = ""
var columns: PackedStringArray = PackedStringArray()
var header_line: int = 0
## Each row maps column name -> trimmed cell text.
var rows: Array[Dictionary] = []
var row_lines: PackedInt32Array = PackedInt32Array()
var errors: PackedStringArray = PackedStringArray()
## False when the file is missing or has no header line.
var is_readable: bool = false
## True after begin(): readable and every required column present.
var is_usable: bool = false

var _id_regex: RegEx = RegEx.create_from_string("^[a-z][a-z0-9_]*$")
var _key_regex: RegEx = RegEx.create_from_string("^[a-z][a-z0-9_.]*$")
var _int_regex: RegEx = RegEx.create_from_string("^-?[0-9]+$")
var _non_ascii_regex: RegEx = RegEx.create_from_string("[^\\x00-\\x7F]")


func read(path: String, label: String) -> bool:
	file_name = label
	if not FileAccess.file_exists(path):
		add_error(LINE_FILE, "file not found: " + path)
		return false
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() >= 3 and bytes[0] == 0xEF and bytes[1] == 0xBB and bytes[2] == 0xBF:
		bytes = bytes.slice(3)
	var lines: PackedStringArray = bytes.get_string_from_utf8().split("\n")
	var delimiter: String = ""
	for index: int in lines.size():
		var line_number: int = index + 1
		var text: String = lines[index].trim_suffix("\r")
		if _non_ascii_regex.search(text) != null:
			add_error(line_number, "non-ASCII character in line")
		if delimiter == "":
			if text.strip_edges() == "":
				continue
			delimiter = ";" if text.contains(";") else ","
			header_line = line_number
			_read_header(text, delimiter)
		elif text.replace(delimiter, "").strip_edges() != "":
			_read_row(text, delimiter, line_number)
	if delimiter == "":
		add_error(LINE_FILE, "file is empty (no header line)")
		return false
	is_readable = true
	return true


## Parser entry guard: reports missing/unknown columns. False if the file is
## unreadable or a column is missing (rows are then not parsed and the loader
## skips the files that depend on this one).
func begin(expected: PackedStringArray) -> bool:
	is_usable = is_readable
	for column: String in expected if is_readable else PackedStringArray():
		if not columns.has(column):
			add_error(header_line, "missing column '%s'" % column)
			is_usable = false
	for column: String in columns:
		if not expected.has(column):
			add_error(header_line, "unknown column '%s'" % column)
	return is_usable


func add_error(line: int, message: String) -> void:
	errors.append("%s:%d: %s" % [file_name, line, message])


func row_error(row: int, message: String) -> void:
	add_error(row_lines[row], message)


func cell(row: int, column: String) -> String:
	return String(rows[row].get(column, ""))


func is_valid_id(text: String) -> bool:
	return _id_regex.search(text) != null


func get_id(row: int, column: String, required: bool) -> String:
	return _get_matching(row, column, required, _id_regex, "id")


func get_key(row: int, column: String, required: bool) -> String:
	return _get_matching(row, column, required, _key_regex, "key")


## Returns "" when empty or not in `allowed`.
func get_enum(row: int, column: String, allowed: PackedStringArray, required: bool) -> String:
	var value: String = cell(row, column)
	if _is_unset(row, column, value, required):
		return ""
	if not allowed.has(value):
		row_error(row, "column '%s': '%s' is not one of %s" % [column, value, "|".join(allowed)])
		return ""
	return value


## Returns an int, or null when empty or invalid.
func get_int(row: int, column: String, required: bool) -> Variant:
	var value: String = cell(row, column)
	if _is_unset(row, column, value, required):
		return null
	if _int_regex.search(value) == null:
		row_error(row, "column '%s': '%s' is not an integer" % [column, value])
		return null
	return value.to_int()


## Returns a bool, or null when empty or invalid. Always required.
func get_bool(row: int, column: String) -> Variant:
	var value: String = cell(row, column)
	if value == "0" or value == "1":
		return value == "1"
	if not _is_unset(row, column, value, true):
		row_error(row, "column '%s': '%s' is not a boolean (0 or 1)" % [column, value])
	return null


## Required `|`-separated list of ids without duplicates.
func get_id_list(row: int, column: String) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	var value: String = cell(row, column)
	if _is_unset(row, column, value, true):
		return result
	for item: String in value.split("|"):
		if not is_valid_id(item):
			row_error(row, "column '%s': '%s' is not a valid id" % [column, item])
		elif result.has(item):
			row_error(row, "column '%s': duplicate id '%s'" % [column, item])
		else:
			result.append(item)
	return result


## Returns a res:// path that exists, or "" when empty or invalid.
func get_res_path(row: int, column: String, required: bool) -> String:
	var value: String = cell(row, column)
	if _is_unset(row, column, value, required):
		return ""
	if not value.begins_with("res://") or not ResourceLoader.exists(value):
		row_error(row, "column '%s': '%s' is not an existing res:// path" % [column, value])
		return ""
	return value


func _get_matching(row: int, column: String, required: bool, regex: RegEx, kind: String) -> String:
	var value: String = cell(row, column)
	if _is_unset(row, column, value, required):
		return ""
	if regex.search(value) == null:
		row_error(row, "column '%s': '%s' is not a valid %s" % [column, value, kind])
		return ""
	return value


## True when the cell is empty; reports it when the column is required.
func _is_unset(row: int, column: String, value: String, required: bool) -> bool:
	if value != "":
		return false
	if required:
		row_error(row, "column '%s' is required" % column)
	return true


func _read_header(text: String, delimiter: String) -> void:
	for raw: String in text.split(delimiter):
		var column: String = raw.strip_edges()
		if not is_valid_id(column):
			add_error(header_line, "invalid column name '%s'" % column)
		elif columns.has(column):
			add_error(header_line, "duplicate column '%s'" % column)
		columns.append(column)


func _read_row(text: String, delimiter: String, line_number: int) -> void:
	var cells: PackedStringArray = text.split(delimiter)
	if cells.size() != columns.size():
		add_error(line_number, "expected %d cells, found %d" % [columns.size(), cells.size()])
		return
	var row: Dictionary = {}
	for index: int in cells.size():
		var value: String = cells[index].strip_edges()
		if value.contains("\""):
			add_error(line_number, "column '%s': quotes are not allowed" % columns[index])
		elif value.contains(";") or value.contains(","):
			add_error(line_number, "column '%s': cell contains ';' or ','" % columns[index])
		row[columns[index]] = value
	rows.append(row)
	row_lines.append(line_number)
