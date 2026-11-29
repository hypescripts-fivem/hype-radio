local lastCall = {}

function GetRadioPlayer(src)
    if not Framework.Server.GetPlayer(src) then return end

    local job = Framework.Server.GetJob(src)

    return {
        id = src,
        name = Framework.Server.GetCharacterName(src) or GetPlayerName(src) or tostring(src),
        job = job and job.name or 'unemployed',
        onDuty = job and job.onDuty or false,
    }
end

function HasRadio(src)
    if not Config.Item.enabled then return true end
    return Modules.Server.Inventory.HasItem(src, Config.Item.name)
end

local function isRateLimited(src, name)
    local now = GetGameTimer()
    local calls = lastCall[src]

    if not calls then
        calls = {}
        lastCall[src] = calls
    end

    if calls[name] and now - calls[name] < 150 then
        return true
    end

    calls[name] = now
    return false
end

function RegisterCallback(name, handler, worksWithoutDevice)
    lib.callback.register('hype-radio:server:' .. name, function(src, data)
        if isRateLimited(src, name) then
            return { success = false, error = 'rate_limited' }
        end

        local player = GetRadioPlayer(src)

        if not player then
            return { success = false, error = 'no_player' }
        end

        if not worksWithoutDevice and not HasRadio(src) then
            return { success = false, error = 'no_item' }
        end

        return handler(src, player, type(data) == 'table' and data or {})
    end)
end

local function openPayload(src, player)
    return {
        player = player,
        config = Access.WebConfig(Config),
        state = RadioState(src),
    }
end

local function openDevice(src)
    if not HasRadio(src) then
        Modules.Server.Notify.Send(src, locale('error_no_item'), 'error')
        return
    end

    local player = GetRadioPlayer(src)

    if not player then
        Modules.Server.Notify.Send(src, locale('error_no_player'), 'error')
        return
    end

    TriggerClientEvent('hype-radio:client:open', src, openPayload(src, player))
end

RegisterCallback('device:open', function(src, player)
    return { success = true, data = openPayload(src, player) }
end)

if Config.Item.enabled then
    Framework.Server.RegisterUsableItem(Config.Item.name, openDevice)
end

exports('useRadio', function(event, _, inventory)
    if event == 'usingItem' and inventory and inventory.id then
        openDevice(inventory.id)
    end
end)

AddEventHandler('hype-radio:server:player-loaded', function(src)
    RemoveFromAll(src, true)
end)

AddEventHandler('hype-radio:server:player-unloaded', function(src)
    RemoveFromAll(src, true)
    TriggerClientEvent('hype-radio:client:power-off', src)
end)

AddEventHandler('hype-radio:server:job-changed', function(src)
    local player = GetRadioPlayer(src)
    if not player then return end

    CheckAccess(src, player)
    TriggerClientEvent('hype-radio:client:player', src, player)
end)

AddEventHandler('playerDropped', function()
    local src = source

    RemoveFromAll(src, false)
    lastCall[src] = nil
end)

for _, category in ipairs(Config.categories or {}) do
    for _, channel in ipairs(category.channels or {}) do
        if channel.jobs then
            exports['pma-voice']:addChannelCheck(channel.id, function(src)
                local player = GetRadioPlayer(src)
                return player ~= nil and Access.ChannelAccess(channel.id, player, Config) == 'ok' and HasRadio(src)
            end)
        end
    end
end

if Config.Item.enabled then
    CreateThread(function()
        while true do
            Wait(Config.Intervals.itemCheck)

            for _, src in ipairs(AllRadioUsers()) do
                if not HasRadio(src) then
                    RemoveFromAll(src, true)
                    TriggerClientEvent('hype-radio:client:power-off', src)
                    Modules.Server.Notify.Send(src, locale('notify_channel_no_item'), 'error')
                end
            end
        end
    end)
end

for _, err in ipairs(Access.ValidateConfig(Config)) do
    print(('^1[hype-radio] Config error: %s^0'):format(err))
end
