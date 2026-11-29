function Modules.Server.Notify.Send(src, text, kind)
    TriggerClientEvent('hype-radio:client:notify', src, { type = kind or 'info', text = text })
end
