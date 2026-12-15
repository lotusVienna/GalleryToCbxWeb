# GTB UI & Job Ordering Update

## Changes
- Replaced the old `E` logo in the web header, setup screen, login screen, and password-change screen with the new Lotus-style green gradient `G` icon.
- Added the icon as the browser favicon.
- Task snapshots are now returned newest-added-first.
- Added a task creation timestamp (`createdAtUtc`) to management and Service API task data.
- Displayed the task-added time on each task card using the browser's local time zone.
- Persisted the original task-added timestamp in the download work metadata so unfinished tasks retain their timestamp after a restart. Legacy work metadata falls back to the work-directory creation time.

## Verification
- Inline JavaScript syntax checked with Node.js.
- .NET build was not run in this environment because the .NET SDK is unavailable.
