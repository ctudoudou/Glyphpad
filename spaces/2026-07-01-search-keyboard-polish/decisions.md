# Decisions

## Folder-Aware Search

When a query matches an app inside a folder, Glyphpad shows that app directly as a search result so it can be launched immediately. Foldered app results are presentation-only and cannot start top-level drag organization, which preserves layout and folder semantics.

## Keyboard Scope

This iteration adds conservative keyboard behavior only: Return activates the first visible result, and Escape closes a folder before dismissing the launcher.
