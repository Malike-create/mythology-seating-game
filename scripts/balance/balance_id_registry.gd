class_name BalanceIdRegistry
extends RefCounted

## Remembers the first line of every id/key seen in one file and reports
## duplicates, so parsers share one duplicate check.

var _lines: Dictionary[String, int] = {}


## True when `id` is new. Otherwise reports "duplicate <label> '<id>'" on
## the row and returns false.
func register(reader: BalanceCsvReader, row: int, id: String, label: String) -> bool:
	if _lines.has(id):
		reader.row_error(row, "duplicate %s '%s' (first on line %d)" % [label, id, _lines[id]])
		return false
	_lines[id] = reader.row_lines[row]
	return true


func has(id: String) -> bool:
	return _lines.has(id)


## Line of the first occurrence, or `fallback` when unseen.
func line_of(id: String, fallback: int) -> int:
	return _lines.get(id, fallback)
