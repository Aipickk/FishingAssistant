local _, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look and layout
----------------------------------------------------------------------

local WIDTH, HEIGHT = 380, 620
local PAD = 14
local INNER = WIDTH - PAD * 2
local ROW_HEIGHT = 34
local MENU_ROW = 20
local WHITE = "Interface\\Buttons\\WHITE8X8"
local LOGO = "Interface\\AddOns\\FishingAssistant\\Media\\Logo"
ns.OPTIONS = { logo = LOGO, angle = 295, checks = {
    { "AUTO_OPEN", function() return ns.db.autoOpen end, function(v) ns.db.autoOpen = v end },
    { "OPT_NODES_MAP", function() return ns.db.poolsMap ~= false end, function(v) ns.SetNodeOption("poolsMap", v) end },
    { "OPT_NODES_MINIMAP", function() return ns.db.poolsMinimap ~= false end, function(v) ns.SetNodeOption("poolsMinimap", v) end },
} }
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

-- Lake palette: deep water with teal and sand accents.
local C = {
    bg         = { 0.035, 0.065, 0.085, 0.97 },
    border     = { 0.20, 0.52, 0.62, 1 },
    header     = { 0.055, 0.110, 0.140, 1 },
    card       = { 0.050, 0.095, 0.120, 0.92 },
    cardBorder = { 0.14, 0.30, 0.36, 1 },
    banner     = { 0.08, 0.32, 0.40, 0.95 },
    gold       = { 0.98, 0.84, 0.52 },
    text       = { 0.90, 0.95, 0.96 },
    muted      = { 0.58, 0.70, 0.74 },
    green      = { 0.42, 0.86, 0.40 },
    red        = { 0.93, 0.42, 0.35 },
    barBg      = { 0, 0, 0, 0.5 },
    skillBar   = { 0.26, 0.74, 0.88 },
    tabOn      = { 0.09, 0.19, 0.24, 1 },
    tabOff     = { 0.04, 0.08, 0.10, 1 },
}
for key, value in pairs(ns.THEME.colors) do
    C[key] = value
end

local frame
local ui = {}

----------------------------------------------------------------------
-- Building blocks
----------------------------------------------------------------------

local function Paint(f, bg, border)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(unpack(bg))
    f:SetBackdropBorderColor(unpack(border or bg))
end

local function Box(parent, bg, border)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Paint(f, bg, border)
    return f
end

local function Text(parent, font, color, wrapWidth)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    ns.ThemeFont(t, font)
    t:SetJustifyH("LEFT")
    t:SetTextColor(unpack(color or C.text))
    if wrapWidth then
        t:SetWidth(wrapWidth)
        t:SetWordWrap(true)
    else
        t:SetWordWrap(false)
    end
    return t
end

local function Bar(parent, height, color)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetHeight(height)
    bar:SetStatusBarTexture(WHITE)
    bar:SetStatusBarColor(unpack(color))
    bar:SetMinMaxValues(0, 1)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(unpack(C.barBg))
    return bar
end

-- An icon with a thin border, cropped like modern action buttons.
local function Icon(parent, size)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    local edge = holder:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(unpack(C.cardBorder))
    local tex = holder:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    holder.texture = tex
    return holder
end

local function ShowTooltip(owner)
    if not owner.tipID then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if owner.tipKind == "item" then
        GameTooltip:SetItemByID(owner.tipID)
    else
        GameTooltip:SetSpellByID(owner.tipID)
    end
    GameTooltip:Show()
end

local function HideTooltip()
    GameTooltip:Hide()
end

-- Material row: icon, name, have / need, and a thin progress bar.
local function MaterialRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, ROW_HEIGHT)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("LEFT", 4, 0)

    row.count = Text(row, "GameFontHighlight")
    row.count:SetPoint("TOPRIGHT", -6, -5)
    row.count:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 1)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -8, 0)

    row.bar = Bar(row, 4, C.green)
    row.bar:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.bar:SetPoint("RIGHT", row, "RIGHT", -6, 0)

    -- Small line under the name, used instead of the bar.
    row.sub = Text(row, "GameFontDisableSmall", C.muted)
    row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, -1)
    row.sub:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.sub:SetWordWrap(false)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

local function FillMaterialRow(row, itemID, need, kind)
    row.bar:Show()
    row.sub:Hide()
    local have = ns.GetItemCount(itemID)
    row.icon.texture:SetTexture(ns.GetItemIcon(itemID) or QUESTION)
    row.name:SetText(ns.GetItemName(itemID) or L["LOADING"])
    row.tipKind, row.tipID = "item", itemID
    row:Show()
    if kind == "craft" then
        -- Extra parts to make: "need" already takes the bags into account.
        row.count:SetText(string.format(L["CRAFT_EXTRA"], need))
        row.count:SetTextColor(unpack(C.gold))
        row.bar:SetStatusBarColor(unpack(C.skillBar))
        row.bar:SetValue(0)
        return false
    end
    row.count:SetText(string.format("%d / %d", have, need))
    local done = have >= need
    local color = done and C.green or C.red
    row.count:SetTextColor(unpack(color))
    row.bar:SetStatusBarColor(unpack(done and C.green or C.skillBar))
    row.bar:SetValue(need > 0 and math.min(have / need, 1) or 1)
    return done
