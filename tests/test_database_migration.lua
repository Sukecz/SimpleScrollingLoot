-- Regression test for removal of obsolete background-style settings.
-- Run with: lua tests/test_database_migration.lua

local ns = {}
assert(loadfile("Defaults.lua"))("SimpleScrollingLoot", ns)
assert(loadfile("Database.lua"))("SimpleScrollingLoot", ns)

SimpleScrollingLootDB = {
    version = 1,
    showVendorValue = true,
    backgroundStyle = "DIALOG",
    backgroundRed = 0.8,
    backgroundGreen = 0.2,
    backgroundBlue = 0.1,
    backgroundPadding = 12,
    backgroundBorderOpacity = 0.4,
    lootFrameMode = "ALWAYS_HIDE",
    lootFrameBypassModifier = "SHIFT",
}

ns.Database.Initialize()

assert(SimpleScrollingLootDB.version == 8, "database must migrate to version 8")
assert(SimpleScrollingLootDB.showVendorValue == true, "upgrades must preserve the vendor preference")
assert(SimpleScrollingLootDB.showAuctionValue == false, "upgrades must leave Auctionator pricing opt-in")
assert(SimpleScrollingLootDB.auctionPricePoor == false and SimpleScrollingLootDB.auctionPriceCommon == true,
    "off-by-default pricing must retain usable per-quality defaults")
assert(SimpleScrollingLootDB.fontName == "", "upgrades preserve the default font")
assert(SimpleScrollingLootDB.textEffect == "DEFAULT", "upgrades preserve the default text style")
assert(SimpleScrollingLootDB.textEffectStrength == 3, "upgrades use medium strength")
assert(SimpleScrollingLootDB.backgroundRounded == false, "rounded corners must default safely")
assert(SimpleScrollingLootDB.backgroundStyle == nil, "obsolete style must be removed")
assert(SimpleScrollingLootDB.backgroundRed == nil, "obsolete red must be removed")
assert(SimpleScrollingLootDB.backgroundGreen == nil, "obsolete green must be removed")
assert(SimpleScrollingLootDB.backgroundBlue == nil, "obsolete blue must be removed")
assert(SimpleScrollingLootDB.backgroundPadding == nil, "obsolete padding must be removed")
assert(SimpleScrollingLootDB.backgroundBorderOpacity == nil, "obsolete border opacity must be removed")
assert(SimpleScrollingLootDB.lootFrameMode == nil, "loot frame mode must be removed")
assert(SimpleScrollingLootDB.lootFrameBypassModifier == nil, "loot frame bypass must be removed")
assert(SimpleScrollingLootDB.showHonor == nil, "unverified honor setting must be removed")
assert(SimpleScrollingLootDB.showOwnedCount == false, "owned count must default to disabled")

print("Database migration tests passed")

SimpleScrollingLootDB = "corrupt"
ns.Database.Initialize()
assert(type(SimpleScrollingLootDB) == "table", "corrupt root must be replaced")
assert(SimpleScrollingLootDB.anchor.point == "CENTER", "replacement must include a valid anchor")

SimpleScrollingLootDB = {
    version = 3,
    direction = "SIDEWAYS",
    textEffect = "INVALID",
    duration = "bad",
    fadeDuration = 99,
    anchor = "bad",
}
ns.Database.Initialize()
assert(SimpleScrollingLootDB.direction == "UP", "invalid enum must use its default")
assert(SimpleScrollingLootDB.textEffect == "DEFAULT", "invalid saved text effect must use its default")
assert(SimpleScrollingLootDB.duration == ns.Defaults.duration, "invalid numeric type must use its default")
assert(SimpleScrollingLootDB.fadeDuration <= SimpleScrollingLootDB.duration, "fade must not exceed duration")
assert(type(SimpleScrollingLootDB.anchor) == "table", "invalid nested table must be replaced")

ns.Database.Set("textEffect", "SHADOW")
ns.Database.Set("textEffectStrength", 9)
ns.Database.Initialize()
assert(ns.Database.Get("textEffect") == "SHADOW", "selected effect must survive initialization")
assert(ns.Database.Get("textEffectStrength") == 5, "saved effect strength must be limited to the supported range")
ns.Database.Set("textEffect", "INVALID")
assert(ns.Database.Get("textEffect") == "DEFAULT", "invalid new effect must use its default")
ns.Database.Set("textEffect", "THICK_OUTLINE")
ns.Database.Set("showAuctionValue", true)
ns.Database.Set("auctionPriceCommon", false)
ns.Database.Set("auctionPricePoor", true)
ns.Database.Initialize()
assert(ns.Database.Get("showAuctionValue") and ns.Database.Get("auctionPricePoor"))
assert(not ns.Database.Get("auctionPriceCommon"), "explicit category opt-out must survive initialization")
ns.Database.Reset()
assert(not ns.Database.Get("showAuctionValue") and not ns.Database.Get("auctionPricePoor"))
assert(ns.Database.Get("auctionPriceCommon"), "reset must restore the default categories")
assert(ns.Database.Get("textEffect") == "DEFAULT", "reset must restore the default effect")
assert(ns.Database.Get("textEffectStrength") == 3, "reset must restore medium strength")

print("Database corruption tests passed")
