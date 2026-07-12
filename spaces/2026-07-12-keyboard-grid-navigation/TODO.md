# TODO

- [x] Compare keyboard behavior with maintained Launchpad replacements.
- [x] Add deterministic grid selection navigation logic and unit tests.
- [x] Route unmodified arrow keys from the launcher window to the grid.
- [x] Render selected apps and folders with a stable focus treatment.
- [x] Synchronize horizontal pages with keyboard selection.
- [x] Support selection and Return inside folders.
- [x] Run Swift tests and macOS app build.
- [x] Launch the built app for a smoke check.

## Manual Verification

- Built `dist/Glyphpad.app` and launched it on macOS.
- Used the configured global shortcut to show the launcher.
- Verified Down selects the first visible app without shifting the grid.
- Verified Right moves selection to a folder and Return opens it.
- Verified the first app inside the opened folder receives keyboard selection.
