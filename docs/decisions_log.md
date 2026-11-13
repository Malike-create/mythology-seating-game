# decisions_log.md

Append-only log of accepted decisions. Never rewrite old entries: to reverse a decision, add a new entry that references it.
Maintained by Director. Every agent reads this file before work and must not violate a decision without a new entry.
Format: `ID | date | decision | reason | decided by`.

| ID | Date | Decision | Reason | By |
|---|---|---|---|---|
| D-001 | 2026-11-07 | Content (creatures, hosts, levels, locations) lives in `.tres`, not in code | Data-driven: add levels without code changes | team |
| D-002 | 2026-11-07 | Player-visible text only via localization keys; creature ids are never translated | Multiple languages; relationships reference ids | team |
| D-003 | 2026-11-07 | Critical conflict is decided by the score before abilities, threshold −4 | Abilities must not hide a conflict | team |
| D-004 | 2026-11-07 | Six agent roles: Developer, Director, Critic, Game Designer, Narrative Designer, UI/UX Designer | Seventh role not needed | team |
| D-005 | 2026-11-07 | An agent edits only the files assigned to it | Edits in foreign files broke working features | team |
| D-006 | 2026-11-07 | Agents work in branch `dev`, hand over via structured handoff | Isolation from `main` | team |
| D-007 | 2026-11-07 | Critic never fixes; runs the project in Godot before review to catch SCRIPT/PARSE ERROR | Separate finding from fixing | team |
| D-008 | 2026-11-07 | Line limits: orchestrators ≤300, data classes ≤250, feature components ≤200 | Readability, SRP | team |
| D-009 | 2026-11-07 | Visuals are shown via `show_*()` functions | Animation can be added later without changing call sites | team |
| D-010 | 2026-11-07 | Simple tasks skip the handoff chain (direct command to Developer). Developer may fix obvious grammar errors in content files | Fewer steps | team |
| D-011 | 2026-11-07 | When pitch deck and GDD disagree, the pitch deck wins | Pitch is more current | owner |
| D-012 | 2026-11-07 | From pitch: price $9.99–14.99; locations Spirit Yurt / Mountain Lake / Sacred Grove; hosts Harmony and Chaos (Nature out of MVP); working title Myth Card Game; album is called "Mythology Gallery" | Follows from D-011 | Director per D-011 |
| D-013 | 2026-11-07 | Hand of 4 cards, coins, night locations, random location choice are not in the vertical slice | Not in pitch; revisit after slice | Director per D-011 |
| D-014 | 2026-11-13 | Agent documentation is written in English; answers to the owner are in Russian | Owner decision | owner |
| D-015 | 2026-11-13 | Approved roster (10): Alpkarakush, Kumayik, Tulpar, Suu Eesi, Doo, Uy Eesi, Albarsty, Zheztyrnak, Ubyr, Azhydaar | Owner decision; matches GDD list and `lore/` | owner |
| D-016 | 2026-11-13 | Narrative Designer is a human team member. Agents prepare task briefs; the owner hands them over. Localization keys are specified by the owner separately | Real person on the team | owner |
| D-017 | 2026-11-13 | Line limits and SRP apply to our new code only. Existing code is not refactored; it is edited only when our work is inside that piece and there is no way around it. Each feature = its own scene/script/branch | Do not break existing work | owner |
| D-018 | 2026-11-13 | Languages: ru, en, ky. Translations live in JSON files, not hard-coded. Minimum hard-coding overall; discuss and do it well rather than fast | Owner decision | owner |
| D-019 | 2026-11-13 | Spelling is «Албарсты»; id `albarsty` stays | Owner decision | owner |
| D-020 | 2026-11-13 | Creature categories follow lore: Doo is EVIL; Zheztyrnak is EVIL (same principle) | Lore over GDD | owner |
| D-021 | 2026-11-13 | Discord host requires critical conflicts (current code is correct; GDD 5.2 wording is superseded) | Owner decision | owner |
| D-022 | 2026-11-13 | Neutral creatures may have strong bonds and critical conflicts when lore supports it; balance is derived from lore, formula numbers may change | Owner decision | owner |
| D-023 | 2026-11-13 | Non-roster creatures (`umai_ene`, `ak_ilbirs`, `too_eesi`, `zhelmoguz_kempir`) and the levels using them stay in the code untouched | Not our part (D-017) | owner |
| D-024 | 2026-11-13 | Id `alpakarakush` stays as is; player sees the localized name «Алпкаракуш». Portrait file `zhetyrnak.jpg` stays as is | Renaming would silently break relationships in non-roster creatures and old levels (D-023); ids are never shown to the player | owner |

| D-025 | 2026-11-13 | Creature abilities are kept but reworked into lore-based traits visible to the player; one trait per creature for the vertical slice | Pitch: "traits and relationships inspired by folklore become puzzle mechanics"; GDD: preferences, fears, favourite position | owner |
| D-026 | 2026-11-13 | All balance (creatures, traits, relationships, formula numbers) and per-level balance live in a separate table, editable and testable without code | Owner decision | owner |
| D-027 | 2026-11-13 | Balance table = CSV files in `balance/` in the repo, read by the game at startup (no `.tres` generation). Only ids, keys and numbers in balance CSVs (no visible text). Loader accepts `;` and `,`, validates and reports file + line on errors. Balance CSVs are marked "keep file" so Godot does not import them as translations. A balance tester (Godot headless, reuses domain code) brute-forces level arrangements and writes a report. Supersedes D-001 for approved-roster content; non-roster content stays in `.tres` (D-023) | Agents can read/edit repo files; git shows every change; single source of truth; fast edit-test loop | owner |

## Open questions
- Creature abilities (7 types, code-only mechanic): keep, change or drop?
- Lore for Suu Eesi.
- Mythology consultant.
- What keeps the player after 100% gallery.
