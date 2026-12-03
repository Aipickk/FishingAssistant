local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Small wrappers so the addon works with both the modern C_ APIs and
-- the older global functions.
----------------------------------------------------------------------

function ns.GetSpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then
        return (GetSpellInfo(spellID))
    end
end

function ns.GetSpellIcon(spellID)
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    elseif GetSpellTexture then
        return GetSpellTexture(spellID)
    end
end

-- Item names can be missing until the client has loaded them. In that
-- case we ask the server for the data and return nil; the window refreshes
-- when the data arrives (GET_ITEM_INFO_RECEIVED or ITEM_DATA_LOAD_RESULT,
-- depending on the client), and also retries by itself every second for a
-- while in case neither event comes.
local waiting, retries = false, 0

local function WaitForItems()
    if waiting or retries >= 30 then
        return
    end
    waiting = true
    C_Timer.After(1, function()
        waiting = false
        retries = retries + 1
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

function ns.OnItemDataReceived()
    retries = 0
end

function ns.GetItemName(itemID)
    local name
    if C_Item and C_Item.GetItemNameByID then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and GetItemInfo then
        -- On older clients this call also asks the server for the item.
        name = GetItemInfo(itemID)
    end
    if not name then
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        WaitForItems()
    end
    return name
end

function ns.GetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    elseif GetItemIcon then
        return GetItemIcon(itemID)
    end
end

-- Count in bags and bank (the bank only counts once it has been opened).
function ns.GetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemID, true) or 0
    end
    return 0
end

----------------------------------------------------------------------
-- Fishing skill
----------------------------------------------------------------------

-- Returns skill, maxSkill, bonus (from pole, lure and gear), or nil if
-- Fishing is not learned.
function ns.GetProfessionSkill()
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, select("#", GetProfessions()) do
            local index = list[i]
            if index then
                local _, _, rank, maxRank, _, _, skillLine, modifier = GetProfessionInfo(index)
                if skillLine == ns.SKILL_LINE then
                    return rank, maxRank, modifier or 0
                end
            end
        end
    end

    -- Skill list (also used when GetProfessions does not list Fishing):
    -- match the localized name.
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(ns.PROFESSION_SPELL)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, modifier, maxRank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank, maxRank, modifier or 0
            end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Route logic (no UI here, so it can be tested on its own)
----------------------------------------------------------------------

-- Index of the step to work on at this skill, or nil once at 300.
function ns.FindStepIndex(skill)
    for i, step in ipairs(ns.STEPS) do
        if skill < step.max then
            return i
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Catches of a zone (no UI here, so it can be tested on its own)
----------------------------------------------------------------------

-- Skill in any profession, by skill line and the spell that names it.
local function SkillByLine(skillLine, spellID)
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, select("#", GetProfessions()) do
            local index = list[i]
            if index then
                local _, _, rank, _, _, _, line = GetProfessionInfo(index)
                if line == skillLine then
                    return rank
                end
            end
        end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(spellID)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank
            end
        end
    end
    return nil
end

ns.COOKING_LINE, ns.COOKING_SPELL = 185, 2550

function ns.GetCookingSkill()
    return SkillByLine(ns.COOKING_LINE, ns.COOKING_SPELL)
end

-- Spell that names each profession, to show its name in the player's
-- language.
ns.PROFESSION_SPELLS = {
    [171] = 2259, [129] = 3273, [197] = 3908, [165] = 2108, [164] = 2018,
    [202] = 4036, [333] = 7411, [186] = 2575, [356] = 7620, [185] = 2550,
}

-- A Cooking recipe the character knows: from Cooking Assistant's list when
-- it is installed, or from the spellbook.
function ns.KnowsCookingRecipe(spellID)
    local db = CookingAssistantCharDB
    if type(db) == "table" and type(db.known) == "table" and db.known[spellID] then
        return true
    end
    if IsPlayerSpell then
        local ok, known = pcall(IsPlayerSpell, spellID)
        if ok and known then
            return true
        end
    end
    return false
end

