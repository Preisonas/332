fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'mk-events'
description 'Simple events UI'
version '1.0.0'

ui_page 'html/index.html'

dependency 'mk-verslas'

files {
  'html/index.html',
  'html/style.css',
  'html/app.js',
  'html/img/airdrop.svg',
  'html/img/*.jpg',
  'html/img/businesses/*.jpg',
  'html/img/locations/*.jpg',
  'sounds/airdrop.mp3'
}

client_script 'client.lua'
server_scripts {
  '@oxmysql/lib/MySQL.lua',
  'server.lua'
}

shared_script '@ox_lib/init.lua'
