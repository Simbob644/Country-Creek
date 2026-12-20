# TODO

## User Tasks

### Sprites Needed
Placeholder sprite is in **slot `26`** of `country-creek.p8` (pink border with white `?`). Draw final sprites in `country-creek.p8` and update the sprite IDs in `src/data.lua` *(note: slots `24` and `25` already have unused art drawn in `country-creek.p8`)*:

- [ ] **counter** (`make_counter` in `src/data.lua`) — currently using placeholder `26`
- [ ] **alfredo** (`make_cook` -> `make_dish` in `src/data.lua`) — currently using placeholder `26`
- [ ] **parm** (`make_cook` -> `make_dish` in `src/data.lua`) — currently using placeholder `26`
- [ ] **burger** (`make_cook` -> `make_dish` in `src/data.lua`) — currently using placeholder `26`
- [ ] **fine patron** (`init_data` -> `make_patron` in `src/data.lua`) — currently using placeholder `26`
- [ ] **odd patron** (`init_data` -> `make_patron` in `src/data.lua`) — currently using placeholder `26`
- [ ] **tattered patron** (`init_data` -> `make_patron` in `src/data.lua`) — currently using placeholder `26`
- [ ] **monitor** (`make_monitor` in `src/data.lua`) — currently using placeholder `26`
- [ ] **computer** (`make_computer` in `src/data.lua`) — currently using placeholder `26`
- [ ] **bearskin rug** (`make_bearskin_rug` in `src/data.lua`) — currently using placeholder `26`
- [ ] **pantry shelves** (`make_pantry_shelves` in `src/data.lua`) — currently using placeholder `26`
- [ ] **tuna can** (`make_tuna` in `src/data.lua`) — currently using placeholder `26`
- [ ] **bookshelf** (`make_office_bookshelf` in `src/data.lua`) — currently using placeholder `26`
- [ ] **cat** (`make_cat` in `src/data.lua`) — currently using placeholder `26`
- [ ] **mouse hole** (`make_mouse_hole` in `src/data.lua`) — currently using placeholder `26`
- [ ] **alien** (`make_alien` in `src/data.lua`) — currently using placeholder `26`
- [ ] **manager** (`make_manager` in `src/data.lua`) — currently using placeholder `26`
- [ ] **employee** (waiter; `make_waiter` in `src/data.lua`) — currently using placeholder `26`

### Writing Needed
- [x] Fill out `info/descriptions.txt` for the base rooms, objects, keys, notes, and locks.
- [x] Fill out **section 9** of `info/descriptions.txt` (intro, cook's quest, staff meeting, manager, waiter, abduction, front door, ending).

### Design / Plot Needed
- [ ] **Flesh out the alien spaceship section** — once the closet turns into a portal to the alien spaceship, design the spaceship layout, sneaking/encounters, rescuing your compatriots, setting the ship for self-destruction, and the escape sequence.

## Agent Tasks

- [x] **Apply `info/descriptions.txt` into `src/data.lua`** (base rooms, objects, keys, puzzles, locks, `closet` room, and spawning the first alien in `office`).
- [ ] **Implement starting map item/system** *(saved for later)*.
- [x] **Import section 9 of `info/descriptions.txt`** into `src/data.lua`.
- [ ] **Implement large story-state transitions**:
  - [x] Intro, first talking to the cook (pantry key quest), serving
  - [x] Staff meeting (cook/manager/waiter move to staff room, patrons leave)
  - [x] The abduction (NPCs disappear, stairwell unlocks, front door message changes)
  - [ ] Wire the front door lock to `end_game()` once the ending trigger is designed
  - [ ] Doors changing dynamically (e.g., `closet` changing into the door/portal to the spaceship after unlocking the computer)
- [ ] **Support directions that don't go anywhere** (walls/windows/front door/out-of-order elevator) *(saved for later)*.
  - *Potential fix:* point the exit at `to = nil` and use its lock/handler to describe what's on that wall.
  - *Caveat to solve:* `src/main.lua` currently reads `room.to.name` to draw the navigation compass, which would crash on `nil` and needs clear visual distinction so dead-end walls don't look like open paths during navigation.
