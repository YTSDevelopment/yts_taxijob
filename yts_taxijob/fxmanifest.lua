fx_version 'cerulean'
game 'gta5'

author 'yts development'
description 'yts_taxijob'
version '1.0.0'
lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_script 'client.lua'
server_script 'server.lua'

dependencies {
    'es_extended',
    'ox_target',
    'ox_inventory'
}