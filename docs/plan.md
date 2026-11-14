# plan.md — Roadmap

Maintained by Director. Updated after every accepted handoff.
Inputs: `docs/inventory.md` (gaps), `docs/decisions_log.md` (decisions), pitch deck (priority), GDD.

## Goal
- **Vertical slice by Q2 2027:** Spirit Yurt location, 6–7 levels, final art, Steam page.
- **MVP:** 10 creatures, 3 locations, 20 levels, 30–40 legend fragments, Mythology Gallery, ru / en / ky.
- Pitch schedule: prototype Q4 2026 (now) → vertical slice Q1–Q2 2027 → content Q3 2027 → release Q4 2027.

## Stage 0 — Process setup
1. ~~Configure Godot on the owner's PC~~ — done (4.7.2 Mono, `D:/Godot/`).
2. Push branch `dev`. Owner decides when.
3. Narrative brief 01 — written (`docs/briefs/narrative_01_creatures.md`), owner hands it over.

## Stage 1 — Foundations (new code, each its own feature branch)
Order is open; each item needs a spec agreed with the owner before coding.
1. **Balance table + loader + tester** (D-027). `balance/` CSVs, startup loader with validation, headless tester and level report. Moves formula numbers out of code for roster content.
2. **JSON localization** (D-018). `localization/ru|en|ky.json`, loader registering translations in `TranslationServer`, language setting saved. Migrate the 16 existing keys; old hard-coded strings stay until we work in those screens (D-017).

## Stage 2 — Roster content (game-designer + human narrative designer)
1. ~~Balance table v1: traits, relationship matrix, draft levels~~ — drafted; revision per D-028..D-034 in progress.
2. ~~Resolve transliteration of `kumayik` / `uy_eesi`~~ — `kumaiyk` / `ui_eesi` (D-035).
3. Narrative answers to brief 01 → fill gaps (Suu Eesi, enemies/friends for Zheztyrnak, Uy Eesi, Ubyr).
4. Sacred Grove location data.
5. Verify every roster level with the tester (after the loader + tester feature).
6. Open item P1 (D-030): `hate` attitude together with a `yurt_01` rework.
No creature tags for now (D-029).

## Stage 3 — Vertical slice
1. Engine support for traits and seat properties needed by Stage 2.1.
2. Emotion icons (`show_emotion()`), visible traits on cards.
3. 6–7 Spirit Yurt levels on the approved roster, Harmony and Discord.
4. Mythology Gallery minimum: fragments unlocked by combinations for one location, progress saved.
5. UI/UX specs, final art for the slice, sound and music.
6. Language switch in the menu. Steam page.

## Stage 4 — MVP content
20 levels, 3 locations, 30–40 fragments, full gallery, balance pass.

## Stage 5 — Polish and release
Native-speaker check (ky), QA, Steam build (`export_presets.cfg` exists), release.

## Deferred (D-013)
Hand of 4 cards, coins, night locations, random location order. Revisit after the slice.

## Next actions
1. Game designer: apply D-028..D-034 to `balance/**` and `docs/balance.md`, recalculate levels, propose `yurt_01` variants for P1.
2. Owner: hand brief 01 to the narrative designer.
3. Owner: choose the first Stage 1 feature (balance loader + tester, or JSON localization); Director drafts its spec.
