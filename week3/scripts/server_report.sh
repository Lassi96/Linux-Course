#!/bin/bash

# Määritellään kohdetiedosto
REPORT_FILE="/var/www/html/week3/index.html"

# Haetaan dynaamiset tiedot järjestelmästä
CURRENT_TIME=$(date "+%Y-%m-%d %H:%M:%S %Z")
UPTIME_VAL=$(uptime -p)
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')
DISK_STATUS="OK ($DISK_USAGE)"
RAM_USAGE=$(free -m | awk 'NR==2 {printf "%.0fMi / %.1fGi", $3, $2/1024}')

# Kirjoitetaan HTML-raportti tiedostoon
cat << EOF > "$REPORT_FILE"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lassi's Server Status</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        body {
            background-color: #0d1321;
            color: #e2e8f0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            display: flex;
            flex-direction: column;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }
        .nav-buttons {
            display: flex;
            gap: 12px;
            margin-bottom: 24px;
            width: 100%;
            max-width: 480px;
            justify-content: center;
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.2s ease;
        }
        .btn-home {
            background-color: #161e2e;
            color: #e2e8f0;
            border: 1px solid #253046;
        }
        .btn-home:hover {
            background-color: #1e293b;
            border-color: #38bdf8;
        }
        .btn-github {
            background-color: #1d9bf0;
            color: #ffffff;
            border: 1px solid #1d9bf0;
        }
        .btn-github:hover {
            background-color: #1a8cd8;
        }
        .card {
            background-color: #161e2e;
            border: 1px solid #253046;
            border-radius: 10px;
            padding: 32px 36px;
            width: 100%;
            max-width: 480px;
            box-shadow: 0 12px 30px rgba(0, 0, 0, 0.45);
            text-align: center;
            margin-bottom: 30px;
        }
        h1 {
            color: #1d9bf0;
            font-size: 24px;
            font-weight: 700;
            margin-bottom: 6px;
        }
        .subtitle {
            color: #94a3b8;
            font-size: 13px;
            margin-bottom: 22px;
        }
        .status-box {
            background-color: #0f1523;
            border: 1px solid #1e293b;
            border-left: 4px solid #1d9bf0;
            border-radius: 6px;
            padding: 16px 18px;
            margin-bottom: 24px;
            text-align: left;
            font-size: 14px;
        }
        .status-row {
            display: flex;
            justify-content: space-between;
            padding: 7px 0;
            border-bottom: 1px solid #1a2234;
        }
        .status-row:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        .status-row:first-child {
            padding-top: 0;
        }
        .label {
            color: #94a3b8;
        }
        .value {
            font-weight: 600;
            color: #e2e8f0;
        }
        .success {
            color: #22c55e;
        }
        .timestamp {
            font-size: 12px;
            color: #64748b;
        }
        
        .docs-container {
            width: 100%;
            max-width: 680px;
            background-color: #161e2e;
            border: 1px solid #253046;
            border-radius: 10px;
            padding: 28px 32px;
            text-align: left;
            box-shadow: 0 12px 30px rgba(0, 0, 0, 0.45);
        }
        .docs-container h2 {
            color: #1d9bf0;
            font-size: 20px;
            margin-bottom: 16px;
            border-bottom: 1px solid #253046;
            padding-bottom: 8px;
        }
        .docs-container h3 {
            color: #38bdf8;
            font-size: 15px;
            margin-top: 18px;
            margin-bottom: 6px;
        }
        .docs-container p, .docs-container li {
            font-size: 13px;
            color: #cbd5e1;
            line-height: 1.5;
            margin-bottom: 8px;
        }
        .docs-container ul {
            padding-left: 20px;
        }
        .docs-container code {
            background-color: #0f1523;
            color: #38bdf8;
            padding: 2px 5px;
            border-radius: 4px;
            font-family: monospace;
            font-size: 12px;
        }
    </style>
</head>
<body>

    <div class="nav-buttons">
        <a href="/" class="btn btn-home">
            <i class="fas fa-home"></i> Home
        </a>
        <a href="https://github.com/Lassi96/Linux-Course/tree/main/week3" target="_blank" class="btn btn-github">
            <i class="fab fa-github"></i> GitHub Repository
        </a>
    </div>

    <div class="card">
        <h1>Lassi's Server Status</h1>
        <p class="subtitle">Status loaded: $CURRENT_TIME</p>
        
        <div class="status-box">
            <div class="status-row">
                <span class="label">Server uptime:</span>
                <span class="value">$UPTIME_VAL</span>
            </div>
            <div class="status-row">
                <span class="label">Disk space (/):</span>
                <span class="value success">$DISK_STATUS</span>
            </div>
            <div class="status-row">
                <span class="label">RAM Usage:</span>
                <span class="value">$RAM_USAGE</span>
            </div>
        </div>
        <div class="timestamp">Automated Linux Server Report</div>
    </div>

    <div class="docs-container">
        <h2>Linux Course: Week 3 - Documentation</h2>
        
        <h3>1. Commands Used</h3>
        <ul>
            <li><code>crontab -e</code>: Opens and edits the current user's cron job schedule list for background automation tasks.</li>
            <li><code>df -h | grep /dev/root</code>: An example of piping (<code>|</code>). The <code>df -h</code> command displays disk space in a human-readable format, and its output is piped into <code>grep</code> to filter and show only the system partition details.</li>
            <li><code>sudo systemctl restart nginx</code>: Restarts the Nginx web server to ensure configuration or file changes take effect immediately.</li>
        </ul>

        <h3>2. Script Logic, Disk Space, and Scheduling</h3>
        <p>A Bash script (<code>server_report.sh</code>) was created to gather current server statistics and dynamically generate an HTML report page into the web root directory (<code>/var/www/html/week3/</code>).</p>
        <p><strong>Disk Space Logic:</strong> The script queries the system's disk usage status and formats the information clearly to be displayed on the web page.</p>
        <p><strong>Scheduling:</strong> The script is scheduled to run automatically in the background using Linux's <code>cron</code> service with a minute-based interval rule (<code>* * * * *</code>), ensuring that the report updates automatically without manual effort.</p>

        <h3>3. Test Results</h3>
        <ul>
            <li><strong>Disk Space Test (PASSED):</strong> Manual execution of the script (<code>/bin/bash server_report.sh</code>) combined with monitoring the timestamp of the file in the Nginx directory (<code>ls -la</code>) confirmed that the file updates successfully every minute via cron.</li>
            <li><strong>Reboot Test (PASSED):</strong> The reboot test succeeded completely. After restarting the server (<code>sudo reboot</code>), the cron background service started back up automatically, and report generation continued seamlessly without any manual intervention.</li>
        </ul>

        <h3>4. Encountered Issues and Lessons Learned</h3>
        <p><strong>Issue:</strong> A conflict occurred between the Git remote repository and the local folder (divergent branches / remote contained pre-existing files), causing <code>git push</code> to be rejected.</p>
        <p><strong>Solution:</strong> After safeguarding local files, the clean project files were successfully synchronized and pushed to the remote <code>main</code> branch using a force push / history reconciliation approach, ensuring the project repository is correctly structured on GitHub.</p>
    </div>

</body>
</html>
EOF
