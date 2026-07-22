-- FiveM Report System - Main Server Script
local Config = require('shared.config')
local Reports = {}
local StaffOnDuty = {}
local PlayerReportChat = {}

-- Initialize
AddEventHandler('onServerResourceStart', function(resourceName)
  if GetCurrentResourceName() == resourceName then
    print('^2[Report System]^7 Server started successfully')
    LoadStaffPermissions()
  end
end)

-- Load staff permissions from database/file
function LoadStaffPermissions()
  -- Load persisted staff permissions
  -- This would typically load from a database
end

-- Save staff permissions
function SaveStaffPermissions()
  -- Save staff permissions to database/file
end

-- Get player's staff status
function IsPlayerStaff(playerId)
  local steamId = GetPlayerIdentifier(playerId, 0)
  return Config.StaffPermissions[steamId] or false
end

-- Register callbacks
RegisterServerEvent('reports:submitReport')
AddEventHandler('reports:submitReport', function(category, message)
  local playerId = source
  local steamId = GetPlayerIdentifier(playerId, 0)
  local playerName = GetPlayerName(playerId)
  
  if not message or message == '' then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'Message cannot be empty'},
      color = {255, 0, 0}
    })
    return
  end
  
  if string.len(message) > Config.ReportSettings.maxReportLength then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'Message too long'},
      color = {255, 0, 0}
    })
    return
  end
  
  local report = {
    id = Utils.generateReportId(),
    reporterId = playerId,
    reporterName = playerName,
    reporterSteamId = steamId,
    category = category,
    message = message,
    timestamp = os.time(),
    status = 'open',
    assignedTo = nil,
    chat = {}
  }
  
  Reports[report.id] = report
  
  -- Notify all staff
  for playerId, _ in pairs(StaffOnDuty) do
    TriggerClientEvent('reports:notifyStaff', playerId, report)
  end
  
  TriggerClientEvent('chat:addMessage', playerId, {
    args = {'Report System', 'Report submitted successfully: ' .. report.id},
    color = {255, 140, 0}
  })
end)

-- Get all reports for staff
RegisterServerEvent('reports:getReports')
AddEventHandler('reports:getReports', function()
  local playerId = source
  
  if not IsPlayerStaff(playerId) then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'You do not have permission'},
      color = {255, 0, 0}
    })
    return
  end
  
  TriggerClientEvent('reports:receiveReports', playerId, Reports)
end)

-- Get specific report
RegisterServerEvent('reports:getReport')
AddEventHandler('reports:getReport', function(reportId)
  local playerId = source
  local report = Reports[reportId]
  
  if not report then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'Report not found'},
      color = {255, 0, 0}
    })
    return
  end
  
  TriggerClientEvent('reports:receiveReport', playerId, report)
end)

-- Claim report
RegisterServerEvent('reports:claimReport')
AddEventHandler('reports:claimReport', function(reportId)
  local playerId = source
  local report = Reports[reportId]
  
  if not report then return end
  if not IsPlayerStaff(playerId) then return end
  
  report.assignedTo = playerId
  report.status = 'claimed'
  
  -- Notify all staff of update
  TriggerEvent('reports:notifyStaffUpdate', report)
end)

-- Send chat message in report
RegisterServerEvent('reports:sendMessage')
AddEventHandler('reports:sendMessage', function(reportId, message)
  local playerId = source
  local report = Reports[reportId]
  
  if not report then return end
  if not message or message == '' then return end
  
  local senderName = GetPlayerName(playerId)
  local isStaff = IsPlayerStaff(playerId)
  
  if not report.chat then
    report.chat = {}
  end
  
  table.insert(report.chat, {
    sender = senderName,
    senderId = playerId,
    message = message,
    timestamp = os.time(),
    isStaff = isStaff
  })
  
  -- Notify both parties
  TriggerClientEvent('reports:chatUpdate', report.reporterId, report)
  if report.assignedTo then
    TriggerClientEvent('reports:chatUpdate', report.assignedTo, report)
  end
end)

-- Execute staff command
RegisterServerEvent('reports:executeCommand')
AddEventHandler('reports:executeCommand', function(command, targetId, reportId)
  local playerId = source
  
  if not IsPlayerStaff(playerId) then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'You do not have permission'},
      color = {255, 0, 0}
    })
    return
  end
  
  local target = tonumber(targetId)
  if not target or not GetPlayerName(target) then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'Invalid player ID'},
      color = {255, 0, 0}
    })
    return
  end
  
  -- Execute command based on type
  if command == 'bring' then
    local coords = GetEntityCoords(GetPlayerPed(playerId))
    TriggerClientEvent('reports:bringPlayer', target, coords)
  elseif command == 'goto' then
    local coords = GetEntityCoords(GetPlayerPed(target))
    TriggerClientEvent('reports:teleportPlayer', playerId, coords)
  elseif command == 'revive' then
    TriggerClientEvent('reports:revivePlayer', target)
  elseif command == 'freeze' then
    TriggerClientEvent('reports:freezePlayer', target, true)
  elseif command == 'unfreeze' then
    TriggerClientEvent('reports:freezePlayer', target, false)
  elseif command == 'mute' then
    TriggerClientEvent('reports:mutePlayer', target, true)
  elseif command == 'unmute' then
    TriggerClientEvent('reports:mutePlayer', target, false)
  elseif command == 'kill' then
    TriggerClientEvent('reports:killPlayer', target)
  elseif command == 'garage' then
    TriggerClientEvent('reports:teleportGarage', target)
  end
  
  TriggerClientEvent('chat:addMessage', playerId, {
    args = {'Report System', 'Command executed: ' .. command},
    color = {255, 140, 0}
  })
end)

-- Close report
RegisterServerEvent('reports:closeReport')
AddEventHandler('reports:closeReport', function(reportId)
  local playerId = source
  local report = Reports[reportId]
  
  if not report then return end
  if not IsPlayerStaff(playerId) then return end
  
  report.status = 'closed'
  
  -- Notify reporter
  TriggerClientEvent('chat:addMessage', report.reporterId, {
    args = {'Report System', 'Your report has been closed'},
    color = {255, 140, 0}
  })
end)

print('^2[Report System]^7 Main server script loaded')