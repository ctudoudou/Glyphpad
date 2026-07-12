# Competitive Notes

Research snapshot: 2026-07-12.

| Product | Publicly advertised strengths | Glyphpad response |
| --- | --- | --- |
| [LaunchpadPlus](https://kristof12345.github.io/Launchpad/) | Fuzzy search, keyboard navigation, multiple sort modes, app hiding, layout import/export | Close the keyboard gap now; keep fuzzy search, hiding, and backup as separate iterations. |
| [AppGrid](https://appgridmac.com/) | Import the old Launchpad layout, multi-select organization, hot-corner activation, active-monitor launch | Prioritize backup/import and active-monitor behavior after core interaction polish. |
| [LaunchNext](https://docs.closex.org/launchnext/) | Context menus, Core Animation rendering, gestures, backup, CLI/TUI, fuzzy search | Add contextual app management and profile performance before considering power-user automation. |
| [LaunchGrid](https://www.launch-grid.app/) | Recent/frequent sorting, fullscreen or windowed presentation | Treat usage-based views and windowed mode as optional workflows, not changes to the default native Launchpad surface. |

## Prioritized Follow-Ups

1. App and folder context menus: reveal in Finder, hide/unhide, rename, dissolve folder.
2. Layout backup and restore with a versioned, validated local file format.
3. Launch at login and active-monitor placement.
4. Fuzzy search with deterministic scoring and multilingual fixtures.
5. Recent/frequent views without changing the user's saved manual order.
6. Hot Corner or trackpad activation only after permissions and reliability are validated.

Automatic and LLM-assisted classification remains Glyphpad's larger differentiator, but it should build on a reliable manual organization baseline.
