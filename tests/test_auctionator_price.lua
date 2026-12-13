local ns = {}
for _, file in ipairs({
    "ApiCompat.lua", "Locales/enUS.lua", "Defaults.lua", "Database.lua", "ItemResolver.lua", "NotificationManager.lua",
}) do
    assert(loadfile(file))("SimpleScrollingLoot", ns)
end
ns.Database.Initialize()

local GetValue = ns.NotificationManager.GetItemValue
local function Item(quality, canPriceOnAH)
    return {
        kind = "item", itemLink = "|cff1eff00|Hitem:123:0:0:0:0:0:7:0|h[Variant]|h|r",
        itemID = 123, quantity = 3, quality = quality, sellPrice = 60, canPriceOnAH = canPriceOnAH,
    }
end

assert(not ns.ApiCompat.HasAuctionatorPriceAPI(), "Auctionator is optional")
assert(not ns.ApiCompat.IsAuctionableBindType(1), "skip bind-on-pickup")
assert(not ns.ApiCompat.IsAuctionableBindType(4), "skip bind-as-quest")
assert(not ns.ApiCompat.IsAuctionableBindType(nil), "skip unknown binding")
assert(ns.ApiCompat.IsAuctionableBindType(0) and ns.ApiCompat.IsAuctionableBindType(2)
    and ns.ApiCompat.IsAuctionableBindType(3), "unbound drops, BoE, and BoU are eligible")
ns.Database.Set("itemPriceUncommon", "VENDOR")
assert(GetValue(Item(2, true)) == 60, "vendor pricing works without Auctionator")
assert(GetValue(Item(0, true)) == nil, "vendor pricing applies only to the configured quality")

local price, linkCalls, idCalls = 125, 0, 0
Auctionator = { API = { v1 = {
    GetAuctionPriceByItemLink = function(caller, link)
        assert(caller == "SimpleScrollingLoot" and link == Item(2, true).itemLink)
        linkCalls = linkCalls + 1
        return price
    end,
    GetAuctionPriceByItemID = function(caller, id)
        assert(caller == "SimpleScrollingLoot" and id == 123)
        idCalls = idCalls + 1
        return 200
    end,
} } }
assert(ns.ApiCompat.HasAuctionatorPriceAPI(), "provider loaded after ApiCompat must be detected")
assert(GetValue(Item(2, true)) == 60 and linkCalls == 0, "opt-out skips lookup")

ns.Database.Set("itemPricePoor", "VENDOR")
ns.Database.Set("itemPriceUncommon", "AUCTION_VENDOR")
assert(GetValue(Item(0, true)) == 60, "vendor pricing can be used for gray items while green uses AH")
assert(GetValue(Item(2, false)) == 60, "bound loot uses vendor value")
assert(linkCalls == 0, "excluded items never query the provider")

local item = Item(2, true)
local value, priceFormat = GetValue(item)
assert(value == 375 and priceFormat == ns.L.AUCTION_PRICE_FORMAT, "the stack's auction price replaces its vendor price")
assert(linkCalls == 1 and idCalls == 0, "prefer the full variant link")
ns.Database.Set("itemPriceUncommon", "AUCTION")
assert(GetValue(item) == 375 and linkCalls == 1, "AH works independently and reuses the visible item's value")
ns.Database.Set("itemPriceUncommon", "NONE")
assert(GetValue(item) == nil, "turning off a category updates the visible item")
ns.Database.Set("itemPricePoor", "AUCTION")
assert(GetValue(Item(0, true)) == 375, "a selected gray item can show an AH price")

ns.Database.Set("itemPriceUncommon", "AUCTION")
assert(GetValue(Item(2, false)) == nil, "AH only leaves the price blank for non-tradable items")
price = nil
assert(GetValue(Item(2, true)) == nil and idCalls == 0, "a missing link price must skip the AH label")
ns.Database.Set("itemPriceUncommon", "AUCTION_VENDOR")
assert(GetValue(Item(2, true)) == 60, "missing prices fall back to vendor if enabled")
price = 0
assert(GetValue(Item(2, true)) == 60, "ignore unusable prices")
price = 125.5
assert(GetValue(Item(2, true)) == 377, "round at the stack level to whole copper")
Auctionator.API.v1.GetAuctionPriceByItemLink = nil
assert(GetValue(Item(2, true)) == 600 and idCalls == 1, "support ID lookup with an ID-only provider")
Auctionator = nil
assert(GetValue(Item(2, true)) == 60, "fall back when the provider is unavailable")
ns.Database.Set("itemPriceOther", "VENDOR")
assert(GetValue(Item(7, true)) == 60, "other qualities have an independent vendor setting")
assert(GetValue({ kind = "money", copper = 600 }) == nil, "pricing does not affect money notifications")

ns.Database.Set("itemPriceUncommon", "AUCTION")
ns.Database.Set("itemPriceRare", "AUCTION")
ns.Database.Set("itemPriceEpic", "AUCTION")

