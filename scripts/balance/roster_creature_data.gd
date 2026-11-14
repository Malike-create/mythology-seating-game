class_name RosterCreatureData
extends CreatureData

## Roster creature built in memory from balance/creatures.csv.
## `ability` stays null; the lore trait replaces it (spec section 3).

## Lore trait, or null when the creature has none.
@export var creature_trait: TraitData

## approved | proposed | needs_review (informational; the tester flags
## levels that use non-approved creatures).
@export var status: StringName = &""
