rooms = {}
inventory = {}
hidden = false
health = 10

function init_data()
    -- init player
    player = make_player()
    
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

    -- init rooms
    room1 = make_room{
        description = "a boring and dusty room",
        objects = {
            make_lamp(),
            make_lamp(),
            make_baddie(),
            make_baddie()
        }
    }

    room2 = make_room{
        description = "a fashionably furnished\ndining room. fancy!",
        objects = {
            make_chair(),
            make_table(),
            make_chair()
        }
    }

    room3 = make_room{
        description = "a tiny office. cute.",
        objects = {
            make_chair()
        }
        
    }

    -- connect rooms using keyed dictionaries
    room1.directions = { north = make_exit(room2) }
    room2.directions = { south = make_exit(room1), west = make_exit(room3,key_lock("key","the door is locked.","you unlock the door!",false)) }
    room3.directions = { east = make_exit(room2)}
    
    current_room = room1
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

function make_player()
    return {
        health = 10,
        damage = 3,
        hidden = false,
        inventory = {}
    }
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
        health         = props.health or 1,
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

function make_table()
    o = make_object{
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
        contents = {
            make_note("the code is 1-2-3-4"),
            make_key()
        },
    }
    o.interaction = function() show_contents(o.contents) end
    return o
end

function make_note(message,special_name)
    return make_object{
        spr           = 6,
        name          = special_name or "note",
        description   = "the note says\n    \""..(message or "blah, blah, blah").."\"",
        health        = 3,
        damage        = 1,
        takeable      = true,
        take_message  = "you pick up the note",
        attack_odds   = 0.01,
        death_message = "the note is destroyed!",
        use_message   = "you whap 'em with the paper!",
        hide_odds     = 0,
    }
end

function make_key(special_name,special_description)
    return make_object{
        spr           = 7,
        name          = special_name or "key",
        description   = "a basic key." or special_description,
        health        = 3,
        damage        = 1,
        takeable      = true,
        take_message  = "you pocket the key",
        attack_odds   = 0.01,
        death_message = "the key is destroyed!",
        use_message   = "you whack 'em with a key!",
        hide_odds     = 0,
    }
end

-- common interaction types
function show_contents(contents)
    object_menu = contents
    if #contents == 0 then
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