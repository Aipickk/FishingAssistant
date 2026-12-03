local _, ns = ...
local L = ns.L

-- What NodeMap.lua records for Fishing: the schools (pools) the player
-- fishes in. Wowhead's WoW Forever database has no school locations yet
-- (checked on 29 November and 3 December 2026), so the addon keeps the
-- ones the player finds. A school is recognised by its object number
-- (the loot source of a fishing loot), or by its name in the tooltip
-- (English and French names from Wowhead, 3 December 2026). The place
-- saved is where the player stood when fishing it, so a few yards from
-- the school itself. What each kind of school gave is added up.

-- kind = { icon item (or icon path), object numbers }
local POOLS = {
    oily        = { 6358,  { 180582, 180664, 180682, 180750, 180900 } },
    firefin     = { 6359,  { 180657, 180683, 180752, 180902 } },
    sagefish    = { 21071, { 180656, 180663 } },
    greatersage = { 21153, { 180684 } },
    deviate     = { 6522,  { 180658 } },
    stonescale  = { 13422, { 180712 } },
    elemental   = { 7070,  { 180753 } },
    maelstrom   = { 7070,  { 180669 } },
    oilspill    = { 6358,  { 180661 } },
    wreckage    = { "Interface\\Icons\\INV_Crate_01", { 180662, 180685, 180751, 180901 } },
    debris      = { "Interface\\Icons\\INV_Crate_01", { 180655 } },
    fish        = { false, { 180184 } },
    tastyfish   = { false, { 180248 } },
    whimsyfin   = { false, { 572928 } },
}

-- Names shown by the game, in English and French (Wowhead WoW Forever).
local NAMES = {
    ["Oily Blackmouth School"] = "oily", ["Banc de bouches-noires huileux"] = "oily",
    ["Firefin Snapper School"] = "firefin", ["Banc de lutjans de nagefeu"] = "firefin",
    ["Sagefish School"] = "sagefish", ["Banc de sagerelles"] = "sagefish",
    ["Greater Sagefish School"] = "greatersage", ["Banc de grandes sagerelles"] = "greatersage",
    ["School of Deviate Fish"] = "deviate", ["Banc de poissons déviants"] = "deviate",
    ["Stonescale Eel Swarm"] = "stonescale", ["Banc d'anguilles pierre-écaille"] = "stonescale",
    ["Patch of Elemental Water"] = "elemental", ["Remous d'eau élémentaire"] = "elemental",
    ["Swirling Maelstrom"] = "maelstrom", ["Maelström tourbillonnant"] = "maelstrom",
    ["Oil Spill"] = "oilspill", ["Nappe de pétrole"] = "oilspill",
    ["Floating Wreckage"] = "wreckage", ["Débris flottants"] = "wreckage",
    ["Floating Debris"] = "debris",
    ["School of Fish"] = "fish", ["Banc de poissons"] = "fish",
    ["School of Tastyfish"] = "tastyfish", ["Banc de courbines"] = "tastyfish",
    ["School of Whimsyfin"] = "whimsyfin", ["Banc de fantailerons"] = "whimsyfin",
}

local BY_OBJECT = {}
for key, pool in pairs(POOLS) do
    for _, id in ipairs(pool[2]) do
        BY_OBJECT[id] = key
    end
end
ns.POOL_KINDS = POOLS

local FISHING_SPELL = 7620

local function Icon(key)
    local icon = POOLS[key] and POOLS[key][1]
    if type(icon) == "number" then
        return ns.GetItemIcon(icon)
    elseif type(icon) == "string" then
        return icon
    end
    return ns.GetSpellIcon(FISHING_SPELL)
end

ns.NODEMAP = {
    dbKey = "pools",
    merge = 25,
    optMap = "poolsMap",
    optMinimap = "poolsMinimap",
    keepLoot = true,
    accept = function()
        return IsFishingLoot and IsFishingLoot() and true or false
    end,
    keyFromObject = function(id)
        return BY_OBJECT[id]
    end,
    keyFromName = function(title)
        return NAMES[title]
    end,
    info = function(key)
        return L["POOL_" .. key] or key, Icon(key), 0.20, 0.62, 0.72
    end,
    extraLines = function(tooltip, key)
        local loot = ns.NodeLoot(key)
        if not loot or not loot.casts or loot.casts <= 0 then
            return
        end
        local items = {}
        for itemID, count in pairs(loot) do
            if type(itemID) == "number" then
                items[#items + 1] = { itemID, count }
            end
        end
        table.sort(items, function(a, b) return a[2] > b[2] end)
        tooltip:AddLine(string.format(L["POOL_LOOT_TITLE"], loot.casts), 0.82, 0.70, 0.45)
        for i = 1, math.min(5, #items) do
            local name = ns.GetItemName(items[i][1]) or ("#" .. items[i][1])
            tooltip:AddDoubleLine(name, "x" .. items[i][2], 0.9, 0.9, 0.9, 0.7, 0.7, 0.7)
        end
    end,
}