end

-- A fishing item: name, "owned / 1", and a short line (bonus, where to get it).
local function FillGearRow(row, entry, sub)
    local have = ns.GetItemCount(entry.item)
    if entry.kind == "pole" or entry.kind == "gear" then
        local check = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem
        if check and check(entry.item) then
            have = math.max(have, 1)
        end
    end
    row.icon.texture:SetTexture(ns.GetItemIcon(entry.item) or QUESTION)
    row.name:SetText(ns.GetItemName(entry.item) or L["LOADING"])
    row.tipKind, row.tipID = "item", entry.item
    local done = have > 0
    row.count:SetText(done and tostring(have) or "0")
    row.count:SetTextColor(unpack(done and C.green or C.red))
    row.bar:Hide()
    row.sub:SetText(sub or "")
    row.sub:Show()
    row:Show()
    return done
end

local function GearSubText(entry, withSource)
    local parts = {}
    if entry.boost and entry.boost > 0 then
        parts[#parts + 1] = string.format(L["BOOST"], entry.boost)
    end
    if entry.min and entry.min > 1 then
        parts[#parts + 1] = string.format(L["MIN_SKILL"], entry.min)
    end
    if entry.level and entry.level > 1 then
        parts[#parts + 1] = string.format(L["MIN_LEVEL"], entry.level)
    end
    if entry.kind == "enchant" and entry.enchanting then
        parts[#parts + 1] = string.format(L["ENCHANT_NOTE"], entry.enchanting)
    elseif entry.kind == "food" then
        parts[#parts + 1] = L["FOOD_NOTE"]
    end
    if withSource then
        local where = ns.RecipeSourceText(entry.item, 1)
        if where then
            parts[#parts + 1] = (where:gsub("^%u", string.lower))
        end
    end
    return table.concat(parts, " - ")
end

-- Flat button with a hover highlight.
local function FlatButton(parent, width, height, label)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(width, height)
    Paint(b, C.tabOff, C.cardBorder)
    b.label = Text(b, "GameFontNormal", C.gold)
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(unpack(C.tabOn)) end)
    b:SetScript("OnLeave", function(self)
        if not self.selected then
            self:SetBackdropColor(unpack(C.tabOff))
        end
    end)
    return b
end

----------------------------------------------------------------------
-- Window shell: header, skill bar, rank banner, tabs
----------------------------------------------------------------------

-- Saved from the window's screen position, so it is right even when the
-- window was glued to the profession window before being moved.
local function SavePosition()
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        ns.db.position = { "TOPLEFT", "BOTTOMLEFT", left, top }
    else
        local point, _, relativePoint, x, y = frame:GetPoint()
        ns.db.position = { point, relativePoint, x, y }
    end
end

local function RestorePosition()
    frame:ClearAllPoints()
    local pos = ns.db.position
    if pos then
        frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    end
end

function ns.ResetPosition()
    ns.db.position = nil
    if frame then
        RestorePosition()
    end
end

local function BuildShell()
    frame = CreateFrame("Frame", "FishingAssistantFrame", UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    Paint(frame, C.bg, C.border)
    ns.ThemeDecorate(frame)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    frame:Hide()

    -- Header
    local header = Box(frame, C.header, C.header)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(58)
    local line = header:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.border))

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(42, 42)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture(LOGO)

    ui.title = Text(header, "GameFontNormalLarge", C.gold)
    ui.title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
    ui.title:SetText(L["TITLE"])

    ui.subtitle = Text(header, "GameFontHighlightSmall", C.muted)
    ui.subtitle:SetPoint("TOPLEFT", ui.title, "BOTTOMLEFT", 0, -4)
    ui.subtitle:SetText(L["SUBTITLE"])

    local close = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    close:SetScript("OnClick", function()
        ns.HideWindow()
    end)

    -- Skill bar
    ui.skillBar = Bar(frame, 18, C.skillBar)
    ui.skillBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", PAD - 1, -12)
    ui.skillBar:SetWidth(INNER)
    ui.skillText = Text(ui.skillBar, "GameFontHighlightSmall", C.text)
    ui.skillText:SetPoint("CENTER")
    -- A dark shadow keeps it readable over the filled part of the bar.
    ui.skillText:SetShadowColor(0, 0, 0, 1)
    ui.skillText:SetShadowOffset(1, -1)

    -- Rank banner (shown only when a new rank can be trained)
    ui.banner = Box(frame, C.banner, C.skillBar)
    ui.banner:SetWidth(INNER)
    ui.bannerText = Text(ui.banner, "GameFontNormal", C.gold, INNER - 16)
    ui.bannerText:SetPoint("TOPLEFT", 8, -7)

    -- Tabs
    ui.tabs = {}
    local tabWidth = (INNER - 12) / 3
    local labels = { step = L["TAB_STEP"], shop = L["TAB_SHOP"], zone = L["TAB_ZONE"] }
    local order = { "step", "shop", "zone" }
    for i, key in ipairs(order) do
        local tab = FlatButton(frame, tabWidth, 26, labels[key])
        tab.key = key
        tab.underline = tab:CreateTexture(nil, "OVERLAY")
        tab.underline:SetPoint("BOTTOMLEFT", 1, 1)
        tab.underline:SetPoint("BOTTOMRIGHT", -1, 1)
        tab.underline:SetHeight(2)
        tab.underline:SetColorTexture(unpack(C.gold))
        tab:SetScript("OnClick", function(self)
            ns.SelectTab(self.key)
        end)
        ui.tabs[key] = tab
        if i > 1 then
            tab:SetPoint("LEFT", ui.tabs[order[i - 1]], "RIGHT", 6, 0)
        end
    end

    -- Pages share the space under the tabs.
    ui.pages = {}
    for _, key in ipairs(order) do
        local page = CreateFrame("Frame", nil, frame)
        page:SetPoint("TOPLEFT", ui.tabs.step, "BOTTOMLEFT", 0, -10)
        page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
        ui.pages[key] = page
    end
end

-- Place the tabs under the skill bar, or under the banner when it shows.
local function PlaceTabs(showBanner)
    ui.tabs.step:ClearAllPoints()
    if showBanner then
        ui.banner:ClearAllPoints()
        ui.banner:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -10)
        ui.banner:SetHeight(ui.bannerText:GetStringHeight() + 14)
        ui.banner:Show()
        ui.tabs.step:SetPoint("TOPLEFT", ui.banner, "BOTTOMLEFT", 0, -10)
    else
        ui.banner:Hide()
        ui.tabs.step:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -12)
    end
end

----------------------------------------------------------------------
-- Step page
----------------------------------------------------------------------

local function BuildStepPage()
    local page = ui.pages.step
    local width = INNER

    ui.message = Text(page, "GameFontHighlight", C.text, width)
    ui.message:SetPoint("TOPLEFT", 4, -4)

    -- Card: current step
    local card = Box(page, C.card, C.cardBorder)
    card:SetPoint("TOPLEFT")
    card:SetWidth(width)
    ui.stepCard = card

    ui.stepLabel = Text(card, "GameFontNormalSmall", C.gold)
    ui.stepLabel:SetPoint("TOPLEFT", 10, -9)

    local recipe = CreateFrame("Frame", nil, card)
    recipe:SetPoint("TOPLEFT", 10, -26)
    recipe:SetSize(width - 20, 40)
    recipe:EnableMouse(true)
    recipe:SetScript("OnEnter", ShowTooltip)
    recipe:SetScript("OnLeave", HideTooltip)
    ui.recipe = recipe

    ui.recipeIcon = Icon(recipe, 40)
    ui.recipeIcon:SetPoint("LEFT")
    ui.recipeName = Text(recipe, "GameFontHighlightLarge", C.text)
    ui.recipeName:SetPoint("TOPLEFT", ui.recipeIcon, "TOPRIGHT", 10, -2)
    ui.recipeName:SetPoint("RIGHT", recipe, "RIGHT")
    ui.craftsLeft = Text(recipe, "GameFontHighlightSmall", C.muted)
    ui.craftsLeft:SetPoint("BOTTOMLEFT", ui.recipeIcon, "BOTTOMRIGHT", 10, 2)

    ui.stepBar = Bar(card, 6, C.skillBar)
    ui.stepBar:SetPoint("TOPLEFT", recipe, "BOTTOMLEFT", 0, -10)
    ui.stepBar:SetWidth(width - 20)

    ui.source = Text(card, "GameFontHighlightSmall", C.muted, width - 20)
    ui.source:SetPoint("TOPLEFT", ui.stepBar, "BOTTOMLEFT", 0, -8)

    ui.tools = Text(card, "GameFontHighlightSmall", C.muted, width - 20)
    ui.tools:SetPoint("TOPLEFT", ui.source, "BOTTOMLEFT", 0, -6)

    -- Card: materials
    local mats = Box(page, C.card, C.cardBorder)
    mats:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -10)
    mats:SetWidth(width)
    ui.matsCard = mats

    ui.matsLabel = Text(mats, "GameFontNormalSmall", C.gold)
    ui.matsLabel:SetPoint("TOPLEFT", 10, -9)
    ui.matsLabel:SetText(L["GEAR_CARD"])

    ui.matRows = {}
    for i = 1, 6 do
        local row = MaterialRow(mats, width - 12)
        row:SetPoint("TOPLEFT", 6, -26 - (i - 1) * ROW_HEIGHT)
        ui.matRows[i] = row
    end

    ui.whereNote = Text(mats, "GameFontHighlightSmall", C.text, width - 20)

    ui.nextStep = Text(page, "GameFontHighlightSmall", C.muted, width)
    ui.nextStep:SetPoint("TOPLEFT", mats, "BOTTOMLEFT", 2, -10)

    ui.credit = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.credit:SetPoint("BOTTOMLEFT", 2, 0)
    ui.credit:SetText(L["ROUTE_CREDIT"])
end

local function ShowOnlyMessage(text)
    ui.stepCard:Hide()
    ui.matsCard:Hide()
    ui.nextStep:Hide()
    ui.message:SetText(text)
    ui.message:Show()
end

local function RefreshStepPage(skill, bonus)
    if not skill then
        ShowOnlyMessage(L["NOT_LEARNED"] .. "\n\n" .. L["NOT_LEARNED_HINT"])
        return
    end
    local index = ns.FindStepIndex(skill)
    if not index then
        ShowOnlyMessage(L["DONE"])
        return
    end
    ui.message:Hide()

    local step = ns.STEPS[index]
    ui.stepLabel:SetText(string.format(L["CURRENT_STEP"], step.min, step.max))
    ui.recipeIcon.texture:SetTexture(ns.GetItemIcon(step.fish) or ns.GetSpellIcon(ns.PROFESSION_SPELL) or QUESTION)
    -- A labelled step ("A capital city") shows its label as the title and
    -- its zones on their own line below, so the title is never cut.
    local zones = ns.StepZones(step)
    local zoneLine
    if step.label then
        if zones ~= "" then
            zoneLine = string.format(L["ZONES_LINE"], zones)
        end
        zones = L[step.label]
    end
    ui.recipeName:SetText(zones)
    ui.recipe.tipKind, ui.recipe.tipID = "item", step.fish
    ui.craftsLeft:SetText(string.format(L["POINTS_LEFT"], step.max - math.max(skill, step.min)))
    ui.stepBar:SetValue((math.max(skill, step.min) - step.min) / (step.max - step.min))

    local effective = skill + (bonus or 0)
    local lines = {}
    if zoneLine then
        lines[#lines + 1] = zoneLine
    end
    lines[#lines + 1] = string.format(L["EFFECTIVE"], effective, skill, bonus or 0)
    if effective >= step.safe then
        lines[#lines + 1] = string.format(L["SAFE_OK"], step.safe)
    else
        lines[#lines + 1] = string.format(L["SAFE_LOW"], step.safe)
        local food = ns.BestFood()
        if food then
            lines[#lines + 1] = string.format(L["FOOD_TIP"], ns.GetItemName(food.item) or L["LOADING"], food.boost)
        end
    end
    ui.source:SetText(table.concat(lines, "\n"))
    ui.tools:Hide()
    ui.stepCard:SetHeight(26 + 40 + 10 + 6 + 8 + ui.source:GetStringHeight() + 12)
    ui.stepCard:Show()

    -- Gear card: best pole and lure, with where to get them.
    local shown = {}
    local pole, lure = ns.BestPole(skill), ns.BestLure(skill)
    if pole then shown[#shown + 1] = { pole, L["BEST_POLE"] } end
    if lure then shown[#shown + 1] = { lure, L["BEST_LURE"] } end
    for i, row in ipairs(ui.matRows) do
        local e = shown[i]
        if e then
            FillGearRow(row, e[1], e[2] .. " - " .. GearSubText(e[1]))
        else
            row:Hide()
        end
    end
    local y = 26 + #shown * ROW_HEIGHT + 6
    local where = {}
    for _, e in ipairs(shown) do
        local text = ns.RecipeSourceText(e[1].item, 2)
        if text then
            where[#where + 1] = string.format(L["WHERE_LINE"], ns.GetItemName(e[1].item) or L["LOADING"],
                (text:gsub("\n", " ; "):gsub("^%u", string.lower)))
        end
    end
    if #where > 0 then
        ui.whereNote:ClearAllPoints()
        ui.whereNote:SetPoint("TOPLEFT", 10, -y)
        ui.whereNote:SetText(L["WHERE_TITLE"] .. "\n" .. table.concat(where, "\n"))
        ui.whereNote:Show()
        y = y + ui.whereNote:GetStringHeight() + 8
    else
        ui.whereNote:Hide()
    end
    ui.matsCard:SetHeight(y + 2)
    ui.matsCard:Show()

    local nextStep = ns.STEPS[index + 1]
    if nextStep then
        local name = ns.StepZones(nextStep)
        if nextStep.label then
            name = (L[nextStep.label]:gsub("^%u", string.lower))
        end
        ui.nextStep:SetText(string.format(L["NEXT_STEP"], nextStep.min, nextStep.max, name))
        ui.nextStep:Show()
    else
        ui.nextStep:Hide()
    end
end

----------------------------------------------------------------------
-- Shopping list page
----------------------------------------------------------------------

local function UpdateScrollThumb()
    local scroll, child = ui.scroll, ui.scrollChild
    local visible = scroll:GetHeight()
    local total = child:GetHeight()
    if total <= visible then
        ui.thumb:Hide()
        return
    end
    local trackHeight = visible
    local thumbHeight = math.max(24, trackHeight * visible / total)
    local maxScroll = total - visible
    local offset = (trackHeight - thumbHeight) * (scroll:GetVerticalScroll() / maxScroll)
    ui.thumb:SetHeight(thumbHeight)
    ui.thumb:ClearAllPoints()
    ui.thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -offset)
    ui.thumb:Show()
end

local function ScrollBy(delta)
    local scroll = ui.scroll
    local maxScroll = math.max(0, ui.scrollChild:GetHeight() - scroll:GetHeight())
    local value = scroll:GetVerticalScroll() - delta * ROW_HEIGHT * 2
    scroll:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    UpdateScrollThumb()
end

local function BuildShopPage()
    local page = ui.pages.shop
    local width = INNER

    ui.shopSummary = Text(page, "GameFontHighlight", C.text, width - 130)
    ui.shopSummary:SetPoint("TOPLEFT", 2, -4)

    ui.hideDone = FlatButton(page, 122, 22, "")
    ui.hideDone:SetPoint("TOPRIGHT", 0, 0)
    ui.hideDone:SetScript("OnClick", function()
        ns.db.hideDone = not ns.db.hideDone
        ns.Refresh()
    end)

    local list = Box(page, C.card, C.cardBorder)
    list:SetPoint("TOPLEFT", 0, -32)
    list:SetPoint("BOTTOMRIGHT", 0, 22)

    local scroll = CreateFrame("ScrollFrame", nil, list)
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -10, 4)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        ScrollBy(delta)
    end)
    ui.scroll = scroll

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(width - 18, 1)
    scroll:SetScrollChild(child)
    ui.scrollChild = child

    ui.thumb = list:CreateTexture(nil, "OVERLAY")
    ui.thumb:SetWidth(3)
    ui.thumb:SetColorTexture(unpack(C.skillBar))

    ui.shopRows = {}

    ui.shopEmpty = Text(child, "GameFontHighlight", C.muted, width - 30)
    ui.shopEmpty:SetPoint("TOPLEFT", 8, -10)

    ui.bankNote = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.bankNote:SetPoint("BOTTOMLEFT", 2, 2)
    ui.bankNote:SetText(L["BANK_NOTE"])
end

-- One equipment line: name and count, then every detail on its own
-- lines (bonus, skill, where to get it), never cut.
local function GearRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(width)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("TOPLEFT", 4, -4)

    row.count = Text(row, "GameFontHighlight")
    row.count:SetPoint("TOPRIGHT", -6, -9)
    row.count:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -5)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -8, 0)
    -- Long names go on two lines instead of being cut.
    row.name:SetWordWrap(true)
    row.name:SetMaxLines(2)

    row.detail = Text(row, "GameFontHighlightSmall", C.muted, width - 50)
    row.detail:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4)
    row.detail:SetSpacing(2)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

local function RefreshShopPage(skill)
    ui.hideDone.label:SetText(ns.db.hideDone and L["SHOW_ALL"] or L["HIDE_DONE"])

    local list = ns.GearList()
    local shown, doneCount, y = 0, 0, 0
    for _, entry in ipairs(list) do
        local have = ns.GetItemCount(entry.item)
        if entry.kind == "pole" or entry.kind == "gear" then
            local check = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem
            if check and check(entry.item) then
                have = math.max(have, 1)
            end
        end
        local done = have > 0
        if done then
            doneCount = doneCount + 1
        end
        if not (done and ns.db.hideDone) then
            shown = shown + 1
            local row = ui.shopRows[shown]
            if not row then
                row = GearRow(ui.scrollChild, INNER - 18)
                ui.shopRows[shown] = row
            end
            row.icon.texture:SetTexture(ns.GetItemIcon(entry.item) or QUESTION)
            row.name:SetText(ns.GetItemName(entry.item) or L["LOADING"])
            row.tipKind, row.tipID = "item", entry.item
            row.count:SetText(tostring(have))
            row.count:SetTextColor(unpack(done and C.green or C.red))
            local lines = {}
            local sub = GearSubText(entry, false)
            if sub ~= "" then
                lines[1] = sub
            end
            local where = ns.RecipeSourceText(entry.item)
            if where then
                lines[#lines + 1] = where
            end
            local cook = ns.CookText(entry)
            if cook then
                lines[#lines + 1] = cook
            end
            local height = 34
            if #lines > 0 then
                row.detail:SetText(table.concat(lines, "\n"))
                row.detail:Show()
                height = math.max(height, 4 + 5 + row.name:GetStringHeight() + 4 + row.detail:GetStringHeight() + 8)
            else
                row.detail:SetText("")
                row.detail:Hide()
            end
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:Show()
            y = y + height
        end
    end
    for i = shown + 1, #ui.shopRows do
        ui.shopRows[i]:Hide()
    end

    ui.shopSummary:SetText(string.format(L["SHOP_SUMMARY"], doneCount, #list))
    if shown == 0 then
        ui.shopEmpty:SetText(L["SHOPPING_NOTHING"])
        ui.shopEmpty:Show()
        y = 40
    else
        ui.shopEmpty:Hide()
    end

    ui.scrollChild:SetHeight(math.max(1, y))
    ScrollBy(0)
end


----------------------------------------------------------------------
-- Catches of the zone page
----------------------------------------------------------------------

local function UpdateZoneThumb()
    local scroll, child = ui.zoneScroll, ui.zoneChild
    local visible = scroll:GetHeight()
    local total = child:GetHeight()
    if total <= visible then
        ui.zoneThumb:Hide()
        return
    end
    local thumbHeight = math.max(24, visible * visible / total)
    local offset = (visible - thumbHeight) * (scroll:GetVerticalScroll() / (total - visible))
    ui.zoneThumb:SetHeight(thumbHeight)
    ui.zoneThumb:ClearAllPoints()
    ui.zoneThumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -offset)
    ui.zoneThumb:Show()
end

local function ZoneScrollBy(delta)
    local scroll = ui.zoneScroll
    local maxScroll = math.max(0, ui.zoneChild:GetHeight() - scroll:GetHeight())
    local value = scroll:GetVerticalScroll() - delta * ROW_HEIGHT * 2
    scroll:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    UpdateZoneThumb()
end

-- One catch: icon, name, share on the right, and detail lines under it.
local function CatchRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(width)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("TOPLEFT", 4, -4)

    row.share = Text(row, "GameFontHighlight", C.gold)
    row.share:SetPoint("TOPRIGHT", -6, -9)
    row.share:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -5)
    row.name:SetPoint("RIGHT", row.share, "LEFT", -8, 0)
    -- Long names go on two lines instead of being cut.
    row.name:SetWordWrap(true)
    row.name:SetMaxLines(2)

    row.detail = Text(row, "GameFontHighlightSmall", C.muted, width - 50)
    row.detail:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -6)
    row.detail:SetSpacing(2)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

local function BuildZonePage()
    local page = ui.pages.zone
    local width = INNER

    -- Zone picker: a drop-down list of every zone with catches.
    ui.zoneHere = FlatButton(page, 64, 26, L["ZONE_HERE"])
    ui.zoneHere:SetPoint("TOPRIGHT", 0, 0)
    ui.zoneHere:SetScript("OnClick", function()
        ns.zoneView = nil
        ui.zoneMenu:Hide()
        ns.Refresh()
    end)

    local drop = FlatButton(page, width - 70, 26, "")
    drop:SetPoint("TOPLEFT", 0, 0)
    drop.label:ClearAllPoints()
    drop.label:SetPoint("LEFT", 10, 0)
    drop.label:SetPoint("RIGHT", -26, 0)
    drop.label:SetJustifyH("LEFT")
    drop.label:SetWordWrap(false)
    drop.arrow = drop:CreateTexture(nil, "OVERLAY")
    drop.arrow:SetSize(16, 16)
    drop.arrow:SetPoint("RIGHT", -6, 0)
    drop.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")
    drop:SetScript("OnClick", function()
        if ui.zoneMenu:IsShown() then
            ui.zoneMenu:Hide()
        else
            ns.OpenZoneMenu()
        end
    end)
    ui.zoneDrop = drop

    -- The list itself, above everything else in the window.
    local menu = Box(page, C.menu or C.bg, C.border) -- opaque: the list covers the page
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", drop, "BOTTOMLEFT", 0, -2)
    menu:SetWidth(width - 70)
    menu:EnableMouse(true)
    menu:Hide()
    ui.zoneMenu = menu

    local menuScroll = CreateFrame("ScrollFrame", nil, menu)
    menuScroll:SetPoint("TOPLEFT", 4, -4)
    menuScroll:SetPoint("BOTTOMRIGHT", -8, 4)
    menuScroll:EnableMouseWheel(true)
    menuScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, ui.zoneMenuChild:GetHeight() - self:GetHeight())
        local value = self:GetVerticalScroll() - delta * MENU_ROW * 3
        self:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    end)
    ui.zoneMenuScroll = menuScroll

    local menuChild = CreateFrame("Frame", nil, menuScroll)
    menuChild:SetSize(width - 82, 1)
    menuScroll:SetScrollChild(menuChild)
    ui.zoneMenuChild = menuChild
    ui.zoneMenuRows = {}

    -- Closing the tab or the window closes the list too.
    page:SetScript("OnHide", function()
        menu:Hide()
    end)

    ui.zoneInfo = Text(page, "GameFontHighlightSmall", C.muted, width)
    ui.zoneInfo:SetPoint("TOPLEFT", ui.zoneDrop, "BOTTOMLEFT", 2, -8)

    local list = Box(page, C.card, C.cardBorder)
    list:SetPoint("TOPLEFT", 0, -60)
    list:SetPoint("BOTTOMRIGHT", 0, 22)
    ui.zoneList = list

    local scroll = CreateFrame("ScrollFrame", nil, list)
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -10, 4)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        ZoneScrollBy(delta)
    end)
    ui.zoneScroll = scroll

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(width - 18, 1)
    scroll:SetScrollChild(child)
    ui.zoneChild = child

    ui.zoneThumb = list:CreateTexture(nil, "OVERLAY")
    ui.zoneThumb:SetWidth(3)
    ui.zoneThumb:SetColorTexture(unpack(C.skillBar))

    ui.zoneRows = {}

    ui.zoneEmpty = Text(child, "GameFontHighlight", C.muted, width - 30)
    ui.zoneEmpty:SetPoint("TOPLEFT", 8, -10)

    -- Fishing needed in the zone, above its catches.
    ui.zoneSkill = Text(child, "GameFontHighlightSmall", C.text, width - 34)
    ui.zoneSkill:SetPoint("TOPLEFT", 8, -6)

    ui.zoneCredit = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.zoneCredit:SetPoint("BOTTOMLEFT", 2, 2)
    ui.zoneCredit:SetText(L["ZONE_CREDIT"])
