# TODO

## User Tasks

### Sprites Needed
Placeholder sprite is in **slot `26`** of `country-creek.p8` (pink border with white `?`). Draw final sprites in `country-creek.p8` and update the sprite IDs in `src/data.lua` *(note: slots `24` and `25` already have unused art drawn in `country-creek.p8`)*:

- [x] **counter** (`make_counter` in `src/data.lua`) — 37
- [x] **alfredo** (`make_cook` -> `make_dish` in `src/data.lua`) — plate 27
- [x] **parm** (`make_cook` -> `make_dish` in `src/data.lua`) — plate 27
- [x] **burger** (`make_cook` -> `make_dish` in `src/data.lua`) — plate 27
- [x] **fine patron** (`init_data` -> `make_patron` in `src/data.lua`) — person 25
- [x] **odd patron** (`init_data` -> `make_patron` in `src/data.lua`) — person 25
- [x] **tattered patron** (`init_data` -> `make_patron` in `src/data.lua`) — person 25
- [x] **monitor** (`make_monitor` in `src/data.lua`) — 28
- [x] **computer** (`make_computer` in `src/data.lua`) — 39
- [x] **bearskin rug** (`make_bearskin_rug` in `src/data.lua`) — 30
- [x] **pantry shelves** (`make_pantry_shelves` in `src/data.lua`) — 31
- [x] **tuna can** (`make_tuna` in `src/data.lua`) — 36
- [x] **bookshelf** (`make_office_bookshelf` in `src/data.lua`) — 29
- [x] **cat** (`make_cat` in `src/data.lua`) — 24
- [x] **mouse hole** (`make_mouse_hole` in `src/data.lua`) — 34
- [x] **alien** (`make_alien` in `src/data.lua`) — 38
- [x] **manager** (`make_manager` in `src/data.lua`) — person 25
- [x] **employee** (waiter; `make_waiter` in `src/data.lua`) — person 25
- [x] **portal console** (`make_portal_console` in `src/data.lua`) — 46
- [x] **alienito** (`make_small_alien` in `src/data.lua`) — 40
- [x] **big alien** (`make_big_alien` in `src/data.lua`) — 41
- [x] **hover chair** (`make_hover_chair` in `src/data.lua`) — 42
- [x] **nav computer** (`make_nav_computer` in `src/data.lua`) — 43
- [x] **reactor** (`make_reactor` in `src/data.lua`) — 44
- [x] **reactor computer** (`make_reactor_computer` in `src/data.lua`) — 39
- [x] **stasis pod** (`make_stasis_pods` in `src/data.lua`) — 45
- [x] **stasis computer** (`make_stasis_computer` in `src/data.lua`) — 39
- [x] **pickpocket's journal** (`make_journal` in `src/data.lua`) — 6

### Writing Needed
- [x] Fill out `info/descriptions.txt` for the base rooms, objects, keys, notes, and locks.
- [x] Fill out **section 9** of `info/descriptions.txt` (intro, cook's quest, staff meeting, manager, waiter, abduction, front door, ending).
- [x] Fill out **section 10** of `info/descriptions.txt` (staff room window, den fireplace, north hallway window).
- [x] Fill out **section 11** of `info/descriptions.txt` (spaceship rooms, objects, computers, big/small alien, locks).
- [x] Fill out **section 12** of `info/descriptions.txt` (pickpocket's journal entry, plus temporary `south_hallway` and `landing` descriptions pointing to the closet after the computer turns on).

### Design / Plot Needed
- [x] **Flesh out the alien spaceship section** — sketched in `info/IMG_0097.heic` and implemented.

## Agent Tasks

- [x] **Apply `info/descriptions.txt` into `src/data.lua`** (base rooms, objects, keys, puzzles, locks, `closet` room, and spawning the first alien in `office`).
- [x] **Implement starting map item/system** (`"map"` main action, PICO-8 `map()` + `mset()` with sprite `47`, floors 1 / 2 / spaceship, flashing current room, D-pad red cursor over visited rooms, `"change floor"` button).
- [x] **Import section 9 of `info/descriptions.txt`** into `src/data.lua`.
- [x] **Import section 10 of `info/descriptions.txt`** into `src/data.lua` and `src/main.lua`.
- [x] **Import section 11 of `info/descriptions.txt`** into `src/data.lua`.
- [x] **Implement large story-state transitions**:
  - [x] Intro, first talking to the cook (pantry key quest), serving
  - [x] Staff meeting (cook/manager/waiter move to staff room, patrons leave)
  - [x] The abduction (NPCs disappear, stairwell unlocks, front door message changes)
  - [x] Wire the front door lock to `end_game()` once compatriots are freed and self-destruct is armed
  - [x] Doors changing dynamically (`landing` south `closet` turns into `portal` -> `portal_room` after unlocking the computer)
- [x] **Support directions that don't go anywhere** (staff room window, den fireplace, north hallway window, lobby front door — using dummy rooms + locks; elevator removed).
- [x] **Add pickpocket's journal to Guest Room 1 desk** (`guest_room1` desk contents, using text from section 12 of `info/descriptions.txt`).
- [x] **Temporarily update `south_hallway` and `landing` descriptions** after activating the computer in `computer_room` (pointing the player to the closet), and restore their original descriptions once the player enters `portal_room` (using text from section 12 of `info/descriptions.txt`).
