if Framework.Name ~= 'standalone' then return end

function Framework.Server.GetPlayer(src)
    return GetPlayerName(src) and { source = src } or nil
end

function Framework.Server.GetIdentifier(src)
    return GetPlayerIdentifierByType(src, 'license')
end

function Framework.Server.GetCharacterName(src)
    return GetPlayerName(src)
end

function Framework.Server.GetJob()
    return { name = 'unemployed', onDuty = false }
end

function Framework.Server.GetPlayerItems()
    return {}
end

function Framework.Server.RegisterUsableItem() end
