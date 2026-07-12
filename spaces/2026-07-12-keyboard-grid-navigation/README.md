# Keyboard Grid Navigation

## Background

Glyphpad supports typing to search, Return for the first search result, Escape, and horizontal page arrows. Comparable Launchpad replacements also let users navigate visible app results from the keyboard and launch the selected item without returning to the pointer.

## Goals

- Let arrow keys select apps and folders in the visible launcher grid.
- Keep the selected item visibly distinct without changing the Launchpad-like layout.
- Keep horizontal pages synchronized when selection moves across page boundaries.
- Support the same selection and Return flow inside an open folder.
- Preserve horizontal cursor movement while editing non-empty search or folder text.

## Non-Goals

- Fuzzy search or ranked search.
- Custom keyboard shortcut mapping for grid navigation.
- Multi-selection or bulk actions.
- Layout backup/import, hiding apps, or recent/frequent sorting.

## Scope

This iteration adds a small testable navigation model in `GlyphpadCore`, routes launcher arrow keys through the existing AppKit window, and renders keyboard selection in the existing SwiftUI tiles.
