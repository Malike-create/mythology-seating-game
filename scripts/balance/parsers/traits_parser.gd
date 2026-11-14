class_name BalanceTraitsParser
extends RefCounted

## traits.csv -> Dictionary[trait id, TraitData] (docs/balance.md 3.3, 5).

const COLUMNS: PackedStringArray = [
	"id", "mechanic", "target", "good", "neutral", "evil", "amount",
	"name_key", "description_key", "status",
]
const CATEGORY_COLUMNS: PackedStringArray = ["good", "neutral", "evil"]
const STATUSES: PackedStringArray = ["draft", "approved", "needs_review"]


func parse(reader: BalanceCsvReader) -> Dictionary[String, TraitData]:
	var traits: Dictionary[String, TraitData] = {}
	if not reader.is_readable or not reader.require_columns(COLUMNS):
		return traits
	var id_lines: Dictionary[String, int] = {}
	for row: int in reader.rows.size():
		var id: String = reader.get_id(row, "id", true)
		var data: TraitData = TraitData.new()
		data.id = StringName(id)
		data.name_key = StringName(reader.get_key(row, "name_key", true))
		data.description_key = StringName(reader.get_key(row, "description_key", true))
		data.status = StringName(reader.get_enum(row, "status", STATUSES, true))
		var target: String = reader.get_enum(row, "target", TraitData.TARGET_NAMES, true)
		if target != "":
			data.target = TraitData.TARGET_NAMES.find(target) as TraitData.Target
		var mechanic: String = reader.get_enum(row, "mechanic", TraitData.MECHANIC_NAMES, true)
		if mechanic != "":
			data.mechanic = TraitData.MECHANIC_NAMES.find(mechanic) as TraitData.Mechanic
			_read_parameters(reader, row, data, mechanic)
			if data.mechanic == TraitData.Mechanic.SOFTEN_NEGATIVE and target == "neighbors":
				reader.row_error(row, "mechanic 'soften_negative' supports only target 'self'")
		if id == "":
			continue
		if id_lines.has(id):
			reader.row_error(row, "duplicate trait id '%s' (first on line %d)" % [id, id_lines[id]])
			continue
		id_lines[id] = reader.row_lines[row]
		traits[id] = data
	return traits


## A parameter cell is required by its mechanic and must be empty otherwise.
func _read_parameters(
	reader: BalanceCsvReader,
	row: int,
	data: TraitData,
	mechanic: String
) -> void:
	var uses_categories: bool = data.mechanic == TraitData.Mechanic.CATEGORY_MODIFIER
	for column: String in CATEGORY_COLUMNS:
		if uses_categories:
			var value: Variant = reader.get_int(row, column, true)
			if value != null:
				data.set(column, value)
		elif reader.cell(row, column) != "":
			reader.row_error(row, "column '%s' must be empty for mechanic '%s'" % [column, mechanic])
	if data.mechanic != TraitData.Mechanic.SOFTEN_NEGATIVE:
		if reader.cell(row, "amount") != "":
			reader.row_error(row, "column 'amount' must be empty for mechanic '%s'" % mechanic)
		return
	var amount: Variant = reader.get_int(row, "amount", true)
	if amount == null:
		return
	if amount <= 0:
		reader.row_error(row, "column 'amount' must be greater than 0")
		return
	data.amount = amount
