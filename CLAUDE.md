# CLAUDE.md

**Myth Card Game** (working title; Godot project name `mythology_seating_game`).
A cozy seating puzzle with creatures from Kyrgyz and Turkic mythology. PC / Steam, single-player, premium.
Engine: **Godot 4.7**, GDScript, GL Compatibility renderer.

**Language rule (D-014):** all agent documentation is in English. Answers to the owner are in Russian.

## Required reading for every agent
1. `CLAUDE.md` (this file)
2. `docs/what_is_done.md` — current state
3. `docs/decisions_log.md` — accepted decisions; do not violate them without a new entry
4. `docs/inventory.md` — what exists vs what is needed (mechanics, creatures, balance, locations)
5. `docs/plan.md` — roadmap

## Product context
- Source priority: **pitch deck > GDD** (D-011). Both live outside the repo with the owner.
- Player seats mythical creatures at a table in a location. The location **host** sets the goal: Harmony or Discord (D-012).
- MVP: 10 creatures, 3 locations (Spirit Yurt, Mountain Lake, Sacred Grove), 20 levels, 30–40 legend fragments in the **Mythology Gallery**.
- Next milestone: vertical slice by Q2 2027 (1 location, final art, Steam page).
- Educational game: mythology must be accurate. Never invent lore. Source material is in `lore/` (PDF, Russian).

## Approved roster (D-015)
Alpkarakush (`alpakarakush`), Kumaiyk (`kumaiyk`), Tulpar (`tulpar`), Suu Eesi (`suu_eesi`), Doo (`doo`), Ui Eesi (`ui_eesi`), Albarsty (`albarsty`), Zheztyrnak (`zheztyrnak`), Ubyr (`ubyr`), Azhydaar (`azhydaar`).
- **Id transliteration (D-035):** lowercase ASCII, words joined by `_`; ж→zh, й→i, ы→y, э→e, ө→o, ү→u, ң→ng, х→kh, ч→ch, ш→sh, ц→ts, ю→yu, я→ya, ъ/ь dropped, other letters one-to-one. Derive ids of new creatures with this rule. `alpakarakush` is the only legacy exception.
- Categories follow lore, not GDD (D-020): Doo and Zheztyrnak are EVIL.
- Ids `alpakarakush` and portrait file `zhetyrnak.jpg` stay as they are (D-024).
- Non-roster creatures `umai_ene`, `ak_ilbirs`, `too_eesi`, `zhelmoguz_kempir` and the 3 existing levels are prototype content: **do not touch** (D-023).

## Scope rules (D-017)
- Line limits and SRP apply to **our new code**. Existing code is not refactored.
- Existing code is edited only when our work is inside that piece and there is no way around it; keep the change minimal.
- Each feature = its own scene + script + branch. Parents only orchestrate and talk via signals.

## Architecture rules for new code
- Line limits (D-008): orchestrators ≤300, data classes ≤250, feature components ≤200.
- Components do not know about each other; communication via signals.
- Visuals are shown via `show_*()` functions (e.g. `show_emotion()`), so animation can be added later (D-009).
- **Minimum hard-coding (D-018):** no visible text in code or scenes (localization keys only), no balance numbers in code (balance table), no layout numbers in scripts (scenes / Theme).
- Typed GDScript, tabs for indentation.

## Localization (D-018)
- Languages: **ru, en, ky**.
- Translations live in **JSON files** (target: `localization/<lang>.json`, flat keys). Not implemented yet; current state is a Godot CSV with 16 keys.
- Code uses `tr("key")`. Key patterns: `creature.<id>.name|role|description`, `host.<id>.name|description`, `location.<id>.name|description`, `level.<id>.title`, `ui.<screen>.<element>`.
- Keys are specified by the owner; texts are written by the human narrative designer (D-016).

## Balance (D-025, D-026, D-027)
- All roster balance lives in CSV files in `balance/` (not created yet): formula config, creatures, traits, relationship matrix, levels, plus a generated level report.
- The game reads `balance/` at startup. No `.tres` generation.
- Balance CSVs contain only ids, keys and numbers (no visible text). Loader accepts `;` and `,`, validates, reports file + line.
- Balance CSVs are marked "keep file" in Godot import settings (otherwise Godot imports them as translations).
- Creature abilities are reworked into **lore-based traits visible to the player**, one per creature for the slice.
- A balance tester (Godot headless, reuses `scripts/domain/`) brute-forces arrangements per level and writes the report.

