-- takes a table of strings
action_menu = nil

-- takes a table of objects
object_menu = nil

-- takes a list of strings
active_menu = nil

-- takes a list of integers
code_menu = {0,0,0,0}

-- takes rooms
navigation_menu = nil

map_floor = 1
map_cursor = nil

vert_item_split = 10
hor_item_split = 58

amenu_x = 18
amenu_y = 80

omenu_x = 18
omenu_y = 38
imenu_y = 28

cmenu_x = 18
cmenu_y = 40

cmenu_split = 8

code_return = ""

current_room = nil
narration = ""

select_index = nil
hover_item = 1

function _init()
    init_data()
    l = cocreate(loop)
    assert(coresume(l))
end

function _update()
    if active_menu == map_menu then
        if btnp(0) then map_move_cursor(-1, 0)
        elseif btnp(1) then map_move_cursor(1, 0)
        elseif btnp(2) then map_move_cursor(0, -1)
        elseif btnp(3) then map_move_cursor(0, 1)
        end

        if btnp(🅾️) then
            local max_f = portal_room.visited and 3 or 2
            map_floor = (map_floor % max_f) + 1
            map_cursor = map_select_default(map_floor)
        elseif btnp(❎) then
            assert(coresume(l))
        end
    elseif active_menu == object_menu or active_menu == action_menu then
        if btnp(1) then
            hover_item += 1
        elseif btnp(0) then
            hover_item -= 1
        elseif btnp(3) then
            hover_item += 2
        elseif btnp(2) then
            hover_item -= 2
        end
        hover_item = mid(1, hover_item, #active_menu)

        if btnp(🅾️) then
            select_index = hover_item
            assert(coresume(l))
            select_index = nil
        elseif btnp(❎) then
            select_index = nil
            assert(coresume(l))
        end
    elseif active_menu == code_menu then
        if btnp(1) then
            hover_item += 1
        elseif btnp(0) then
            hover_item -= 1
        elseif btnp(3) then
            code_menu[hover_item] -= 1
            if code_menu[hover_item] < 0 then
                code_menu[hover_item] = 9
            end
        elseif btnp(2) then
            code_menu[hover_item] += 1
            if code_menu[hover_item] > 9 then
                code_menu[hover_item] = 0
            end
        end
        hover_item = mid(1, hover_item, #code_menu)
        if btnp(🅾️) then
            code_return = ""
            for i in ipairs(code_menu) do
                code_return = code_return..tostr(code_menu[i])
            end
            assert(coresume(l))
            code_return = nil
        elseif btnp(❎) then
            code_return = nil
            assert(coresume(l))
        end
    end
end

function _draw()
    cls()
    color(7)

    if show_inn then
        spr(64,64,88,4,4)
    end

    -- update narration
    print("\n")
    print(narration)

    -- draw hidden icon
    if hidden then
        spr(17, 0, 78)
    else
        spr(16, 0, 78)
    end

    -- draw healthbar
    if health > 0 then
        line(16,82,16+(health*5),82,8)
    end

    color(7)
    local item_x = 0
    local item_y = 0

    -- update action menu
    if action_menu != nil then
        local j = 0
        for i in ipairs(action_menu) do
            j = j + (i % 2)
            item_x = amenu_x + (hor_item_split * ((i + 1) % 2))
            item_y = (j * vert_item_split) + amenu_y

            if active_menu == action_menu and hover_item == i then
                spr(0, item_x - 10, item_y - 1)
            end
            print(action_menu[i], item_x, item_y)
        end
    end

    -- update object stage menu
    if object_menu != nil then
        local menu_y = object_menu == inventory and imenu_y or omenu_y
        local j = 0
        for i in ipairs(object_menu) do
            j = j + (i % 2)
            item_x = omenu_x + (hor_item_split * ((i + 1) % 2))
            item_y = (j * vert_item_split) + menu_y

            if active_menu == object_menu and hover_item == i then
                spr(0, item_x - 10, item_y - 1)
            end

            spr(object_menu[i].spr, item_x, item_y - 1)
            print(object_menu[i].name, item_x + 10, item_y, 7)

            if object_menu[i].agressive then
                print("!", item_x + 38, item_y, 8)
            end
            if object_menu[i].health != nil then
                line(item_x + 10, item_y + 6, item_x + 10 + object_menu[i].health, item_y + 6, 8)
            end
        end
    end

    -- update code menu
    if active_menu == code_menu then
        for i,letter in ipairs(code_menu) do
            item_x = cmenu_x+((i-1)*cmenu_split)
            item_y = cmenu_y
            print(letter, item_x,cmenu_y)
            if i == hover_item then
                spr(18,item_x-3,item_y-8-(sin(time())))
            end
        end
    end

    -- update navigation menu
    if navigation_menu != nil then
        spr(32,56,40,2,2)
        local room = current_room.directions.north
        if room then
            local lbl = room.label or room.to.name
            print(lbl,65-(#lbl)*2,31)
        end
        room = current_room.directions.south
        if room then
            local lbl = room.label or room.to.name
            print(lbl,65-(#lbl)*2,60)
        end
        room = current_room.directions.east
        if room then
            local lbl = room.label or room.to.name
            print(lbl,76,46)
        end
        room = current_room.directions.west
        if room then
            local lbl = room.label or room.to.name
            print(lbl,max(0,52-((#lbl)*4)),46)
        end
        
    end

    -- draw map in object menu area
    if active_menu == map_menu then
        local f = map_floors[map_floor]
        print(f.name, 64 - #f.name * 2, 30, 7)
        local ox = 64 - f.w * 4
        local oy = 40
        map(f.mx, f.my, ox, oy, f.w, f.h)
        if current_room.floor == map_floor and flr(time() * 2) % 2 == 0 then
            local cx = ox + (current_room.mx - f.mx) * 8
            local cy = oy + (current_room.my - f.my) * 8
            rectfill(cx + 1, cy + 1, cx + 6, cy + 6, 8)
        end
        if map_cursor then
            local rx = ox + (map_cursor.mx - f.mx) * 8
            local ry = oy + (map_cursor.my - f.my) * 8
            rect(rx, ry, rx + 7, ry + 7, 8)
            print(map_cursor.name, 64 - #map_cursor.name * 2, 68, 7)
        else
            print("unexplored", 44, 68, 6)
        end
    end
end

-- coroutine helpers
function choose(menu, prompt, can_cancel)
    if prompt then narration = prompt end
    active_menu = menu
    hover_item = 1
    yield()
    
    -- if cancel isn't allowed (like main_menu), treat ❎ as nothing or loop
    if not select_index and not can_cancel then
        if menu == dialogue_menu then
            return menu[1], 1
        end
        return choose(menu, prompt, false)
    end

    return menu[select_index], select_index
end

function say(text)
    action_menu = dialogue_menu
    choose(action_menu, text)
end

function enemy_attack(o)
    if rnd() < o.attack_odds then
        health -= o.damage
        say(o.attack_message.."\n"..tostr(o.damage).." damage to player!")
    else
        say(o.attack_message.."\nmissed!")
    end
end

-- verb dispatch table
verbs = {
    ["attack"] = function()
        if #current_room.objects == 0 then
            say("there's nothing here to attack!")
            return false
        end

        local attacked = choose(object_menu, "attack what?", true)
        if not attacked then return false end -- backed out!

        if attacked.health == nil then
                say("you can't attack that!")
                return false
        end
        if #inventory == 0 then
            say("you have no items to use!")
            return false
        end
        
        action_menu = object_names(inventory)
        local _, weapon_idx = choose(action_menu, "use what item?", true)
        if not weapon_idx then return false end -- backed out!

        local weapon = inventory[weapon_idx]
        if rnd() < weapon.attack_odds then
            attacked.health -= weapon.damage
            say(weapon.use_message.."\n"..tostr(weapon.damage).." damage to "..attacked.name.."!")
        else
            say(weapon.use_message.."\nyou missed!")
        end
        if attacked.on_attack then
            attacked.on_attack()
        end
        return true
    end,

    ["take"] = function()
        if #current_room.objects == 0 then
            say("there's nothing here to take!")
            return false
        end

        local chosen, idx = choose(object_menu, "take what?", true)
        if not chosen then return false end -- backed out!

        if chosen.takeable then
            if #inventory >= max_inventory then
                say(inventory_full_msg)
                return false
            end
            add(inventory, chosen)
            deli(current_room.objects, idx)
        end
        say(chosen.take_message)
        return true
    end,

    ["inventory"] = function()
        object_menu = inventory
        if #inventory == 0 then
            say("your inventory is empty.")
            return false
        end

        action_menu = inventory_menu
        local choice = choose(action_menu, "inventory", true)
        if not choice then return false end -- backed out!

        if choice == "drop" then
            local chosen, idx = choose(object_menu, "drop what?", true)
            if not chosen then return false end -- backed out!

            add(current_room.objects, chosen)
            deli(inventory, idx)
            say("dropped "..chosen.name..".")
            return true
        elseif choice == "look at" then
            local chosen, idx = choose(object_menu, "look at what?", true)
            if not chosen then return false end -- backed out!

            object_menu = nil
            say(chosen.description)
        end
        return false
    end,

    ["interact"] = function()
        if #current_room.objects == 0 then
            say("there's nothing here\nto interact with!")
            return false
        end

        local chosen = choose(object_menu, "interact with what?", true)
        if not chosen then return false end -- backed out!

        
        if chosen.interaction then
            narration = chosen.description
            chosen.interaction()
        else
            say(chosen.description.."\nit doesn't do anything.")
        end

        return true
    end,

    ["hide"] = function()
        if #current_room.objects == 0 then
            say("there's nothing here\nto hide behind!")
            return false
        end

        local chosen = choose(object_menu, "hide behind what?", true)
        if not chosen then return false end -- backed out!

        if rnd() < chosen.hide_odds then
            hidden = true
            just_hid = true
            for o in all(current_room.objects) do
                o.agressive = false
            end
            say("you hid successfully!")
        else
            say("you didn't hide well enough.")
        end
        return true
    end,

    ["move"] = function()
        action_menu = navigation_choice
        object_menu = nil
        navigation_menu = current_room.directions
        local dir = choose(action_menu, "choose a direction.", true)
        navigation_menu = nil
        if not dir then return false end
    
        local exit = current_room.directions[dir]
        if not exit then
            say("you can't go that way!")
            return false
        end
    
        if exit.lock and not exit.lock(exit) then
            return false
        end

        for o in all(current_room.objects) do
            if o.agressive and not hidden then
                enemy_attack(o)
            end
        end
        if health <= 0 then return false end

        current_room = exit.to
        visit_room(current_room)
        say("you head "..dir..".")
        return false
    end,

    ["map"] = function()
        object_menu = nil
        action_menu = map_menu
        map_floor = current_room.floor or 1
        map_cursor = map_select_default(map_floor)
        narration = "map"
        active_menu = map_menu
        hover_item = 1
        yield()
        return false
    end
}

function map_select_default(fl)
    if current_room.floor == fl and current_room.visited then
        return current_room
    end
    for r in all(rooms) do
        if r.floor == fl and r.visited then
            return r
        end
    end
    return nil
end

function map_move_cursor(dx, dy)
    if not map_cursor then return end
    local best = nil
    local best_score = 999
    for r in all(rooms) do
        if r.floor == map_floor and r.visited and r != map_cursor then
            local ddx = r.mx - map_cursor.mx
            local ddy = r.my - map_cursor.my
            local primary = ddx * dx + ddy * dy
            if primary > 0 then
                local secondary = abs(ddx * dy - ddy * dx)
                local score = primary + secondary * 2
                if score < best_score then
                    best_score = score
                    best = r
                end
            end
        end
    end
    if best then map_cursor = best end
end

function loop()
    play_intro()
    while true do
        action_menu = main_menu
        object_menu = current_room.objects

        local verb = choose(
            action_menu,
            current_room.description.."\n\nwhat do you want to do?"
        )

        local action = verbs[verb]
        local action_taken = false
        if action then
            action_taken = action()
        end

        -- update room objects after a turn-consuming action
        if action_taken then
            for o in all(current_room.objects) do
                if o.health != nil and o.health <= 0 then
                    del(current_room.objects, o)
                    say(o.death_message)
                else
                    if o.agressive and not hidden then
                        enemy_attack(o)
                    end
                    if o.agressable then
                        o.agressive = not hidden
                    end
                end
            end
        end

        -- death
        if health <= 0 then
            action_menu = death_menu
            local chosen = choose(action_menu, rnd(death_messages))
            if chosen == "continue?" then
                if portal_checkpoint then
                    respawn_at_computer_room()
                else
                    run()
                end
            else
                stop()
            end
        end

        if hidden and action_taken then
            if just_hid then
                just_hid = false
            else
                hidden = false
            end
        end
    end
end

function object_names(tabl)
    local names = {}
    for t in all(tabl) do
        add(names, t.name)
    end
    return names
end

function input_code(code,message)
    narration = message or "input code"
    local from_string = split(code,"")
    for i in ipairs(from_string) do
        from_string[i] = 0
    end
    code_menu = from_string
    object_menu = nil
    active_menu = code_menu
    hover_item = 1
    yield()
    if code_return == nil then
        return nil
    end
    return code_return == code
end