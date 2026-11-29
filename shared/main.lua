lib.locale()

Config = require 'config.config'
Access = require 'shared.access'

function Debug(message, ...)
    if Config.Debug then
        print(('^5[hype-radio]^0 ' .. message):format(...))
    end
end
