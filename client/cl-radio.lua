local LAST_CHANNEL_KEY = 'hype-radio:last'

Radio = {
    powered = false,
    channel = nil,
    listen = {},
    talking = false,
    battery = 100.0,
}

local panicBlips = {}

function Radio.Signal()
    if not Config.Signal.enabled then return 100 end

    local ped = PlayerPedId()
    local signal = 100

    if IsPedSwimmingUnderWater(ped) then signal = signal - Config.Signal.underwater end
    if GetInteriorFromEntity(ped) ~= 0 then signal = signal - Config.Signal.interior end
    if IsPedInAnyVehicle(ped, false) then signal = signal + Config.Signal.vehicle end
    if GetEntityCoords(ped).z > 50.0 then signal = signal + Config.Signal.height end

    return math.max(0, math.min(100, math.floor(signal)))
end

function Radio.Snapshot()
    return {
        powered = Radio.powered,
        channel = Radio.channel or json.null,
        listen = Radio.listen,
        battery = Radio.battery,
        signal = Radio.Signal(),
    }
end

local function sendChannel()
    SendNui('nui/channel', Radio.channel or json.null)
end

local function sendListen()
    SendNui('nui/listen', Radio.listen)
end

function Radio.SetState(state)
    if type(state) ~= 'table' or not Radio.powered then return end

    Radio.channel = type(state.channel) == 'table' and state.channel or nil
    Radio.listen = type(state.listen) == 'table' and state.listen or {}
end

local function applyState(state)
    Radio.SetState(state)
    sendChannel()
    sendListen()
end

local function afterChange(result)
    if result.success and type(result.data) == 'table' then
        applyState(result.data)
    end
    return result
end

function Radio.Join(id)
    if not Radio.powered then return { success = false, error = 'off' } end

    local result = afterChange(CallServer('channel:join', { id = id }))

    if result.success then
        SetResourceKvpInt(LAST_CHANNEL_KEY, id)
    end

    return result
end

function Radio.Leave()
    SetResourceKvpInt(LAST_CHANNEL_KEY, 0)
    return afterChange(CallServer('channel:leave'))
end

local function powerDown()
    Radio.powered = false
    Radio.channel = nil
    Radio.listen = {}
    Radio.talking = false
    sendChannel()
    sendListen()
    SendNui('nui/power', { powered = false })
end

function Radio.SetPower(on)
    if on == Radio.powered then return end

    if not on then
        CallServer('device:powerOff')
        return powerDown()
    end

    if Config.Battery.enabled and Radio.battery <= 0 then return end

    Radio.powered = true
    ApplyAudio()
    SendNui('nui/power', { powered = true })

    local last = GetResourceKvpInt(LAST_CHANNEL_KEY)
    if last > 0 then Radio.Join(last) end
end

RegisterNetEvent('hype-radio:client:power-off', function()
    if Radio.powered then powerDown() end
end)

RegisterNetEvent('hype-radio:client:state', applyState)

RegisterNetEvent('hype-radio:client:channel', function(state)
    if type(state) ~= 'table' or not Radio.powered then return end

    if Radio.channel and Radio.channel.id == state.id then
        Radio.channel = state
        return sendChannel()
    end

    for i, channel in ipairs(Radio.listen) do
        if channel.id == state.id then
            Radio.listen[i] = state
            return sendListen()
        end
    end
end)

local function setTalking(channel, memberId, isTalking)
    for _, member in ipairs(channel.members) do
        if member.id == memberId then
            member.talking = isTalking
        end
    end

    SendNui('nui/talking', { memberId = memberId, channelId = channel.id, talking = isTalking })
end

RegisterNetEvent('pma-voice:setTalkingOnRadio', function(memberId, isTalking)
    if Radio.channel then
        setTalking(Radio.channel, memberId, isTalking == true)
    end
end)

RegisterNetEvent('hype-radio:client:talking', function(data)
    if type(data) ~= 'table' then return end

    for _, channel in ipairs(Radio.listen) do
        if channel.id == data.channelId then
            setTalking(channel, data.memberId, data.talking == true)
        end
    end
end)

