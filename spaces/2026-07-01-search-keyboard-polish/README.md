# Search And Keyboard Polish

## Background

Glyphpad already supports search, folders, horizontal page navigation, and launching apps. The current search only checks top-level launcher items, so apps that live inside folders can become invisible to search.

## Goals

- Search should find apps inside folders.
- Search results should remain safe for layout persistence and drag behavior.
- Keyboard interaction should feel closer to native Launchpad.
- Empty search and page state should stay coherent as the query changes.

## Non-Goals

- Automatic classification.
- LLM-assisted search.
- Full Spotlight-style ranking.
- Making foldered app search results draggable top-level layout items.

## Scope

This iteration builds on `spaces/2026-06-26-folder-app-search/`: foldered app matches are visible as launchable app results, but they are not treated as draggable top-level layout items. Keyboard commands operate on the visible result set.
