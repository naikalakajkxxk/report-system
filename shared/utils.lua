Utils = {}

function Utils.isStaff(playerId)
  return TriggerClientCallback('hasStaffRole', playerId)
end

function Utils.isOwner(steamId)
  local Config = require('shared.config')
  for _, owner in ipairs(Config.Owners) do
    if owner == steamId then
      return true
    end
  end
  return false
end

function Utils.getPlayerName(playerId)
  return GetPlayerName(playerId)
end

function Utils.formatTime(timestamp)
  return os.date('%Y-%m-%d %H:%M:%S', timestamp)
end

function Utils.generateReportId()
  return 'REPORT-' .. tostring(os.time()):sub(-8)
end

return Utils