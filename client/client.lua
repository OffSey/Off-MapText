local resName = GetCurrentResourceName()
local texts = {}
local textSeq = 0

local atlas = {
    dui = nil,
    handle = nil,
    ready = false,
    bounds = nil,
    dirty = false,
}

local ATLAS_TXD = 'maptext_atlas_txd'
local ATLAS_TXN = 'maptext_atlas_txn'

local function computeBounds()
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local maxSize = 0
    local any = false

    for _, data in pairs(texts) do
        if data.x < minX then minX = data.x end
        if data.x > maxX then maxX = data.x end
        if data.y < minY then minY = data.y end
        if data.y > maxY then maxY = data.y end
        local size = data.size or Config.DefaultSize
        if size > maxSize then maxSize = size end
        any = true
    end

    if not any then
        return nil
    end
    
    local k = maxSize * Config.TextPadFactor
    local span = math.max(maxX - minX, maxY - minY)
    local size = Config.AtlasSize
    local textPad = 0
    if size - 2 * k > 0 then
        textPad = (k * span) / (size - 2 * k)
    end
    local pad = math.max(Config.Pad, textPad)
    return {
        minX = minX - pad,
        minY = minY - pad,
        maxX = maxX + pad,
        maxY = maxY + pad,
    }
end

local function projectPoint(data)
    local b = atlas.bounds
    if not b then
        return 0, 0
    end
    local worldW = b.maxX - b.minX
    local worldH = b.maxY - b.minY
    local size = Config.AtlasSize

    local px = (data.x - b.minX) / worldW * size
    local py
    if Config.FlipY == false then
        py = (data.y - b.minY) / worldH * size
    else
        py = (b.maxY - data.y) / worldH * size
    end
    return px, py
end

local function pushText(id, data)
    local px, py = projectPoint(data)
    SendDuiMessage(atlas.dui, json.encode({
        action = 'set',
        id = tostring(id),
        text = data.text or '',
        x = px,
        y = py,
        font = data.font or Config.DefaultFont,
        size = data.size or Config.DefaultSize,
        bold = data.bold or false,
        color = data.color or Config.DefaultColor,
        alpha = data.alpha or Config.DefaultAlpha,
        align = data.align or Config.DefaultAlign,
        rot = data.rotation or 0,
        outline = data.outline ~= false and Config.DefaultOutline,
        outlineColor = data.outlineColor or Config.DefaultOutlineColor,
        outlineAlpha = data.outlineAlpha or Config.DefaultOutlineAlpha,
        outlineWidth = data.outlineWidth or Config.DefaultOutlineWidth,
    }))
end

local function placeSprite()
    local b = atlas.bounds
    if not b then
        return
    end
    local worldW = b.maxX - b.minX
    local worldH = b.maxY - b.minY
    local centerX = (b.minX + b.maxX) / 2.0
    local centerY = (b.minY + b.maxY) / 2.0

    Overlay.addSprite(
        ATLAS_TXD, ATLAS_TXN,
        centerX, centerY, worldW, worldH,
        100, true, 0.0, 'maptext_atlas'
    )
end

local function ensureAtlas()
    if atlas.dui then
        return
    end

    local size = Config.AtlasSize
    local url = string.format('nui://%s/html/text.html?w=%d&h=%d', resName, size, size)

    atlas.dui = CreateDui(url, size, size)
    atlas.handle = GetDuiHandle(atlas.dui)

    local tries = 0
    while not IsDuiAvailable(atlas.dui) and tries < 200 do
        Wait(10)
        tries = tries + 1
    end
    Wait(250)

    if not Overlay.bindDui(atlas.handle, ATLAS_TXD, ATLAS_TXN) then
        return
    end

    atlas.ready = true
end

local function rebuildAtlas()
    ensureAtlas()
    if not atlas.ready then
        return
    end

    local b = computeBounds()
    if not b then
        SendDuiMessage(atlas.dui, json.encode({ action = 'clear' }))
        Overlay.removeByTag('maptext_atlas')
        atlas.bounds = nil
        return
    end

    atlas.bounds = b

    SendDuiMessage(atlas.dui, json.encode({ action = 'clear' }))
    for id, data in pairs(texts) do
        pushText(id, data)
    end

    placeSprite()
end

local function markDirty()
    if atlas.dirty then
        return
    end
    atlas.dirty = true
    CreateThread(function()
        Wait(0)
        while not Overlay.isReady() do
            Wait(100)
        end
        atlas.dirty = false
        rebuildAtlas()
    end)
end

local function addText(data)
    if not data or not data.text or not data.x or not data.y then
        return nil
    end

    textSeq = textSeq + 1
    local id = textSeq
    texts[id] = data

    markDirty()

    return id
end

local function removeText(id)
    if not texts[id] then
        return false
    end
    texts[id] = nil
    markDirty()
    return true
end

local function clearTexts()
    texts = {}
    markDirty()
end

local function updateText(id, data)
    if not texts[id] then
        return false
    end
    texts[id] = data
    markDirty()
    return true
end

exports('addText', addText)
exports('removeText', removeText)
exports('clearTexts', clearTexts)
exports('updateText', updateText)

AddEventHandler('onResourceStop', function(res)
    if res ~= resName then
        return
    end
    if Overlay and Overlay.clear then
        Overlay.clear()
    end
    if atlas.dui then
        DestroyDui(atlas.dui)
        atlas.dui = nil
    end
end)
