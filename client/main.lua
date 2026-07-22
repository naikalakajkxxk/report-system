-- FiveM Report System - Main Client Script

local Config = require('shared.config')
local hasStaffRole = false
local reportUIOpen = false
local staffDashboardOpen = false

-- Initialize
AddEventHandler('onClientResourceStart', function(resourceName)
  if GetCurrentResourceName() == resourceName then
    print('^2[Report System]^7 Client started successfully')
    CheckStaffStatus()
  end
end)

-- Check player's staff status on join
function CheckStaffStatus()
  local steamId = GetPlayerIdentifier(PlayerId(), 0)
  TriggerServerEvent('reports:checkStaffStatus', steamId)
end

-- Receive staff status
RegisterNetEvent('reports:setStaffStatus')
AddEventHandler('reports:setStaffStatus', function(status)
  hasStaffRole = status
end)

-- Open report UI
RegisterCommand('report', function(source, args, rawCommand)
  if reportUIOpen then
    print('Report UI already open')
    return
  end
  
  reportUIOpen = true
  TriggerEvent('reports:openReportUI')
end, false)

-- Open staff dashboard
RegisterCommand('reports', function(source, args, rawCommand)
  if not hasStaffRole then
    TriggerEvent('chat:addMessage', {
      args = {'Report System', 'You do not have permission'},
      color = {255, 0, 0}
    })
    return
  end
  
  if staffDashboardOpen then
    print('Dashboard already open')
    return
  end
  
  staffDashboardOpen = true
  TriggerEvent('reports:openStaffDashboard')
  TriggerServerEvent('reports:getReports')
end, false)

-- Close UI
RegisterNetEvent('reports:closeUI')
AddEventHandler('reports:closeUI', function()
  reportUIOpen = false
  staffDashboardOpen = false
  SendNUIMessage({action = 'close'})
end)

-- Notify staff of new report
RegisterNetEvent('reports:notifyStaff')
AddEventHandler('reports:notifyStaff', function(report)
  if hasStaffRole then
    TriggerEvent('chat:addMessage', {
      args = {'Report System', 'New report: [' .. report.id .. '] ' .. report.reporterName .. ' - ' .. report.category},
      color = {255, 140, 0}
    })
  end
end)

-- Receive reports
RegisterNetEvent('reports:receiveReports')
AddEventHandler('reports:receiveReports', function(reports)
  SendNUIMessage({
    action = 'loadReports',
    reports = reports
  })
end)

-- Receive single report
RegisterNetEvent('reports:receiveReport')
AddEventHandler('reports:receiveReport', function(report)
  SendNUIMessage({
    action = 'loadReport',
    report = report
  })
end)

-- Chat update
RegisterNetEvent('reports:chatUpdate')
AddEventHandler('reports:chatUpdate', function(report)
  SendNUIMessage({
    action = 'updateChat',
    messages = report.chat
  })
end)

-- Player commands
RegisterNetEvent('reports:bringPlayer')
AddEventHandler('reports:bringPlayer', function(coords)
  local ped = PlayerPedId()
  RequestModel(GetHashKey('a_m_m_business_1'))
  SetEntityCoords(ped, coords.x, coords.y, coords.z)
  TriggerEvent('chat:addMessage', {
    args = {'Report System', 'You have been brought'},
    color = {255, 140, 0}
  })
end)

RegisterNetEvent('reports:teleportPlayer')
AddEventHandler('reports:teleportPlayer', function(coords)
  local ped = PlayerPedId()
  SetEntityCoords(ped, coords.x, coords.y, coords.z)
  TriggerEvent('chat:addMessage', {
    args = {'Report System', 'Teleported'},
    color = {255, 140, 0}
  })
end)

RegisterNetEvent('reports:revivePlayer')
AddEventHandler('reports:revivePlayer', function()
  local ped = PlayerPedId()
  if IsEntityDead(ped) then
    NetworkResurrectLocalPlayer(GetEntityCoords(ped), GetEntityHeading(ped), true, false)
  end
  TriggerEvent('chat:addMessage', {
    args = {'Report System', 'You have been revived'},
    color = {255, 140, 0}
  })
end)

RegisterNetEvent('reports:freezePlayer')
AddEventHandler('reports:freezePlayer', function(freeze)
  local ped = PlayerPedId()
  FreezeEntityPosition(ped, freeze)
  if freeze then
    TriggerEvent('chat:addMessage', {
      args = {'Report System', 'You have been frozen'},
      color = {255, 140, 0}
    })
  else
    TriggerEvent('chat:addMessage', {
      args = {'Report System', 'You have been unfrozen'},
      color = {255, 140, 0}
    })
  end
end)

RegisterNetEvent('reports:killPlayer')
AddEventHandler('reports:killPlayer', function()
  local ped = PlayerPedId()
  ApplyDamageToPed(ped, 1000, false)
  TriggerEvent('chat:addMessage', {
    args = {'Report System', 'You have been killed'},
    color = {255, 0, 0}
  })
end)

RegisterNetEvent('reports:teleportGarage')
AddEventHandler('reports:teleportGarage', function()
  local ped = PlayerPedId()
  -- Garage coordinates (customize as needed)
  SetEntityCoords(ped, 231.17, -921.56, 24.07)
  TriggerEvent('chat:addMessage', {
    args = {'Report System', 'You have been sent to the garage'},
    color = {255, 140, 0}
  })
end)

RegisterNetEvent('reports:mutePlayer')
AddEventHandler('reports:mutePlayer', function(mute)
  -- Mute implementation
end)

print('^2[Report System]^7 Main client script loaded')