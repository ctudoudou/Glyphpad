# Decisions

## Competitive Baseline

LaunchpadPlus and LaunchNext both advertise keyboard navigation and Return-to-open behavior. Glyphpad already supports immediate typing and Return for the first search result, so this iteration closes the remaining pointer-free navigation gap instead of adding another configuration surface.

## Selection Model

Selection is identified by launcher item id rather than array index. Indexes are derived from the current visible item list, which keeps selection safe when search results, folders, or app scans change.

## Text Editing

Unmodified Up and Down arrows navigate launcher items. Left and Right navigate items unless the active field editor contains text, in which case macOS keeps normal cursor movement.

## Page Synchronization

Keyboard selection owns page changes. Moving onto an item on another page updates the same `currentPageID` binding used by scrolling and page dots.

When no item is selected in horizontal page mode, Left and Right retain the existing page-by-page behavior. Up or Down starts selection on the current page; after that, arrows move the selected item and crossing a page boundary updates the page.

## Persistence

Keyboard selection is transient UI state. It does not alter the SQLite layout order or folder membership.
