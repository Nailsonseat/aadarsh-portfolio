# Portfolio redesign wireframes

Source files for the "Paint chips" redesign. The live, interactive canvas is at
https://claude.ai/artifact/D5H6dPcP79JvffYVXy77QX (private; share it from the canvas's Share menu).

| Folder | Boards |
| --- | --- |
| `01-scheme/` | `Main` colour, type, shapes and components; `Motion` live motion spec; `Type` display font options (Outfit chosen) |
| `02-pages/` | `Intro` loader, `Home`, `Projects` (Work), `ProjectDetail` (project template with collapsible TOC and fold line) |
| `03-sections/` | The 43 project page section types: `CompStory`, `CompMedia`, `CompData`, `CompEng` |
| `04-mobile/` | `Mobile` first screen and menu, `MHome`, `MWork`, `MProject`, `MSections` (how sections adapt) |

`canvas.json` is the canvas index (board positions and titles).

## Notes

- Each `.dc.html` is a Design canvas artboard. They load `./support.js` from the canvas runtime, so they render on the canvas, not when opened directly in a browser.
- Links between boards (for example `Projects.dc.html`) assume all files sit in one folder, as they do on the canvas.
- Scheme: paper `#FAF9F6`, ink `#16161D`, link and focus colour cobalt `#3D5AFE`; every project uses its own soft and strong colour pair from `lib/all_projects.dart`.
- Type: Outfit (display), Instrument Sans (body), DM Mono (metadata).
- Values in `[brackets]` are placeholders; charts marked "sample data" show shape only.
