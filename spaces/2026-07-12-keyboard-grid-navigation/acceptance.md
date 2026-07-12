# Acceptance

- Pressing an arrow key selects a visible app or folder and subsequent arrows move the selection predictably.
- The selected tile has a visible focus treatment that does not resize the grid.
- Pressing Return launches the selected app or opens the selected folder.
- An open folder supports arrow selection and Return-to-launch.
- Moving selection across horizontal pages updates the page position and page dots.
- With no active selection, Left and Right still flip one horizontal page at a time.
- Clearing or changing search never leaves selection pointing at an invisible item.
- Left and Right still move the insertion point in a non-empty text field.
- Existing drag, folder, search, Escape, and blank-dismiss behavior remain intact.
- Swift tests and the macOS app build pass.
