local function ReadFile(path)
    local file = assert(io.open(path, "r"))
    local contents = file:read("*a")
    file:close()
    return contents
end

local options = ReadFile("Options.lua")
local locale = ReadFile("Locales/enUS.lua")

assert(options:find('TAB_GENERAL', 1, true), "options must provide simple page navigation")
assert(options:find('itemPrices = ns.L.TAB_ITEM_PRICES', 1, true), "prices must have a dedicated tab")
assert(options:find('ns.ItemPriceQualitySettings[quality]', 1, true), "the price dropdowns cover all qualities")
assert(options:find('value = "VENDOR", label = ns.L.ITEM_PRICE_VENDOR', 1, true),
    "each quality must allow vendor-only pricing")
assert(options:find('value = "AUCTION_VENDOR", label = ns.L.ITEM_PRICE_AUCTION_VENDOR', 1, true),
    "each quality must offer explicit vendor fallback")
assert(options:find('auctionHelp:SetText(ns.L.OPT_AUCTION_SETUP_HELP)', 1, true),
    "show setup help regardless of Auctionator availability")
assert(locale:find('A Full Scan is optional', 1, true) and locale:find('Auction House > Auctionator > Full Scan', 1, true),
    "setup help must explain whether and where to run a full scan")
assert(locale:find('If available, enable', 1, true) and locale:find('Run autoscan when Auction House is opened', 1, true)
    and locale:find('Auctionator > Open Addon Options > Basic Options', 1, true),
    "show the optional Autoscan setting and its location")
assert(options:find('TAB_APPEARANCE', 1, true), "options must include an appearance page")
assert(options:find('TAB_MOVEMENT', 1, true), "options must include a movement and position page")
assert(options:find('TAB_ADVANCED', 1, true), "options must keep technical controls separate")
assert(options:find('AddTooltip', 1, true), "controls must provide help on hover")
assert(options:find('QUALITY_ALL', 1, true), "quality selection must use named choices")
assert(options:find('RefreshDependencies', 1, true), "irrelevant controls must be visually disabled")

assert(locale:find('OPT_MOVE_NOTIFICATIONS = "Move Notifications"', 1, true),
    "user-facing position control must avoid anchor jargon")
assert(locale:find('OPT_FINISH_MOVING = "Finish Moving"', 1, true),
    "moving mode must have a clear completion action")
assert(locale:find('OPT_SAVE_POSITION = "Save"', 1, true),
    "the standalone moving mode must have a concise save action")
assert(options:find("SimpleScrollingLootSavePositionButton", 1, true),
    "moving mode must provide a standalone save button")
assert(locale:find('OPT_TEST_WHILE_MOVING = "Test Notifications"', 1, true),
    "moving mode must offer an explicit test notification action")
assert(options:find("SimpleScrollingLootMovePreviewButton", 1, true),
    "moving mode must provide a standalone test notification button")
assert(options:find("CreateMovePreviewButton%(%s*%):Show%(%s*%)"),
    "the test notification button must appear while moving")
assert(options:find("movePreviewButton:Hide%(%s*%)"),
    "the test notification button must hide after saving")
assert(options:find("frame:Hide%(%s*%)%s+ns%.NotificationManager%.UnlockAnchor%(%s*%)"),
    "settings must close before the notification anchor is unlocked")
assert(options:find("ns%.NotificationManager%.LockAnchor%(%s*%)%s+if optionsWindowFrame then%s+optionsWindowFrame:Show%(%s*%)"),
    "saving the notification position must lock the anchor and reopen settings")
assert(options:find('previewButton:SetPoint%("LEFT", moveButton, "RIGHT", 10, 0%)'),
    "preview and move actions must stay together")
assert(options:find('closeButton:SetPoint%("BOTTOMRIGHT", frame, "BOTTOMRIGHT", %-28, 24%)'),
    "close must remain on the bottom row below preview")
assert(locale:find('QUALITY_UNCOMMON = "|cff1eff00Uncommon or better|r"', 1, true),
    "quality choices must be named and color coded")
assert(not locale:find('OPT_ROW_OPACITY = "Row Opacity"', 1, true),
    "technical row opacity wording must not return")

print("Options usability tests passed")
