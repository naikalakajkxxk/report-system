-- UI Management

local reportData = {}
local currentReport = nil

-- Send NUI message
function SendNUIMessage(data)
  SendNUIMessage(data)
end

-- Register NUI callbacks
RegisterNUICallback('reportSubmit', function(data, cb)
  local category = data.category
  local message = data.message
  
  if not category or not message then
    cb('error')
    return
  end
  
  TriggerServerEvent('reports:submitReport', category, message)
  cb('ok')
end)

RegisterNUICallback('claimReport', function(data, cb)
  TriggerServerEvent('reports:claimReport', data.reportId)
  cb('ok')
end)

RegisterNUICallback('sendMessage', function(data, cb)
  TriggerServerEvent('reports:sendMessage', data.reportId, data.message)
  cb('ok')
end)

RegisterNUICallback('executeCommand', function(data, cb)
  TriggerServerEvent('reports:executeCommand', data.command, data.targetId, data.reportId)
  cb('ok')
end)

RegisterNUICallback('closeUI', function(data, cb)
  TriggerEvent('reports:closeUI')
  SetNuiFocus(false, false)
  cb('ok')
end)

RegisterNUICallback('closeReport', function(data, cb)
  TriggerServerEvent('reports:closeReport', data.reportId)
  cb('ok')
end)

print('^2[Report System]^7 UI client script loaded')