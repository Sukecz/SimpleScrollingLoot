-- Regression test for content refreshes preserving manager-owned visual state.
-- Run with: lua tests/test_notification_row_visual_state.lua

local function NewRegion()
    local region = {
        shown = true,
        text = "",
    }

    function region:SetAllPoints() end
    function region:ClearAllPoints() self.point = nil end
    function region:SetColorTexture() end
    function region:SetTexture() end
    function region:SetSize() end
    function region:SetPoint(...) self.point = { ... } end
    function region:SetJustifyH() end
    function region:SetWordWrap() end
    function region:SetMaxLines() end
    function region:SetTextColor() end
    function region:SetFont(path, size, flags)
        if path == "missing.ttf" then return false end
        self.fontPath, self.fontSize, self.fontFlags = path, size, flags
        return true
    end
    function region:GetFont() return self.fontPath, self.fontSize, self.fontFlags end
    function region:SetShadowColor(r, g, b, alpha)
        self.shadowColor = { r, g, b, alpha }
    end
    function region:SetShadowOffset(x, y)
        self.shadowOffset = { x, y }
    end
    function region:SetWidth(width) self.width = width end
    function region:SetText(text) self.text = text or "" end
    function region:GetText() return self.text end
    function region:GetStringWidth() return #self.text * 8 end
    function region:Show() self.shown = true end
    function region:Hide() self.shown = false end
    function region:IsShown() return self.shown end

    return region
end

function CreateFrame()
    local frame = {
        alpha = 1,
        shown = false,
        fontStrings = {},
    }

    function frame:SetSize() end
    function frame:SetFrameStrata() end
    function frame:EnableMouse() end
    function frame:RegisterForClicks() end
    function frame:CreateTexture() return NewRegion() end
    function frame:CreateFontString(_, drawLayer)
        local region = NewRegion()
        region.drawLayer = drawLayer
        table.insert(self.fontStrings, region)
        return region
    end
    function frame:SetScript() end
    function frame:SetBackdrop() end
    function frame:SetBackdropColor() end
    function frame:SetBackdropBorderColor() end
    function frame:SetHeight() end
    function frame:SetWidth() end
    function frame:SetAlpha(alpha) self.alpha = alpha end
    function frame:GetAlpha() return self.alpha end
    function frame:Show() self.shown = true end
    function frame:Hide() self.shown = false end
    function frame:IsShown() return self.shown end

    return frame
end

GameFontHighlight = {
    GetFont = function()
        return "Fonts\\FRIZQT__.TTF", 14, ""
    end,
    GetShadowColor = function() return 0, 0, 0, 1 end,
    GetShadowOffset = function() return 1, -1 end,
}
GameFontNormal = GameFontHighlight
GameFontNormalSmall = {
    GetShadowColor = function() return 0, 0, 0, 0.5 end,
    GetShadowOffset = function() return 0, -1 end,
}

local ns = {
    ApiCompat = {
        GetItemQualityColor = function() return 1, 1, 1 end,
        FormatMoney = function(copper) return copper .. "c" end,
    },
}

assert(loadfile("Defaults.lua"))("SimpleScrollingLoot", ns)
assert(loadfile("Locales/enUS.lua"))("SimpleScrollingLoot", ns)
assert(loadfile("Media.lua"))("SimpleScrollingLoot", ns)
assert(loadfile("NotificationRow.lua"))("SimpleScrollingLoot", ns)

local row = ns.NotificationRow.Create({})
row:SetAlpha(0.25)
row:Hide()
row:SetRecord({
    kind = "money",
    formattedText = "12 Silver",
}, {
    showIcons = true,
    iconSize = 24,
    fontSize = 14,
    maxWidth = 480,
    rowOpacity = 1,
})

assert(row:GetAlpha() == 0.25, "content refresh must preserve the current fade alpha")
assert(not row:IsShown(), "content setup must not show a pooled row before positioning")

ns.Media.GetFontPath = function() return "custom.ttf", "", "default.ttf" end
row:SetRecord({ kind = "money" }, { fontSize = 18 })
assert(row.mainText.fontPath == "custom.ttf" and row.quantityText.fontPath == "custom.ttf")
assert(row.ownedText.fontPath == "custom.ttf" and row.priceText.fontSize == 16)
ns.Media.GetFontPath = function() return "missing.ttf", "MONOCHROME", "default.ttf" end
row:SetRecord({ kind = "money" }, { fontSize = 18, textEffect = "THICK_OUTLINE" })
assert(row.mainText.fontPath == "default.ttf" and row.priceText.fontPath == "default.ttf")

