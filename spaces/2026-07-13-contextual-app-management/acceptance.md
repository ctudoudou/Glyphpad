# Acceptance

- Reopening the launcher reuses the existing application library and does not start another full app scan.
- Hidden state survives process restart and application-directory rescans.
- Right-clicking an app offers Open, Show in Finder, and Hide from Glyphpad.
- Apps inside folders additionally offer Move Out of Folder.
- A hidden app disappears from top-level grids, folders, and search without changing folder membership.
- A folder with no visible members disappears and returns when a member is restored.
- Settings lists hidden apps with icon, name, bundle identifier, and Restore action.
- Hiding the selected item never leaves an invisible keyboard selection.
- Hiding the final visible app in an open folder closes the folder cleanly.
- Swift tests and the Xcode macOS build pass.
- The built app is manually verified on macOS.
