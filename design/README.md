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

- Open `index.html` in a browser to browse every board. They are fully live: the collapsible TOC and fold line, filters, menus and animations all work. An internet connection is needed for Google Fonts and React (loaded from cdnjs).
- Each `.dc.html` is a template (markup with `{{holes}}`, `<sc-for>`, `<sc-if>` and a `class Component extends DCLogic` script). `support.js` is a small standalone runtime that renders them with React 18; on the design canvas the canvas runtime does the same job.
- To refresh these files from the canvas, copy the boards back in and point their script tag at `../support.js`; links between boards in different folders use `../<folder>/<Board>.dc.html`.
- Scheme: paper `#FAF9F6`, ink `#16161D`, link and focus colour cobalt `#3D5AFE`; every project uses its own soft and strong colour pair from `lib/all_projects.dart`.
- Type: Outfit (display), Instrument Sans (body), DM Mono (metadata).
- Values in `[brackets]` are placeholders; charts marked "sample data" show shape only.
