fx_version 'cerulean'
game 'gta5'

author 'Report System'
description 'Comprehensive FiveM Report Management System'
version '1.0.0'

shared_scripts {
  'shared/config.lua',
  'shared/utils.lua'
}

server_scripts {
  'server/main.lua',
  'server/reports.lua',
  'server/permissions.lua',
  'server/commands.lua'
}

client_scripts {
  'client/main.lua',
  'client/ui.lua',
  'client/commands.lua'
}

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/style.css',
  'html/app.js'
}

dependencies {
  '/server:7290',
  '/onesync'
}