## Game rules (domain)
1. `RelationshipCalculator` scores each pair in both directions:
   category score (GOOD+GOOD 2, NEUTRAL+NEUTRAL 1, EVIL+EVIL 2, GOOD+NEUTRAL 1, NEUTRAL+EVIL 0, GOOD+EVIL −2) + personal modifier. `TOLERATE` zeroes the score before abilities.
2. Critical conflict: score **before abilities** ≤ −4 (D-003).
3. `AbilityResolver` applies the neighbour's ability, then the observer's.
4. `HappinessCalculator.evaluate_table(seats, wrap_around)` builds `TableHappinessResult`; a critical pair is counted once.
5. `HostObjectiveEvaluator`: Harmony = `required_happiness` + `max_critical_conflicts`; Discord = `maximum_happiness` + `minimum_critical_conflicts` (Discord **requires** critical conflicts, D-021).
These numbers currently live in code; they move to `balance/` with the balance feature. Neutral creatures may get strong bonds and critical conflicts where lore supports it (D-022).

## Project structure
```
balance/         (planned) balance CSVs + level report
data/            prototype .tres: creatures, hosts, levels (+ level_catalog.tres), locations
art/             creatures/portraits, locations (jpg, AI placeholders)
localization/    translations.csv (current) -> <lang>.json (planned)
lore/            approved lore texts (PDF, Russian)
docs/            agent docs (English)
scenes/          startup, intro, main_menu, level_select, gameplay, tests
scripts/
  core/          autoloads: GameSession (selected level), SaveManager (intro_seen)
  data/          Resource classes
  domain/        pure game logic, no scene dependencies
  gameplay/      GameplayController, LevelSceneBuilder, PlacementController, SeatSlot, CreatureCard
  ui/            menu and level select controllers
  tests/         manual test scene scripts
```
Scene flow: `startup` → `game_intro` (first run) → `main_menu` → `level_select` → `gameplay`.

## Agents
Agent definitions live only on the owner's PC (`.claude/agents/`, excluded via `.git/info/exclude`) and are never committed.
- Roles: developer, director, critic, game-designer, ui-ux-designer. Narrative designer is a **human**: agents write task briefs, the owner hands them over (D-016).
- One component at a time. Commits go to branch `dev`. End with a structured handoff.
- **An agent edits only its assigned files** (D-005).
- Critic only finds problems, never fixes. Before review it runs the project headless (see "Run and test"), looking for SCRIPT/PARSE ERROR (D-007).
- Argue with concrete facts (file, line, number). Every output ends with a concrete action or question.
- Each agent may spawn at most 2 child agents.
- Simple tasks skip the chain: direct command to Developer; Developer may fix obvious grammar errors in content files (D-010).

| Agent | May edit |
|---|---|
| developer | `scripts/**`, `scenes/**` (logic, signals), loaders and tools |
| director | `CLAUDE.md`, `README.md`, `docs/**` |
| critic | nothing (read and run only) |
| game-designer | `balance/**` (once created), `docs/balance.md` |
| ui-ux-designer | `docs/ui/**`, layout and Theme in `.tscn` (never nodes referenced by scripts) |

## Run and test
- Open the project folder in Godot 4.7, press F5.
- Godot on the owner's PC: **4.7.2 Mono**, `D:/Godot/`. For command-line runs use the console build:
  - Re-import (after adding/renaming assets): `"D:/Godot/Godot_v4.7.2-stable_mono_win64_console.exe" --headless --path . --import`
  - Check for errors: `"D:/Godot/Godot_v4.7.2-stable_mono_win64_console.exe" --headless --path . --quit 2>&1`
  - Errors about missing `localization/*.translation` on a fresh checkout disappear after the first `--import` (those files are generated and git-ignored).
- Every CSV that is not a translation (all of `balance/`) must have a `.import` file with `importer="keep"`, otherwise Godot imports it as a translation.
- No automated tests. Manual test scenes in `scenes/tests/` (`HappinessTest.tscn`, `HostObjectiveTest.tscn`, `drag_drop_test.tscn`), run with F6.

## Known issues (existing code, not ours to fix unless we work there)
- `gameplay_controller.gd` ~1250 lines; `level_select_controller.gd` 324; `placement_controller.gd` 301.
- 25 hard-coded visible strings in `.gd`, 27 in `.tscn`.
- `relationship_test.gd` duplicated in three folders.
