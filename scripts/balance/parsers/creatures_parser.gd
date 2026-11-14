class_name BalanceCreaturesParser
extends RefCounted

## creatures.csv -> Dictionary[creature id, RosterCreatureData]
## (docs/balance.md 3.2). Resolves traits against traits.csv.

const COLUMNS: PackedStringArray = [
	"id", "category", "trait", "name_key", "role_key", "description_key",
	"portrait", "status",
]
const STATUSES: PackedStringArray = ["approved", "proposed", "needs_review"]


func parse(
	reader: BalanceCsvReader,
	traits: Dictionary[String, TraitData]
) -> Dictionary[String, RosterCreatureData]:
	var creatures: Dictionary[String, RosterCreatureData] = {}
	if not reader.is_readable or not reader.require_columns(COLUMNS):
		return creatures
	var id_lines: Dictionary[String, int] = {}
	var trait_users: Dictionary[String, String] = {}
	for row: int in reader.rows.size():
		var id: String = reader.get_id(row, "id", true)
		var creature: RosterCreatureData = RosterCreatureData.new()
		creature.id = StringName(id)
		creature.ability = null
		var category: String = reader.get_enum(row, "category", BalanceConfig.CATEGORY_NAMES, true)
		if category != "":
			creature.category = BalanceConfig.CATEGORY_NAMES.find(category) as CreatureData.Category
		creature.name_key = StringName(reader.get_key(row, "name_key", true))
		creature.role_key = StringName(reader.get_key(row, "role_key", true))
		creature.description_key = StringName(reader.get_key(row, "description_key", true))
		creature.status = StringName(reader.get_enum(row, "status", STATUSES, true))
		_assign_trait(reader, row, creature, traits, trait_users)
		_assign_portrait(reader, row, creature)
		if id == "":
			continue
		if id_lines.has(id):
			reader.row_error(row, "duplicate creature id '%s' (first on line %d)" % [id, id_lines[id]])
			continue
		id_lines[id] = reader.row_lines[row]
		creatures[id] = creature
	return creatures


## Trait must exist in traits.csv and be used by at most one creature.
func _assign_trait(
	reader: BalanceCsvReader,
	row: int,
	creature: RosterCreatureData,
	traits: Dictionary[String, TraitData],
	trait_users: Dictionary[String, String]
) -> void:
	var trait_id: String = reader.get_id(row, "trait", false)
	if trait_id == "":
		return
	if not traits.has(trait_id):
		reader.row_error(row, "trait '%s' is not defined in traits.csv" % trait_id)
		return
	if trait_users.has(trait_id):
		reader.row_error(row, "trait '%s' is already used by creature '%s'" % [trait_id, trait_users[trait_id]])
		return
	trait_users[trait_id] = String(creature.id)
	creature.creature_trait = traits[trait_id]


func _assign_portrait(
	reader: BalanceCsvReader,
	row: int,
	creature: RosterCreatureData
) -> void:
	var path: String = reader.get_res_path(row, "portrait", false)
	if path == "":
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		reader.row_error(row, "column 'portrait': '%s' is not a texture" % path)
		return
	creature.portrait = texture
