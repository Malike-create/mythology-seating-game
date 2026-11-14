class_name CombinedLevelList
extends RefCounted

## Level order shown in the level select and used for "next level" (D-039):
## CSV slice levels from BalanceDB first (by `order`), then the prototype
## levels from level_catalog.tres. Nothing is removed (D-023).

const PROTOTYPE_CATALOG: LevelCatalog = preload("res://data/levels/level_catalog.tres")


static func get_levels() -> Array[LevelData]:
	var levels: Array[LevelData] = BalanceDB.get_levels()
	levels.append_array(PROTOTYPE_CATALOG.levels)
	return levels


## Null after the last level or when `current` is unknown.
static func get_next_level(current: LevelData) -> LevelData:
	if current == null:
		return null
	var levels: Array[LevelData] = get_levels()
	for index: int in levels.size():
		if levels[index] != null and levels[index].id == current.id:
			return levels[index + 1] if index + 1 < levels.size() else null
	return null
