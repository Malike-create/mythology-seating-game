class_name TraitResolver
extends RefCounted

## Applies lore traits (TraitData) to one direction observer -> neighbor
## (docs/balance.md sections 4 and 5). Call it after the critical check
## (D-003), once the prototype ability step has run. Pure domain, no autoload.
##
## Order: neighbor's trait if target = neighbors, then observer's trait if
## target = self. Each applied trait is recorded with its id as description.


func apply(
	observer: CreatureData,
	neighbor: CreatureData,
	result: RelationshipResult
) -> void:
	var neighbor_trait: TraitData = _get_trait(neighbor)
	if neighbor_trait != null and neighbor_trait.target == TraitData.Target.NEIGHBORS:
		# The neighbor's trait changes how *others* react to it: the amount
		# depends on the category of the one who reacts (the observer).
		_apply_trait(neighbor_trait, neighbor.id, observer.category, result)

	var observer_trait: TraitData = _get_trait(observer)
	if observer_trait != null and observer_trait.target == TraitData.Target.SELF:
		_apply_trait(observer_trait, observer.id, neighbor.category, result)


## Null for prototype creatures and creatures without a trait.
func _get_trait(creature: CreatureData) -> TraitData:
	var roster: RosterCreatureData = creature as RosterCreatureData
	if roster == null:
		return null
	return roster.creature_trait


## `other_category` is the category that selects the category_modifier amount.
func _apply_trait(
	data: TraitData,
	source_id: StringName,
	other_category: int,
	result: RelationshipResult
) -> void:
	var amount: int = 0
	match data.mechanic:
		TraitData.Mechanic.CATEGORY_MODIFIER:
			amount = data.get_category_amount(other_category)
		TraitData.Mechanic.IGNORE_CATEGORY_PENALTY:
			# Cancels only the category part; personal dislike still counts.
			amount = maxi(-result.category_score, 0)
		TraitData.Mechanic.SOFTEN_NEGATIVE:
			# Raises a negative reaction by up to `amount`, never above 0.
			amount = mini(data.amount, maxi(-result.final_score, 0))
	result.add_ability_modifier(source_id, amount, data.id)