local textRegions = { row.mainText, row.quantityText, row.ownedText, row.priceText }
for _, region in ipairs(textRegions) do
    assert(region.fontFlags == "THICKOUTLINE" and region.shadowColor[4] == 0)
end

local modes = {
    { effect = "SHADOW", flags = "", alpha = 1, offset = 4 },
    { effect = "OUTLINE", flags = "OUTLINE", alpha = 0, offset = 0 },
    { effect = "NONE", flags = "", alpha = 0, offset = 0 },
}
for _, mode in ipairs(modes) do
    row:SetRecord({ kind = "money" }, { textEffect = mode.effect, showBackground = false })
    for _, region in ipairs(textRegions) do
        assert(region.fontFlags == mode.flags and region.shadowColor[4] == mode.alpha, mode.effect)
        assert(region.shadowOffset[1] == mode.offset and region.shadowOffset[2] == -mode.offset, mode.effect)
    end
end

row:SetRecord({ kind = "money" }, { textEffect = "DEFAULT" })
assert(row.mainText.fontFlags == "MONOCHROME", "default must restore Blizzard font flags")
assert(row.mainText.shadowOffset[1] == 1 and row.mainText.shadowOffset[2] == -1)
assert(row.priceText.shadowColor[4] == 0.5 and row.priceText.shadowOffset[1] == 0,
    "default must restore the inherited shadow for secondary text")
assert(row:GetAlpha() == 0.25 and not row:IsShown(), "effect changes must preserve animation state")

local outlineRow = ns.NotificationRow.Create({})
local item = { kind = "item", name = "|cff0070ddLong Item Name|r", quantity = 2 }
outlineRow:SetRecord(item, { textEffect = "OUTLINE", textEffectStrength = 1, showQuantity = true })
assert(#outlineRow.fontStrings == 4, "native outline alone needs no additional layers")
outlineRow:SetRecord(item, { textEffect = "THICK_OUTLINE", textEffectStrength = 5, showQuantity = true, maxWidth = 80 })
assert(#outlineRow.fontStrings == 12, "each visible text field gains four shared-font outline layers")
local layer = outlineRow.fontStrings[5]
assert(layer.drawLayer == "ARTWORK" and layer.fontFlags == "THICKOUTLINE")
assert(layer.point[2] == outlineRow.mainText and layer.point[4] == -3)
assert(layer.text == "Long Item Name" and layer.width == outlineRow.mainText.width)
assert(outlineRow.mainText.text == item.name, "foreground must retain its color codes")

outlineRow:SetRecord(item, { textEffect = "THICK_OUTLINE", textEffectStrength = 2 })
assert(#outlineRow.fontStrings == 12 and layer.point[4] == -1.5, "changing strength must reuse outline layers")
assert(not outlineRow.fontStrings[9]:IsShown(), "outline layers must hide with their quantity text")
local coins = "12 |TInterface\\MoneyFrame\\UI-SilverIcon:12:12:0:0|t"
outlineRow:SetRecord({ kind = "money", coinIconsText = coins }, { textEffect = "THICK_OUTLINE", textEffectStrength = 5 })
assert(not layer:IsShown() and outlineRow.mainText.text == coins, "coin art must not be duplicated")
assert(outlineRow.mainText.shadowOffset[1] == 3 and outlineRow.mainText.shadowColor[4] == 1)

outlineRow:SetRecord(item, { textEffect = "SHADOW", textEffectStrength = 5 })
assert(not layer:IsShown() and outlineRow.mainText.shadowOffset[1] == 6)
outlineRow:SetRecord(item, { textEffect = "SHADOW", textEffectStrength = 1 })
assert(outlineRow.mainText.shadowOffset[1] == 2, "strength must change the shadow offset")

outlineRow:SetRecord(item, {}, 250, ns.L.AUCTION_PRICE_FORMAT)
assert(outlineRow.priceText:IsShown() and outlineRow.priceText.text == "AH 250c", "label Auctionator prices")
outlineRow:SetRecord(item, {}, 200, ns.L.PREVIEW_AUCTION_PRICE_FORMAT)
assert(outlineRow.priceText.text == "AH (sample) 200c", "distinguish sample prices from scan prices")
outlineRow:SetRecord(item, {}, 50)
assert(outlineRow.priceText:IsShown() and outlineRow.priceText.text == "50c", "vendor fallback uses the original display")
outlineRow:SetRecord({ kind = "money" }, {})
assert(not outlineRow.priceText:IsShown(), "a pooled money row must hide the previous item's value")
outlineRow:SetRecord(item, {})
assert(not outlineRow.priceText:IsShown() and outlineRow.priceText.text == "", "hide missing prices")

print("Notification row visual-state tests passed")
