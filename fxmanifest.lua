fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_experimental_fxv2_oal 'yes'

author 'vezironi'
description 'Handheld radio for pma-voice: channels, favorites, listen-in, member list and panic button.'
version '1.0.0'

dependencies {
    'ox_lib',
    'pma-voice',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/main.lua',
    'frameworks/main.lua',
    'modules/main.lua',
}

client_scripts {
    'modules/notify/cl-main.lua',
    'client/cl-nui.lua',
    'client/cl-radio.lua',
}

server_scripts {
    'frameworks/**/sv-main.lua',
    'modules/**/sv-main.lua',
    'server/sv-main.lua',
    'server/sv-channels.lua',
}

files {
    'config/config.lua',
    'shared/*.lua',
    'locales/*.json',
    'web/build/index.html',
    'web/build/**/*',
}

ui_page 'web/build/index.html'

escrow_ignore {
    'config/*.lua',
    'frameworks/**/*.lua',
    'modules/**/*.lua',
    'locales/*.json',
    'INSTALL/*',
}
