fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Nsqweado'
description 'QBCore garage system with modern NUI, locales, rename and E interaction'
version '3.0.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/img/*.svg',
    'html/img/vehicles/*.*',
    'locales/*.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/locale.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'qb-core',
    'ox_lib',
    'oxmysql'
}
