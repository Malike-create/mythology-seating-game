# balance.md — Balance table (v1 draft)

Owner of this file and of `balance/**`: Game Designer.
Status: **v1 draft, revised 2026-11-14 after owner decisions D-028..D-035.** Levels remain `unverified` until the balance tester exists.
Decisions this implements: D-015 (roster), D-020 (lore categories), D-022 (neutrals), D-023 (no non-roster content), D-025 (one lore trait per creature), D-026 / D-027 (CSV balance table), D-028 (ids), D-029 (no tags), D-030 (no `hate` yet), D-031 (two links removed), D-032 (friend definition), D-033 (Doo transcription), D-034 (Doo trait), D-035 (id transliteration).

**Ids (D-035):** ids follow the transliteration rule in `CLAUDE.md` (lowercase ASCII, `_` between words; ж→zh, й→i, ы→y, э→e, ө→o, ү→u, ...; `alpakarakush` is the only legacy exception). Hence Кумайык -> `kumaiyk` (trait `kumaiyk_gaze`) and Үй ээси -> `ui_eesi` (trait `ui_eesi_hearth`), renamed on 2026-11-14 from the first-draft spellings in all `balance/` files and this document.

Godot import: every `balance/*.csv` has a `.csv.import` file with `importer="keep"` (added by the coordinator). Any new CSV in `balance/` needs one too.

Contents
1. Files
2. CSV contract (rules for every file)
3. File schemas
4. How the numbers are used (formula)
5. Trait mechanic types and engine support
6. Creatures: design notes with lore citations
7. Relationships: provenance of every non-empty cell
8. GDD target check
9. Gaps (no lore)
10. Draft levels and verification
11. Proposed number changes (NOT applied)
12. Doo lore transcription record
13. Open questions

---

## 1. Files

| File | Rows | Purpose |
|---|---|---|
| `balance/config.csv` | 16 keys | Formula numbers that are hard-coded in scripts today |
| `balance/creatures.csv` | 10 | Roster: category, trait, localization keys, portrait, status |
| `balance/traits.csv` | 10 | One trait per creature as mechanic type + numbers |
| `balance/relationships.csv` | 10x10 | Directed personal attitudes (row = observer, column = target) |
| `balance/levels.csv` | 3 | Draft Spirit Yurt slice levels |

Planned, not created: `balance/level_report.csv` (written by the balance tester, D-027).
Non-roster creatures (`umai_ene`, `ak_ilbirs`, `too_eesi`, `zhelmoguz_kempir`) and the 3 prototype levels never appear in `balance/` (D-023). They stay in `.tres`.

## 2. CSV contract (applies to every file)

This section is the contract for the Developer's loader.

| Rule | Value |
|---|---|
| Encoding | UTF-8, ASCII content only. A leading UTF-8 BOM (Excel adds it) must be stripped. |
| Line endings | `\n` or `\r\n`, both accepted. |
| Delimiter | Detected per file from the header line: if the header contains `;` the delimiter is `;`, otherwise `,`. One delimiter per file. |
| Header | First non-empty line. Columns are matched **by name**, so column order is free. Missing required column = error. Unknown column = error (catches typos). |
| Blank lines | Ignored (a line that is empty after trimming, or that contains only delimiters). |
| Whitespace | Every cell is trimmed. |
| Quotes | Not used. No value may contain `;`, `,`, `"` or a line break, so quoting is never needed. A cell starting with `"` = error. |
| Comments | None. Prose lives in this document only (D-027). |
| Empty cell | Means "not set". Each column below states what "not set" means; if a required cell is empty = error. |
| Integers | Optional leading `-`, digits only (`-2`, `0`, `3`). No `+`, no decimals, no spaces. |
| Booleans | `0` or `1`. |
| Ids and keys | Lowercase `a-z`, digits, `_`; keys may also contain `.`. Regex: ids `^[a-z][a-z0-9_]*$`, keys `^[a-z][a-z0-9_.]*$`. |
| Enumerations | Lowercase words listed per column (`good`, `like`, `neighbors`, ...). |
| Lists | Inside one cell, separated by `|` (pipe), no spaces: `alpakarakush|tulpar|ui_eesi`. |
| Paths | `res://...` Godot paths. Must exist if set. |
| Row count per cell | Wrong number of cells in a row (vs header) = error. |
| Errors | Loader reports `file:line: message` (line = 1-based physical line in the file, header = line 1) and continues validating to report all errors in one run. |

Excel / Google Sheets notes: a ru-locale Excel saves with `;`, en-locale with `,`; both work. Values were chosen so that Excel does not convert them (no dates, no leading zeros, no decimals). The relationship matrix opens as a readable 10x10 grid.

