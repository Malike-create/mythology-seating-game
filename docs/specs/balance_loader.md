# Spec: Balance loader + tester

Status: **DRAFT — for owner review**. Owner decisions needed: §9.
Author: Director, 2026-11-14. Implements D-026, D-027. Data contract: `docs/balance.md` §2–§5 (authoritative; this spec does not repeat it).
Branch: `feature/balance-loader` from `dev`.

## 1. Goal
The game and a headless tester read the roster balance from `balance/*.csv`. Changing a number in a CSV and restarting changes the game; running the tester proves every level.

Done = the 3 draft `yurt_*` levels can be played in the game with roster creatures, traits applied, numbers taken from `balance/config.csv`; the tester reports all levels; prototype content behaves exactly as before.

## 2. Out of scope
- Showing traits in the UI (separate UI feature; needs localization keys).
- Localization keys/texts for new creatures (cards fall back to the id — existing `creature_card.gd` behaviour).
- Portraits for the 5 new creatures (cards show no portrait).
- JSON localization (separate feature).
- Any change to prototype creatures, prototype levels or their behaviour (D-023).

## 3. Architecture (new code)
All new files respect D-008 limits. Proposed layout:

```
scripts/balance/
  balance_csv_reader.gd      # parse one file: BOM, delimiter detection, header map, rows with line numbers, errors   (≤200)
  balance_config.gd          # data: category scores, attitude values, critical threshold, emotion thresholds;
                             #       static defaults() == today's hard-coded numbers                                  (≤250)
  trait_data.gd              # data: id, mechanic, target, good/neutral/evil, amount, keys, status                   (≤250)
  roster_creature_data.gd    # extends CreatureData, adds `creature_trait: TraitData`                                (≤250)
  parsers/
    config_parser.gd         # config.csv  -> BalanceConfig                                                          (≤200)
    traits_parser.gd         # traits.csv  -> Dictionary[id, TraitData]                                              (≤200)
    creatures_parser.gd      # creatures.csv -> Dictionary[id, RosterCreatureData]                                   (≤200)
    relationships_parser.gd  # relationships.csv -> fills CreatureData.relationships (CreatureRelationData)           (≤200)
    levels_parser.gd         # levels.csv -> Array[LevelData] (host/location resolved from data/*.tres)              (≤200)
  balance_loader.gd          # orchestrates the 5 parsers + cross-file validation, returns BalanceLoadResult          (≤300)
  balance_load_result.gd     # data: config, creatures, traits, levels, errors (Array of "file:line: message")        (≤250)
  balance_database.gd        # autoload `BalanceDB`: loads once at startup, exposes result, logs errors               (≤200)
scripts/domain/traits/
  trait_resolver.gd          # applies TraitData per docs/balance.md §4 step 4 and §5                                 (≤200)
tools/
  balance_tester.gd          # extends SceneTree; headless entry point                                               (≤300)
  arrangement_enumerator.gd  # permutations with symmetry reduction                                                  (≤200)
```

Rules:
- **Roster creatures are built in memory** as `RosterCreatureData` (a `CreatureData` subclass), so the existing domain (`HappinessCalculator`, `HostObjectiveEvaluator`) works on them unchanged.
- Relationship modifiers are taken from `config.csv` at build time (`attitude.like` / `attitude.dislike`), stored in ordinary `CreatureRelationData`.
- Prototype creatures keep their `AbilityData`; roster creatures have `ability = null` and a `creature_trait`. The two paths never mix.
- The loader is a plain class usable without the autoload (the tester instantiates it directly).
- Validation follows `docs/balance.md` §2: report **all** errors in one run as `file:line: message`.
- If any error exists: `BalanceDB` loads **no** roster content (all-or-nothing), prints every error with `push_error`, and the game still starts with prototype content.

## 4. Changes to existing code (D-017: minimal, each with default = today's behaviour)

| # | File | Change | Why unavoidable |
|---|---|---|---|
| E1 | `project.godot` | Add autoload `BalanceDB` | Startup loading |
| E2 | `scripts/domain/relationships/relationship_calculator.gd` | `_init(config: BalanceConfig = null)`; when null use `BalanceConfig.defaults()`. Category score, tolerate value and critical threshold read from config. After the existing ability step, call `TraitResolver` when observer/neighbour is `RosterCreatureData` | Numbers must come from `config.csv`; traits must apply |
| E3 | `scripts/domain/happiness/happiness_calculator.gd` | `_init(config: BalanceConfig = null)` passes config to `RelationshipCalculator` | Pass-through |
| E4 | `scripts/gameplay/gameplay_controller.gd` | `HappinessCalculator.new(BalanceDB.get_config())` (1 line) | Game uses CSV numbers |
| E5 | `scripts/gameplay/seat_slot.gd` | Emotion thresholds from `BalanceDB.get_config()` (lines ~189–198) | **Owner decision §9.2** |
| E6 | `scripts/ui/level_select_controller.gd`, `gameplay_controller.gd` `_get_next_level()` | Level list and "next level" include CSV levels | **Owner decision §9.1** |

