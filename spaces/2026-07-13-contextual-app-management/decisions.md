# Decisions

## Visibility Storage

Visibility is an app preference stored as `apps.is_hidden`. Scanner upserts may change display name, path, category, and timestamps, but conflict updates do not change `is_hidden`. This keeps discovery data and user intent separate.

## Shared Library Lifetime

`LauncherAppDelegate` owns the application library. Launcher and Settings views observe that same instance. `loadIfNeeded()` performs the initial cache load and scan once; directory watcher events still call an explicit reload.

## Hidden Folder Members

Hiding an app does not remove it from its folder or change the saved layout. Folder membership is user organization data. A folder with no visible members is omitted from the launcher and returns when any member is restored.

## Context Menu Safety

Context menus contain only reversible or system-navigation actions: Open, Show in Finder, Move Out of Folder, and Hide from Glyphpad. Destructive uninstall behavior is out of scope.

## Restoration Surface

Hidden apps are restored from an Applications section in the separate Settings window. The full-screen launcher remains focused on launching and spatial organization.
