# inventory.md — What exists vs what is needed

Compiled by Director on 2026-11-13 from: repository (`dev`, base `dad0284`), GDD MVP v0.1, pitch deck, `lore/` folder.
Source priority: pitch > GDD (D-011). Approved roster: the 10 creatures below (owner decision, 2026-11-13).
Legend: ✅ done · 🟡 partial · ❌ missing · ⏸ deferred (not in pitch, D-013) · ➕ exists in code but not in GDD

## 1. Mechanics

| Mechanic (GDD section) | Status | Notes |
|---|---|---|
| Seat creatures at a table-location (5.1) | ✅ | Linear and circular (`wrap_around`) tables |
| Drag-and-drop placement (5.1) | ✅ | Plus seat swapping ➕ |
| Score after all seats filled (5.1) | ✅ | "Check result" button, result overlay |
| Host objective: Harmony (5.2) | ✅ | `required_happiness`, `max_critical_conflicts` |
| Host objective: Discord (5.2) | 🟡 | Implemented, but **contradicts GDD**: GDD says "seat conflicting creatures together, but not to deadly feud"; code *requires* `minimum_critical_conflicts ≥ N` |
| Host objective: Dark / Nature (5.2, 10) | ⏸ | Not in pitch (D-012) |
| Real-time reaction on placement (5.3) | 🟡 | Text only (HAPPY / CONTENT / NEUTRAL / UNHAPPY / CRITICAL!) |
| Emotion icons, critical-conflict animation (5.3) | ❌ | |
| Reaction to table atmosphere and position relative to host (5.3) | ❌ | Host is not seated at the table; only left/right neighbours count |
| Personal relationships (8.1) | ✅ | Directed LIKE / DISLIKE / TOLERATE with modifier |
| Creature abilities | ➕ | 7 ability types; not described in GDD or pitch |
| "Favourite position" of a creature (6.2) | ❌ | |
| Hand of 4 cards drawn from a deck (5.1) | ⏸ | All cards are shown at once |
| Random location, no repeat in a row (5.4) | ⏸ | Manual level select from catalog |
| Mythology Gallery: creature pages (6.1) | ❌ | Main menu button is a stub |
| Legend fragments unlocked by combinations (6.2, 8.3) | ❌ | |
| Coins (7) | ⏸ | |
| Night versions of locations (7.2) | ⏸ | |
| Difficulty ramp: conditions per creature (8.2) | ❌ | No per-creature condition concept beyond relationships |
| Timer mode (10) | ⏸ | Not MVP in GDD either |
| Intro story, intro-seen save | ➕ | |
| Level catalog, next level | ➕ | |

## 2. Creatures

### 2.1 Approved roster (10)

| Creature | Data `.tres` | Lore | Portrait | Name key | Category: data / GDD / lore suggests |
|---|---|---|---|---|---|
| Алпкаракуш (`alpakarakush`) | ✅ | ✅ 2 files | ✅ | ✅ | GOOD / GOOD / good |
| Кумайык | ❌ | ✅ 2 files | ❌ | ❌ | — / GOOD / good |
| Тулпар | ❌ | ✅ | ❌ | ❌ | — / GOOD / good |
| Суу ээси (`suu_eesi`) | ✅ | ❌ | ✅ | ✅ | NEUTRAL / NEUTRAL / ? |
| Дөө | ❌ | ✅ (scanned, no text layer) | ❌ | ❌ | — / NEUTRAL / **evil** (man-eating giant) |
| Үй ээси | ❌ | ✅ | ❌ | ❌ | — / NEUTRAL / neutral |
| Албасты (`albarsty`) | ✅ | ✅ 2 files | ✅ | ✅ | EVIL / EVIL / evil |
| Жезтырнак (`zheztyrnak`) | ✅ | ✅ | 🟡 file named `zhetyrnak.jpg` | ✅ | **NEUTRAL** / EVIL / evil |
| Убыр | ❌ | ✅ | ❌ | ❌ | — / EVIL / evil |
| Ажыдаар (`azhydaar`) | ✅ | ✅ | ✅ | ✅ | EVIL / EVIL / evil |

Summary: 5 of 10 in data, 9 of 10 have lore, 5 of 10 have portraits.

### 2.2 In code but not in the roster
`umai_ene`, `ak_ilbirs`, `too_eesi`, `zhelmoguz_kempir` — have data, portrait, name key; no lore.
**All 3 existing levels use at least two of them** (`level_01`: umai_ene, zhelmoguz_kempir; `level_02`: ak_ilbirs, umai_ene, too_eesi; `discord_test`: umai_ene, zhelmoguz_kempir).

### 2.3 Naming inconsistencies
- Албасты (GDD, lore) vs `albarsty` / «Албарсты» (data, localization).
- Алпкаракуш vs id `alpakarakush` (extra "a").
- `zheztyrnak` (data) vs `zhetyrnak.jpg` (portrait).
IDs must not change once content depends on them (D-002); decide now, before new content references them.

