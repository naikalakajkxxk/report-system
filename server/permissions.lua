-- Staff Permissions Management

local StaffList = {}

function GiveStaffPermission(steamId, steamName)
  StaffList[steamId] = {
    steamName = steamName,
    grantedAt = os.time()
  }
  return true
end

function RemoveStaffPermission(steamId)
  StaffList[steamId] = nil
  return true
end

function IsStaff(steamId)
  return StaffList[steamId] ~= nil
end

function GetStaffList()
  return StaffList
end

function LoadStaffFromStorage()
  -- Load from persistent storage
  -- This would connect to a database or file
end

function SaveStaffToStorage()
  -- Save to persistent storage
  -- This would connect to a database or file
end

return {
  GiveStaffPermission = GiveStaffPermission,
  RemoveStaffPermission = RemoveStaffPermission,
  IsStaff = IsStaff,
  GetStaffList = GetStaffList,
  LoadStaffFromStorage = LoadStaffFromStorage,
  SaveStaffToStorage = SaveStaffToStorage
}