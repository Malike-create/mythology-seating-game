# what_is_done.md

Current state of the project. Updated by Director after every accepted handoff.
Entry format for changes: `date | component | what is done | files | who`.
Full gap analysis: `docs/inventory.md`.

## State on 2026-11-13 (branch `dev`, base `main` @ `dad0284`)

| Component | Status | Files |
|---|---|---|
| Creature / relationship / ability data | Done (9 prototype creatures, 5 of them in the approved roster) | `scripts/data/*.gd`, `data/creatures/*.tres` |
| Relationship and ability calculation | Done | `scripts/domain/relationships/` |
| Table happiness (linear and circular) | Done | `scripts/domain/happiness/` |
| Host objective Harmony | Done | `scripts/domain/objectives/host_objective_evaluator.gd` |
| Host objective Discord | Done, matches D-021; verified only by a test level | same, `data/hosts/discord_spirit.tres`, `data/levels/discord_test.tres` |
| Drag-and-drop and seat swapping | Done | `scripts/gameplay/placement_controller.gd`, `seat_slot.gd`, `creature_card.gd` |
| Level built from data | Done | `scripts/gameplay/level_scene_builder.gd` |
| HUD, result overlay, level intro | Done (existing code, oversized) | `scripts/gameplay/gameplay_controller.gd` |
| Level catalog (3 prototype levels) | Done | `scripts/data/level_catalog.gd`, `data/levels/level_catalog.tres` |
| Locations (2 in data, 3 backgrounds) | Partial | `data/locations/`, `art/locations/` |
| Creature portraits | 9 AI placeholders (5 roster creatures missing) | `art/creatures/portraits/` |
| Localization | Partial: Godot CSV, 16 keys, 4 languages | `localization/translations.csv` |
| Game intro + intro-seen save | Done | `scenes/intro/`, `scenes/startup/`, `scripts/core/save_manager.gd` |
| Main menu, level select | Done | `scenes/main_menu/`, `scenes/level_select/`, `scripts/ui/` |
| Manual test scenes | Present, no automated tests | `scenes/tests/`, `scripts/tests/` |
| Approved lore | 9 of 10 creatures (no Suu Eesi) | `lore/` |
| Project docs | Done | `CLAUDE.md`, `docs/` |
| Godot on owner's PC | Configured: 4.7.2 Mono, `D:/Godot/`; project runs headless without errors | `CLAUDE.md` "Run and test" |
| Balance table v1 (data only) | Draft, under revision per D-028..D-034; not committed; no loader yet | `balance/*.csv`, `docs/balance.md` |
| Narrative brief 01 | Written, to be handed over by owner | `docs/briefs/narrative_01_creatures.md` |

## Not started
Balance loader + tester (D-027), JSON localization (D-018), engine support for traits (D-025), 5 missing roster creatures in the game, Sacred Grove location data, emotion icons, Mythology Gallery and legend fragments, roster levels in the game.