-- Area ID of the zone the player is in, if we have its catches.
function ns.CurrentCatchZone()
    local names = {}
    if GetRealZoneText then
        names[#names + 1] = GetRealZoneText()
    end
    if GetZoneText then
        names[#names + 1] = GetZoneText()
    end
    if C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo then
        local mapID = C_Map.GetBestMapForUnit("player")
        local guard = 0
        while mapID and guard < 4 do
            local info = C_Map.GetMapInfo(mapID)
            if not info then
                break
            end
            names[#names + 1] = info.name
            mapID = info.parentMapID
            guard = guard + 1
        end
    end
    for _, name in ipairs(names) do
        if name and name ~= "" then
            for areaID in pairs(ns.ZONE_CATCHES) do
                if ns.ZoneName(areaID) == name then
                    return areaID
                end
            end
        end
    end
    return nil
end

-- Zones with catches, sorted by name in the player's language.
function ns.CatchZoneList()
    local list = {}
    for areaID in pairs(ns.ZONE_CATCHES) do
        list[#list + 1] = areaID
    end
    table.sort(list, function(a, b)
        return (ns.ZoneName(a) or tostring(a)) < (ns.ZoneName(b) or tostring(b))
    end)
    return list
end

-- Share of a catch as text: "12%" or "2.5%".
function ns.ShareText(tenths)
    local number
    if tenths >= 100 then
        number = tostring(math.floor(tenths / 10 + 0.5))
    else
        number = string.format("%.1f", tenths / 10):gsub("%.", ns.L["DECIMAL"])
    end
    return string.format(ns.L["PERCENT"], number)
end

-- Detail lines for one catch: school, chest or quest item, Cooking recipes
-- (known, or where to learn them), and other professions that use it.
function ns.CatchLines(itemID)
    local L = ns.L
    local lines = {}
    if ns.CATCH_SCHOOL[itemID] then
        lines[#lines + 1] = L["CATCH_SCHOOL"]
    end
    local kind = ns.CATCH_KIND[itemID]
    if kind == "chest" then
        lines[#lines + 1] = L["CATCH_CHEST"]
    elseif kind == "quest" then
        lines[#lines + 1] = L["CATCH_QUEST"]
    end
    local recipes = ns.CATCH_RECIPES[itemID]
    if recipes then
        local cooking = ns.GetCookingSkill()
        local cookingName = ns.GetSpellName(ns.COOKING_SPELL) or L["COOKING"]
        for _, r in ipairs(recipes) do
            local spellID, dishID, skill, recipeItem = r[1], r[2], r[3], r[4]
            local dish = ns.GetItemName(dishID) or L["LOADING"]
            local level = tostring(skill)
            if not cooking or cooking < skill then
                level = "|cffee6b59" .. level .. "|r"
            end
            local text = string.format(L["CATCH_RECIPE"], cookingName, level, dish)
            if ns.KnowsCookingRecipe(spellID) then
                text = text .. " - |cff6bdb66" .. L["KNOWN"] .. "|r"
            else
                local where = recipeItem and ns.RecipeSourceText(recipeItem, 1)
                if where then
                    text = text .. " - " .. (where:gsub("^%u", string.lower))
                else
                    text = text .. " - " .. L["SOURCE_UNKNOWN"]
                end
            end
            lines[#lines + 1] = text
        end
    end
    local profs = ns.CATCH_PROFESSIONS[itemID]
    if profs then
        local names = {}
        for _, line in ipairs(profs) do
            local name = ns.PROFESSION_SPELLS[line] and ns.GetSpellName(ns.PROFESSION_SPELLS[line])
            if name then
                names[#names + 1] = name
            end
        end
        if #names > 0 then
            lines[#lines + 1] = string.format(L["CATCH_ALSO"], table.concat(names, ", "))
        end
    end
    return lines
end

local function Faction()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if faction == "Alliance" then
        return "A"
    elseif faction == "Horde" then
        return "H"
    end
    return nil
end
ns.Faction = Faction

local function SideOK(side)
    local mine = Faction()
    return not side or side == "AH" or not mine or side == mine
end

-- Zone names of a step for the player's faction: "Zone, Zone or Zone".
function ns.StepZones(step)
    local mine = Faction()
    local names = {}
    local function Add(list)
        for _, id in ipairs(list or {}) do
            local name = ns.ZoneName(id)
            if name then
                names[#names + 1] = name
            end
        end
    end
    if mine then
        Add(step.zones[mine])
    else
        Add(step.zones.A)
        Add(step.zones.H)
    end
    Add(step.zones.N)
    if #names <= 1 then
        return names[1] or ""
    end
    return table.concat(names, ", ", 1, #names - 1) .. ns.L["OR"] .. names[#names]
end

-- Up to "max" Fishing trainers of the player's faction: "Name (Zone)".
function ns.TrainerText(max)
    local parts = {}
    for _, t in ipairs(ns.TRAINERS) do
        if SideOK(t[3]) and #parts < (max or 3) then
            local zone = ns.ZoneName(t[2])
            local name = ns.LocName(t[1])
            parts[#parts + 1] = zone and string.format("%s (%s)", name, zone) or name
        end
    end
    return table.concat(parts, ns.L["OR"])
end

local function Usable(entry, skill)
    return skill >= entry.min and SideOK(entry.side)
end

-- Character level needed to get an item: the level of the monster that
-- drops it or of the quest that gives it (0 when bought or unknown).
local function SourceLevel(itemID)
    local src = ns.SOURCES and ns.SOURCES[itemID]
    if not src or src.vendors then
        return 0
    end
    local level
    for _, d in ipairs(src.drops or {}) do
        local n = tonumber((d[3] or ""):match("^(%d+)"))
        if n and (not level or n < level) then
            level = n
        end
    end
    for _, q in ipairs(src.quests or {}) do
        if SideOK(q[5] == 1 and "A" or q[5] == 2 and "H" or "AH") and q[4] and q[4] > 0
            and (not level or q[4] < level) then
            level = q[4]
        end
    end
    return level or 0
end

-- Best fishing pole for the player: one they own, or one they can get at
-- their level (bought, or from a monster or quest of their level).
function ns.BestPole(skill)
    local level = UnitLevel and UnitLevel("player") or 60
    local best
    for _, e in ipairs(ns.FISHING_ITEMS) do
        if e.kind == "pole" and Usable(e, skill) and (not best or e.boost > best.boost) then
            local owned = ns.GetItemCount(e.item) > 0
                or ((C_Item and C_Item.IsEquippedItem or IsEquippedItem) and (C_Item and C_Item.IsEquippedItem or IsEquippedItem)(e.item))
            if owned or SourceLevel(e.item) <= level + 2 then
                best = e
            end
        end
    end
    return best
end

-- Lure to use: the best one the player already has, unless a vendor sells a
-- better one they can use; otherwise the best lure sold by vendors.
function ns.BestLure(skill)
    local owned, bought
    for _, e in ipairs(ns.FISHING_ITEMS) do
        if e.kind == "lure" and Usable(e, skill) then
            if ns.GetItemCount(e.item) > 0 and (not owned or e.boost > owned.boost) then
                owned = e
            end
            if e.buy and (not bought or e.boost > bought.boost) then
                bought = e
            end
        end
    end
    if owned and (not bought or owned.boost >= bought.boost) then
        return owned
    end
    return bought or owned
end

-- Best fishing food in the player's bags that their level allows, or nil.
function ns.BestFood()
    local level = UnitLevel and UnitLevel("player") or 60
    local best
    for _, e in ipairs(ns.FISHING_ITEMS) do
        if e.kind == "food" and (e.level or 1) <= level and ns.GetItemCount(e.item) > 0
            and (not best or e.boost > best.boost) then
            best = e
        end
    end
    return best
end

-- "Cook it (Cooking 100): recipe sold by ..." for a fishing food, or nil.
function ns.CookText(entry)
    local cook = entry.cook
    if not cook then
        return nil
    end
    local src = cook[2] and ns.SOURCES[cook[2]]
    local vendors = src and ns.VendorText(src.vendors, 2) or ""
    if vendors ~= "" then
        return string.format(ns.L["COOK_RECIPE"], cook[1], vendors)
    end
    return string.format(ns.L["COOK_SKILL"], cook[1])
end

-- Every fishing item the player's faction can get, in the order of the data.
function ns.GearList()
    local list = {}
    for _, e in ipairs(ns.FISHING_ITEMS) do
        if SideOK(e.side) then
            list[#list + 1] = e
        end
    end
    return list
end

-- True when the item in the main hand is a fishing pole.
function ns.HasPoleEquipped()
    local item = GetInventoryItemID and GetInventoryItemID("player", 16)
    if not item then
        return false
    end
    local getter = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not getter then
        return false
    end
    local _, _, _, _, _, classID, subClassID = getter(item)
    return classID == 2 and subClassID == ns.FISHING_POLE_SUBCLASS
end

----------------------------------------------------------------------
-- Opening when a fishing pole is equipped
----------------------------------------------------------------------

local autoOpened, hadPole = false, nil

local function OnEquipmentChanged()
    local hasPole = ns.HasPoleEquipped()
    if hasPole == hadPole then
        return
    end
    local before = hadPole
    hadPole = hasPole
    if before == nil or not ns.db.autoOpen then
        return
    end
    if hasPole then
        if ns.ShowAuto then
            autoOpened = ns.ShowAuto()
        end
    elseif autoOpened then
        if ns.HideAuto then
            ns.HideAuto()
        end
        autoOpened = false
    end
end

----------------------------------------------------------------------
-- Opening next to the profession window, on its Fishing tab
----------------------------------------------------------------------

local function ProfessionFrame()
    return _G.ProfessionsFrame or _G.TradeSkillFrame
end

local function IsOurProfessionOpen()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            if info.professionID == ns.SKILL_LINE or info.skillLineID == ns.SKILL_LINE then
                return true
            end
            local name = ns.GetSpellName(ns.PROFESSION_SPELL)
            if name and info.professionName == name then
                return true
            end
            return false
        end
    end
    if GetTradeSkillLine then
        local name = GetTradeSkillLine()
        return name ~= nil and name == ns.GetSpellName(ns.PROFESSION_SPELL)
    end
    return false
end

-- The window opened because a fishing pole is equipped stays tied to the
-- pole, not to the profession window.
function ns.KeepAfterProfession()
    return autoOpened and hadPole and true or false
end

local tradeOpened = false
local watcher, seenOpen, lastKey, suspended

-- Which profession the profession window shows (nil while it loads).
local function CurrentProfessionKey()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            return info.professionID or info.skillLineID or info.professionName
        end
    end
    if GetTradeSkillLine then
        return GetTradeSkillLine()
    end
    return nil
end

local function StopWatching()
    if watcher then
        watcher:Cancel()
        watcher = nil
    end
    seenOpen, lastKey = false, nil
end

local function OnProfessionClosed()
    if tradeOpened and ns.HideAutoOpened then
        ns.HideAutoOpened()
    end
    tradeOpened = false
    -- Closing the profession window closes the assistants with it. A
    -- window hidden for another profession stays closed, unless something
    -- else still wants it open (Fishing: the pole is still equipped).
    if suspended and ns.KeepAfterProfession and ns.KeepAfterProfession() and ns.ResumeWindow then
        ns.ResumeWindow()
    end
    suspended = false
    StopWatching()
end

-- A window already on screen for our profession (opened by hand, or
-- shown again on its tab) now follows the profession window and closes
-- with it.
local function Adopt()
    if not (ns.KeepAfterProfession and ns.KeepAfterProfession()) then
        tradeOpened = true
    end
end

-- The profession window can switch from one profession to another with
-- its own tabs without closing. So while it is open, only the assistant of
-- the profession it shows stays on screen: ours opens next to it (or where
-- the player moved it) on our tab, and for any other tab the copy we
-- opened closes, while a window the player opened himself (minimap
-- button, command) is hidden until our tab comes back. Closing the
-- profession window closes the assistants with it. This runs only when the
-- shown profession changes, so the player can still open our window by
-- hand on another tab.
local function SyncWithProfession()
    local anchor = ProfessionFrame()
    local shown = anchor and anchor:IsShown()
    if not shown then
        if seenOpen then
            OnProfessionClosed()
        end
        return
    end
    seenOpen = true
    local key = CurrentProfessionKey()
    if key == nil or key == lastKey then
        return
    end
    lastKey = key
    if IsOurProfessionOpen() then
        if suspended then
            if ns.ResumeWindow then
                ns.ResumeWindow()
            end
            suspended = false
            Adopt()
        elseif ns.db.autoOpen and not tradeOpened then
            if ns.IsWindowShown and ns.IsWindowShown() then
                Adopt()
            elseif ns.ShowNextTo then
                tradeOpened = ns.ShowNextTo(anchor)
            end
        end
    elseif tradeOpened then
        if ns.HideAutoOpened then
            ns.HideAutoOpened()
        end
        tradeOpened = false
    elseif ns.SuspendWindow and ns.SuspendWindow() then
        suspended = true
    end
end

local function OnProfessionShown()
    SyncWithProfession()
    if not watcher and C_Timer and C_Timer.NewTicker then
        watcher = C_Timer.NewTicker(0.25, SyncWithProfession)
    end
end

function ns.NextRankHint(skill, maxSkill)
    if maxSkill >= ns.MAX_SKILL then
        return nil
    end
    for _, rank in ipairs(ns.RANKS) do
        if rank.max > maxSkill then
            if skill >= rank.learnAt then
                return rank
            end
            return nil
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Saved settings
----------------------------------------------------------------------

local defaults = {
    shown = true,
    tab = "step",
    hideDone = false,
    autoOpen = true,
}

local function InitDB()
    FishingAssistantDB = FishingAssistantDB or {}
    for key, value in pairs(defaults) do
        if FishingAssistantDB[key] == nil then
            FishingAssistantDB[key] = value
        end
    end
    ns.db = FishingAssistantDB
end

----------------------------------------------------------------------
-- Chat output
----------------------------------------------------------------------

function ns.Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4fc3e8" .. L["TITLE"] .. "|r: " .. text)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local refreshQueued = false

-- Many events can fire at once (looting, crafting); refresh once.
function ns.QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

-- Some events do not exist in every client; skip those quietly.
local function SafeRegister(event)
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        ns.OnItemDataReceived()
        ns.QueueRefresh()
        return
    end
    if event == "TRADE_SKILL_SHOW" then
        C_Timer.After(0, OnProfessionShown)
        ns.QueueRefresh()
        return
    elseif event == "TRADE_SKILL_CLOSE" then
        OnProfessionClosed()
        return
    end
    if event == "PLAYER_EQUIPMENT_CHANGED" then
        OnEquipmentChanged()
        ns.QueueRefresh()
        return
    end
    if event == "ADDON_LOADED" and arg1 == addonName then
        InitDB()
    elseif event == "PLAYER_LOGIN" then
        ns.CreateUI()
        if ns.db.shown then
            ns.ShowWindow()
        end
        -- Remember whether a pole is already in hand, without opening anything.
        C_Timer.After(1, function()
            hadPole = ns.HasPoleEquipped()
        end)
    else
        ns.QueueRefresh()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
SafeRegister("SKILL_LINES_CHANGED")
SafeRegister("CHAT_MSG_SKILL")
SafeRegister("BAG_UPDATE_DELAYED")
SafeRegister("BANKFRAME_OPENED")
SafeRegister("GET_ITEM_INFO_RECEIVED")
SafeRegister("ITEM_DATA_LOAD_RESULT")
SafeRegister("PLAYER_LEVEL_UP")
SafeRegister("PLAYER_EQUIPMENT_CHANGED")
SafeRegister("UNIT_INVENTORY_CHANGED")
SafeRegister("TRADE_SKILL_SHOW")
SafeRegister("TRADE_SKILL_CLOSE")
SafeRegister("ZONE_CHANGED_NEW_AREA")
SafeRegister("NEW_RECIPE_LEARNED")

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

SLASH_FISHINGASSISTANT1 = "/fsh"
SLASH_FISHINGASSISTANT2 = "/peche"
SLASH_FISHINGASSISTANT3 = "/pêche"
SlashCmdList["FISHINGASSISTANT"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "gear" or msg == "equipement" or msg == "équipement" or msg == "list" then
        ns.ShowWindow("shop")
    elseif msg == "here" or msg == "ici" or msg == "zone" or msg == "fish" or msg == "poissons" then
        ns.ShowWindow("zone")
    elseif msg == "reset" then
        ns.ResetPosition()
        ns.Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "map" or msg == "carte" then
        local show = not (ns.db.poolsMap ~= false or ns.db.poolsMinimap ~= false)
        ns.SetNodeOption("poolsMap", show)
        ns.SetNodeOption("poolsMinimap", show)
        ns.Print(show and L["NODES_ON"] or L["NODES_OFF"])
    elseif msg == "clear" or msg == "effacer" then
        ns.ClearNodes()
        ns.Print(L["NODES_CLEARED"])
    elseif msg == "help" or msg == "aide" or msg == "?" then
        ns.Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

function FishingAssistant_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
