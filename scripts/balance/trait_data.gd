class_name TraitData
extends Resource

## One lore trait from balance/traits.csv (docs/balance.md sections 3.3 and 5).

enum Mechanic {
	CATEGORY_MODIFIER,
	IGNORE_CATEGORY_PENALTY,
	SOFTEN_NEGATIVE,
}

enum Target {
	SELF,
	NEIGHBORS,
}

## Index == Mechanic.
const MECHANIC_NAMES: PackedStringArray = [
	"category_modifier", "ignore_category_penalty", "soften_negative",
]
## Index == Target.
const TARGET_NAMES: PackedStringArray = ["self", "neighbors"]

@export var id: StringName = &""
@export var mechanic: Mechanic = Mechanic.CATEGORY_MODIFIER
@export var target: Target = Target.NEIGHBORS

## category_modifier amounts by the other creature's category.
@export var good: int = 0
@export var neutral: int = 0
@export var evil: int = 0

## soften_negative amount (> 0).
@export var amount: int = 0

@export var name_key: StringName = &""
@export var description_key: StringName = &""

## draft | approved | needs_review (informational).
@export var status: StringName = &""


## Amount for a CreatureData.Category value (category_modifier only).
func get_category_amount(category: int) -> int:
	match category:
		CreatureData.Category.GOOD:
			return good
		CreatureData.Category.NEUTRAL:
			return neutral
		CreatureData.Category.EVIL:
			return evil
	return 0
