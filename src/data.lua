rooms = {}
inventory = {}
hidden = false
health = 15

function init_data()
    
    -- init menus
    main_menu = {
        "attack",
        "hide",
        "move",
        "take",
        "inventory",
        "interact"
    }

    dialogue_menu = {
        "continue"
    }

    inventory_menu = {
        "drop",
        "look at"
    }

    navigation_choice = {
        "north",
        "east",
        "west",
        "south"
    }

    death_menu = {
        "continue?",
        "quit?"
    }

    -- story stages: "intro", "key_quest", "serving", "meeting", "abducted"
    story_stage = "intro"
    seated_chairs = {}

    intro_pages = {
        "you are the newest employee at\ncountry creek bed and breakfast!\nthe manager just gave you your\napron, you should be so proud!",
        "manager\n\"we are glad to have you here at\nthe ccb&b.  well, no use dilly\ndallying, it's almost time for\ndinner.  go see what the cook\nneeds done.\"",
        "just go north and then west\nuntil you reach the kitchen."
    }

    -- init rooms

    staff_room = make_room{
        name = "staff room",
        description = "the staff room. the window\nis nice, i guess.",
        objects = {
            make_lamp(),
            make_round_table(),
            make_cabinet()
        }
    }

    lobby = make_room{
        name = "lobby",
        description = "the fancy lobby. plush carpet. \nlook! a chandelier. nice.",
        objects = {
            make_plant()
        }
    }

    den = make_room{
        name = "den",
        description = "the cozy den with a roaring\nfire. wow, bearskin rug!",
        objects = {
            make_plush_chair(),
            make_plush_chair(),
            make_bearskin_rug()
        }
    }

    local dining_patrons = {
        make_patron(
            "fine patron",
            "alfredo",
            "i'll have the chicken alfredo,\nmy good man",
            "well? where is my food?",
            "thank you.  *service at this\nplace is great!*"
        ),
        make_patron(
            "odd patron",
            "parm",
            "i'll have parmesan chicken with\nsauce and noodle, thank.",
            "i need fuel, please you",
            "mmm this looks good in\nmy tum tum."
        ),
        make_patron(
            "tattered patron",
            "burger",
            "cheezeburger.",
            "yo, where my vittles at?",
            "tanks! i'm starved!"
        )
    }

    dining_room = make_room{
        name = "dining room",
        description = "the beautiful dining room.",
        objects = {
            make_chair(),
            make_dining_room_table(),
            make_chair(),
            make_chair(),
            make_chair()
        }
    }

    local kitchen_counter = make_counter()

    kitchen = make_room{
        name = "kitchen",
        description = "the kitchen.  looks a bit grimy.",
        objects = {
            make_kitchen_cabinet(),
            make_stove(),
            make_refrigerator(),
            kitchen_counter,
            make_cook(dining_patrons, kitchen_counter)
        }
    }

    pantry = make_room{
        name = "pantry",
        description = "the pantry, lined with shelves\nof food.",
        objects = {
            make_wall_safe(),
            make_pantry_shelves()
        }
    }

    downstairs_hall = make_room{
        name = "stairwell",
        description = "a dimly lit hall.",
        objects = {
            
        }
    }

    landing = make_room{
        name = "landing",
        description = "the staircase landing.",
        objects = {
            
        }
    }

    office = make_room{
        name = "office",
        description = "the manager's office.  not\ntoo fancy.",
        objects = {
            make_office_desk(),
            make_office_bookshelf(function()
                office.directions.east = make_exit(computer_room)
            end)
        }
    }

    guest_room1 = make_room{
        name = "guest room 1",
        description = "a guest room.  seems a bit in a\ntizzy, items strewn about.",
        objects = {
            make_desk({make_computer_key()}),
            make_briefcase(),
            make_bed()
        }
    }

    guest_room2 = make_room{
        name = "guest room 2",
        description = "a guest room, though you can\nhardly tell. almost nothing\nwas touched.",
        objects = {
            make_desk({make_half_note1()}),
            make_bed()
        }
    }

    south_hallway = make_room{
        name = "south hallway",
        description = "the south part of the hall.\ncomfy carpet.",
        objects = {
            make_cat()
        }
    }

    north_hallway = make_room{
        name = "north hallway",
        description = "the north part of the hall.\ndim light."
    }

    computer_room = make_room{
        name = "computer room",
        description = "wow! a room filled with a huge\ncomputer. cool! the floor and\nwalls are metal.",
        objects = {
            make_monitor(function()
                landing.directions.south.lock = nil
                add(office.objects, make_alien())
            end),
            make_computer()
        }
    }

    closet = make_room{
        name = "closet",
        description = "a boring closet.  spiders, ugh."
    }

    -- dummy room: only exists so the lobby can show "front door"
    -- in the navigation menu. the lock never lets you in.
    front_door = make_room{ name = "front door" }

    -- connect rooms using keyed dictionaries
    local master_locked_msg = "it's locked.  i think there was\nsome kind of master key that\ncould unlock these doors."

    staff_room.directions = { north = make_exit(lobby) }
    lobby.directions = {
        south = make_exit(staff_room),
        north = make_exit(den),
        west  = make_exit(dining_room),
        east  = make_exit(front_door, front_door_lock)
    }
    den.directions = { south = make_exit(lobby) }
    dining_room.directions = {
        east  = make_exit(lobby),
        west  = make_exit(kitchen),
        north = make_exit(downstairs_hall, function()
            say("this is no time to explore, you\nhave work to do!")
            return false
        end)
    }
    downstairs_hall.directions = { east = make_exit(landing), south = make_exit(dining_room) }
    landing.directions = {
        west = make_exit(downstairs_hall),
        north = make_exit(south_hallway),
        south = make_exit(closet, function()
            say("you jiggle the handle,\nbut the door is locked.")
            return false
        end)
    }
    closet.directions = { north = make_exit(landing) }
    south_hallway.directions = {
        north = make_exit(north_hallway),
        west = make_exit(guest_room1, key_lock("master key", master_locked_msg, nil, false)),
        east = make_exit(office),
        south = make_exit(landing)
    }
    office.directions = { west = make_exit(south_hallway) }
    computer_room.directions = { west = make_exit(office) }
    north_hallway.directions = {
        south = make_exit(south_hallway),
        east = make_exit(guest_room2, key_lock("master key", master_locked_msg, nil, false))
    }
    guest_room2.directions = { west = make_exit(north_hallway) }
    guest_room1.directions = { east = make_exit(south_hallway) }
    kitchen.directions = {
        east = make_exit(dining_room),
        south = make_exit(pantry, key_lock("pantry key", nil, nil, true))
    }
    pantry.directions = { north = make_exit(kitchen) }


    current_room = staff_room