### 2.4 GDD descriptions not supported by lore
| Creature | GDD claim | Lore says |
|---|---|---|
| Алпкаракуш | Lives on a giant plane tree, healer, carries heroes out of the underworld | Black golden eagle sent by the Sky, carries heroes over mountains, appears and vanishes. No tree, no healing |
| Кумайык | Afraid of fire and dark water | No fears; Manas's taigan, born from a snow vulture chick |
| Дөө | Not evil, just big and clumsy | One-eyed man-eating giant, defeated by human cunning |
| Албасты | Conflicts with Алпкаракуш and Кумайык | Fears fire, bright light, noise. No link to those creatures |
| Убыр | Afraid of fire and sacred symbols | Killed by an oak stake through the corpse. No sacred symbols |
| Жезтырнак | Avoids open light; Tulpar's antagonist | Sits by the campfire. No Tulpar link |
| Relationship pairs in GDD (6.2) | Алпкаракуш+Кумайык, Убыр+Үй ээси, Тулпар vs Жезтырнак | Not stated in lore |
Lore texts have no cited sources except `Кумайык-инфо` (Manas epic).

## 3. Balance

Formula (code): category score (GOOD+GOOD 2, NEUTRAL+NEUTRAL 1, EVIL+EVIL 2, GOOD+NEUTRAL 1, NEUTRAL+EVIL 0, GOOD+EVIL −2) + personal modifier (LIKE +1, DISLIKE −2) + abilities. Critical if score before abilities ≤ −4.

Current abilities (data):
| Creature | Ability |
|---|---|
| umai_ene | Neighbours +1 |
| alpakarakush | Self +1 per GOOD neighbour |
| ak_ilbirs | Self +1 on positive reaction to GOOD neighbour |
| suu_eesi | NEUTRAL neighbours +1 |
| too_eesi | Reduce own negative reaction by 1 |
| zheztyrnak | Ignore category penalty |
| albarsty | GOOD neighbours −1 |
| zhelmoguz_kempir | Self +1 per EVIL neighbour |
| azhydaar | none |

Findings:
1. **No balance document.** Relationships live only inside `.tres` files; no compatibility table.
2. **A neutral creature can never be in a critical conflict** with current numbers: worst case NEUTRAL+EVIL 0 + DISLIKE −2 = −2 > −4. GDD rule "every creature has ≥1 critical enemy" is impossible for neutrals without changing modifiers or the formula.
3. GDD rule "≥2 friends, ≥1 critical enemy" is met by only 4 of 9 current creatures (umai_ene, alpakarakush, ak_ilbirs, albarsty).
4. Relationships reference the 4 non-roster creatures; the matrix must be rebuilt for the approved 10 (45 pairs).
5. Balance numbers are hard-coded in scripts: category table and threshold (`relationship_calculator.gd`), emotion thresholds `≥3` / `>0` (`seat_slot.gd`).
6. Abilities are a code-only mechanic; decide whether they stay and how they map to lore.

## 4. Locations

| Location | Data | Background | Name key | Levels | Description / music / icon |
|---|---|---|---|---|---|
| Юрта духов (`spirit_yurt`) | ✅ | ✅ | ✅ | 2 | ❌ |
| Горное озеро (`mountain_lake`) | ✅ | ✅ | ✅ | 1 | ❌ |
| Священная роща | ❌ | ✅ `sacred_grove.jpg` | ❌ | 0 | ❌ |
| Подземное царство | out of MVP (D-012) | | | | |

Locations have no gameplay effect; host is set per level, not per location.

## 5. Hosts

| Host | Data | Name key | Description key | Portrait | Logic |
|---|---|---|---|---|---|
| Дух гармонии | ✅ | ✅ | ❌ | ❌ | ✅ |
| Дух раздора | ✅ | ✅ | ❌ | ❌ | 🟡 contradicts GDD (see §1) |

## 6. Levels
3 of 20. Seat counts 4–5, no circular tables used. `title_key` set for 2 levels, no translations for any title. `discord_test` is a test level in the player-facing catalog. All depend on non-roster creatures (§2.2).

## 7. Localization

| Item | Now | Target (owner decision 2026-11-13) |
|---|---|---|
| Languages | ru, ky, en, tr | **ru, en, ky** |
| Format | Godot CSV → `.translation` | **JSON files** |
| Keys | 16 (creature names, categories, 2 hosts, 2 locations) | All player-visible text |
| `tr()` usage | 7 call sites | Everywhere |
| Hard-coded visible strings | 25 in `.gd` (English), 27 in `.tscn` (incl. Russian intro text) | 0 |
| Language switch / saved setting | ❌ | Needed |

## 8. Other hard-coding
- UI sizes and font sizes set in scripts (~49 places in `gameplay_controller.gd` and `scripts/ui/`) instead of scenes/Theme.
- Scene paths as constants in 6 scripts (no central route table).
- Balance numbers in code (§3.5).

## 9. Art & audio
- Portraits: 9 (4 of them non-roster); missing for Кумайык, Тулпар, Дөө, Үй ээси, Убыр. All AI placeholders.
- Backgrounds: 3. Host portraits, emotion icons, UI art: none.
- Audio: none (`LocationData.music` field exists, unused).

## 10. Save / progress
Only `intro_seen`. Missing: completed levels, settings (language), gallery progress.

## 11. Tests & process
- Manual test scenes only; `relationship_test.gd` duplicated in 3 places.
- Godot executable path not configured; Critic cannot run the project.

## 12. Open questions for the owner
Resolved 2026-11-13: spelling and ids (D-019, D-024), Doo and Zheztyrnak categories (D-020), Discord rule (D-021), neutrals (D-022), non-roster creatures (D-023), existing hard-coded strings are touched only when our work is inside that piece (D-017).

Still open:
1. Abilities: proposed to rework into lore-based creature traits visible to the player, one per creature for the slice. Awaiting owner approval.
2. Lore for Суу ээси.
