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
        description = "the staff room. the window\nis nice, i guess.",
        objects = {
            make_lamp(),
            make_round_table(),
            make_cabinet(),
            make_key("staff key")
        }
    }

    lobby = make_room{
        description = "the fancy lobby. plush carpet. \nlook! a chandelier. nice.",
        objects = {
            make_plant()
        }
    }

    den = make_room{
        description = "the cozy den with a roaring fire.\nwow, bearskin rug!",
        objects = {
            make_plush_chair(),
            make_plush_chair()
        }
    }

    dining_room = make_room{
        description = "the beatiful dining room.",
        objects = {
            make_chair(),
            make_chair(),
            make_chair(),
            make_dining_room_table()
        }
    }

    kitchen = make_room{
        description = "the kitchen.  looks a bit grimy."
    }

    pantry = make_room{
        description = "the pantry, lined with shelves\nof food."
    }

    downstairs_hall = make_room{
        description = "a dimly lit hall."
    }

    landing = make_room{
        description = "the staircase landing."
    }

    office = make_room{
        description = "the manager's office.  not\ntoo fancy."
    }

    guest_room1 = make_room{
        description = "a guest room.  seems a bit in a\ntizzy, items strewn about."
    }

    guest_room2 = make_room{
        description = "a guest room, though you can hardly\ntell. almost nothing was touched."
    }

    south_hallway = make_room{
        description = "the south part of the hall.\ncomfy carpet."
    }

    north_hallway = make_room{
        description = "the north part of the hall.\ndim light."
    }

    computer_room = make_room{
        description = "wow! a room full of a huge computer.\ncool! the floor and walls are metal."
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
    north_hallway.directions = { south = make_exit(south_hallway), east = make_exit(guest_room2) }
    guest_room2.directions = { west = make_exit(north_hallway) }
    guest_room1.directions = { east = make_exit(south_hallway) }
    kitchen.directions = { east = make_exit(dining_room), south = make_exit(pantry) }
    pantry.directions = { north = make_exit(kitchen) }


    
    current_room = staff_room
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
function code_lock(secret_code, locked_msg, unlock_msg)
    return function(exit)
        -- say(locked_msg or "a keypad blocks the way.")
        -- local guess = enter_code(#secret_code) -- your keypad helper
        -- if guess == secret_code then
        --     say(unlock_msg or "beep! the lock clicks open.")
        --     exit.lock = nil
        --     return true
        -- end
        -- say("wrong code!")
        say("code locks aren't implemented yet")
        return false
    end
end

function make_room(props)
    local r = {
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
    for item in all(inventory) do 
        if item.name == "staff key" then
            say("you unlocked the cabinet!")
            cabinet.interaction = function()
                show_contents(cabinet.contents)
            end
            show_contents(cabinet.contents)
            return
        end
    end
    say("it's locked!\ni think you need a key.")
end

-- lobby
function make_plant()
    return make_object{
        spr           = 10,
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

function make_note(message,special_name)
    return make_object{
        spr           = 6,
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