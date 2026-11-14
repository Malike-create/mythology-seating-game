class_name BalanceLevelsParser
extends RefCounted

## levels.csv -> Array[LevelData] sorted by `order` (docs/balance.md 3.5).
## Host and location are resolved from data/hosts and data/locations.

const COLUMNS: PackedStringArray = [
	"id", "order", "title_key", "location", "host", "seat_count", "wrap_around",
	"creatures", "required_happiness", "max_critical_conflicts",
	"maximum_happiness", "minimum_critical_conflicts", "status",
]
const HARMONY_COLUMNS: PackedStringArray = ["required_happiness", "max_critical_conflicts"]
const DISCORD_COLUMNS: PackedStringArray = ["maximum_happiness", "minimum_critical_conflicts"]
const STATUSES: PackedStringArray = ["unverified", "verified", "rejected"]
const HOSTS_DIR: String = "res://data/hosts/"
const LOCATIONS_DIR: String = "res://data/locations/"
const MIN_SEATS: int = 2
const MAX_SEATS: int = 12

## Filled by parse(): level id -> status.
var level_statuses: Dictionary[String, StringName] = {}


func parse(
	reader: BalanceCsvReader,
	creatures: Dictionary[String, RosterCreatureData]
) -> Array[LevelData]:
	var levels: Array[LevelData] = []
	level_statuses.clear()
	if not reader.is_readable or not reader.require_columns(COLUMNS):
		return levels
	var id_lines: Dictionary[String, int] = {}
	var order_lines: Dictionary[int, int] = {}
	var orders: Dictionary[StringName, int] = {}
	for row: int in reader.rows.size():
		var id: String = reader.get_id(row, "id", true)
		var level: LevelData = LevelData.new()
		level.id = StringName(id)
		level.title_key = StringName(reader.get_key(row, "title_key", true))
		level.location = _load_location(reader, row)
		level.host = _load_host(reader, row)
		var seats: Variant = reader.get_int(row, "seat_count", true)
		if seats != null and (seats < MIN_SEATS or seats > MAX_SEATS):
			reader.row_error(row, "seat_count %d is outside %d-%d" % [seats, MIN_SEATS, MAX_SEATS])
			seats = null
		if seats != null:
			level.seat_count = seats
		var wrap: Variant = reader.get_bool(row, "wrap_around")
		if wrap != null:
			level.wrap_around = wrap
		_read_creatures(reader, row, level, creatures, seats)
		_read_objective(reader, row, level)
		var status: String = reader.get_enum(row, "status", STATUSES, true)
		var order: Variant = reader.get_int(row, "order", true)
		if order != null:
			if order_lines.has(order):
				reader.row_error(row, "duplicate order %d (first on line %d)" % [order, order_lines[order]])
			else:
				order_lines[order] = reader.row_lines[row]
		if id == "":
			continue
		if id_lines.has(id):
			reader.row_error(row, "duplicate level id '%s' (first on line %d)" % [id, id_lines[id]])
			continue
		id_lines[id] = reader.row_lines[row]
		orders[level.id] = order if order != null else 0
		level_statuses[id] = StringName(status)
		levels.append(level)
	levels.sort_custom(func(a: LevelData, b: LevelData) -> bool: return orders[a.id] < orders[b.id])
	return levels


func _load_location(reader: BalanceCsvReader, row: int) -> LocationData:
	var resource: Resource = _load_by_id(reader, row, "location", LOCATIONS_DIR)
	if resource != null and not resource is LocationData:
		reader.row_error(row, "column 'location': resource is not a LocationData")
		return null
	return resource as LocationData


func _load_host(reader: BalanceCsvReader, row: int) -> HostData:
	var resource: Resource = _load_by_id(reader, row, "host", HOSTS_DIR)
	if resource != null and not resource is HostData:
		reader.row_error(row, "column 'host': resource is not a HostData")
		return null
	return resource as HostData


func _load_by_id(reader: BalanceCsvReader, row: int, column: String, directory: String) -> Resource:
	var id: String = reader.get_id(row, column, true)
	if id == "":
		return null
	var path: String = directory + id + ".tres"
	if not ResourceLoader.exists(path):
		reader.row_error(row, "column '%s': '%s' not found (%s)" % [column, id, path])
		return null
	return load(path)


## Every id must be a creature; v1 rule: count == seat_count.
func _read_creatures(
	reader: BalanceCsvReader,
	row: int,
	level: LevelData,
	creatures: Dictionary[String, RosterCreatureData],
	seats: Variant
) -> void:
	var ids: PackedStringArray = reader.get_id_list(row, "creatures")
	for id: String in ids:
		if creatures.has(id):
			level.creatures.append(creatures[id])
		else:
			reader.row_error(row, "column 'creatures': '%s' is not a creature in creatures.csv" % id)
	if seats != null and not ids.is_empty() and ids.size() != seats:
		reader.row_error(row, "creatures has %d ids but seat_count is %d" % [ids.size(), seats])


## The host's objective decides which win columns are used; the other
## objective's columns must be empty.
func _read_objective(reader: BalanceCsvReader, row: int, level: LevelData) -> void:
	if level.host == null:
		return
	var used: PackedStringArray
	var unused: PackedStringArray
	match level.host.objective_type:
		HostData.ObjectiveType.HARMONY:
			used = HARMONY_COLUMNS
			unused = DISCORD_COLUMNS
		HostData.ObjectiveType.DISCORD:
			used = DISCORD_COLUMNS
			unused = HARMONY_COLUMNS
		_:
			reader.row_error(row, "host '%s' has an objective type not supported in levels.csv" % level.host.id)
			return
	for column: String in unused:
		if reader.cell(row, column) != "":
			reader.row_error(row, "column '%s' must be empty for host '%s'" % [column, level.host.id])
	var happiness: Variant = reader.get_int(row, used[0], true)
	var critical: Variant = reader.get_int(row, used[1], true)
	if level.host.objective_type == HostData.ObjectiveType.HARMONY:
		if happiness != null:
			level.required_happiness = happiness
		if critical != null and critical < 0:
			reader.row_error(row, "max_critical_conflicts must be >= 0")
		elif critical != null:
			level.max_critical_conflicts = critical
		return
	if happiness != null:
		level.maximum_happiness = happiness
	if critical != null and critical < 1:
		reader.row_error(row, "minimum_critical_conflicts must be >= 1 (D-021)")
	elif critical != null:
		level.minimum_critical_conflicts = critical