## 3. File schemas

### 3.1 `balance/config.csv`

Columns: `key` (key, required, unique), `value` (integer, required).
All keys listed below are required; an unknown key = error.

| Key | Current value | Meaning | Code it replaces |
|---|---|---|---|
| `category_score.<observer>.<target>` (9 keys, `good|neutral|evil` each side) | gg 2, gn 1, ge -2, ng 1, nn 1, ne 0, eg -2, en 0, ee 2 | Base score of observer toward target from categories. Stored **directed** (observer first) so an asymmetric value can be tried without a schema change; today all values are symmetric. | `relationship_calculator.gd` `_get_category_score()` |
| `attitude.like` | 1 | Modifier added to category score for `like` | `CreatureRelationData.modifier` (LIKE "usually +1") |
| `attitude.dislike` | -2 | Modifier added to category score for `dislike` | same (DISLIKE "usually -2") |
| `attitude.tolerate` | 0 | For `tolerate` the score before abilities is **set** to this value (category ignored), not added | `relationship_calculator.gd` lines 73-83 |
| `critical.threshold` | -4 | A direction is critical if score **before abilities** <= this (D-003) | `CRITICAL_CONFLICT_THRESHOLD` |
| `emotion.happy_min` | 3 | Creature total >= this -> HAPPY | `seat_slot.gd` line 189 (`>= 3`) |
| `emotion.content_min` | 1 | Total >= this -> CONTENT (same as today's `> 0` for integers) | `seat_slot.gd` line 192 |
| `emotion.neutral_min` | 0 | Total >= this -> NEUTRAL; below -> UNHAPPY | `seat_slot.gd` line 195 (`== 0`) |

Emotion order: CRITICAL (any critical neighbour) wins, then HAPPY, CONTENT, NEUTRAL, else UNHAPPY. Validation: `happy_min > content_min > neutral_min`.

### 3.2 `balance/creatures.csv`

| Column | Type | Required | Allowed / meaning |
|---|---|---|---|
| `id` | id | yes, unique | Creature id. Never translated, never renamed once used (D-002, D-024). |
| `category` | enum | yes | `good`, `neutral`, `evil` |
| `trait` | id | no | Id from `traits.csv`. Empty = creature has no trait. Each trait may be used by at most one creature. |
| `name_key` | key | yes | `creature.<id>.name` |
| `role_key` | key | yes | `creature.<id>.role` |
| `description_key` | key | yes | `creature.<id>.description` |
| `portrait` | path | no | `res://art/creatures/portraits/<file>.jpg`. Empty = no portrait yet (UI shows a placeholder). |
| `status` | enum | yes | `approved` = id exists in the game and lore reviewed; `proposed` = new id awaiting owner approval; `needs_review` = no lore, values are placeholders. Informational: the loader loads every row; the tester flags levels that use non-`approved` creatures. |

Note: `zheztyrnak` portrait is `zhetyrnak.jpg` (D-024).

### 3.3 `balance/traits.csv`

| Column | Type | Required | Meaning |
|---|---|---|---|
| `id` | id | yes, unique | `<creature_id>_<word>` |
| `mechanic` | enum | yes | One of section 5 |
| `target` | enum | yes | `self` or `neighbors` (which reactions are changed, see section 5) |
| `good`, `neutral`, `evil` | integer | per mechanic | Amount by category of the other creature. Required (0 allowed) for `category_modifier`; must be empty otherwise. |
| `amount` | integer | per mechanic | Required for `soften_negative` (> 0); must be empty otherwise. |
| `name_key` | key | yes | `trait.<trait_id>.name` (new key pattern, owner to approve) |
| `description_key` | key | yes | `trait.<trait_id>.description` |
| `status` | enum | yes | `draft`, `approved`, `needs_review` |

A parameter cell filled for a mechanic that does not use it = error (prevents silent typos).

### 3.4 `balance/relationships.csv`

- Header: `observer` then one column per creature id. Every creature in `creatures.csv` must appear exactly once as a row and once as a column (order free).
- Cell = attitude of the **row** creature toward the **column** creature: `like`, `dislike`, `tolerate`, or empty.
- Empty = no personal relation: score = category score only (today's "no CreatureRelationData").
- Diagonal (creature toward itself) must be empty.
- The numbers for each attitude live in `config.csv`, so changing DISLIKE from -2 to -3 is one cell.
- Provenance (explicit / derived, lore file) is in section 7, not in the CSV (D-027).

### 3.5 `balance/levels.csv`

| Column | Type | Required | Meaning |
|---|---|---|---|
| `id` | id | yes, unique | Level id |
| `order` | integer | yes, unique | Position in the slice catalog (lets a sorted sheet keep its order) |
| `title_key` | key | yes | `level.<id>.title` |
| `location` | id | yes | Location id, resolved to `data/locations/<id>.tres` (locations stay in `.tres`, no balance numbers) |
| `host` | id | yes | Host id, resolved to `data/hosts/<id>.tres`; its `objective_type` decides which win columns are used |
| `seat_count` | integer | yes | 2-12 (same range as `LevelData`) |
| `wrap_around` | bool | yes | `1` = circular table (first and last seats are neighbours) |
| `creatures` | list of ids | yes | `|`-separated, no duplicates. v1 rule: count must equal `seat_count` (every card is seated). |
| `required_happiness` | integer | Harmony only | Harmony: total >= this |
| `max_critical_conflicts` | integer | Harmony only | Harmony: critical pairs <= this |
| `maximum_happiness` | integer | Discord only | Discord: total <= this |
| `minimum_critical_conflicts` | integer | Discord only | Discord: critical pairs >= this, must be >= 1 (D-021) |
| `status` | enum | yes | `unverified` (hand/draft calculation only), `verified` (tester report passes), `rejected` |

The two columns of the other objective must be empty (error otherwise).

## 4. How the numbers are used (formula, unchanged from code)

For each adjacent pair, each direction observer -> target:
1. `category = category_score.<observer>.<target>`
2. attitude empty: `before = category`; `like`/`dislike`: `before = category + attitude.<x>`; `tolerate`: `before = attitude.tolerate`.
3. `critical = before <= critical.threshold` (before traits, D-003).
4. `final = before`, then the **target's** trait if its `target` is `neighbors`, then the **observer's** trait if its `target` is `self` (existing `AbilityResolver` order).
5. Creature total = sum of its two (or one) `final` values; table total = sum of creature totals; a critical pair is counted once.

With current numbers a single `dislike` makes a GOOD/EVIL pair critical (-2 + -2 = -4) and can never make a pair involving a NEUTRAL critical (worst 0 + -2 = -2). That is the main structural lever; see section 11.

Resulting score-before-traits matrix (row = observer):

| | alp | kum | tul | suu | doo | ui | alb | zhe | uby | azh |
|---|---|---|---|---|---|---|---|---|---|---|
| alpakarakush | . | 2 | **3** | 1 | -2 | 1 | -2 | -2 | -2 | -2 |
| kumaiyk | 2 | . | **3** | 1 | **-4** | 1 | -2 | -2 | -2 | **-4** |
| tulpar | **3** | **3** | . | 1 | -2 | 1 | **-4** | -2 | -2 | -2 |
| suu_eesi | 1 | 1 | 1 | . | 0 | 1 | 0 | 0 | 0 | 0 |
| doo | -2 | -2 | -2 | 0 | . | 0 | 2 | 2 | 2 | 2 |
| ui_eesi | 1 | 1 | 1 | 1 | 0 | . | **-2** | 0 | **-2** | 0 |
| albarsty | **-4** | -2 | -2 | 0 | 2 | **-2** | . | 2 | 2 | 2 |
| zheztyrnak | -2 | -2 | -2 | 0 | 2 | 0 | 2 | . | 2 | 2 |
| ubyr | -2 | -2 | -2 | 0 | 2 | 0 | 2 | 2 | . | 2 |
| azhydaar | -2 | -2 | -2 | 0 | 2 | 0 | 2 | 2 | 2 | . |

Bold = a personal attitude changed the cell. Critical pairs (either direction <= -4): alpakarakush-albarsty, tulpar-albarsty, kumaiyk-doo, kumaiyk-azhydaar.

## 5. Trait mechanic types and engine support

Design goal: 3 mechanic types cover all 10 traits; each reads as one sentence on a card. `category_modifier` replaces 4 of the 7 existing `AbilityType` values with one rule.

| Mechanic | `target` | Params | Effect | Engine today (`ability_data.gd`, `ability_resolver.gd`) |
|---|---|---|---|---|
| `category_modifier` | `neighbors` | `good`, `neutral`, `evil` | Each neighbour's reaction toward this creature gets the amount for the **neighbour's** category. | Supported if all three equal (`ADJACENT_HAPPINESS_BONUS`, amount may be negative) or exactly one non-zero (`ADJACENT_CATEGORY_BONUS` / `ADJACENT_CATEGORY_PENALTY` + `target_category`). **Mixed amounts (e.g. +1/+1/-1) = new engine work.** |
| `category_modifier` | `self` | `good`, `neutral`, `evil` | This creature's reaction toward each neighbour gets the amount for that neighbour's category. | Supported if exactly one non-zero (`SELF_BONUS_PER_CATEGORY`). Mixed = new. Not used in v1. |
| `ignore_category_penalty` | `self` | none | If this creature's category score toward a neighbour is negative, it is cancelled (personal dislike still counts). | Supported (`IGNORE_ALIGNMENT_PENALTY`). |
| `ignore_category_penalty` | `neighbors` | none | Neighbours' negative category score toward this creature is cancelled. | **New engine work** (neighbour-side variant of the same rule, in `_apply_neighbor_ability`). |
| `soften_negative` | `self` | `amount` | If this creature's reaction is negative, it rises by up to `amount`, never above 0. | Supported (`REDUCE_NEGATIVE_PENALTY`). |

All traits act after the critical check (D-003): a trait can never create or hide a critical conflict.
Existing `AMPLIFY_POSITIVE_BONUS` is not used by any v1 trait; no mechanic type is defined for it.
Recommendation for the Developer: implement `category_modifier` directly as three integers rather than mapping to the old enum; the mapping above is only to show which v1 traits already work.

Considered and not used in v1 (would need new engine work, no strong lore fit found yet): seat-position mechanics (table end, next to host — host is not seated today).
**No creature tags for now (D-029):** tags such as `fire` / `noise` / `horse` are not introduced; lore-derived fears stay as cells in `relationships.csv`. Revisit when the roster grows noticeably.

### Trait list

| Creature | Trait id | Mechanic | Numbers | Player reading (draft, for the narrative designer) | Engine |
|---|---|---|---|---|---|
| alpakarakush | `alpakarakush_protector` | category_modifier, neighbors | good +1 | Good neighbours +1 | supported |
| kumaiyk | `kumaiyk_gaze` | category_modifier, neighbors | evil -1 | Evil neighbours -1 | supported |
| tulpar | `tulpar_three_worlds` | ignore_category_penalty, self | - | Not bothered by evil neighbours' nature | supported |
| suu_eesi | `suu_eesi_placeholder` | category_modifier, neighbors | neutral +1 | Neutral neighbours +1 (prototype ability, no lore) | supported |
| doo | `doo_carefree` | soften_negative, self | 1 | Its bad moods are 1 milder | supported |
| ui_eesi | `ui_eesi_hearth` | category_modifier, neighbors | good +1, neutral +1, evil -1 | Good and neutral neighbours +1, evil neighbours -1 | **new** (mixed) |
| albarsty | `albarsty_night_rider` | category_modifier, neighbors | good -1 | Good neighbours -1 | supported |
| zheztyrnak | `zheztyrnak_at_the_fire` | ignore_category_penalty, self | - | Calm beside anyone | supported |
| ubyr | `ubyr_hidden` | ignore_category_penalty, neighbors | - | Neighbours do not sense its evil nature | **new** |
| azhydaar | `azhydaar_tribute` | category_modifier, neighbors | -1 / -1 / -1 | All neighbours -1 | supported |

Worked examples (show trait order):
- Tulpar next to Albarsty: Tulpar -> Albarsty before = -2 + -2 = -4, critical. Albarsty's trait (good neighbours -1) -> -5. Tulpar's own trait cancels category -2 -> -3. Still critical (flag set before traits).
- Kumaiyk next to Ubyr: Kumaiyk -> Ubyr before -2; Ubyr's trait cancels the category part -> 0. Ubyr -> Kumaiyk before -2; Kumaiyk's trait -> -3.
- Doo next to Kumaiyk: Doo -> Kumaiyk before -2; Kumaiyk's trait -> -3; Doo's trait -> -2.

## 6. Creatures: design notes with lore citations

Lore files are in `lore/`. Quotes are short fragments; the rest is paraphrase.

**alpakarakush — GOOD** (`Алпкаракуш.pdf`, `Алпкаракуш 2.pdf`). Huge black golden eagle sent by the Sky; appears in the hour of danger, carries the hero over mountains and chasms, then vanishes. File 2: embodies strength, "защита рода" (protection of the kin), luck. Trait `protector`: protection of the kin -> good neighbours +1. Same mechanic as the prototype ability family (prototype: self +1 per good neighbour); changed to a neighbour effect because the lore is about helping others, not itself.

**kumaiyk — GOOD** (`Кумайык-легенда.pdf`, `Кумайык-инфо.pdf`). Hound raised from a snow-vulture chick; served people; Manas's taigan (`Кумайык-инфо`, Manas epic). The she-wolf that feared neither dogs, people nor eagle retreated after one look. Trait `gaze`: evil neighbours -1 (the predator senses mortal danger). GDD fear of fire / dark water has no lore and is not used.

**tulpar — GOOD** (`Тулпар.pdf`). Winged steed of the Upper world, born with the batyr, foresees danger, crosses the borders of the three worlds, nothing stops it including the underworld; does not tolerate another's will; follows the dead warrior into the world of the dead. Trait `three_worlds`: ignore negative category score (belongs to all worlds, unafraid of underworld beings).

**suu_eesi — NEUTRAL — no lore — needs narrative review.** Category kept from current data. Trait is the prototype ability (neutral neighbours +1) kept only as a placeholder. No relationships.

**doo — EVIL** (D-020; `Дөө.pdf`, transcription in section 12). One-eyed mountain-sized giant, man-eater, carries a pine as a whip, feasts for days, sleeps for weeks; feared neither beasts nor armed warriors and became careless, undone by its own stupidity and human cunning. Trait `carefree`: own negative reactions softened by 1 (confirmed by D-034; gluttony rejected because it duplicates Azhydaar's effect).

**ui_eesi — NEUTRAL** (`Уй ээси.pdf`). Spirit of the dwelling that comes with the first fire under a new roof; quiet guardian while the hearth is honoured, the traveller received and no kin blood shed; warns hosts at night; when the house fills with cruelty and betrayal it turns hostile. Trait `hearth`: good and neutral neighbours +1, evil neighbours -1 (guardian to the kind, hostile to cruelty). Needs new engine work (mixed amounts).

**albarsty — EVIL** (`Албасты(Ала-Басу).pdf`, `Албасты(Ала-Басу)2.pdf`). Night spirit in the shape of a black-haired woman; sits on sleepers' chests and strangles them; brings illness; rides horses to exhaustion; fears fire, bright light and loud noise (file 1); retreats only before fire (file 2). Trait `night_rider`: good neighbours -1 (she torments people and horses). Mechanic kept from the prototype ability, now with a lore reason.

**zheztyrnak — EVIL** (D-020; `Жезтырнак.pdf`). Beautiful woman in rich clothes who comes to a lone traveller's campfire and calmly sits opposite, as if he were on her land; a hunter with metal claws; reads the traveller first; true face unknown; only the cunning escape. Trait `at_the_fire`: ignore negative category score (sits calmly beside anyone). Same mechanic as the prototype ability. GDD "avoids open light" contradicts this file (she sits at the fire) and is not used.

**ubyr — EVIL** (`Убыр.pdf`). Insatiable bodiless spirit that lives inside living people; at night leaves as a fireball, enters houses, steals infants, torments sleepers; hard to find among people (a wound on the spirit appears on its host); after the host dies it eats rain clouds from the grave (drought); ended by an oak stake. Trait `hidden`: neighbours do not get the negative category score toward it ("найти его среди людей было непросто"). New engine work. GDD fear of fire / sacred symbols has no lore.

**azhydaar — EVIL** (`Ажыдаар.pdf`). Dragon in a cave above a village; demanded a ram a day, then girls; threatened to destroy the village; nobody dared refuse; killed by Ali with the sword Zulfiqar, body burned. Trait `tribute`: all neighbours -1 (everyone beside him pays). The prototype had no ability.

## 7. Relationships: provenance of every non-empty cell

No pair in the 10 lore files mentions another roster creature by name, so **every link below is `derived`; none is `explicit`.** Derivations use only traits stated in the files. 11 directed cells in 7 pairs.

| Observer -> target | Attitude | Score before | Type | Reasoning and source |
|---|---|---|---|---|
| tulpar -> albarsty | dislike | -4 critical | derived | Albarsty rides horses to exhaustion at night (`Албасты(Ала-Басу).pdf`, `...2.pdf`); Tulpar "не терпит чужой воли" (`Тулпар.pdf`). |
| albarsty -> alpakarakush | dislike | -4 critical | derived | She is driven off by noise, "криком, грохотом" (`Албасты(Ала-Басу).pdf`); Alpkarakush arrives with "грохот крыльев" (`Алпкаракуш.pdf`). Only cell kept from the prototype `.tres` (now with a lore reason). |
| albarsty -> ui_eesi | dislike | -2 | derived | Fears fire (both Albarsty files); Ui Eesi comes "вместе с пламенем", warns with a sudden flare of flame (`Уй ээси.pdf`). |
| ui_eesi -> albarsty | dislike | -2 | derived | Ui Eesi guards the sleeping household and turns against cruelty (`Уй ээси.pdf`); Albarsty strangles sleepers in their beds (both Albarsty files). Stays `dislike`, not `hate` (D-030). |
| ui_eesi -> ubyr | dislike | -2 | derived | Same guardian role (`Уй ээси.pdf`); Ubyr enters houses at night, steals infants, torments sleepers (`Убыр.pdf`). Stays `dislike`, not `hate` (D-030). |
| kumaiyk -> doo | dislike | -4 critical | derived | Kumaiyk's story is a hunter's dog against a predator that ravaged the herds (`Кумайык-легенда.pdf`); Doo devours livestock and people (`Дөө.pdf`). |
| kumaiyk -> azhydaar | dislike | -4 critical | derived | Same herd-guardian reasoning; Azhydaar took a ram a day (`Ажыдаар.pdf`). |
| tulpar <-> alpakarakush | like (both) | 3 | derived | Both carry heroes where people cannot go and both come from above: "существо Верхнего мира" (`Тулпар.pdf`), "посланный самой небесной силой" (`Алпкаракуш.pdf`). |
| tulpar <-> kumaiyk | like (both) | 3 | derived | Both are the batyr's companions: Kumaiyk is Manas's taigan (`Кумайык-инфо.pdf`); a Tulpar is born with every great batyr (`Тулпар.pdf`). |

**Removed by D-031 (2026-11-14):**
- `tulpar -> zheztyrnak` dislike — basis too weak (Tulpar foresees danger vs Zheztyrnak's victims fail to see it). Zheztyrnak now has no critical enemy; accepted, no link is invented to meet the GDD target.
- `albarsty -> tulpar` like — "loves horses" means a tormentor's attraction, but a `like` cell reads as sympathy to the player.

Prototype `.tres` values **not** carried over (no lore support): alpakarakush -> albarsty dislike, alpakarakush -> azhydaar dislike, azhydaar -> albarsty like, azhydaar -> alpakarakush dislike, azhydaar -> suu_eesi dislike, suu_eesi -> azhydaar dislike, albarsty -> azhydaar like, zheztyrnak -> suu_eesi like. All others in those files involve non-roster creatures.
GDD pairs not used (no lore, see `docs/inventory.md` 2.4): Alpkarakush+Kumaiyk, Ubyr+Ui Eesi as friends, Tulpar vs Zheztyrnak.

## 8. GDD target check (>= 2 friends, >= 1 critical enemy)

The GDD target is a **checklist, not a rule** (D-032). Creatures that miss it for lack of lore stay as they are; no relationship is invented to meet it.
Definitions (D-032): **friend** = score before traits >= +2 in the direction creature -> other, category score included. **Critical enemy** = a pair that is critical in either direction (score before traits <= -4).

| Creature | Friends (creature -> other >= 2) | Of which personal `like` | Critical enemies | Target |
|---|---|---|---|---|
| alpakarakush | kumaiyk, tulpar | tulpar | albarsty | met |
| kumaiyk | alpakarakush, tulpar | tulpar | doo, azhydaar | met |
| tulpar | alpakarakush, kumaiyk | both | albarsty | met |
| suu_eesi | none | none | none | **missing target — sent to narrative brief 01** |
| doo | albarsty, zheztyrnak, ubyr, azhydaar | none (category) | kumaiyk | met |
| ui_eesi | none | none | none | **missing target — sent to narrative brief 01** |
| albarsty | doo, zheztyrnak, ubyr, azhydaar | none (category) | alpakarakush, tulpar | met |
| zheztyrnak | doo, albarsty, ubyr, azhydaar | none (category) | none | **missing target — sent to narrative brief 01** |
| ubyr | doo, albarsty, zheztyrnak, azhydaar | none (category) | none | **missing target — sent to narrative brief 01** |
| azhydaar | doo, albarsty, zheztyrnak, ubyr | none (category) | kumaiyk | met |

Narrative brief: `docs/briefs/narrative_01_creatures.md`.
Why each one misses:
- **suu_eesi**: no lore at all.
- **ui_eesi**: friends need a `like` (NEUTRAL toward anyone scores at most +1) and no file shows Ui Eesi favouring a roster creature; a NEUTRAL cannot reach -4 with current numbers (0 + -2), and `hate` is not adopted (D-030).
- **zheztyrnak**: its only critical enemy was the removed weak link (D-031).
- **ubyr**: only lore-derived enemy is Ui Eesi at -2 (not critical).

## 9. Gaps (no lore — needs narrative review)

- Suu Eesi: everything (category, trait, all 18 relationship cells).
- Section 7 fills 11 directed cells in 7 pairs; the other 38 of 45 pairs have no relation in either direction. Highest-value questions (also in narrative brief 01):
  - Ui Eesi: anyone it welcomes (friend)? Not in lore.
  - Ubyr: a critical enemy among the good creatures?
  - Zheztyrnak: any lore-backed enemy?
  - Albarsty <-> Ubyr: both night stranglers of sleepers (`Албасты*.pdf`, `Убыр.pdf`) — similarity, not a stated bond; left empty.
  - Suu Eesi <-> Ubyr: Ubyr eats rain clouds (drought, `Убыр.pdf`); an enmity with a water spirit is plausible but Suu Eesi has no lore.
  - Alpakarakush -> albarsty / azhydaar (helper of heroes against calamity): no file links them; left at category -2.
  - Doo <-> other evils, Azhydaar <-> others: nothing stated.

## 10. Draft levels and verification

Status of all three: **`unverified`**. Recalculated 2026-11-14 after D-031 with a throwaway Node.js brute-force (not in the repo) that reads the `balance/` CSVs and models **only category + relationships + critical threshold. Traits are NOT modelled**, so real totals will differ (most traits shift a pair by 1-2). Counts include mirror arrangements (a linear table read backwards scores the same), so distinct solutions = half.

| Level | Host | Seats | Creatures | Win condition | Arrangements | Pass | Best / worst total |
|---|---|---|---|---|---|---|---|
| `yurt_01` | harmony_spirit | 4, linear | alpakarakush, tulpar, ui_eesi, albarsty | total >= 4, critical <= 0 | 24 | 4 (16.7%), 2 distinct | 4 / -10 |
| `yurt_02` | harmony_spirit | 5, linear | kumaiyk, tulpar, ui_eesi, doo, zheztyrnak | total >= 8, critical <= 0 | 120 | 14 (11.7%), 7 distinct | 12 / -14 |
| `yurt_03` | discord_spirit | 5, linear | albarsty, tulpar, kumaiyk, azhydaar, ubyr | total <= 0, critical >= 2 | 120 | 24 (20.0%), 12 distinct | 10 / -20 |

Change vs the first draft: pass counts match the owner's recalculation (yurt_01 and yurt_03 unchanged, yurt_02 12 -> 14). Worst totals moved (yurt_01 -9 -> -10, yurt_02 -16 -> -14, yurt_03 -19 -> -20) because `albarsty -> tulpar` went from -1 to -2 and `tulpar -> zheztyrnak` from -4 to -2. yurt_02 no longer has a tulpar-zheztyrnak trap; its only critical trap is kumaiyk-doo.

Hand check, `yurt_01` solution `alpakarakush | tulpar | ui_eesi | albarsty`:
alpakarakush<->tulpar 3 + 3 = 6; tulpar<->ui_eesi 1 + 1 = 2; ui_eesi<->albarsty -2 + -2 = -4; total 4, no critical. Passes (>= 4). Any arrangement with albarsty next to alpakarakush or tulpar is critical.

Design intent: yurt_01 teaches "keep Albarsty away from the sky creatures, the hearth spirit can take her"; yurt_02 has one critical trap (kumaiyk-doo) and rewards grouping the good creatures; yurt_03 is the first Discord level, the player must create both possible critical pairs (tulpar-albarsty and kumaiyk-azhydaar) — 2 is the maximum available in that set.
Next step: rerun with the Godot balance tester once it exists, with traits, and set `verified`.

## 11. Proposed number changes (NOT applied; current CSV values are unchanged)

- **P1 — attitude `hate` = -4: NOT adopted this round (D-030). Open item, revisit only together with a yurt_01 rework.** It would add `attitude.hate` to `config.csv` and a `hate` cell value, used for ui_eesi -> albarsty and ui_eesi -> ubyr (-2 -> -4, critical), giving Ui Eesi and Ubyr a lore-backed critical enemy (D-022). Without traits it makes the current yurt_01 unsolvable: 0 of 24 pass (best total 2), because Albarsty then always sits next to Alpkarakush, Tulpar or Ui Eesi and all three pairs are critical. yurt_02 (14) and yurt_03 (24) are unaffected (no ui_eesi/albarsty or ui_eesi/ubyr adjacency possible in them).

  **yurt_01 rework variants for P1 — NOT applied** (brute-force without traits; computed both with `hate` on ui_eesi -> albarsty and ui_eesi -> ubyr, and with current values):

  | Variant | Seats | Creatures | Win condition | With `hate`: pass / best / worst | Without `hate`: pass / best / worst | Hand check of a solution |
  |---|---|---|---|---|---|---|
  | A — neutral buffer | 4, linear | alpakarakush, tulpar, suu_eesi, albarsty | total >= 8, critical <= 0 | 4 of 24 (16.7%), 8 / -10 | same | alp-tul 6, tul-suu 2, suu-alb 0 = 8 |
  | B — evil buffer | 4, linear | alpakarakush, tulpar, zheztyrnak, albarsty | total >= 6, critical <= 0 | 4 of 24 (16.7%), 6 / -16 | same | alp-tul 6, tul-zhe -4, zhe-alb 4 = 6 |
  | C — keep Ui Eesi, 5 seats | 5, linear | alpakarakush, tulpar, ui_eesi, zheztyrnak, albarsty | total >= 8, critical <= 0 | 8 of 120 (6.7%), 12 / -20 | 12 of 120 (10.0%), 12 / -18 | alp-tul 6, tul-uy 2, uy-zhe 0, zhe-alb 4 = 12 |

  Notes:
  - A and B do not contain Ui Eesi, so they are identical with or without `hate`: safe to ship before the P1 decision. A uses Suu Eesi, which has no lore (`needs_review`); B with `doo` instead of `zheztyrnak` gives identical numbers.
  - B teaches "evil sits with evil": Albarsty must sit next to Zheztyrnak, the GOOD/EVIL boundary costs -4 but is not critical.
  - C keeps the hearth-spirit theme and teaches the most (two kinds of buffer), but is harder (6.7% with `hate`) and is a 5-seat first level.
  - Recommendation: B for the first level (no lore gap, independent of P1); C as a later Spirit Yurt level if P1 is adopted.
- **P2 — do not change `attitude.dislike` to -3 or `category_score.neutral.evil` to -1** as alternatives to P1: with -3, every GOOD/EVIL pair with any dislike goes to -5 and NEUTRAL/EVIL dislikes still only reach -3 (or -4 only if both are changed, which would make all derived -2 neutral links critical at once). P1 is the narrower lever.
- **P3 — review `tribute` and `night_rider` together**: two negative auras among 5 evils plus Kumaiyk's evil -1 may push Harmony totals low once traits are modelled. Decide after the tester runs.

## 12. Doo lore transcription record

`lore/Дөө.pdf` has no text layer (pdftotext fails). Transcription read visually; **verified against the scan 2026-11-14** (D-033). The original has a paragraph break after «…целыми месяцами».

> В глухих ущельях, куда редко ступала нога человека, обитали великаны Дөө. Ростом с гору, с единственным глазом посреди лба, они обладали чудовищной силой. Вместо кнута Дөө носил целую сосну, а его аппетиту позавидовала бы сотня голодных волков. Он мог пировать несколько суток подряд, пожирая скот и людей, а насытившись, укладывался спать, подстелив одно ухо и укрывшись другим. Его сон длился неделями, а порой и целыми месяцами.
>
> Дөө привык брать всё, что пожелает. Он не боялся ни зверей, ни вооружённых воинов, ведь любого человека мог раздавить одной рукой. Оттого и стал беспечным, считая людей слишком слабыми, чтобы представлять угрозу. Но в кыргызских сказках даже таким чудовищам приходил конец. И чаще всего губила великанов не сила богатырей, а собственная глупость и человеческая хитрость.

Used for: EVIL category (man-eater, D-020), trait `doo_carefree` ("не боялся ни зверей, ни вооружённых воинов ... стал беспечным", D-034), kumaiyk -> doo dislike ("пожирая скот").

## 13. Open questions

Open:
1. P1 `hate` (D-030) together with a yurt_01 rework: pick variant A, B or C (section 11), or keep the current yurt_01 and no `hate`.
2. Enemies / friends for suu_eesi, ui_eesi, zheztyrnak, ubyr: waiting for narrative brief 01.

Closed 2026-11-14:
- Ids `tulpar`, `doo`, `ubyr`, trait ids, level ids `yurt_01..03`, key pattern `trait.<trait_id>.name|description` — approved (D-028).
- Transliteration of the two pending ids — renamed to `kumaiyk` / `ui_eesi` (D-035).
- Creature tags — not now (D-029).
- `hate` attitude — not adopted this round (D-030); remains open item P1 above.
- `tulpar -> zheztyrnak` and `albarsty -> tulpar` — removed (D-031).
- Friend definition — score before traits >= +2, category included; GDD target is a checklist (D-032).
- Doo transcription — verified (D-033).
- Doo trait — `doo_carefree` (D-034).
