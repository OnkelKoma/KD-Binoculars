fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kd_binoculars'
author 'Koma Development · komadev.dk'
description 'KD-Binoculars – realistic binoculars with zoom, rangefinder, night vision and thermal'
version '1.0.0'
repository 'https://github.com/OnkelKoma/KD-Binoculars'

shared_scripts {
    'config.lua',
    'shared/locale.lua',
    'locales/*.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
}
