# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-04-17

### Added

- Initial release
- One-key screenshot transfer via `Ctrl+Shift+V` global Windows hotkey
- SCP transfer to remote dev server
- Timestamped archive copies (`YYYY-MM-DD_HH-mm-ss.png`)
- `latest.png` always points to the most recent transfer
- Automatic pruning of old screenshots on the server (keeps newest 50)
- Windows 10/11 toast notifications for send progress and result
- Fallback to balloon tip notifications if toast API unavailable
- Local log file (`send-screenshot.log`) with timestamps
