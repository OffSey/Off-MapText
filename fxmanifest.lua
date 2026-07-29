fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'OffSey'
name 'MapText'
description 'Custom map text (font, size, color, position) rendered via DUI -> runtime texture -> scaleform overlay.'

files {
    'MINIMAP_LOADER.gfx',
    'html/text.html',
    'html/text.js'
}

client_scripts {
    'config.lua',
    'client/overlay.lua',
    'client/client.lua',
    'test.lua'
}
