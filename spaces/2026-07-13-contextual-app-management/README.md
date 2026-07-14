# Contextual App Management

## Background

Glyphpad can organize apps through drag and drop, but common maintenance actions still require leaving the launcher. Comparable Launchpad replacements expose contextual app actions and hidden-app management. The launcher also recreates its application library whenever its window is rebuilt, causing avoidable cache loads, scans, and icon work on repeated opens.

## Goals

- Keep one application library alive for the Glyphpad process lifetime.
- Scan applications only on initial load or an application-directory change.
- Add native context menus for safe app-management actions.
- Persist hidden apps in SQLite without allowing app scans to reset the preference.
- Restore hidden apps from the separate Settings window.
- Keep search, folders, keyboard selection, and layout state coherent when visibility changes.

## Non-Goals

- Uninstalling or deleting applications.
- Multi-select or bulk folder operations.
- Dissolving folders.
- Layout import/export.
- Fuzzy search or usage-based sorting.

## Scope

This iteration adds schema version 6, extends the app repository visibility contract, shares `ApplicationLibrary` between launcher windows and Settings, and adds contextual actions to existing tiles.
