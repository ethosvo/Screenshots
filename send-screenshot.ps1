# send-screenshot.ps1 — SCP most recent screenshot to dev server
# Run from Windows: powershell -File send-screenshot.ps1

# --- Windows Toast Notification (reliable on Win10/11) ---
function Show-Toast {
    param(
        [string]$Title,
        [string]$Message
    )
    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime] | Out-Null

        $template = @"
<toast>
  <visual>
    <binding template="ToastGeneric">
      <text>$Title</text>
      <text>$Message</text>
    </binding>
  </visual>
</toast>
"@
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml($template)
        $toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
        $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
    }
    catch {
        # Fallback to balloon tip if WinRT fails
        Add-Type -AssemblyName System.Windows.Forms
        $balloon = New-Object System.Windows.Forms.NotifyIcon
        $balloon.Icon = [System.Drawing.SystemIcons]::Information
        $balloon.BalloonTipTitle = $Title
        $balloon.BalloonTipText = $Message
        $balloon.Visible = $true
        $balloon.ShowBalloonTip(3000)
        Start-Sleep -Milliseconds 3500
        $balloon.Dispose()
    }
}

# --- Log file ---
$logFile = "$PSScriptRoot\send-screenshot.log"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

function Write-Log {
    param([string]$Msg)
    "$timestamp  $Msg" | Out-File -Append -FilePath $logFile
    Write-Host $Msg
}

# --- Main ---
Write-Log "=== Screenshot send started ==="

$screenshotDir = "$env:USERPROFILE\OneDrive\Pictures\Screenshots"
$latest = Get-ChildItem -Path $screenshotDir -Filter *.png -File |
          Sort-Object LastWriteTime -Descending |
          Select-Object -First 1

if (-not $latest) {
    $msg = "No screenshots found in $screenshotDir"
    Write-Log $msg
    Show-Toast -Title "Screenshot" -Message $msg
    exit 1
}

$timestampName = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$remoteName = "$timestampName.png"

$msg = "Sending $($latest.Name)..."
Write-Log $msg
Show-Toast -Title "Screenshot" -Message $msg

# Send as timestamped copy and as latest.png
scp $latest.FullName "dev:/home/robert/screenshots/$remoteName" 2>&1 | ForEach-Object { Write-Log $_ }
$scpResult1 = $LASTEXITCODE

scp $latest.FullName "dev:/home/robert/screenshots/latest.png" 2>&1 | ForEach-Object { Write-Log $_ }
$scpResult2 = $LASTEXITCODE

if ($scpResult1 -eq 0 -and $scpResult2 -eq 0) {
    # Prune old screenshots on dev, keep newest 50 (plus latest.png)
    ssh dev 'ls -t /home/robert/screenshots/20*.png 2>/dev/null | tail -n +51 | xargs -r rm --' 2>&1 | ForEach-Object { Write-Log $_ }

    $msg = "Sent $($latest.Name) as $remoteName"
    Write-Log $msg
    Show-Toast -Title "Screenshot" -Message $msg
} else {
    $msg = "SCP failed (exit codes: $scpResult1, $scpResult2)"
    Write-Log $msg
    Show-Toast -Title "Screenshot Failed" -Message $msg
    exit 1
}

Write-Log "=== Done ==="
