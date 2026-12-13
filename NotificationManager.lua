local addonName, ns = ...

ns.NotificationManager = {}

local NotificationManager = ns.NotificationManager
local anchorFrame = nil
local anchorUnlocked = false
local activeRows = {}
local rowPool = {}
local animDriverFrame = nil
local previewGeneration = 0
local LAYOUT_TRANSITION_DURATION = 0.12
local PREVIEW_ITEMS = {
    { itemID = 14047, quality = 1, quantity = 5 }, -- Runecloth
    { itemID = 4234, quality = 1, quantity = 2 }, -- Heavy Leather
    { itemID = 20725, quality = 4, quantity = 1 }, -- Nexus Crystal
    { itemID = 6661, quality = 2, quantity = 1 }, -- Recipe: Savory Deviate Delight
    { itemID = 6663, quality = 2, quantity = 1 }, -- Recipe: Elixir of Giant Growth
    { itemID = 10978, quality = 3, quantity = 2 }, -- Small Glimmering Shard
    { itemID = 14344, quality = 3, quantity = 2 }, -- Large Brilliant Shard
    { itemID = 14551, quality = 4, quantity = 1 }, -- Edgemaster's Handguards
    { itemID = 2589, quality = 1, quantity = 5 }, -- Linen Cloth
    { itemID = 7073, quality = 0, quantity = 2 }, -- Broken Fang
    { itemID = 19019, quality = 5, quantity = 1 }, -- Thunderfury
}

function NotificationManager.CalculateTravelY(baseOffset, progress, travelDistance, direction)
    local directionMultiplier = direction == "DOWN" and -1 or 1
    return baseOffset + progress * travelDistance * directionMultiplier
end

function NotificationManager.CalculateLayoutOffset(startOffset, targetOffset, progress)
    local clampedProgress = math.max(0, math.min(1, tonumber(progress) or 0))
    local easedProgress = clampedProgress * clampedProgress * (3 - 2 * clampedProgress)
    return startOffset + (targetOffset - startOffset) * easedProgress
end

function NotificationManager.CalculateRowFrameLevel(baseFrameLevel, activeCount, rowIndex)
    local baseLevel = tonumber(baseFrameLevel) or 0
    local count = math.max(1, tonumber(activeCount) or 1)
    local index = math.max(1, tonumber(rowIndex) or 1)
    return baseLevel + math.max(1, count - index + 1)
end

function NotificationManager.CalculateLocationCounts(bagCount, totalCount, quantity)
    local lootedQuantity = math.max(1, tonumber(quantity) or 1)
    local bags = math.max(tonumber(bagCount) or 0, lootedQuantity)
    local total = math.max(tonumber(totalCount) or 0, bags)
    return bags, math.max(0, total - bags)
end

function NotificationManager.GetItemValue(record)
    if record.kind ~= "item" then return end

    local qualitySetting = ns.AuctionPriceQualitySettings[record.quality]
    if record.canPriceOnAH and qualitySetting and ns.Database.Get("showAuctionValue")
        and ns.Database.Get(qualitySetting) then
        -- Keep the value stable if a later visual or bag count update redraws the row.
        if record.auctionUnitPrice == nil then
            record.auctionUnitPrice = ns.ApiCompat.GetAuctionUnitPrice(record.itemLink, record.itemID) or false
        end
        if record.auctionUnitPrice then
            local value = math.floor(record.auctionUnitPrice * (record.quantity or 1) + 0.5)
            return value, ns.L.AUCTION_PRICE_FORMAT
        end
    end

    if ns.Database.Get("showVendorValue") then
        return record.sellPrice
    end
end

local function GetRowConfig()
    return {
        showIcons = ns.Database.Get("showIcons"),
        showQuantity = ns.Database.Get("showQuantity"),
        showOwnedCount = ns.Database.Get("showOwnedCount"),
        showBackground = ns.Database.Get("showBackground"),
        backgroundOpacity = ns.Database.Get("backgroundOpacity"),
        backgroundRounded = ns.Database.Get("backgroundRounded"),
        rowOpacity = ns.Database.Get("rowOpacity"),
        mouseInteraction = ns.Database.Get("mouseInteraction"),
        iconSize = ns.Database.Get("iconSize") or 24,
        fontSize = ns.Database.Get("fontSize") or 14,
        fontName = ns.Database.Get("fontName"),
        textEffect = ns.Database.Get("textEffect"),
        textEffectStrength = ns.Database.Get("textEffectStrength"),
        maxWidth = ns.Database.Get("maxWidth") or 480,
        scale = ns.Database.Get("scale") or 1.0,
    }
end

