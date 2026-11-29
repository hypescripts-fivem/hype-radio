local mainChannel = {}
local listening = {}
local talking = {}
local names = {}
local callsigns = {}
local lastPanic = {}

local function membersOf(id)
    local list = {}

    for src, channel in pairs(mainChannel) do
        if channel == id then list[#list + 1] = src end
    end

    table.sort(list)
    return list
end

local function listenersOf(id)
    local set = {}

    for src, ids in pairs(listening) do
        if ids[id] then set[src] = true end
    end

    return set
end

local function audienceOf(id)
    local set = listenersOf(id)

    for src, channel in pairs(mainChannel) do
        if channel == id then set[src] = true end
    end

    return set
end

function ChannelState(id)
    if not id then return end

    local def = Access.FindChannel(id, Config)
    local members = {}

    for i, src in ipairs(membersOf(id)) do
        members[i] = {
            id = src,
            name = names[src] or tostring(src),
            callsign = callsigns[src] or '',
            talking = talking[src] == true,
        }
    end

    return {
        id = id,
        label = def and def.label or nil,
        locked = def ~= nil and def.jobs ~= nil,
        emergency = Access.IsEmergency(id, Config),
        members = members,
    }
end

local function listenStates(src)
    local list = {}

    for id in pairs(listening[src] or {}) do
        list[#list + 1] = ChannelState(id)
    end

    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

function RadioState(src)
    return {
        channel = ChannelState(mainChannel[src]),
        listen = listenStates(src),
        callsign = callsigns[src] or '',
    }
end

local function broadcast(id)
    local state = ChannelState(id)

    for src in pairs(audienceOf(id)) do
        TriggerClientEvent('hype-radio:client:channel', src, state)
    end
end

local function leaveMain(src, updateVoice)
    local old = mainChannel[src]
    if not old then return end

    mainChannel[src] = nil
    talking[src] = nil

    if updateVoice then exports['pma-voice']:setPlayerRadio(src, 0) end
    broadcast(old)
end

function RemoveFromAll(src, updateVoice)
    listening[src] = nil
    leaveMain(src, updateVoice)

    if not updateVoice then
        names[src] = nil
        callsigns[src] = nil
        lastPanic[src] = nil
    end
end

function AllRadioUsers()
    local set = {}

    for src in pairs(mainChannel) do set[src] = true end
    for src in pairs(listening) do set[src] = true end

    local list = {}
    for src in pairs(set) do list[#list + 1] = src end
    return list
end

function CheckAccess(src, player)
    local changed = false

    if mainChannel[src] and Access.ChannelAccess(mainChannel[src], player, Config) ~= 'ok' then
        leaveMain(src, true)
        changed = true
    end

    for id in pairs(listening[src] or {}) do
        if Access.ChannelAccess(id, player, Config) ~= 'ok' then
            listening[src][id] = nil
            changed = true
        end
    end

    if changed then
        TriggerClientEvent('hype-radio:client:state', src, RadioState(src))
        Modules.Server.Notify.Send(src, locale('notify_channel_access_lost'), 'info')
    end
end

RegisterCallback('channel:join', function(src, player, data)
    local id = Access.ToId(data.id)
    local access = Access.ChannelAccess(id, player, Config)
    if access ~= 'ok' then return { success = false, error = access } end

    names[src] = player.name

    if mainChannel[src] == id then
        return { success = true, data = RadioState(src) }
    end

    if listening[src] then listening[src][id] = nil end

    leaveMain(src, false)
    mainChannel[src] = id
    talking[src] = false
    exports['pma-voice']:setPlayerRadio(src, id)
    broadcast(id)

    return { success = true, data = RadioState(src) }
end)

RegisterCallback('channel:leave', function(src)
    leaveMain(src, true)
    return { success = true, data = RadioState(src) }
end, true)

RegisterCallback('listen:add', function(src, player, data)
    local id = Access.ToId(data.id)
    local access = Access.ChannelAccess(id, player, Config)
    if access ~= 'ok' then return { success = false, error = access } end
    if mainChannel[src] == id then return { success = false, error = 'same' } end

    local ids = listening[src] or {}
    local count = 0
    for _ in pairs(ids) do count = count + 1 end

    if not ids[id] and count >= Config.maxListenIn then
        return { success = false, error = 'full' }
    end

    ids[id] = true
    listening[src] = ids
    names[src] = player.name

    return { success = true, data = RadioState(src) }
end)

RegisterCallback('listen:remove', function(src, _, data)
    local id = Access.ToId(data.id)

    if id and listening[src] then
        listening[src][id] = nil
        if next(listening[src]) == nil then listening[src] = nil end
    end

    return { success = true, data = RadioState(src) }
end, true)

RegisterCallback('device:powerOff', function(src)
    RemoveFromAll(src, true)
    return { success = true }
end, true)

RegisterCallback('callsign:set', function(src, _, data)
    callsigns[src] = Access.CleanCallsign(data.callsign)

    if mainChannel[src] then broadcast(mainChannel[src]) end
    return { success = true, data = callsigns[src] }
end, true)

RegisterCallback('panic:send', function(src, player)
    local id = mainChannel[src]
    if not id or not Access.IsEmergency(id, Config) then return { success = false, error = 'no_channel' } end

    local now = os.time()
    if lastPanic[src] and now - lastPanic[src] < Config.Panic.cooldown then
        return { success = false, error = 'cooldown' }
    end
    lastPanic[src] = now

    local coords = GetEntityCoords(GetPlayerPed(src))
    local alert = {
        memberId = src,
        name = player.name,
        callsign = callsigns[src] or '',
        channelId = id,
        coords = { x = coords.x, y = coords.y, z = coords.z },
        time = now * 1000,
    }

    for target in pairs(audienceOf(id)) do
        if target ~= src then
            TriggerClientEvent('hype-radio:client:panic', target, alert)
        end
    end

    return { success = true }
end)

RegisterNetEvent('pma-voice:setTalkingOnRadio', function(isTalking)
    local src = source
    local id = mainChannel[src]
    if not id then return end

    talking[src] = isTalking == true

    local payload = { memberId = src, channelId = id, talking = talking[src] }

    for target in pairs(listenersOf(id)) do
        TriggerClientEvent('hype-radio:client:talking', target, payload)
    end
end)
