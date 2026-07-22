// Report System UI Handler

const ReportSystem = {
  currentPanel: null,
  reports: {},
  selectedReport: null,
  categories: ['RDM', 'VDM', 'BUG', 'PUBG', 'QUESTION'],

  init: function() {
    this.setupListeners();
    this.hideAllPanels();
  },

  setupListeners: function() {
    // Report Panel
    document.getElementById('submitBtn')?.addEventListener('click', () => this.submitReport());
    document.getElementById('closeReportBtn')?.addEventListener('click', () => this.closePanel());
    document.getElementById('reportMessage')?.addEventListener('input', (e) => this.updateCharCount(e));

    // Dashboard
    document.getElementById('closeDashboardBtn')?.addEventListener('click', () => this.closePanel());

    // Give Perms
    document.getElementById('continuePermsBtn')?.addEventListener('click', () => this.processGivePerms());
    document.getElementById('closePermsBtn')?.addEventListener('click', () => this.closePanel());
  },

  hideAllPanels: function() {
    document.getElementById('reportPanel')?.classList.remove('active');
    document.getElementById('staffDashboard')?.classList.remove('active');
    document.getElementById('givePermsPanel')?.classList.remove('active');
  },

  updateCharCount: function(event) {
    const count = event.target.value.length;
    const element = document.getElementById('charCount');
    if (element) {
      element.textContent = count + '/500';
    }
  },

  submitReport: function() {
    const category = document.getElementById('categorySelect')?.value;
    const message = document.getElementById('reportMessage')?.value;

    if (!category) {
      alert('Please select a category');
      return;
    }

    if (!message || message.length < 10) {
      alert('Message must be at least 10 characters');
      return;
    }

    if (message.length > 500) {
      alert('Message too long');
      return;
    }

    fetch(`https://${GetParentResourceName()}/reports:submitReport`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        category: category,
        message: message
      })
    }).then(res => res.json()).then(data => {
      if (data.success !== false) {
        alert('Report submitted successfully!');
        this.closePanel();
      }
    });
  },

  loadReports: function(reports) {
    this.reports = reports;
    const list = document.getElementById('reportsList');
    if (!list) return;

    list.innerHTML = '';

    for (let id in reports) {
      const report = reports[id];
      const item = document.createElement('div');
      item.className = 'report-item';
      item.innerHTML = `
        <div class="report-id">${report.id}</div>
        <div class="report-name">${report.reporterName}</div>
        <span class="report-category">${report.category}</span>
      `;

      item.addEventListener('click', () => this.selectReport(id));
      list.appendChild(item);
    }
  },

  selectReport: function(reportId) {
    this.selectedReport = reportId;
    const report = this.reports[reportId];
    const detail = document.getElementById('reportDetail');

    if (!detail) return;

    let html = `
      <h3>${report.id}</h3>
      <p><strong>Reporter:</strong> ${report.reporterName}</p>
      <p><strong>Category:</strong> <span class="report-category">${report.category}</span></p>
      <p><strong>Status:</strong> ${report.status}</p>
      <hr>
      <p><strong>Message:</strong></p>
      <p>${report.message}</p>
      <hr>
    `;

    if (report.status === 'open') {
      html += `<button class="btn btn-primary" onclick="ReportSystem.claimReport('${reportId}')">Get Case</button>`;
    }

    if (report.chat && report.chat.length > 0) {
      html += `<div class="chat-container">`;
      report.chat.forEach(msg => {
        html += `
          <div class="chat-message">
            <span class="message-sender${msg.isStaff ? ' staff' : ''}">${msg.sender}</span>
            <span class="message-time">${new Date(msg.timestamp * 1000).toLocaleTimeString()}</span>
            <div class="message-text">${msg.message}</div>
          </div>
        `;
      });
      html += `</div>`;
    }

    html += `
      <input type="text" id="chatInput" class="form-control" placeholder="Send message...">
      <button class="btn btn-primary" onclick="ReportSystem.sendMessage('${reportId}')">Send</button>
    `;

    if (report.status === 'claimed' || report.status === 'open') {
      html += `
        <h3>Staff Tools</h3>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('bring', ${report.reporterId}, '${reportId}')">Bring</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('goto', ${report.reporterId}, '${reportId}')">Go To</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('revive', ${report.reporterId}, '${reportId}')">Revive</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('freeze', ${report.reporterId}, '${reportId}')">Freeze</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('unfreeze', ${report.reporterId}, '${reportId}')">Unfreeze</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('mute', ${report.reporterId}, '${reportId}')">Mute</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('unmute', ${report.reporterId}, '${reportId}')">Unmute</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('kill', ${report.reporterId}, '${reportId}')">Kill</button>
        <button class="btn btn-primary" onclick="ReportSystem.executeCommand('garage', ${report.reporterId}, '${reportId}')">Garage</button>
        <button class="btn btn-danger" onclick="ReportSystem.closeReport('${reportId}')">Close Report</button>
      `;
    }

    detail.innerHTML = html;
  },

  claimReport: function(reportId) {
    fetch(`https://${GetParentResourceName()}/reports:claimReport`, {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({reportId: reportId})
    }).then(res => res.json()).then(data => {
      this.selectReport(reportId);
    });
  },

  sendMessage: function(reportId) {
    const input = document.getElementById('chatInput');
    const message = input?.value;

    if (!message) return;

    fetch(`https://${GetParentResourceName()}/reports:sendMessage`, {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({
        reportId: reportId,
        message: message
      })
    }).then(res => res.json()).then(data => {
      if (input) input.value = '';
    });
  },

  executeCommand: function(command, targetId, reportId) {
    fetch(`https://${GetParentResourceName()}/reports:executeCommand`, {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({
        command: command,
        targetId: targetId,
        reportId: reportId
      })
    }).then(res => res.json());
  },

  closeReport: function(reportId) {
    fetch(`https://${GetParentResourceName()}/reports:closeReport`, {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({reportId: reportId})
    }).then(res => res.json()).then(data => {
      this.selectedReport = null;
      this.loadReports(this.reports);
    });
  },

  processGivePerms: function() {
    const steamInput = document.getElementById('steamInput')?.value;
    if (!steamInput) {
      alert('Please enter a Steam ID or name');
      return;
    }

    fetch(`https://${GetParentResourceName()}/reports:processGivePerms`, {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({
        targetSteamId: steamInput,
        targetName: steamInput
      })
    }).then(res => res.json()).then(data => {
      alert('Staff permissions granted!');
      this.closePanel();
    });
  },

  closePanel: function() {
    this.hideAllPanels();
    fetch(`https://${GetParentResourceName()}/reports:closeUI`, {
      method: 'POST'
    });
  }
};

// NUI Message Handler
window.addEventListener('message', function(event) {
  const data = event.data;

  if (data.action === 'openReport') {
    ReportSystem.hideAllPanels();
    document.getElementById('reportPanel')?.classList.add('active');
    ReportSystem.currentPanel = 'report';
  } else if (data.action === 'openDashboard') {
    ReportSystem.hideAllPanels();
    document.getElementById('staffDashboard')?.classList.add('active');
    ReportSystem.currentPanel = 'dashboard';
  } else if (data.action === 'openGivePerms') {
    ReportSystem.hideAllPanels();
    document.getElementById('givePermsPanel')?.classList.add('active');
    ReportSystem.currentPanel = 'giveperms';
  } else if (data.action === 'loadReports') {
    ReportSystem.loadReports(data.reports);
  } else if (data.action === 'loadReport') {
    ReportSystem.selectReport(data.report.id);
  } else if (data.action === 'close') {
    ReportSystem.closePanel();
  }
});

// Initialize on load
window.addEventListener('load', function() {
  ReportSystem.init();
});