# Screenshots

One-key screenshot transfer from Windows to a remote dev server via SCP.

## What it does

Press `Ctrl+Shift+V` (global Windows hotkey) to instantly send your most recent screenshot to a remote server. Works from any app, including VS Code / Kiro connected via Remote SSH.

Each screenshot is sent as:
- **`latest.png`** — always the most recent, overwritten each time
- **`YYYY-MM-DD_HH-mm-ss.png`** — timestamped archive copy

The 50 most recent timestamped screenshots are kept on the server. Older ones are pruned automatically.

## How it works

1. A Windows Start Menu shortcut (`Send Screenshot.lnk`) binds `Ctrl+Shift+V` at the OS level
2. The shortcut runs `send-screenshot.ps1` via PowerShell (hidden window)
3. The script finds the newest `.png` in `OneDrive\Pictures\Screenshots`
4. SCPs it to `dev:/home/robert/screenshots/` as both `latest.png` and a timestamped copy
5. Prunes old files on the server, keeping the newest 50
6. Shows Windows toast notifications for progress and result

## Setup

### Prerequisites

- Windows 10 or 11
- SSH config with a `dev` host alias (used by `scp` and `ssh`)
- Screenshots saved to `%USERPROFILE%\OneDrive\Pictures\Screenshots`

### Install the hotkey

Create a Start Menu shortcut with a hotkey:

```powershell
$WshShell = New-Object -ComObject WScript.Shell
$shortcut = $WshShell.CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Send Screenshot.lnk")
$shortcut.TargetPath = "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
$shortcut.Arguments = '-ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\Users\mail\Documents\000 Development\Screenshots\send-screenshot.ps1"'
$shortcut.WorkingDirectory = "C:\Users\mail\Documents\000 Development\Screenshots"
$shortcut.WindowStyle = 7
$shortcut.Hotkey = "Ctrl+Shift+V"
$shortcut.Save()
```

### Configuration

Edit the variables at the top of `send-screenshot.ps1` to change:
- `$screenshotDir` — where to find screenshots locally
- The `scp` destination — remote server path
- Pruning threshold — change `tail -n +51` to keep more or fewer files

## Files

| File | Purpose |
|---|---|
| `send-screenshot.ps1` | Main script |
| `send-screenshot.log` | Local log file (auto-created on first run) |

## License

MIT