local function UpdateOwnedCount(record, config)
    if not record or record.kind ~= "item" then return end
    if not config.showOwnedCount then
        record.bagCount = nil
        record.bankCount = nil
        return
    end

    local itemIdentifier = record.itemLink or record.itemID
    local bagCount = ns.ApiCompat.GetItemCount(itemIdentifier, false)
    local totalCount = ns.ApiCompat.GetItemCount(itemIdentifier, true)
    if type(bagCount) == "number" and type(totalCount) == "number" then
        record.bagCount, record.bankCount = NotificationManager.CalculateLocationCounts(
            bagCount,
            totalCount,
            record.quantity
        )
    else
        record.bagCount = nil
        record.bankCount = nil
    end
end

local function CreateAnchor()
    if anchorFrame then return anchorFrame end

    anchorFrame = CreateFrame("Frame", "SimpleScrollingLootAnchor", UIParent)
    anchorFrame:SetSize(220, 30)

    local savedAnchor = ns.Database.Get("anchor") or { point = "CENTER", relativePoint = "CENTER", x = 0, y = 120 }
    anchorFrame:SetPoint(savedAnchor.point or "CENTER", UIParent, savedAnchor.relativePoint or "CENTER", savedAnchor.x or 0, savedAnchor.y or 120)
    anchorFrame:SetMovable(true)
    anchorFrame:EnableMouse(false)
    anchorFrame:SetClampedToScreen(true)

    -- Anchor visual backdrop when unlocked
    local bg = anchorFrame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(anchorFrame)
    bg:SetColorTexture(0, 0.4, 0.8, 0.5)
    bg:Hide()
    anchorFrame.bg = bg

    local title = anchorFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    title:SetPoint("CENTER", anchorFrame, "CENTER", 0, 0)
    title:SetText(ns.L.ANCHOR_TITLE or "Simple Scrolling Loot")
    title:Hide()
    anchorFrame.title = title

    anchorFrame:RegisterForDrag("LeftButton")
    anchorFrame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    anchorFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        ns.Database.Set("anchor", {
            point = point,
            relativePoint = relativePoint,
            x = math.floor(x + 0.5),
            y = math.floor(y + 0.5),
        })
    end)

    return anchorFrame
end

local function GetRowFromPool()
    if #rowPool > 0 then
        local row = table.remove(rowPool)
        return row
    end
    return ns.NotificationRow.Create(CreateAnchor())
end

local function RecycleRow(row)
    row:Reset()
    table.insert(rowPool, row)
end

local function ApplySavedAnchor()
    if not anchorFrame then return end
    local savedAnchor = ns.Database.Get("anchor")
    anchorFrame:ClearAllPoints()
    anchorFrame:SetPoint(
        savedAnchor.point,
        UIParent,
        savedAnchor.relativePoint,
        savedAnchor.x,
        savedAnchor.y
    )
end

local function TrimVisibleRows()
    local maxVisible = ns.Database.Get("maxVisible") or 6
    while #activeRows > maxVisible do
        local oldest = table.remove(activeRows)
        RecycleRow(oldest.row)
    end
end

function NotificationManager.Initialize()
    CreateAnchor()

    -- Animation driver frame
    animDriverFrame = CreateFrame("Frame", "SimpleScrollingLootAnimDriver", UIParent)
    animDriverFrame:SetScript("OnUpdate", function(self, elapsed)
        NotificationManager.OnUpdate(elapsed)
    end)
    animDriverFrame:Hide()

    local appearanceSettings = {
        "showIcons",
        "showQuantity",
        "showOwnedCount",
        "showVendorValue",
        "showAuctionValue",
        "showBackground",
        "backgroundOpacity",
        "backgroundRounded",
        "rowOpacity",
        "mouseInteraction",
        "iconSize",
        "fontSize",
        "fontName",
        "textEffect",
        "textEffectStrength",
        "maxWidth",
        "scale",
    }
    for _, key in ipairs(appearanceSettings) do
        ns.Database.RegisterCallback(key, NotificationManager.RefreshActiveRows)
    end
    for _, key in pairs(ns.AuctionPriceQualitySettings) do
        ns.Database.RegisterCallback(key, NotificationManager.RefreshActiveRows)
    end
    ns.Database.RegisterCallback("direction", NotificationManager.UpdateLayout)
    ns.Database.RegisterCallback("staticMode", NotificationManager.UpdateLayout)
    ns.Database.RegisterCallback("rowSpacing", NotificationManager.UpdateLayout)
    ns.Database.RegisterCallback("duration", function(value)
        for _, entry in ipairs(activeRows) do
            entry.duration = value
        end
    end)
    ns.Database.RegisterCallback("fadeDuration", function(value)
        for _, entry in ipairs(activeRows) do
            entry.fadeDuration = math.min(value, entry.duration)
        end
    end)
    ns.Database.RegisterCallback("travelDistance", function(value)
        for _, entry in ipairs(activeRows) do
            entry.travelDistance = value
        end
    end)
    ns.Database.RegisterCallback("maxVisible", function()
        TrimVisibleRows()
        NotificationManager.UpdateLayout()
    end)
    ns.Database.RegisterCallback("anchor", ApplySavedAnchor)
    ns.Database.RegisterCallback("enabled", function(enabled)
        if not enabled then
            NotificationManager.Clear()
        end
    end)