end

-- story
function play_intro()
    object_menu = nil
    for page in all(intro_pages) do say(page) end
end

function front_door_lock()
    if story_stage == "abducted" then
        -- later: once the ending trigger exists,
        -- call end_game() here instead
        say("the front door is locked!  the\nonly one with the key is the\nmanager, you better go find him.")
    else
        say("you can't leave now, you just\nstarted work!")
    end
    return false
end

-- not wired up yet (ending trigger isn't designed)
function end_game()
    say("you made it out.  just in time,\ntoo! the whole building explodes\nin a fiery inferno.  at least\nthe aliens will never be able to\ninvade earth.")
    say("you never know why the aliens\nnever abducted you, but you do\nknow one thing: you need better\nchoice of workplace.")
    say("the end")
    stop()
end

function find_item(name)
    for item in all(inventory) do
        if item.name == name then return item end
    end
end

function pantry_unlocked()
    return kitchen.directions.south.lock == nil
end

function all_patrons(patrons, field)
    for p in all(patrons) do
        if not p[field] then return false end
    end
    return true
end

function seat_patrons(patrons)
    for p in all(patrons) do
        for i = #dining_room.objects, 1, -1 do
            if dining_room.objects[i].is_dining_chair then
                add(seated_chairs, deli(dining_room.objects, i))
                break
            end
        end
        add(dining_room.objects, p)
    end
end

function unseat_patrons(patrons)
    for p in all(patrons) do del(dining_room.objects, p) end
    while #seated_chairs > 0 do
        add(dining_room.objects, deli(seated_chairs, 1))
    end
end

function start_staff_meeting(cook, patrons)
    say("nice work.  while you were doing\nthat, the manager called a\nmeeting in the staff room.")
    say("the patrons have finished eating\nand gone to their rooms, we\nshould bounce too.")
    del(kitchen.objects, cook)
    unseat_patrons(patrons)
    cook.interaction = function() say("i haven't the faintest what this\nmeeting is for.") end
    cook.is_staff = true
    add(staff_room.objects, cook)
    add(staff_room.objects, make_manager())
    add(staff_room.objects, make_waiter())
    story_stage = "meeting"
end

function start_abduction()
    say("i'm sure you're all wondering\nwhy i called this meeting.  i\njust want to cover a few things.\nfirst welcoming our newest\nmember of the team.")
    say("i know we have a reputation for\nstrange goings on, but i'm sure\nsoon we'll feel like fa...")
    say("suddenly, there is a bright\nflash, blinding you!")
    say("...")
    say("when you come to, everyone is\ngone.  you check the clock and\nit reads 9:57 pm! how long have\nyou been out?  where is\neveryone?")
    for o in all(staff_room.objects) do
        if o.is_staff then del(staff_room.objects, o) end
    end
    dining_room.directions.north.lock = nil
    story_stage = "abducted"
end

function make_manager()
    local m = make_npc(nil, "manager", 26, "look, it's the manager, he runs\nthis show.")
    m.is_staff = true
    m.interaction = start_abduction
    return m
end

function make_waiter()
    local w = make_npc("hey man, don't think you're\ngonna steal my promotion!", "employee", 26, "i think this guy helps take out\nthe trash?")
    w.is_staff = true
    return w
end

-- Helper to make room exits
function make_exit(target_room, lock_fn)
    return {
        to   = target_room,
        lock = lock_fn -- nil if unlocked, or a function(exit)
    }
end

-- Reusable factory for key/item locks
function key_lock(key_name, locked_msg, unlock_msg, consume)
    return function(exit)
        for item in all(inventory) do
            if item.name == key_name then
                say(unlock_msg or "you unlocked it with the\n"..key_name.."!")
                if consume then del(inventory, item) end
                exit.lock = nil -- clears the lock permanently!
                return true
            end
        end
        say(locked_msg or "it's locked. you need a\n"..key_name..".")
        return false
    end
end

-- Reusable factory for code locks
function code_lock(secret_code, input_message)
    local result = input_code(secret_code,input_message)
    if result == nil then
        return false
    end
    if result then
        say("the code works!")
        return true
    else
        say("wrong code!")
        return false
    end
end

function make_room(props)
    local r = {
        name = props.name or "room",
        description = props.description or "an empty room.",
        objects     = props.objects or {},
        directions  = props.directions or {}
    }
    add(rooms, r)
    return r
end

function make_object(props)
    local name = props.name or "object"
    return {
        spr            = props.spr or 0,
        name           = name,
        description    = props.description or "nothing special.",
        health         = props.health,
        damage         = props.damage or 0,
        takeable       = props.takeable or false,
        take_message   = props.take_message or "you can't take that!",
        attack_odds    = props.attack_odds or 0.5,
        death_message  = props.death_message or ("the "..name.." broke!"),
        use_message    = props.use_message or ("you swing the "..name.."!"),
        hide_odds      = props.hide_odds or 0.5,
        agressable     = props.agressable or false,
        agressive      = props.agressive or false,
        attack_message = props.attack_message or (name.." attacks!"),
        interaction = props.interaction,
        contents = props.contents
    }
end

function make_npc(dialogue,name,sprite,description,take_fail)
    local n = make_object{
        spr           = sprite or 1,
        name          = name or "person",
        description   = description or "just some dude",
        health        = nil,
        takeable      = false,
        take_message = take_fail or "get your filthy mitts\noff me!",
        hide_odds     = 0
    }
    n.dialogue = dialogue or "hi?"
    n.interaction = function() say(n.dialogue) end
    return n
end

function test_code_box()
    local o = make_object{
        spr           = 2,
        name          = "code test",
        description   = "a fashionable lamp",
        health        = 1,
        damage        = 5,
        takeable      = true,
        take_message= "you stuff the lamp into your\npocket.  it's a tight fit!",
        attack_odds   = 0.8,
        death_message = "the lamp broke!",
        use_message   = "you swing the lamp!",
        hide_odds     = 0.5
    }
    o.interaction = function() code_lock("1234") end
    return o
end

function make_baddie()
    return make_object{
        spr            = 1,
        name           = "baddie",
        description    = "a bad guy",
        health         = 10,
        damage         = 3,
        takeable       = false,
        take_message   = "get your hands off me!",
        attack_odds    = 0.5,
        death_message  = "baddie perished!",
        hide_odds      = 0.09,
        agressable     = true,
        agressive      = false,
        attack_message = "left hook from baddie!"
    }
end

-- staff room
function make_lamp()
    return make_object{
        spr           = 2,
        name          = "lamp",
        description   = "a fashionable lamp",
        health        = 1,
        damage        = 5,
        takeable      = true,
        take_message= "you stuff the lamp into your\npocket.  it's a tight fit!",
        attack_odds   = 0.8,
        death_message = "the lamp broke!",
        use_message   = "you swing the lamp!",
        hide_odds     = 0.5
    }
end
function make_round_table()
    return make_object{
        spr           = 8,
        name          = "table",
        description   = "a round, stained foldout table",
        health        = 1,
        damage        = 5,
        takeable      = true,
        take_message= "you fold up the table and\ntuck it under your arm.",
        attack_odds   = 0.8,
        death_message = "the table broke!",
        use_message   = "you swing the table!",
        hide_odds     = 0.5
    }
end
function make_cabinet()
    local o = make_object{
        spr           = 9,
        name          = "cabinet",
        description   = "classic locked lockers.",
        health        = nil,
        damage        = 10,
        takeable      = false,
        take_message  = "it's heavy!",
        attack_odds   = 0.2,
        hide_odds     = 0.95,
        contents = {
            make_note("the last shall be first.\nthe third is taped on the end.\nollie's caught in the middle.")
        }
    }
    o.interaction = function() cabinet_interaction(o) end
    return o
end
function cabinet_interaction(cabinet)
    locked_box("locker key",cabinet)
end

-- lobby
function make_plant()
    return make_object{
        spr           = 13,
        name          = "plant",
        description   = "it appears to be a\nmonstera.  posh!",
        health        = 4,
        damage        = 7,
        takeable      = true,
        take_message  = "you heft the plant over\nyour shoulder",
        attack_odds   = 0.9,
        death_message = "the pot shatters!\ndirt everywhere!",
        use_message   = "you heave the plant,\npot and all!",
        hide_odds     = 0.99
    }
end

function make_chair()
    local o = make_object{
        spr           = 4,
        name          = "chair",
        description   = "a softly upholstered chair",
        health        = 4,
        damage        = 7,
        takeable      = true,
        take_message  = "you heft the chair over\nyour shoulder",
        attack_odds   = 0.9,
        death_message = "the chair shatters!",
        use_message   = "you heave the chair!",
        hide_odds     = 0.75
    }
    o.is_dining_chair = true
    return o
end

function make_dining_room_table()
    local o = make_object{
        spr           = 5,
        name          = "table",
        description   = "it's hand-carved mahogany.",
        health        = 15,
        damage        = 10,
        takeable      = true,
        take_message  = "you resolve to drag this\ntable with you wherever you go.",
        attack_odds   = 0.2,
        death_message = "the table broke!\na pity.",
        use_message   = "you heave the table!",
        hide_odds     = 0.95,
    }
    return o
end

-- den
function make_plush_chair()
    return make_object{
        spr           = 3,
        name          = "chair",
        description   = "a plush chair",
        health        = 10,
        damage        = 7,
        takeable      = true,
        take_message  = "you hoist the chair",
        attack_odds   = 0.4,
        use_message   = "you heave the chair!",
        hide_odds     = 0.9,
    }
end

function make_bearskin_rug()
    local o = make_object{
        spr          = 26,
        name         = "bearskin rug",
        description  = "a thick, black bearskin rug.\ni wonder who got the bear?",
        health       = nil,
        takeable     = false,
        take_message = "the rug is stuck to the floor.",
        contents     = {
            make_pantry_key()
        }
    }
    o.interaction = function()
        show_contents(o.contents, "the rug is clean.")
    end
    return o
end

function make_pantry_key()
    return make_key("pantry key", "a pretty simple key.")
end

function make_note(message,special_name,special_sprite)
    return make_object{
        spr           = special_sprite or 6,
        name          = special_name or "note",
        description   = "the note says\n    \""..(message or "blah, blah, blah").."\"",
        health        = nil,
        damage        = 1,
        takeable      = true,
        take_message  = "you pick up the note",
        attack_odds   = 0.01,
        use_message   = "you whap 'em with the paper!",
        hide_odds     = 0
    }
end

function make_key(special_name,special_description,special_sprite)
    return make_object{
        spr           = special_sprite or 7,
        name          = special_name or "key",
        description   = special_description or "a basic key.",
        health        = nil,
        damage        = 1,
        takeable      = true,
        take_message  = "you pocket the key",
        attack_odds   = 0.01,
        use_message   = "you whack 'em with a key!",
        hide_odds     = 0,
    }
end

-- kitchen
function make_refrigerator()
    local o = make_object{
        spr           = 10,
        name          = "fridge",
        description   = "a white refrigerator.\na classic.",
        health        = nil,
        takeable      = false,
        take_message  = "oof, it's so heavy!",
        hide_odds     = 0.8,
        contents      = {}
    }
    o.interaction = function () show_contents(o.contents) end
    return o
end
function make_stove()
    return make_object{
        spr           = 11,
        name          = "stove",
        description   = "a well-used stove.",
        health        = 24,
        damage        = 18,
        takeable      = true,
        take_message  = "you drag the stove behind you.",
        attack_odds   = 0.01,
        use_message   = "you heave the stove!",
        hide_odds     = 0.8,
    }
end
function make_kitchen_cabinet()
    local o = make_object{
        spr           = 12,
        name          = "cabinet",
        description   = "a wooden cabinet.",
        health        = nil,
        takeable      = false,
        hide_odds     = 0.8,
        contents = {

        }
    }
    o.interaction = function() show_contents(o.contents) end
    return o
end

function make_dish(name, description, spr)
    return make_object{
        spr          = spr or 26,
        name         = name,
        description  = description,
        health       = nil,
        takeable     = true,
        take_message = "you carry the plate"
    }
end

function make_counter()
    local o = make_object{
        spr         = 26,
        name        = "counter",
        description = "it appears to be linoleum.",
        health      = nil,
        takeable    = false,
        hide_odds   = 0.8,
        contents    = {}
    }
    o.interaction = function()
        show_contents(o.contents, "the counter is empty,\nif a bit sticky")
    end
    return o
end

function make_patron(name, dish_name, order_msg, waiting_msg, served_msg, spr)
    local p = make_npc(order_msg, name, spr or 26)
    p.ordered = false
    p.served = false
    p.interaction = function()
        if not p.ordered then
            p.ordered = true
            say(order_msg)
        elseif not p.served then
            for item in all(inventory) do
                if item.name == dish_name then
                    del(inventory, item)
                    p.served = true
                    say(served_msg)
                    return
                end
            end
            say(waiting_msg)
        else
            say(served_msg)
        end
    end
    return p
end

function make_cook(patrons, counter)
    local c = make_npc(
        "you need to take people's\norders and give them what they\nwant.  kapeesh?",
        "the cook",
        23
    )
    local dishes_made = false
    c.interaction = function()
        if story_stage == "intro" then
            story_stage = "key_quest"
            say("so you're the newbie, huh?  good\ntiming, i dropped the key to the\npantry in the den.  go grab that\nfor me.")
            if not (find_item("pantry key") or pantry_unlocked()) then return end
        end

        if story_stage == "key_quest" then
            local key = find_item("pantry key")
            if not (key or pantry_unlocked()) then
                say("c'mon, we don't have all day!")
                return
            end
            if key then del(inventory, key) end
            say("thanks, now i'm ready to prepare\nfood.  go take the orders of the\npatrons, they should be in the\ndining room by now.")
            kitchen.directions.south.lock = nil
            seat_patrons(patrons)
            story_stage = "serving"
            return
        end

        if all_patrons(patrons, "served") then
            start_staff_meeting(c, patrons)
        elseif not all_patrons(patrons, "ordered") then
            say("you need to take people's\norders and give them what they\nwant.  kapeesh?")
        elseif not dishes_made then
            dishes_made = true
            add(counter.contents, make_dish("alfredo", "chicken fettuccine alfredo,\ndelish!", 26))
            add(counter.contents, make_dish("parm", "a chicken parmesan, it's\nmaking you hungry", 26))
            add(counter.contents, make_dish("burger", "a juicy burger", 26))
            say("good work.")
            say("dup dee dum doh, cooking away!")
            say("alright, serve the dishes\ni put on the counter.  with a\nsmile, mind you!")
        else
            say("alright, serve these.  with a\nsmile, mind you!")
        end
    end
    return c
end

-- pantry
function make_wall_safe()
    local o = make_object{
        spr           = 22,
        name          = "wall safe",
        description   = "a solid wall safe.\nfireproof too, cool!",
        health        = nil,
        takeable      = false,
        hide_odds     = 0,
        contents = {
            make_key("master key","it's the key that unlocks\nall the guest rooms!")
        }
    }
    o.interaction = function()
        if code_lock("1486") then
            o.interaction = function() show_contents(o.contents) end
            show_contents(o.contents)
        end
    end
    return o
end

function make_tuna()
    return make_object{
        spr          = 26,
        name         = "tuna can",
        description  = "\"fish: it's good!\"",
        health       = nil,
        damage       = 2,
        takeable     = true,
        take_message = "you pick up the can.",
        attack_odds  = 0.5,
        use_message  = "you chuck the can!",
        hide_odds    = 0
    }
end

function make_pantry_shelves()
    local o = make_object{
        spr         = 26,
        name        = "shelves",
        description = "well worn, wooden shelves",
        health      = nil,
        takeable    = false,
        hide_odds   = 0.8,
        contents    = {
            make_tuna()
        }
    }
    o.interaction = function()
        show_contents(o.contents, "the shelves are empty.")
    end
    return o
end

-- office
function make_office_desk()
    return make_desk({make_note("this is my formal\nresignation i want nothing more\nto do with this business!\n~ margret style"),
        make_key("locker key")})
end

function make_office_bookshelf(on_solve)
    local o = make_object{
        spr          = 26,
        name         = "bookshelf",
        description  = "a solid bookshelf.\nquite handsome.",
        health       = nil,
        takeable     = false,
        take_message = "it's a bit too heavy to carry.",
        hide_odds    = 0.8
    }
    local books = {
        "the screwtape letters",
        "the last battle",
        "oliver twist"
    }
    local solved = false
    local swap_menu = {
        "swap 1 & 2",
        "swap 2 & 3",
        "swap 1 & 3"
    }
    o.interaction = function()
        if solved then
            say("that was so cool!")
            return
        end
        object_menu = nil
        while not solved do
            local prompt = o.description.."\n\n1. "..books[1].."\n2. "..books[2].."\n3. "..books[3]
            action_menu = swap_menu
            local _, idx = choose(action_menu, prompt, true)
            if not idx then return end
            if idx == 1 then
                books[1], books[2] = books[2], books[1]
            elseif idx == 2 then
                books[2], books[3] = books[3], books[2]
            elseif idx == 3 then
                books[1], books[3] = books[3], books[1]
            end
            if books[1] == "the last battle"
                and books[2] == "oliver twist"
                and books[3] == "the screwtape letters" then
                solved = true
                if on_solve then on_solve() end
                say("there is a clunking sound and\nthe bookshelf slides away to\nreveal a secret room!  wizard!")
            end
        end
    end
    return o
end

function make_alien()
    return make_object{
        spr            = 26,
        name           = "alien",
        description    = "a little bug eyed creature.\nwhat even is he?",
        health         = 10,
        damage         = 3,
        takeable       = false,
        take_message   = "the alien is squirming too much\nto carry.",
        attack_odds    = 0.5,
        death_message  = "the alien disappears in\na puff of gas!",
        hide_odds      = 0.09,
        agressable     = true,
        agressive      = false,
        attack_message = "the alien swings his\nlittle fist!"
    }
end

-- south hallway
function make_cat()
    local c = make_npc(
        "    \"hisss\"\ndid he just swipe at you?\nwhere'd you learn your manners?",
        "cat",
        26,
        "an orange tabby cat.  mean!",
        "*scratch!*\nouch! he doesn't seem to be\nwanting to be picked up..."
    )
    c.interaction = function()
        for item in all(inventory) do
            if item.name == "tuna can" then
                del(inventory, item)
                del(south_hallway.objects, c)
                add(south_hallway.objects, make_mouse_hole())
                say("he seems to be satiated by the\ntuna and walks off.")
                return
            end
        end
        say(c.dialogue)
    end
    return c
end

function make_mouse_hole()
    local o = make_object{
        spr         = 26,
        name        = "mouse hole",
        description = "a hole in the wall, if you will.",
        health      = nil,
        takeable    = false,
        hide_odds   = 0,
        contents    = {
            make_half_note2()
        }
    }
    o.interaction = function()
        show_contents(o.contents, "better leave the mouse alone.")
    end
    return o
end

function make_half_note2()
    local n = make_note("461","torn slip",21)
    n.description = "a half torn note.\n"..n.description
    return n
end

-- computer room
function make_monitor(on_unlock)
    local o = make_object{
        spr           = 26,
        name          = "monitor",
        description   = "a super sci-fi computer!",
        health        = nil,
        takeable      = false,
        hide_odds     = 0.8,
    }
    local unlocked = false
    o.interaction = function()
        if unlocked then
            say("the computer is on and it did\nsomething...")
            return
        end
        if code_lock("092461","please input code and\ninsert key.") then
            for item in all(inventory) do
                if item.name == "thingy" then
                    del(inventory, item)
                    unlocked = true
                    if on_unlock then on_unlock() end
                    say("the computer activates!\nyou hear a weird buzzing sound\ncoming from the hallway.\nwhat could that be?")
                    return
                end
            end
            say("it worked, but it looks like you\nalso need some kind of key to\nactivate it.")
        end
    end
    return o
end

function make_computer()
    local o = make_object{
        spr         = 26,
        name        = "computer",
        description = "this computer is huge!\nit must be super powerful!",
        health      = nil,
        takeable    = false,
        hide_odds   = 0.8,
        contents    = {
            make_note("safe code: 1486")
        }
    }
    o.interaction = function() show_contents(o.contents) end
    return o
end

-- guest room 1 (pickpocket)
function make_briefcase()
    return make_object{
        spr           = 19,
        name          = "briefcase",
        description   = "a nice leather briefcase.\nyou look inside and see\nnothing but watches and\nwallets.  weird!",
        health        = 10,
        damage        = 9,
        takeable      = true,
        take_message  = "you pick up the briefcase.",
        attack_odds   = 0.79,
        use_message   = "you clobber 'em with\nthe briefcase!",
        hide_odds     = 0.02,
    }
end
function make_bed()
    return make_object{
        spr           = 20,
        name          = "bed",
        description   = "a comfy bed.",
        health        = 24,
        damage        = 18,
        takeable      = true,
        take_message  = "you drag the bed behind you.",
        attack_odds   = 0.01,
        use_message   = "you heave the bed!",
        hide_odds     = 0.95,
    }
end
function make_computer_key()
    local c = make_key("thingy","a weird chip of some sort",15)
    c.take_message = "whatever it is,\nyou're taking it."
    return c
end

-- guest room 2 (alien)
function make_half_note1()
    local n = make_note("092","torn slip",21)
    n.description = "it's half chewed, probably by\nmice.  "..n.description
    return n
end
function make_desk(contents)
    local o = make_object{
        spr           = 14,
        name          = "desk",
        description   = "a well-made desk.",
        health        = nil,
        takeable      = false,
        hide_odds     = 0.8,
        contents = contents
    }
    o.interaction = function() show_contents(o.contents) end
    return o
end



-- common interaction types
function show_contents(contents, empty_msg)
    object_menu = contents
    if contents == nil or #contents == 0 then
        say(empty_msg or "there's nothing here to take!")
        return false
    end

    local chosen, idx = choose(object_menu, "you rifle through the contents.\nwhat do you want to take?", true)
    if not chosen then return false end -- backed out!

    if chosen.takeable then
        add(inventory, chosen)
        deli(contents, idx)
    end
    say(chosen.take_message)
    return true
end

function locked_box(key_name,obj,fail_message,success_message)
    for item in all(inventory) do 
        if item.name == key_name then
            say(success_message or ("you unlocked the "..obj.name.."!"))
            del(inventory,item)
            obj.interaction = function()
                show_contents(obj.contents)
            end
            show_contents(obj.contents)
            return
        end
    end
    say(fail_message or "it's locked!\ni think you need a key.")
end