Existing tests (`scripts/tests/*`) call `HappinessCalculator.new()` without arguments → defaults → identical results. No other existing file may change; Critic checks the diff.

## 5. Trait resolution (summary; full rules in `docs/balance.md` §4–§5)
Order per direction observer → neighbour, after the critical check (D-003):
1. existing ability step (prototype only);
2. neighbour's trait if `target = neighbors`;
3. observer's trait if `target = self`.

| Mechanic | Effect |
|---|---|
| `category_modifier` | add the amount for the other creature's category (`good` / `neutral` / `evil`) |
| `ignore_category_penalty` | if the relevant category score is negative, add its absolute value (personal dislike still counts) |
| `soften_negative` | if the reaction is negative, raise it by up to `amount`, never above 0 |

Each applied trait is recorded through `RelationshipResult.add_ability_modifier()` with the trait id as description, so result breakdowns keep working.

## 6. Tester
Run:
```
"D:/Godot/Godot_v4.7.2-stable_mono_win64_console.exe" --headless --path . --script res://tools/balance_tester.gd
```
Options: `--validate-only` (load and validate, no level runs), `--level <id>` (one level).

Behaviour:
1. Load via `BalanceLoader`. On errors: print all, exit code 1.
2. For each level: enumerate all arrangements of its creatures over its seats; evaluate each with the **same** domain code as the game (`HappinessCalculator` + `HostObjectiveEvaluator`, config from CSV, traits applied).
3. Symmetry: linear tables count mirror images once; circular tables count rotations and mirrors once. Report both raw and unique counts.
4. Limit: exhaustive search only up to 10 seats (3 628 800 raw). Above that: error for that level (no sampling in v1).
5. Write `balance/level_report.csv` (ASCII, `,`, `importer="keep"` `.import` committed with it) and print a summary table.
6. Exit code 0 if loading succeeded (failing levels are reported, not fatal); 1 on load errors.

`level_report.csv` columns: `level_id, host, seats, wrap_around, arrangements, unique, pass, pass_unique, best_total, worst_total, best_total_no_critical, min_critical, max_critical, uses_non_approved, result` where `result` = `ok` / `unsolvable` / `too_easy` (pass_unique ≥ 50% of unique) / `error`.

Also write `balance/roster_report.csv` (GDD checklist, D-032): per creature `friends` (score before traits ≥ +2 toward other), `critical_enemies`, `meets_target` (0/1).

## 7. Acceptance criteria
1. `--headless --path . --quit` and `--import`: no errors, no `.translation` generated from `balance/`.
2. Valid CSVs: `BalanceDB` loads 10 creatures, 10 traits, 3 levels, 0 errors.
3. Broken CSVs (Critic prepares copies in a temp folder via a `--balance-dir <path>` tester option): each rule in `docs/balance.md` §2–§3 produces a `file:line` error; all errors reported in one run.
4. Delimiter `;` and `,` versions of the same files give identical results; a UTF-8 BOM is accepted.
5. Tester numbers without traits match the game designer's brute force (yurt_01 4/24, yurt_02 14/120, yurt_03 24/120). With traits: report the new numbers (expected to differ).
6. Regression: output of the existing test scenes (`HappinessTest`, `HostObjectiveTest`, `relationship_test`) is identical before and after the change.
7. Changing `attitude.dislike` from −2 to −3 in `config.csv` changes the in-game score after restart without code changes.
8. All new files within line limits; only files listed in §3–§4 changed.

## 8. Work split
| Step | Agent | Output |
|---|---|---|
| 1 | developer | §3 loader + parsers + autoload (E1), `--validate-only` tester stub |
| 2 | critic | review step 1 (criteria 1–4) |
| 3 | developer | trait resolver + E2–E4 (+E5/E6 per §9) |
| 4 | critic | review step 3 (criteria 5–8) |
| 5 | developer | full tester + reports |
| 6 | critic | review step 5; game-designer updates level `status` from the report |
| 7 | director | update docs |

## 9. Owner decisions needed
1. **Level select:** (a) slice levels from CSV first, prototype levels after them; (b) only CSV levels, prototype levels only from the editor; (c) prototype only until the slice is ready (CSV levels reachable only via the tester). Recommendation: (a) — playable now, nothing removed.
2. **Emotion thresholds** (E5): move to `config.csv` now (touches `seat_slot.gd`) or later. Recommendation: now — the numbers are already in `config.csv`; leaving them unused creates two sources of truth.
3. **Reports in git:** commit `level_report.csv` / `roster_report.csv` (recommended: Critic and owner see balance changes in diffs) or git-ignore them.
4. **Errors in CSV:** all-or-nothing (recommended, §3) or load what is valid.
