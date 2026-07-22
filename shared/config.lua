Config = {}

-- Report Categories
Config.Categories = {
  {id = 1, name = 'RDM', label = 'Random Death Match'},
  {id = 2, name = 'VDM', label = 'Vehicle Death Match'},
  {id = 3, name = 'BUG', label = 'Bug Report'},
  {id = 4, name = 'PUBG', label = 'PublicServer Issue'},
  {id = 5, name = 'QUESTION', label = 'Question'}
}

-- Staff Commands
Config.StaffCommands = {
  'bring',
  'goto',
  'revive',
  'freeze',
  'unfreeze',
  'mute',
  'unmute',
  'kill',
  'garage'
}

-- UI Theme (Orange)
Config.Theme = {
  primary = '#FF8C00',
  secondary = '#FFA500',
  dark = '#1a1a1a',
  light = '#f5f5f5',
  danger = '#ff4444'
}

-- Owner Steam IDs (can use /giveperms)
Config.Owners = {
  'steam:110000100000000' -- Replace with your Steam ID
}

-- Staff Permissions Storage
Config.StaffPermissions = {}

-- Report Settings
Config.ReportSettings = {
  maxReportLength = 500,
  minReportLength = 10,
  reportExpireTime = 604800 -- 7 days in seconds
}

return Config