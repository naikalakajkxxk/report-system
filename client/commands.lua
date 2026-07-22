-- Client-side command handlers

AddEventHandler('reports:openReportUI', function()
  SetNuiFocus(true, true)
  SendNUIMessage({
    action = 'openReport'
  })
end)

AddEventHandler('reports:openStaffDashboard', function()
  SetNuiFocus(true, true)
  SendNUIMessage({
    action = 'openDashboard'
  })
end)

AddEventHandler('reports:openGivePerms', function()
  SetNuiFocus(true, true)
  SendNUIMessage({
    action = 'openGivePerms'
  })
end)

RegisterNUICallback('givePerms', function(data, cb)
  TriggerServerEvent('reports:processGivePerms', data.steamId, data.steamName)
  cb('ok')
end)

print('^2[Report System]^7 Commands client script loaded')