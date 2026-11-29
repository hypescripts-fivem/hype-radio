local SETTINGS_KEY = 'hype-radio:settings'
local FAVORITES_KEY = 'hype-radio:favorites'
local CALLSIGN_KEY = 'hype-radio:callsign'

local clockRun = 0

IsOpen = false

function SendNui(action, payload)
    SendNUIMessage({ action = action, payload = payload })
end

function CallServer(name, data)
    local ok, result = pcall(lib.callback.await, 'hype-radio:server:' .. name, false, data)
    return ok and type(result) == 'table' and result or { success = false, error = 'unknown' }
end

local function readJson(key)
    local ok, value = pcall(json.decode, GetResourceKvpString(key) or '')
    return ok and value or nil
end

local function clamp(value, min, max, fallback)
    value = tonumber(value)
    if not value then return fallback end
    return math.max(min, math.min(max, math.floor(value + 0.5)))
end

local function sanitizePos(value)
    if type(value) ~= 'table' then return end

    local x, y = tonumber(value.x), tonumber(value.y)
    if not x or not y or x < 0 or x > 1 or y < 0 or y > 1 then return end

    return { x = x, y = y }
end

local function sanitizeSettings(value)
    value = type(value) == 'table' and value or {}

    return {
        theme = value.theme == 'light' and 'light' or 'dark',
        size = clamp(value.size, 60, 140, Config.defaultSize),
        volume = clamp(value.volume, 0, 100, Config.defaultVolume),
        micClicks = value.micClicks ~= false,
        showList = value.showList ~= false,
        listSize = clamp(value.listSize, 60, 140, Config.defaultListSize),
        devicePos = sanitizePos(value.devicePos),
        listPos = sanitizePos(value.listPos),
    }
end

Settings = sanitizeSettings(readJson(SETTINGS_KEY))

local function sanitizeFavorites(value)
    local list = {}

    for _, fav in ipairs(type(value) == 'table' and value or {}) do
        local id = type(fav) == 'table' and Access.ToId(fav.channel)

        if id and #list < Config.maxFavorites then
            list[#list + 1] = { channel = id, label = tostring(fav.label or id):sub(1, 24) }
        end
    end

    return list
end

function ApplyAudio()
    exports['pma-voice']:setRadioVolume(Settings.volume)
    exports['pma-voice']:setVoiceProperty('micClicks', Settings.micClicks)
end

local function initPayload()
    return {
        lang = lib.getLocaleKey(),
        locale = lib.getLocales(),
        settings = Settings,
        memberList = Config.MemberList,
    }
end

RegisterNUICallback('init', function(_, cb)
    cb({ success = true, data = initPayload() })
end)

local function startClock()
    clockRun = clockRun + 1
    local run = clockRun
    local hour, minute

    CreateThread(function()
        while IsOpen and run == clockRun do
            local h, m = GetClockHours(), GetClockMinutes()

            if h ~= hour or m ~= minute then
                hour, minute = h, m
                SendNui('nui/time', { hour = h, minute = m })
            end

            Wait(1000)
        end
    end)
end

local function close()
    IsOpen = false
    SetNuiFocus(false, false)
end

function CloseDevice()
    if not IsOpen then return end
    SendNui('nui/hide')
    close()
end

local function open(payload)
    if type(payload) ~= 'table' then return end

    Radio.SetState(payload.state)

    local serverCallsign = type(payload.state) == 'table' and payload.state.callsign or ''
    local savedCallsign = GetResourceKvpString(CALLSIGN_KEY) or ''

    if savedCallsign ~= '' and serverCallsign ~= savedCallsign then
        local result = CallServer('callsign:set', { callsign = savedCallsign })
        serverCallsign = result.success and result.data or serverCallsign
    end

    payload.state = nil
    payload.settings = Settings
    payload.favorites = sanitizeFavorites(readJson(FAVORITES_KEY))
    payload.callsign = serverCallsign
    payload.radio = Radio.Snapshot()

    SetNuiFocus(true, true)
    SendNui('nui/open', payload)
    IsOpen = true
    startClock()
end

RegisterNetEvent('hype-radio:client:open', open)

function OpenDevice()
    if IsOpen then return CloseDevice() end

    local result = CallServer('device:open')

    if result.success then
        open(result.data)
    elseif result.error == 'no_item' then
        Modules.Client.Notify.Send(locale('error_no_item'), 'error')
    elseif result.error == 'no_player' then
        Modules.Client.Notify.Send(locale('error_no_player'), 'error')
    end
end

if Config.Keys.open ~= '' then
    RegisterCommand('hype-radio:open', OpenDevice, false)
    RegisterKeyMapping('hype-radio:open', locale('key_open'), 'keyboard', Config.Keys.open)
end

RegisterNetEvent('hype-radio:client:notify', function(data)
    if type(data) ~= 'table' or type(data.text) ~= 'string' then return end

    if IsOpen then
        SendNui('nui/notify', { type = data.type or 'info', text = data.text })
    else
        Modules.Client.Notify.Send(data.text, data.type)
    end
end)

RegisterNetEvent('hype-radio:client:player', function(player)
    if type(player) == 'table' then
        SendNui('nui/player', player)
    end
end)

RegisterNUICallback('close', function(_, cb)
    close()
    cb({ success = true })
end)

RegisterNUICallback('settings:save', function(data, cb)
    Settings = sanitizeSettings(data)
    SetResourceKvp(SETTINGS_KEY, json.encode(Settings))
    ApplyAudio()
    cb({ success = true, data = Settings })
end)

RegisterNUICallback('favorites:save', function(data, cb)
    local favorites = sanitizeFavorites(type(data) == 'table' and data.favorites)
    SetResourceKvp(FAVORITES_KEY, json.encode(favorites))
    cb({ success = true, data = favorites })
end)

RegisterNUICallback('callsign:set', function(data, cb)
    local result = CallServer('callsign:set', data)

    if result.success then
        SetResourceKvp(CALLSIGN_KEY, result.data or '')
    end

    cb(result)
end)

CreateThread(ApplyAudio)

AddEventHandler('ox_lib:setLocale', function()
    Wait(0)
    SendNui('nui/init', initPayload())
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and IsOpen then
        SetNuiFocus(false, false)
    end
end)
