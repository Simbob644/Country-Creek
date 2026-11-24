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

    navigation_menu = {
        "north",
        "south",
        "east",
        "west"
    }

    death_menu = {
        "continue?",
        "quit?"
    }

    -- init rooms

    staff_room = make_room{
        name = "staff room",
        description = "the staff room. the window\nis nice, i guess.",
        objects = {
            make_lamp(),
            make_round_table(),
            make_cabinet(),
            test_code_box()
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
        description = "the cozy den with a roaring fire.\nwow, bearskin rug!",
        objects = {
            make_plush_chair(),
            make_plush_chair()
        }
    }

    dining_room = make_room{
        name = "dining room",
        description = "the beatiful dining room.",
        objects = {
            make_chair(),
            make_chair(),
            make_chair(),
            make_dining_room_table()
        }
    }

    kitchen = make_room{
        name = "kitchen",
        description = "the kitchen.  looks a bit grimy.",
        objects = {
            make_kitchen_cabinet(),
            make_stove(),
            make_refrigerator()
        }
    }

    pantry = make_room{
        name = "pantry",
        description = "the pantry, lined with shelves\nof food.",
        objects = {
            
        }
    }

    downstairs_hall = make_room{
        name = "downstairs hall",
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
        description = "a guest room, though you can hardly\ntell. almost nothing was touched.",
        objects = {
            make_desk({make_half_note1()}),
            make_bed()
        }
    }

    south_hallway = make_room{
        name = "south hallway",
        description = "the south part of the hall.\ncomfy carpet."
    }

    north_hallway = make_room{
        name = "north hallway",
        description = "the north part of the hall.\ndim light."
    }

    computer_room = make_room{
        name = "computer room",
        description = "wow! a room filled with a huge\ncomputer. cool! the floor and\nwalls are metal.",
        objects = {
            make_computer(),
            make_key()
        }
    }

    -- connect rooms using keyed dictionaries
    staff_room.directions = { north = make_exit(lobby) }
    lobby.directions = { south = make_exit(staff_room), north = make_exit(den), 
                            west = make_exit(dining_room) }
    den.directions = { south = make_exit(lobby) }
    dining_room.directions = { east = make_exit(lobby), west = make_exit(kitchen), north = make_exit(downstairs_hall) }
    downstairs_hall.directions = { east = make_exit(landing), south = make_exit(dining_room) }
    landing.directions = { west = make_exit(downstairs_hall), north = make_exit(south_hallway) }
    south_hallway.directions = { north = make_exit(north_hallway), west = make_exit(guest_room1), 
                            east = make_exit(office), south = make_exit(landing) }
    office.directions = { west = make_exit(south_hallway), east = make_exit(computer_room) }
    computer_room.directions = { west = make_exit(office) }
    north_hallway.directions = { south = make_exit(south_hallway), east = make_exit(guest_room2) }
    guest_room2.directions = { west = make_exit(north_hallway) }
    guest_room1.directions = { east = make_exit(south_hallway) }
    kitchen.directions = { east = make_exit(dining_room), south = make_exit(pantry) }
    pantry.directions = { north = make_exit(kitchen) }


    current_room = computer_room
end

-- Helper to make room exits
function make_exit(target_room, lock_fn)
    return {
        to   = target_room,
        lock = lock_fn -- nil if unlocked, or a function(exit)
    }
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
                say(unlock_msg or "you unlocked it with the "..key_name.."!")
                if consume then del(inventory, item) end
                exit.lock = nil -- clears the lock permanently!
                return true
            end
        end
        say(locked_msg or "it's locked. you need a "..key_name..".")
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
    return make_object{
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
        name          = "refrigerator",
        description   = "a white refrigerator.\na classic.",
        health        = nil,
        takeable      = false,
        take_message  = "oof, it's so heavy!",
        use_message   = "you whack 'em with a key!",
        hide_odds     = 0.8,
    }
    o.interaction = function () show_contents(o) end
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

-- pantry
function make_wall_safe()
    local o = make_object{
        spr           = 22,
        name          = "wall safe",
        description   = "a wooden cabinet.",
        health        = nil,
        takeable      = false,
        hide_odds     = 0,
        contents = {
            make_key("master key","it's the key that unlocks\nall the guest rooms!")
        }
    }
    o.interaction = function() locked_box("key",o) end
    return o
end
function make_pantry_shelves()
end

-- office
function make_office_desk()
    make_desk({make_note("this is my formal resignation\ni want nothing more to\ndo with this business!\n~ margret style"),
        make_key("locker key")})
end
function make_office_bookshelf()
end

-- computer room
function make_computer()
    local o = make_object{
        spr           = 14,
        name          = "computer",
        description   = "a super sci-fi computer!",
        health        = nil,
        takeable      = false,
        hide_odds     = 0.8,
    }
    o.interaction = function() 
        if code_lock("092461","looks like the computer\nneeds a code.") then
            say("the computer is now unlocked")
        end
    end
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
        take_message  = "pick up the briefcase.",
        attack_odds   = 0.79,
        use_message   = "you clobber 'em with the briefcase!",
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
    local n = make_note("105","torn slip",21)
    n.description = "it's half chewed, probably by\n mice.  "..n.description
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
function show_contents(contents)
    object_menu = contents
    if contents == nil or #contents == 0 then
        say("there's nothing here to take!")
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
            say(success_message or ("you unlocked the "..item.name.."!"))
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