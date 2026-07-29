Overlay = {}

local state = {
    handle = 0,
    indices = {},
    tags = {},
    runtimeTxd = {},
}

local initializing = false

local function initOverlay()
    if state.handle ~= 0 then
        return state.handle
    end

    if initializing then
        while state.handle == 0 do
            Wait(0)
        end
        return state.handle
    end
    initializing = true

    local h = AddMinimapOverlay('MINIMAP_LOADER.gfx')
    if h ~= 0 then
        while not HasMinimapOverlayLoaded(h) do
            Wait(0)
        end
        SetMinimapOverlayDisplay(h, 0.0, 0.0, 100.0, 100.0, 100.0)
        state.handle = h
    else
        state.handle = 1
    end

    initializing = false
    return state.handle
end

local function loadTxd(name)
    if not HasStreamedTextureDictLoaded(name) then
        RequestStreamedTextureDict(name, false)
        while not HasStreamedTextureDictLoaded(name) do
            Wait(0)
        end
    end
end

local function removeIndex(overlayIndex)
    CallMinimapScaleformFunction(state.handle, 'REM_OVERLAY')
    ScaleformMovieMethodAddParamInt(overlayIndex)
    EndScaleformMovieMethod()

    for i = 1, #state.indices do
        if state.indices[i] == overlayIndex then
            table.remove(state.indices, i)
            break
        end
    end

    for i = 1, #state.indices do
        if state.indices[i] > overlayIndex then
            state.indices[i] = state.indices[i] - 1
        end
    end

    for tagKey, idx in pairs(state.tags) do
        if idx == overlayIndex then
            state.tags[tagKey] = nil
        elseif idx > overlayIndex then
            state.tags[tagKey] = idx - 1
        end
    end
end

CreateThread(function()
    initOverlay()
end)

function Overlay.isReady()
    initOverlay()
    return state.handle ~= 0
end

function Overlay.removeByTag(tag)
    if state.handle == 0 or not tag then
        return
    end
    local t = tostring(tag)
    local idx = state.tags[t]
    if not idx then
        return
    end
    removeIndex(idx)
end

function Overlay.clear()
    if state.handle == 0 then
        return
    end
    for i = #state.indices, 1, -1 do
        CallMinimapScaleformFunction(state.handle, 'REM_OVERLAY')
        ScaleformMovieMethodAddParamInt(state.indices[i])
        EndScaleformMovieMethod()
    end
    state.indices = {}
    state.tags = {}
end

function Overlay.bindDui(duiHandle, txd, txn)
    if not duiHandle then
        return false
    end

    local rtxd = state.runtimeTxd[txd]
    if not rtxd then
        rtxd = CreateRuntimeTxd(txd)
        state.runtimeTxd[txd] = rtxd
    end

    CreateRuntimeTextureFromDuiHandle(rtxd, txn, duiHandle)
    loadTxd(txd)

    for _ = 1, 80 do
        local tw, th = table.unpack(GetTextureResolution(txd, txn))
        if tw and th and tw >= 32 and th >= 32 then
            return true, tw, th
        end
        Wait(200)
    end

    return false
end

function Overlay.addSprite(txd, txn, posX, posY, width, height, alpha, centered, rotation, tag)
    initOverlay()

    local tw, th = table.unpack(GetTextureResolution(txd, txn))
    if not tw or tw == 0 or not th or th == 0 then
        return false
    end

    local scaleX = width / tw * 100.0
    local scaleY = height / th * 100.0
    alpha = math.floor(math.abs(alpha or 100))
    centered = centered ~= false
    rotation = (rotation or 0.0) * 1.0

    if tag ~= nil then
        local t = tostring(tag)
        if state.tags[t] ~= nil then
            removeIndex(state.tags[t])
        end
    end

    CallMinimapScaleformFunction(state.handle, 'ADD_SCALED_OVERLAY')
    ScaleformMovieMethodAddParamTextureNameString(txd)
    ScaleformMovieMethodAddParamTextureNameString(txn)
    ScaleformMovieMethodAddParamFloat(posX)
    ScaleformMovieMethodAddParamFloat(posY)
    ScaleformMovieMethodAddParamFloat(rotation)
    ScaleformMovieMethodAddParamFloat(scaleX)
    ScaleformMovieMethodAddParamFloat(scaleY)
    ScaleformMovieMethodAddParamInt(alpha)
    ScaleformMovieMethodAddParamBool(centered)
    EndScaleformMovieMethod()

    local newIndex = #state.indices
    table.insert(state.indices, newIndex)
    if tag ~= nil then
        state.tags[tostring(tag)] = newIndex
    end

    return true
end
