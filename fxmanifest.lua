fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kd_binoculars'
author 'Koma Development · komadev.dk'
description 'KD-Binoculars – realistic binoculars with zoom, rangefinder, night vision and thermal'
version '1.0.1'
distribution 'free' -- free (MIT, GitHub) | paid (Tebex) | koma-club (Koma Club only, never on GitHub)
repository 'https://github.com/OnkelKoma/KD-Binoculars'

shared_scripts {
    'config.lua',
    'shared/locale.lua',
    'locales/*.lua',
}

client_scripts {
    'client/bridge.lua',
    'client/main.lua',
    'client/version.lua',
}

server_scripts {
    'server/main.lua',
    'server/version.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
}
