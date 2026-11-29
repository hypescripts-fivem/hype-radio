local Access = {}

local function isInt(n)
    return type(n) == 'number' and n % 1 == 0
end

function Access.ToId(value)
    local n = tonumber(value)
    return n and math.tointeger(n) or nil
end

function Access.Contains(list, value)
    for i = 1, #(list or {}) do
        if list[i] == value then return true end
    end
    return false
end

function Access.FindChannel(id, cfg)
    for _, category in ipairs(cfg.categories or {}) do
        for _, channel in ipairs(category.channels or {}) do
            if channel.id == id then return channel end
        end
    end
end

function Access.ChannelAccess(id, player, cfg)
    local range = cfg.channelRange
    if not isInt(id) or id < range[1] or id > range[2] then return 'out_of_range' end

    local channel = Access.FindChannel(id, cfg)
    if not channel or not channel.jobs then return 'ok' end
    if not Access.Contains(channel.jobs, player.job) then return 'job_locked' end
    if cfg.requireDuty and not player.onDuty then return 'off_duty' end
    return 'ok'
end

function Access.IsEmergency(id, cfg)
    return Access.Contains(cfg.emergencyChannels, id)
end

function Access.CleanCallsign(value)
    if type(value) ~= 'string' then return '' end
    return (value:gsub('[^%w%-%s]', ''):match('^%s*(.-)%s*$') or ''):sub(1, 10)
end

function Access.WebConfig(cfg)
    local categories = {}

    for i, category in ipairs(cfg.categories or {}) do
        local channels = {}

        for j, channel in ipairs(category.channels or {}) do
            channels[j] = { id = channel.id, label = channel.label, jobs = channel.jobs }
        end

        categories[i] = { label = category.label, color = category.color, channels = channels }
    end

    return {
        channelRange = cfg.channelRange,
        maxFavorites = cfg.maxFavorites,
        maxListenIn = cfg.maxListenIn,
        requireDuty = cfg.requireDuty == true,
        categories = categories,
        emergencyChannels = cfg.emergencyChannels or {},
        battery = cfg.Battery.enabled == true,
        signal = cfg.Signal.enabled == true,
        memberList = cfg.MemberList,
    }
end

function Access.ValidateConfig(cfg)
    local errs = {}
    local range = cfg.channelRange
    local seen = {}

    if range[1] > range[2] then
        errs[#errs + 1] = 'channelRange min is greater than max'
    end

    for _, category in ipairs(cfg.categories or {}) do
        for i, channel in ipairs(category.channels or {}) do
            local id = channel.id

            if not isInt(id) then
                errs[#errs + 1] = ('channel #%d in %s has no valid id'):format(i, tostring(category.label))
            else
                if id < range[1] or id > range[2] then
                    errs[#errs + 1] = ('channel id %s is out of range'):format(id)
                end
                if seen[id] then
                    errs[#errs + 1] = ('channel id %s is duplicated'):format(id)
                end
                seen[id] = true
            end
        end
    end

    return errs
end

return Access
