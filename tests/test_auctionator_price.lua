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
ns.Database.Set("showVendorValue", true)
assert(GetValue(Item(2, true)) == 60, "vendor pricing works without Auctionator")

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

ns.Database.Set("showAuctionValue", true)
assert(GetValue(Item(0, true)) == 60, "gray items are initially excluded")
assert(GetValue(Item(2, false)) == 60, "bound loot uses vendor value")
assert(linkCalls == 0, "excluded items never query the provider")

local item = Item(2, true)
local value, priceFormat = GetValue(item)
assert(value == 375 and priceFormat == ns.L.AUCTION_PRICE_FORMAT, "the stack's auction price replaces its vendor price")
assert(linkCalls == 1 and idCalls == 0, "prefer the full variant link")
ns.Database.Set("showVendorValue", false)
assert(GetValue(item) == 375 and linkCalls == 1, "AH works independently and reuses the visible item's value")
ns.Database.Set("auctionPriceUncommon", false)
assert(GetValue(item) == nil, "turning off a category updates the visible item")
ns.Database.Set("auctionPricePoor", true)
assert(GetValue(Item(0, true)) == 375, "a selected gray item can show an AH price")

ns.Database.Set("auctionPriceUncommon", true)
price = nil
assert(GetValue(Item(2, true)) == nil and idCalls == 0, "a missing link price must skip the AH label")
ns.Database.Set("showVendorValue", true)
assert(GetValue(Item(2, true)) == 60, "missing prices fall back to vendor if enabled")
price = 0
assert(GetValue(Item(2, true)) == 60, "ignore unusable prices")
price = 125.5
assert(GetValue(Item(2, true)) == 377, "round at the stack level to whole copper")
Auctionator.API.v1.GetAuctionPriceByItemLink = nil
assert(GetValue(Item(2, true)) == 600 and idCalls == 1, "support ID lookup with an ID-only provider")
Auctionator = nil
assert(GetValue(Item(2, true)) == 60, "fall back when the provider is unavailable")
assert(GetValue({ kind = "money", copper = 600 }) == nil, "pricing does not affect money notifications")

ns.Database.Set("showVendorValue", false)

local links = {
    [10978] = "|cff0070dd|Hitem:10978:::::::::|h[Small Glimmering Shard]|h|r",
    [6661] = "|cff1eff00|Hitem:6661:::::::::|h[Recipe: Savory Deviate Delight]|h|r",
    [14047] = "|cffffffff|Hitem:14047:::::::::|h[Runecloth]|h|r",
}
local qualities = { [10978] = 3, [6661] = 2, [14047] = 1 }
local prices = { [10978] = 320, [6661] = 10400, [14047] = 500 }
ns.ApiCompat.GetItemInfo = function(id)
    assert(type(id) == "number" and links[id], "preview must resolve an actual item ID")
    local link = links[id]
    return link:match("|h%[(.-)%]|h"), link, qualities[id], nil, nil, nil, nil, nil, nil, "icon", 50, nil, nil, 0
end
Auctionator = { API = { v1 = {
    GetAuctionPriceByItemLink = function(_, link)
        local id = tonumber(string.match(link, "item:(%d+)"))
        assert(link == links[id], "preview must price the link obtained from the game")
        return prices[id]
    end,
    GetAuctionPriceByItemID = function(_, id)
        return prices[id]
    end,
} } }

local emitted = {}
ns.NotificationManager.AddNotification = function(record)
    emitted[#emitted + 1] = record
end
ns.Database.Set("auctionPriceCommon", false)
ns.Database.Set("maxVisible", 1)
ns.NotificationManager.ShowTestNotifications()
assert(#emitted == 1 and emitted[1].itemID == 6661, "prefer a priced item of an enabled quality")
local previewValue, previewFormat = GetValue(emitted[1])
assert(previewValue == 10400 and previewFormat == ns.L.AUCTION_PRICE_FORMAT, "preview uses the actual AH price")

ns.Database.Set("auctionPriceUncommon", false)
emitted = {}
ns.NotificationManager.ShowTestNotifications()
assert(#emitted == 1 and emitted[1].itemID == 10978, "respect selection and show only a priced rare item")
previewValue, previewFormat = GetValue(emitted[1])
assert(previewValue == 640 and previewFormat == ns.L.AUCTION_PRICE_FORMAT, "preview multiplies the AH price by quantity")

Auctionator = nil
emitted = {}
ns.NotificationManager.ShowTestNotifications()
assert(#emitted == 1 and emitted[1].itemID == 14047, "preview remains available without Auctionator")
assert(GetValue(emitted[1]) == nil, "without either price source the preview has no price")
ns.Database.Set("showVendorValue", true)
assert(GetValue(emitted[1]) == 250, "preview uses the real vendor price times quantity as fallback")

print("Auctionator price tests passed")
