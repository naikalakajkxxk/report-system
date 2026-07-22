-- Report Management Functions

local ReportStorage = {}

function CreateReport(playerId, category, message)
  local report = {
    id = 'REPORT-' .. tostring(os.time()),
    reporterId = playerId,
    category = category,
    message = message,
    timestamp = os.time(),
    status = 'open',
    chat = {}
  }
  
  ReportStorage[report.id] = report
  return report
end

function GetReport(reportId)
  return ReportStorage[reportId]
end

function UpdateReportStatus(reportId, status)
  if ReportStorage[reportId] then
    ReportStorage[reportId].status = status
    return true
  end
  return false
end

function AddChatMessage(reportId, sender, message, isStaff)
  if ReportStorage[reportId] then
    table.insert(ReportStorage[reportId].chat, {
      sender = sender,
      message = message,
      timestamp = os.time(),
      isStaff = isStaff
    })
    return true
  end
  return false
end

function GetAllOpenReports()
  local openReports = {}
  for id, report in pairs(ReportStorage) do
    if report.status == 'open' or report.status == 'claimed' then
      table.insert(openReports, report)
    end
  end
  return openReports
end

function AssignReport(reportId, staffId)
  if ReportStorage[reportId] then
    ReportStorage[reportId].assignedTo = staffId
    ReportStorage[reportId].status = 'claimed'
    return true
  end
  return false
end

return {
  CreateReport = CreateReport,
  GetReport = GetReport,
  UpdateReportStatus = UpdateReportStatus,
  AddChatMessage = AddChatMessage,
  GetAllOpenReports = GetAllOpenReports,
  AssignReport = AssignReport
}