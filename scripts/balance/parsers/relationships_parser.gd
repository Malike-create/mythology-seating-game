class_name BalanceRelationshipsParser
extends RefCounted

## relationships.csv -> CreatureData.relationships (docs/balance.md 3.4).
## Row = observer, column = target. Modifiers come from config.csv.

const OBSERVER_COLUMN: String = "observer"
const ATTITUDES: PackedStringArray = ["like", "dislike", "tolerate"]


func parse(
	reader: BalanceCsvReader,
	creatures: Dictionary[String, RosterCreatureData],
	config: BalanceConfig
) -> void:
	if not reader.is_readable or not _check_header(reader, creatures):
		return
	var row_lines: Dictionary[String, int] = {}
	for row: int in reader.rows.size():
		var observer_id: String = reader.get_id(row, OBSERVER_COLUMN, true)
		if observer_id == "":
			continue
		if not creatures.has(observer_id):
			reader.row_error(row, "observer '%s' is not a creature in creatures.csv" % observer_id)
			continue
		if row_lines.has(observer_id):
			reader.row_error(row, "duplicate row for '%s' (first on line %d)" % [observer_id, row_lines[observer_id]])
			continue
		row_lines[observer_id] = reader.row_lines[row]
		_read_row(reader, row, creatures[observer_id], creatures, config)
	for id: String in creatures:
		if not row_lines.has(id):
			reader.add_error(BalanceCsvReader.LINE_FILE, "creature '%s' has no row" % id)


## Header = `observer` + every creature exactly once (duplicates are
## reported by the reader).
func _check_header(
	reader: BalanceCsvReader,
	creatures: Dictionary[String, RosterCreatureData]
) -> bool:
	if not reader.columns.has(OBSERVER_COLUMN):
		reader.add_error(reader.header_line, "missing column '%s'" % OBSERVER_COLUMN)
		return false
	for column: String in reader.columns:
		if column != OBSERVER_COLUMN and not creatures.has(column):
			reader.add_error(reader.header_line, "column '%s' is not a creature in creatures.csv" % column)
	for id: String in creatures:
		if not reader.columns.has(id):
			reader.add_error(reader.header_line, "missing column for creature '%s'" % id)
	return true


func _read_row(
	reader: BalanceCsvReader,
	row: int,
	observer: RosterCreatureData,
	creatures: Dictionary[String, RosterCreatureData],
	config: BalanceConfig
) -> void:
	for column: String in reader.columns:
		if column == OBSERVER_COLUMN or not creatures.has(column):
			continue
		var attitude: String = reader.get_enum(row, column, ATTITUDES, false)
		if attitude == "":
			continue
		if column == String(observer.id):
			reader.row_error(row, "diagonal cell ('%s' toward itself) must be empty" % column)
			continue
		observer.relationships.append(_make_relation(column, attitude, config))


func _make_relation(
	target_id: String,
	attitude: String,
	config: BalanceConfig
) -> CreatureRelationData:
	var relation: CreatureRelationData = CreatureRelationData.new()
	relation.target_creature_id = StringName(target_id)
	match attitude:
		"like":
			relation.attitude = CreatureRelationData.Attitude.LIKE
			relation.modifier = config.attitude_like
		"dislike":
			relation.attitude = CreatureRelationData.Attitude.DISLIKE
			relation.modifier = config.attitude_dislike
		"tolerate":
			# The score is *set* to config.attitude_tolerate by the calculator;
			# modifier stays 0 as for prototype TOLERATE relations.
			relation.attitude = CreatureRelationData.Attitude.TOLERATE
			relation.modifier = 0
	return relation