AddEventHandler('pma-voice:radioActive', function(active)
    Radio.talking = active == true
    SendNui('nui/self-talking', { talking = Radio.talking })
end)

local function addPanicBlip(alert)
    local coords = alert.coords
    if type(coords) ~= 'table' then return end

    local cfg = Config.Panic.blip
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)

    SetBlipSprite(blip, cfg.sprite)
    SetBlipColour(blip, cfg.color)
    SetBlipScale(blip, cfg.scale)
    SetBlipFlashes(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(('%s · %s'):format(locale('blip_panic'), alert.name))
    EndTextCommandSetBlipName(blip)

    if panicBlips[alert.memberId] then RemoveBlip(panicBlips[alert.memberId]) end
    panicBlips[alert.memberId] = blip

    SetTimeout(Config.Panic.blipDuration * 1000, function()
        if panicBlips[alert.memberId] == blip then
            RemoveBlip(blip)
            panicBlips[alert.memberId] = nil
        end
    end)
end

RegisterNetEvent('hype-radio:client:panic', function(alert)
    if type(alert) ~= 'table' or not Radio.powered then return end

    SendNui('nui/panic', alert)
    addPanicBlip(alert)

    if Config.Panic.sound then
        PlaySoundFrontend(-1, 'Beep_Red', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true)
    end

    if not IsOpen then
        Modules.Client.Notify.Send(locale('notify_panic_received', alert.name, alert.channelId), 'error')
    end
end)

RegisterNUICallback('power:toggle', function(_, cb)
    Radio.SetPower(not Radio.powered)
    cb({ success = true })
end)

RegisterNUICallback('channel:join', function(data, cb)
    cb(Radio.Join(Access.ToId(type(data) == 'table' and data.id)))
end)

RegisterNUICallback('channel:leave', function(_, cb)
    cb(Radio.Leave())
end)

RegisterNUICallback('listen:add', function(data, cb)
    if not Radio.powered then return cb({ success = false, error = 'off' }) end
    cb(afterChange(CallServer('listen:add', data)))
end)

RegisterNUICallback('listen:remove', function(data, cb)
    cb(afterChange(CallServer('listen:remove', data)))
end)

local function sendPanic()
    if not Radio.powered then return { success = false, error = 'off' } end
    return CallServer('panic:send')
end

RegisterNUICallback('panic:send', function(_, cb)
    cb(sendPanic())
end)

if Config.Keys.panic ~= '' then
    RegisterCommand('hype-radio:panic', function()
        local result = sendPanic()

        if result.success then
            Modules.Client.Notify.Send(locale('ui_panic_sent'), 'error')
        else
            Modules.Client.Notify.Send(locale('err_' .. (result.error or 'unknown')), 'info')
        end
    end, false)
    RegisterKeyMapping('hype-radio:panic', locale('key_panic'), 'keyboard', Config.Keys.panic)
end

if Config.Battery.enabled or Config.Signal.enabled then
    CreateThread(function()
        local minutes = 5 / 60

        while true do
            Wait(5000)

            if Radio.powered then
                if Config.Battery.enabled then
                    if IsPedInAnyVehicle(PlayerPedId(), false) then
                        Radio.battery = math.min(100, Radio.battery + Config.Battery.charge * minutes)
                    else
                        local drain = Radio.talking and Config.Battery.talkDrain or Config.Battery.drain
                        Radio.battery = math.max(0, Radio.battery - drain * minutes)
                    end

                    if Radio.battery <= 0 then
                        Radio.SetPower(false)
                    end
                end

                if IsOpen then
                    SendNui('nui/status', { battery = Radio.battery, signal = Radio.Signal() })
                end
            end
        end
    end)
end

exports('isRadioOn', function() return Radio.powered end)
exports('getCurrentChannel', function() return Radio.channel and Radio.channel.id or 0 end)
exports('openRadio', function() if not IsOpen then OpenDevice() end end)
exports('closeRadio', CloseDevice)