end

function NotificationManager.AddNotification(record)
    if not ns.Database.Get("enabled") then return end
    if not record then return end

    -- Filter checks
    if record.kind == "item" then
        if not ns.Database.Get("showItems") then return end
        local minQuality = ns.Database.Get("minQuality") or 0
        if (record.quality or 1) < minQuality then
            ns.Debug.Log("Item %s filtered out by minQuality (%d < %d)", tostring(record.name), record.quality or 1, minQuality)
            return
        end
    elseif record.kind == "money" then
        if not ns.Database.Get("showMoney") then return end
    end

    CreateAnchor()
    local config = GetRowConfig()
    UpdateOwnedCount(record, config)

    local row = GetRowFromPool()
    row:SetScale(config.scale)
    row:SetRecord(record, config, NotificationManager.GetItemValue(record))

    local spawnTime = GetTime()
    local entry = {
        row = row,
        spawnTime = spawnTime,
        duration = ns.Database.Get("duration") or 4.0,
        fadeDuration = ns.Database.Get("fadeDuration") or 0.8,
        travelDistance = ns.Database.Get("travelDistance") or 90,
        opacity = config.rowOpacity or 1.0,
        layoutOffset = 0,
        layoutStartOffset = 0,
        layoutTargetOffset = 0,
        layoutStartTime = spawnTime,
    }

    table.insert(activeRows, 1, entry)

    -- Limit visible rows
    TrimVisibleRows()

    NotificationManager.UpdateLayout()
    row:ClearAllPoints()
    row:SetPoint("CENTER", anchorFrame, "CENTER", 0, 0)
    row:SetAlpha(entry.opacity)
    row:Show()
    animDriverFrame:Show()
end

function NotificationManager.RefreshActiveRows()
    local config = GetRowConfig()
    for _, entry in ipairs(activeRows) do
        local record = entry.row.record
        UpdateOwnedCount(record, config)
        entry.row:SetScale(config.scale)
        entry.row:SetRecord(record, config, NotificationManager.GetItemValue(record))
        entry.opacity = config.rowOpacity or 1.0
    end
    NotificationManager.UpdateLayout()
end

function NotificationManager.RefreshOwnedCounts()
    if not ns.Database.Get("showOwnedCount") or #activeRows == 0 then return end
    NotificationManager.RefreshActiveRows()
end

function NotificationManager.UpdateLayout()
    local direction = ns.Database.Get("direction") or "UP"
    local rowSpacing = ns.Database.Get("rowSpacing") or 4
    local dirMultiplier = (direction == "UP") and 1 or -1
    local now = GetTime()
    local baseFrameLevel = anchorFrame:GetFrameLevel()

    local currentOffset = 0
    for index, entry in ipairs(activeRows) do
        local row = entry.row
        local rowHeight = row:GetHeight() * row:GetScale()
        local transitionProgress = (now - (entry.layoutStartTime or now)) / LAYOUT_TRANSITION_DURATION
        local visualOffset = NotificationManager.CalculateLayoutOffset(
            entry.layoutStartOffset or entry.layoutOffset or 0,
            entry.layoutTargetOffset or entry.layoutOffset or 0,
            transitionProgress
        )

        entry.layoutOffset = visualOffset
        entry.layoutStartOffset = visualOffset
        entry.layoutTargetOffset = currentOffset * dirMultiplier
        entry.layoutStartTime = now
        row:SetFrameLevel(NotificationManager.CalculateRowFrameLevel(
            baseFrameLevel,
            #activeRows,
            index
        ))
        currentOffset = currentOffset + rowHeight + rowSpacing
    end
end

