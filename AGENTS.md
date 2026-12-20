# Country Creek — Agent Reference

## Project Overview
Country Creek is a PICO-8 text-adventure / room-interaction game.

- `country-creek.p8` — PICO-8 cartridge (`#include src/data.lua`, `#include src/main.lua`, and `__gfx__` sprite sheet).
- `src/main.lua` — Engine loop (`_init`, `_update`, `_draw`), coroutine menu/dialogue helpers (`choose`, `say`, `input_code`), and verb dispatch (`attack`, `take`, `inventory`, `interact`, `hide`, `move`).
- `src/data.lua` — Game data: rooms (`make_room`), exits & locks (`make_exit`, `key_lock`, `code_lock`), object/NPC factories (`make_object`, `make_npc`, `show_contents`, `locked_box`), and room contents.
- `info/plot.md` — Plot progression, puzzles, codes, and floor layouts.
- `info/TODO.md` — Tracking list for remaining user work (especially sprites to draw).
- `info/descriptions.txt` — Plain-text fill-in sheet where the user writes needed descriptions, notes, dialogue, and lock messages for the agent to import into `src/data.lua`.

## Working With the User
- **All creative text belongs to the user.** Never invent room descriptions, object descriptions, item messages, or NPC dialogue. Ask the user to supply every player-facing string needed before writing it.
- **Plain-text fill-in workflow.** When multiple descriptions, dialogue lines, or messages are needed, write a clean plain-text fill-in sheet (e.g., `info/descriptions.txt`) outlining each field and optional defaults so the user can write their own text at their own pace and ask the agent to import it later. For single quick items, ask concisely with minimal chatter.
- **Placeholder sprites.** Slot `26` in `country-creek.p8` holds the shared placeholder sprite (pink-bordered `?`). Assign new objects without finished art to sprite `26` and add them to `info/TODO.md`.

## PICO-8 Conventions & Constraints
- **Lowercase strings only.** PICO-8 renders uppercase ASCII letters as special glyphs; keep all in-game strings strictly lowercase.
- **Line wrapping.** The screen is 128px wide (4px per character = **32 chars max per line**). Insert `\n` line breaks as needed without altering the user's wording. Keep narration to ~3–4 lines so it stays above the object menu (`omenu_y = 38`).
- **Object menus.** Drawn in 2 columns (`omenu_x = 18`, `hor_item_split = 58`, `vert_item_split = 10`, first row at `y = 48`) above the health bar (`y = 82`) and action menu (`y = 90`). Keep object names short and watch room object counts.
- **Multi-page dialogue.** Sequence multiple `say(...)` calls for separate dialogue pages.
- **Resettable state.** Initialize mutable quest/room state inside `init_data()` (or closures built there) so `reload()` cleanly resets the game.
- **PICO-8 Lua dialect.** Uses `!=`, `+=`, `-=`, `all()`, `add()`, `del()`, `deli()`, `tostr()`, `mid()`, `rnd()`.