end

-- Fills and opens the zone list: every zone with catches, sorted by name,
-- your zone marked, the zone on screen highlighted.
function ns.OpenZoneMenu()
    local here = ns.CurrentCatchZone()
    local current = ns.zoneView or here
    local list = ns.CatchZoneList()
    local width = ui.zoneMenuChild:GetWidth()
    for i, areaID in ipairs(list) do
        local row = ui.zoneMenuRows[i]
        if not row then
            row = CreateFrame("Button", nil, ui.zoneMenuChild)
            row:SetSize(width, MENU_ROW)
            row:SetPoint("TOPLEFT", 0, -(i - 1) * MENU_ROW)
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.bg:SetColorTexture(unpack(C.tabOn))
            row.hover = row:CreateTexture(nil, "BORDER")
            row.hover:SetAllPoints()
            row.hover:SetColorTexture(1, 1, 1, 0.08)
            row.hover:Hide()
            row.text = Text(row, "GameFontHighlight")
            row.text:SetPoint("LEFT", 6, 0)
            row.text:SetPoint("RIGHT", -6, 0)
            row:SetScript("OnEnter", function(self) self.hover:Show() end)
            row:SetScript("OnLeave", function(self) self.hover:Hide() end)
            row:SetScript("OnClick", function(self)
                ns.zoneView = (self.areaID ~= ns.CurrentCatchZone()) and self.areaID or nil
                ui.zoneMenu:Hide()
                ns.Refresh()
            end)
            ui.zoneMenuRows[i] = row
        end
        row.areaID = areaID
        local name = ns.ZoneName(areaID) or tostring(areaID)
        if areaID == here then
            name = name .. " " .. L["ZONE_YOURS"]
        end
        row.text:SetText(name)
        row.text:SetTextColor(unpack(areaID == current and C.gold or C.text))
        if areaID == current then
            row.bg:Show()
        else
            row.bg:Hide()
        end
        row:Show()
    end
    for i = #list + 1, #ui.zoneMenuRows do
        ui.zoneMenuRows[i]:Hide()
    end
    ui.zoneMenuChild:SetHeight(math.max(1, #list * MENU_ROW))
    local height = math.min(#list * MENU_ROW, 14 * MENU_ROW) + 8
    ui.zoneMenu:SetHeight(height)
    -- Start with the zone on screen in view.
    local index = 1
    for i, areaID in ipairs(list) do
        if areaID == current then
            index = i
        end
    end
    local maxScroll = math.max(0, #list * MENU_ROW - (height - 8))
    ui.zoneMenuScroll:SetVerticalScroll(math.max(0, math.min((index - 4) * MENU_ROW, maxScroll)))
    ui.zoneMenu:Show()
end

-- Text of the Fishing needed in a zone for an effective skill, or nil.
local function ZoneSkillText(areaID, effective)
    local need = areaID and ns.ZONE_SKILL[areaID]
    if not need then
        return nil
    end
    local min, safe, part = need[1], need[2], need[3]
    local lines = {}
    if min > 1 then
        local color = (effective and effective >= min) and "|cff6bdb66" or "|cffee6b59"
        lines[#lines + 1] = string.format(L["ZONE_MIN"], color .. min .. "|r")
    end
    local color = (effective and effective >= safe) and "|cff6bdb66" or "|cffee6b59"
    lines[#lines + 1] = string.format(L["ZONE_SAFE"], color .. safe .. "|r")
    if safe >= 425 then
        lines[#lines + 1] = L["ZONE_SAFE_425"]
    end
    if part then
        lines[#lines + 1] = L[part]
    end
    if effective then
        lines[#lines + 1] = string.format(L["ZONE_YOUR_SKILL"], effective)
    end
    return table.concat(lines, "\n")
end

local function RefreshZonePage(skill, bonus)
    local here = ns.CurrentCatchZone()
    local areaID = ns.zoneView or here
    local data = areaID and ns.ZONE_CATCHES[areaID]

    local name = areaID and ns.ZoneName(areaID)
    if not name then
        name = GetRealZoneText and GetRealZoneText() or ""
    end
    ui.zoneDrop.label:SetText(name)
    if ns.zoneView and ns.zoneView ~= here then
        ui.zoneHere:Show()
    else
        ui.zoneHere:Hide()
    end

    local y = 0
    local count = 0
    local effective = skill and (skill + (bonus or 0)) or nil
    local skillText = data and ZoneSkillText(areaID, effective)
    if skillText then
        ui.zoneSkill:SetText(skillText)
        ui.zoneSkill:Show()
        y = 6 + ui.zoneSkill:GetStringHeight() + 8
    else
        ui.zoneSkill:SetText("")
        ui.zoneSkill:Hide()
    end
    if data then
        if data.total < 1000 then
            ui.zoneInfo:SetText(L["ZONE_FEW"])
        else
            ui.zoneInfo:SetText(L["ZONE_INFO"])
        end
        for i, entry in ipairs(data) do
            local itemID, tenths = entry[1], entry[2]
            local row = ui.zoneRows[i]
            if not row then
                row = CatchRow(ui.zoneChild, INNER - 18)
                ui.zoneRows[i] = row
            end
            row.icon.texture:SetTexture(ns.GetItemIcon(itemID) or QUESTION)
            row.name:SetText(ns.GetItemName(itemID) or L["LOADING"])
            row.share:SetText(ns.ShareText(tenths))
            row.tipKind, row.tipID = "item", itemID
            local lines = ns.CatchLines(itemID)
            local height = 34
            if #lines > 0 then
                row.detail:SetText(table.concat(lines, "\n"))
                row.detail:Show()
                height = math.max(height, 4 + 5 + row.name:GetStringHeight() + 6 + row.detail:GetStringHeight() + 8)
            else
                row.detail:SetText("")
                row.detail:Hide()
            end
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:Show()
            y = y + height
            count = i
        end
        ui.zoneEmpty:Hide()
    else
        ui.zoneInfo:SetText("")
        ui.zoneEmpty:SetText(L["ZONE_NONE"])
        ui.zoneEmpty:Show()
        y = 40
    end
    for i = count + 1, #ui.zoneRows do
        ui.zoneRows[i]:Hide()
    end
    ui.zoneChild:SetHeight(math.max(1, y))
    ZoneScrollBy(0)
end

----------------------------------------------------------------------
-- Public functions
----------------------------------------------------------------------

function ns.CreateUI()
    if frame then
        return
    end
    BuildShell()
    BuildStepPage()
    BuildShopPage()
    BuildZonePage()
    RestorePosition()
end

function ns.SelectTab(key)
    ns.db.tab = key
    for tabKey, tab in pairs(ui.tabs) do
        local on = tabKey == key
        tab.selected = on
        tab:SetBackdropColor(unpack(on and C.tabOn or C.tabOff))
        tab.label:SetTextColor(unpack(on and C.gold or C.muted))
        if on then
            tab.underline:Show()
            ui.pages[tabKey]:Show()
        else
            tab.underline:Hide()
            ui.pages[tabKey]:Hide()
        end
    end
    ns.Refresh()
end

function ns.ShowWindow(tab)
    ns.CreateUI()
    ns.db.shown = true
    frame:Show()
    ns.SelectTab(tab or ns.db.tab or "step")
end

-- Opened because a fishing pole was equipped. Returns true if this call
-- opened the window.
function ns.ShowAuto()
    ns.CreateUI()
    if frame:IsShown() then
        return false
    end
    frame:Show()
    ns.SelectTab(ns.db.tab or "step")
    return true
end

function ns.HideAuto()
    if frame then
        frame:Hide()
    end
end

-- Opens the window glued to the right of another frame (the profession
-- window), or where the player last moved it. Returns true if this call
-- opened it.
function ns.ShowNextTo(anchor)
    ns.CreateUI()
    if frame:IsShown() or not anchor then
        return false
    end
    frame:ClearAllPoints()
    if ns.db.position then
        -- The player has moved the window: open it where they left it.
        RestorePosition()
    else
        frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 6, 0)
    end
    frame:Show()
    ns.SelectTab(ns.db.tab or "step")
    return true
end

function ns.HideAutoOpened()
    if frame then
        frame:Hide()
        RestorePosition()
    end
end

function ns.IsWindowShown()
    return frame ~= nil and frame:IsShown()
end

-- Hidden for a while because the profession window shows another
-- profession. Returns true if the window was on screen.
function ns.SuspendWindow()
    if frame and frame:IsShown() then
        frame:Hide()
        return true
    end
    return false
end

-- Shown again where it was, after SuspendWindow.
function ns.ResumeWindow()
    if frame then
        frame:Show()
        ns.Refresh()
    end
end

function ns.HideWindow()
    if frame then
        frame:Hide()
    end
    ns.db.shown = false
end

function ns.ToggleWindow()
    if frame and frame:IsShown() then
        ns.HideWindow()
    else
        ns.ShowWindow()
    end
end

function ns.Refresh()
    if not frame or not frame:IsShown() then
        return
    end

    local skill, maxSkill, bonus = ns.GetProfessionSkill()

    if skill then
        ui.skillBar:SetMinMaxValues(0, math.max(maxSkill, 1))
        ui.skillBar:SetValue(skill)
        ui.skillText:SetText(string.format(L["SKILL"], skill, maxSkill))
    else
        ui.skillBar:SetMinMaxValues(0, 1)
        ui.skillBar:SetValue(0)
        ui.skillText:SetText(L["NOT_LEARNED"])
    end

    local rank = skill and ns.NextRankHint(skill, maxSkill)
    if rank then
        if rank.how then
            local book = rank.book and (ns.GetItemName(rank.book) or L["LOADING"]) or ""
            local where = rank.book and ns.SOURCES[rank.book] and ns.VendorText(ns.SOURCES[rank.book].vendors, 1) or ""
            ui.bannerText:SetText(string.format(L[rank.how], L[rank.key], book, where))
        else
            local text = rank.level > 1 and string.format(L["RANK_HINT"], L[rank.key], rank.level)
                or string.format(L["RANK_HINT_ANY"], L[rank.key])
            local trainers = ns.TrainerText(2)
            if trainers ~= "" then
                text = text .. "\n" .. string.format(L["TRAINERS"], trainers)
            end
            ui.bannerText:SetText(text)
        end
    end
    PlaceTabs(rank ~= nil)

    if ns.db.tab == "shop" then
        RefreshShopPage(skill)
    elseif ns.db.tab == "zone" then
        RefreshZonePage(skill, bonus)
    else
        RefreshStepPage(skill, bonus)
    end
end
