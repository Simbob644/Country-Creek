# Country Creek B&B — Plot Graph & Notes

Transcribed from `info/IMG_0035.HEIC`.

## Plot Progression

```mermaid
flowchart TD
    A["1. Newbie at Country Creek B&B (given a map)"] --> B["2. Bring food to patrons"]
    B --> C["3. Find key in den to unlock pantry"]
    C --> D["4. Staff meeting called; everyone disappears at 9:57 PM; front door locked — find manager who has key"]
    D --> E["5. Go to office: find resignation note & key to locker in staff room"]
    E --> F["6. Locker has note giving book combo for office"]
    F --> G["7. Computer room opened; computer needs code + weird key (desk code is for pantry safe)"]
    G --> H["8. Pantry safe has master room key"]
    H --> I["9. Guest room 1: pickpocket's room w/ computer key lifted off manager"]
    I --> J["10. Guest room 2: half of code, evidence of mouse"]
    J --> K["11. Cat guarding mouse hole; needs tuna from pantry; second half of code in mouse hole"]
    K --> L["12. Computer turns on closet portal; first alien spawns in office"]
    L --> M["13. Enter spaceship via closet: sneak, save compatriots, trigger self-destruct & escape (TBD)"]
```

### Step-by-Step Sequence

1. You are a newbie at the Country Creek B&B. *(They give you a map.)*
2. You must bring food to patrons.
3. You must find key in den to unlock pantry.
4. Staff meeting called, everyone disappears, it is now 9:57 PM, front door is locked — **you must find manager who has key**.
5. Go to office, find resignation note, key to locker in staff room.
6. Locker has note giving book combo for office.
7. Computer room opened, see computer needing code + weird key; code on desk doesn't work (it's for pantry safe).
8. Pantry safe has master room key.
9. Guest room 1, pickpocket's room w/ computer key lifted off manager.
10. Guest room 2, half of code, evidence of mouse.
11. Cat is guarding mouse hole, needs tuna from pantry; second half of code is in mouse hole.
12. Computer turns on closet portal (turning the closet into a portal to the alien spaceship); the first alien spawns in the office on your way back to the closet.
13. Enter the spaceship through the closet portal — sneak or fight through the Portal Room, Nav Room, Stasis Room, and Reactor Room, release your compatriots, get the reactor self-destruct code (`806413`) from the manager, arm self-destruct, defeat the Big Alien (gives up after 1 attack), and escape out the Inn's front door. *(Transcribed from `info/IMG_0097.heic`.)*

### Story Stages (implemented)

Tracked by the global `story_stage` (reset in `init_data()`).

```mermaid
stateDiagram-v2
    [*] --> intro: game start (intro pages)
    intro --> key_quest: first talk to cook
    key_quest --> serving: give cook pantry key (or pantry already unlocked)
    serving --> meeting: talk to cook after all 3 patrons served
    meeting --> abducted: talk to manager
```

| Stage | What changes |
| --- | --- |
| `intro` | Intro pages play; start in staff room. Dining room has no patrons. Stairwell (N of dining room) locked: "do your work". Front door (E of lobby): "you're working". |
| `key_quest` | Cook has asked for the pantry key (in the den's bearskin rug). |
| `serving` | Cook takes the key, pantry unlocks, the 3 patrons appear in the dining room. Order → dishes → serve flow. |
| `meeting` | Cook leaves kitchen, patrons leave dining room; staff room gains cook, manager, waiter. |
| `abducted` | Manager's announcement cut short; all staff vanish; stairwell unlocks; front door now "literally locked". |

The front door leads to a dummy `front_door` room that is never entered; its lock (`front_door_lock`) will later call `end_game()`.

---

## Puzzles & Codes

### Office Bookshelf Combo (`MIXED` -> `RIGHT`)
- **Mixed (starting order):**
  1. *The Screwtape Letters*
  2. *The Last Battle*
  3. *Oliver Twist*
- **Right (solution order):**
  1. *The Last Battle*
  2. *Oliver Twist*
  3. *The Screwtape Letters*

### Pantry Safe Code
- **`1486`** *(found on a note on the computer desk in the Computer Room; unlocks the pantry wall safe containing the master key)*

### Computer Code
- **`092461`**
  - First half: **`092`** *(torn slip in Guest Room 2 desk)*
  - Second half: **`461`** *(torn slip in South Hallway mouse hole, revealed after giving tuna to the cat)*

### Reactor Self-Destruct Code
- **`806413`** *(given by the manager in the Stasis Room after releasing your compatriots; entered into the Reactor Computer to arm self-destruct and spawn the Big Alien in the Portal Room)*

---

## Floor Layout Reference (Sketch)

Compass: **N** up, **S** down, **W** left, **E** right.

### F1 (First Floor)
- **Staff room** (S of Lobby): lamp, round table, window (S wall)
- **Lobby** (N of Staff room, E of Dining room, S of Den): plant, front door (E wall)
- **Den** (N of Lobby): fireplace, bearskin rug *(hides pantry key)*, two chairs
- **Dining room** (W of Lobby, E of Kitchen, S of stairwell): table, chairs, patrons
- **Kitchen** (W of Dining room, N of Pantry): cabinet, stove, fridge, counter, cook
- **Pantry** (S of Kitchen): shelves, safe
- **Stairwell** (N of Dining room): stairs to F2

### F2 (Second Floor)
- **Landing** (top of stairs, S of South Hallway): **closet** (S — locked until computer unlocked; portal)
- **South Hallway (`SH`)** (N of Landing, E of Guest room 1, W of Office, S of North Hallway): cat *(give tuna -> spawns mouse hole holding second half of code, cat leaves)*
- **North Hallway** (N of South Hallway, W of Guest Room 2): window (W wall)
- **Guest room 1** (W of South Hallway)
- **Guest room 2** (E of North Hallway)
- **Office** (E of South Hallway, W of Computer Room): desk, **secret bookshelf** (E wall, hidden until solved — sets `office.directions.east` to Computer Room), *(first alien spawns here when computer activates)*
- **Computer Room** (E of Office, behind secret bookshelf): monitor *(code 092461 + thingy)*, computer *(holds safe code 1486 note)*

### Spaceship (via Landing S `portal` after Computer Room monitor activates)
- **Portal Room** (W of Landing via `closet door` east exit; E of Nav Room): two consoles/desks, `alienito` (extra-small pick-up-able alien), 1 alien *(you can leave freely until compatriots are freed; after that, you must arm self-destruct and get past the Big Alien who spawns here and blocks the Closet Door until attacked once)*
- **Nav Room** (W of Portal Room, S of Reactor Room, N of Stasis Room): Magnificent Hover Chair, nav computer *(alien plan to invade Earth)*, 3 aliens, window (W wall)
- **Reactor Room** (N of Nav Room): reactor, reactor computer *(code `806413`)*, 1 alien
- **Stasis Room** (S of Nav Room): stasis pods, stasis computer *(frees compatriots; manager gives code `806413` and unlocks front door)*, 1 alien
