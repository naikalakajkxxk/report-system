-- Server Commands

local Config = require('shared.config')
local Permissions = require('server.permissions')

-- Command: /report (open report UI)
TriggerEvent('chat:addSuggestion', '/report', 'Submit a report')

-- Command: /reports (open staff dashboard)
TriggerEvent('chat:addSuggestion', '/reports', 'Open staff dashboard', {{
  name = 'Optional: Player ID',
  help = 'View specific player reports'
}})

-- Command: /giveperms (give staff role)
TriggerEvent('chat:addSuggestion', '/giveperms', 'Give staff permissions', {{
  name = 'Steam ID',
  help = 'Steam ID of player to give permissions'
}})

-- /giveperms command
RegisterCommand('giveperms', function(source, args, rawCommand)
  local playerId = source
  local steamId = GetPlayerIdentifier(playerId, 0)
  
  -- Check if owner
  local isOwner = false
  for _, owner in ipairs(Config.Owners) do
    if owner == steamId then
      isOwner = true
      break
    end
  end
  
  if not isOwner then
    TriggerClientEvent('chat:addMessage', playerId, {
      args = {'Report System', 'Only owners can use this command'},
      color = {255, 0, 0}
    })
    return
  end
  
  -- Open giveperms panel
  TriggerClientEvent('reports:openGivePerms', playerId)
end, false)

-- Process giveperms
RegisterServerEvent('reports:processGivePerms')
AddEventHandler('reports:processGivePerms', function(targetSteamId, targetName)
  local playerId = source
  local steamId = GetPlayerIdentifier(playerId, 0)
  
  -- Verify owner
  local isOwner = false
  for _, owner in ipairs(Config.Owners) do
    if owner == steamId then
      isOwner = true
      break
    end
  end
  
  if not isOwner then return end
  
  -- Give permission
  Permissions.GiveStaffPermission(targetSteamId, targetName)
  Config.StaffPermissions[targetSteamId] = true
  
  TriggerClientEvent('chat:addMessage', playerId, {
    args = {'Report System', 'Staff permissions granted to ' .. targetName},
    color = {0, 255, 0}
  })
end)

print('^2[Report System]^7 Commands loaded')