function NotificationManager.OnUpdate(elapsed)
    if #activeRows == 0 then
        if animDriverFrame then animDriverFrame:Hide() end
        return
    end

    local now = GetTime()
    local staticMode = ns.Database.Get("staticMode") or false

    local needsLayoutUpdate = false
    local i = 1
    while i <= #activeRows do
        local entry = activeRows[i]
        local age = now - entry.spawnTime
        local totalDuration = entry.duration
        local fadeDuration = entry.fadeDuration

        if age >= totalDuration then
            RecycleRow(entry.row)
            table.remove(activeRows, i)
            needsLayoutUpdate = true
            -- Do not increment i; the next entry slides into index i.
        else
            local layoutProgress = (now - entry.layoutStartTime) / LAYOUT_TRANSITION_DURATION
            entry.layoutOffset = NotificationManager.CalculateLayoutOffset(
                entry.layoutStartOffset,
                entry.layoutTargetOffset,
                layoutProgress
            )

            -- Fade: full opacity for most of the lifetime, fade at the end.
            local remaining = totalDuration - age
            local alpha = (remaining < fadeDuration)
                and math.max(0.0, remaining / fadeDuration)
                or 1.0
            entry.row:SetAlpha(alpha * entry.opacity)

            -- Smooth linear travel: interpolate from baseOffset to baseOffset+travelDistance.
            -- baseOffset is set by UpdateLayout() and does not change here.
            if not staticMode then
                local progress = math.min(1.0, age / totalDuration)
                local direction = ns.Database.Get("direction") or "UP"
                local animY = NotificationManager.CalculateTravelY(
                    entry.layoutOffset,
                    progress,
                    entry.travelDistance,
                    direction
                )
                entry.row:ClearAllPoints()
                entry.row:SetPoint("CENTER", anchorFrame, "CENTER", 0, animY)
            else
                entry.row:ClearAllPoints()
                entry.row:SetPoint("CENTER", anchorFrame, "CENTER", 0, entry.layoutOffset)
            end

            i = i + 1
        end
    end

    -- Rebuild layout once after removing expired rows, not inside the loop.
    if needsLayoutUpdate then
        NotificationManager.UpdateLayout()
    end
    if #activeRows == 0 and animDriverFrame then
        animDriverFrame:Hide()
    end
end

function NotificationManager.Clear()
    for _, entry in ipairs(activeRows) do
        RecycleRow(entry.row)
    end
    activeRows = {}
    if animDriverFrame then
        animDriverFrame:Hide()
    end
end

function NotificationManager.ResetAnchor()
    ns.Database.Set("anchor", {
        point = ns.Defaults.anchor.point,
        relativePoint = ns.Defaults.anchor.relativePoint,
        x = ns.Defaults.anchor.x,
        y = ns.Defaults.anchor.y,
    })
end

function NotificationManager.UnlockAnchor()
    local anchor = CreateAnchor()
    anchorUnlocked = true
    anchor:EnableMouse(true)
    anchor.bg:Show()
    anchor.title:Show()
    ns.NotificationManager.ShowTestNotifications()
    if ns.Options and type(ns.Options.RefreshPositionControl) == "function" then
        ns.Options.RefreshPositionControl()
    end
end

function NotificationManager.LockAnchor()
    local anchor = CreateAnchor()
    anchorUnlocked = false
    anchor:EnableMouse(false)
    anchor.bg:Hide()
    anchor.title:Hide()
    if ns.Options and type(ns.Options.RefreshPositionControl) == "function" then
        ns.Options.RefreshPositionControl()
    end
end

function NotificationManager.IsAnchorUnlocked()
    return anchorUnlocked
end

local function SelectPreviewItems(limit)
    local preferredItems, otherItems = {}, {}
    local minQuality = ns.Database.Get("minQuality") or 0
    local useAuctionPrices = ns.Database.Get("showAuctionValue") and ns.ApiCompat.HasAuctionatorPriceAPI()
    for _, item in ipairs(PREVIEW_ITEMS) do
        if item.quality >= minQuality then
            -- The ID lookup only selects candidates. The row prices the resolved link like real loot.
            local qualitySetting = ns.AuctionPriceQualitySettings[item.quality]
            local hasAuctionPrice = useAuctionPrices and ns.Database.Get(qualitySetting)
                and ns.ApiCompat.GetAuctionUnitPrice(nil, item.itemID)
            local candidates = hasAuctionPrice and preferredItems or otherItems
            candidates[#candidates + 1] = item
            if #preferredItems == limit then break end
        end
    end
    for index = 1, math.min(limit - #preferredItems, #otherItems) do
        preferredItems[#preferredItems + 1] = otherItems[index]
    end
    return preferredItems
end

function NotificationManager.ShowTestNotifications()
    if not ns.Database.Get("enabled") then return end
    if ns.Database.Get("showMoney") then
        NotificationManager.AddNotification({
            kind = "money", copper = 2580,
            formattedText = ns.ApiCompat.FormatMoney(2580), coinIconsText = ns.ApiCompat.GetCoinIconsText(2580),
        })
    end
    if not ns.Database.Get("showItems") then return end

    previewGeneration = previewGeneration + 1
    local generation = previewGeneration
    local limit = math.min(3, math.floor(ns.Database.Get("maxVisible") or 3))
    for _, item in ipairs(SelectPreviewItems(limit)) do
        ns.ItemResolver.Resolve({ kind = "item", itemID = item.itemID, quantity = item.quantity }, function(record)
            if record.resolved and generation == previewGeneration then
                NotificationManager.AddNotification(record)
            end
        end)
    end
end