local links = {
    [4234] = "|cffffffff|Hitem:4234:::::::::|h[Heavy Leather]|h|r",
    [10978] = "|cff0070dd|Hitem:10978:::::::::|h[Small Glimmering Shard]|h|r",
    [6661] = "|cff1eff00|Hitem:6661:::::::::|h[Recipe: Savory Deviate Delight]|h|r",
    [20725] = "|cffa335ee|Hitem:20725:::::::::|h[Nexus Crystal]|h|r",
}
local qualities = { [4234] = 1, [6661] = 2, [10978] = 3, [20725] = 4 }
local prices = { [4234] = 689, [10978] = 320, [6661] = 10400 }
local greenItemCached = false
ns.ApiCompat.GetItemInfo = function(id)
    assert(type(id) == "number" and links[id], "preview must resolve an actual item ID")
    if id == 6661 and not greenItemCached then return nil end
    local link = links[id]
    return link:match("|h%[(.-)%]|h"), link, qualities[id], nil, nil, nil, nil, nil, nil, "icon", 50, nil, nil, 0
end
Auctionator = { API = { v1 = {
    GetAuctionPriceByItemLink = function(_, link)
        local id = tonumber(string.match(link, "item:(%d+)"))
        assert(link == links[id], "preview must price the link obtained from the game")
        return prices[id]
    end,
    GetAuctionPriceByItemID = function()
        error("price lookups must not select which items appear in the preview")
    end,
} } }

local function Noop() end
local function NewFrame()
    return {
        SetSize = Noop, SetPoint = Noop, SetMovable = Noop, EnableMouse = Noop,
        SetClampedToScreen = Noop, RegisterForDrag = Noop, SetScript = Noop,
        SetAllPoints = Noop, SetColorTexture = Noop, SetText = Noop,
        Hide = Noop, Show = Noop, GetFrameLevel = function() return 0 end,
    }
end
function CreateFrame()
    local frame = NewFrame()
    frame.CreateTexture = NewFrame
    frame.CreateFontString = NewFrame
    return frame
end
function GetTime() return 10 end
ns.Debug = { Log = Noop }
local rows = {}
ns.NotificationRow = {
    Create = function()
        local row = {
            GetHeight = function() return 24 end,
            GetScale = function() return 1 end,
            SetScale = Noop, SetPoint = Noop, ClearAllPoints = Noop, SetAlpha = Noop, Show = Noop,
            Reset = function(self) self.record = nil end,
            SetFrameLevel = function(self, level) self.level = level end,
            SetRecord = function(self, record, _, value, format)
                self.record, self.value, self.format = record, value, format
            end,
        }
        rows[#rows + 1] = row
        return row
    end,
}

local function GetPreviewRows()
    local visible = {}
    for _, row in ipairs(rows) do
        if row.record and row.record.isPreview then visible[#visible + 1] = row end
    end
    table.sort(visible, function(a, b) return a.level > b.level end)
    return visible
end

local function CheckFixedPreview()
    local preview = GetPreviewRows()
    local expected = { 4234, 6661, 10978, 20725 }
    assert(#preview == #expected, "show all four item previews once")
    for index, itemID in ipairs(expected) do
        assert(preview[index].record.itemID == itemID, "keep the four items in a fixed order")
    end
    return preview
end

ns.NotificationManager.Initialize()
ns.Database.Set("itemPriceCommon", "NONE")
ns.Database.Set("minQuality", 5)
ns.Database.Set("maxVisible", 1)
ns.NotificationManager.ShowTestNotifications()
assert(#GetPreviewRows() == 0, "wait for uncached items to keep the preview order stable")
greenItemCached = true
ns.ItemResolver.OnItemInfoReceived(6661, true)
local preview = CheckFixedPreview()
assert(preview[1].value == nil, "unchecked common quality stays visible without an AH price")
assert(preview[2].value == 10400 and preview[2].format == ns.L.AUCTION_PRICE_FORMAT)
assert(preview[3].value == 640 and preview[3].format == ns.L.AUCTION_PRICE_FORMAT)
assert(preview[4].value == nil, "an item with no stored price stays visible")

ns.Database.Set("itemPriceUncommon", "VENDOR")
ns.Database.Set("itemPriceCommon", "AUCTION")
preview = CheckFixedPreview()
assert(preview[1].value == 1378 and preview[1].format == ns.L.AUCTION_PRICE_FORMAT)
assert(preview[2].value == 50 and preview[2].format == nil, "a vendor price can sit beside AH prices in preview")
ns.NotificationManager.ShowTestNotifications()
CheckFixedPreview()

Auctionator = nil
ns.NotificationManager.ShowTestNotifications()
preview = CheckFixedPreview()
assert(preview[1].value == nil and preview[3].value == nil, "keep all four items without Auctionator")
ns.Database.Set("itemPriceCommon", "AUCTION_VENDOR")
ns.NotificationManager.ShowTestNotifications()
preview = CheckFixedPreview()
assert(preview[1].value == 100 and preview[2].value == 50, "preview falls back to actual vendor value")

ns.NotificationManager.AddNotification(Item(1, true))
ns.NotificationManager.AddNotification(Item(5, false))
ns.NotificationManager.AddNotification(Item(5, false))
local liveCount = 0
for _, row in ipairs(rows) do
    if row.record and not row.record.isPreview then
        assert(row.record.quality == 5, "real loot still respects the minimum quality")
        liveCount = liveCount + 1
    end
end
assert(liveCount == 1, "real loot still respects the row limit")
CheckFixedPreview()

print("Auctionator price tests passed")
