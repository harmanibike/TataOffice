# Tata Office — Editor Feature Roadmap

This document separates working commands from planned work. A visible ribbon label is not proof that a command is implemented. Only commands wired to an actual ViewModel action are described as functional.

## Product direction

- One native Android APK, offline-first, local-file workflow.
- Phone: compact ribbon/command strip with overflow-friendly controls.
- Tablet and wide windows: tabbed ribbon and desktop-style workspace.
- Layout responds to available window width, including split-screen and resizable windows.
- Preserve the pinned Kern upstream baseline and apply Tata-specific changes in `scripts/prepare-tata-build.sh` during CI. The upstream submodule is not yet vendored into Tata Office.

## Writer

| Area | Already present in pinned editor | Work still required |
|---|---|---|
| Home / Edit | Text entry, undo/redo, bold, italic, underline, strike, font size, text colour, paragraph styles, alignment, bullets, numbering, indent, find/replace | Complete tabbed ribbon, font family, highlight, borders, copy/paste controls, richer paragraph spacing |
| Insert | Existing table-cell editor can add/delete rows and columns in an existing table | Insert new table, images, shapes, links, page numbers, headers/footers, symbols |
| Layout | Basic document block layout | Margins, orientation, page size, columns, page/section breaks |
| References | — | Table of contents, footnotes/endnotes, citations |
| Review | Find/replace | Comments, spelling, track changes |
| View | A4-like width-constrained white canvas, compact Mobile View, Print Layout width mode, responsive toolbar placement, find/replace | True page pagination and page breaks, page numbers, configurable paper size/orientation/margins, ruler, navigation pane, print preview |

## Sheets

| Area | Already present in pinned editor | Work still required |
|---|---|---|
| Home / Edit | Cell selection and editing, cell-reference/value bar, find/replace, row/column resizing and auto-fit | Cell formatting, number formats, font/alignment/fill/borders, copy/paste, clear/fill |
| Insert | Insert row and column; multiple sheets can be selected when present in the source workbook | New worksheet, table, chart, image, hyperlink |
| Formulas | Existing workbook formula cells are identified and protected from accidental text replacement | Formula bar editing, formula parser/recalculation, function library, references and ranges |
| Data | — | Sort, filter, validation, remove duplicates, text-to-columns |
| Review | Find/replace | Comments/notes, protect sheet/workbook |
| View | Pinch zoom, sheet tabs, frozen header row and row gutter | Zoom slider, freeze panes controls, gridlines/headings toggles, split view |
| History | Cell-edit Undo/Redo implementation is included in the successful CI build | Undo/Redo for row/column insertion, formatting, and other structural operations |

## Slides

| Area | Already present in pinned editor | Work still required |
|---|---|---|
| Home / Edit | Text editing, undo/redo, bold/italic/underline, font size/colour, alignment, shape selection and resize/move | Full text/shape formatting controls, arrange, align/distribute, copy/paste |
| Insert | Add text box, add slide, duplicate/delete/reorder slides, choose preset layout | Images, shapes library, tables, charts, audio/video, hyperlinks |
| Design | Slide background/theme data exists in the document model and layout picker | Full theme gallery, variants, background formatting pane |
| Transitions | — | Transition effects, duration, preview |
| Animations | — | Object animation timeline, effects, ordering |
| Slide Show | — | Present mode, presenter controls, slide timing |
| Review | Find/replace | Comments, notes, accessibility checks |
| View | Slide thumbnails sheet, slide navigation, zoom/drag editing | Persistent thumbnail pane on tablet, zoom controls, notes/master/outline views, guides and grid |

## Delivery order

1. **Reliability and command wiring:** ensure every visible action is real; disable or omit unsupported commands.
2. **Core editing:** Writer insert/layout, Sheets edit/formulas/data, Slides insert/design.
3. **Desktop-style workspace:** true tabs, contextual ribbon groups, persistent side panes and status bars on wide windows.
4. **Review and presentation:** review workflows, slide show, transitions and animations.
5. **Compatibility and validation:** round-trip test DOCX/XLSX/PPTX files, preserve unsupported source content, and test on phone and tablet.

## Current verification boundary

- Writer grouped toolbar patch: verified by GitHub Actions run [47478595481](https://github.com/harmanibike/TataOffice/actions/runs/47478595481).
- Writer A4-like canvas, Mobile View / Print Layout width switch, top action bar additions, and native Share: verified by GitHub Actions run [47481379554](https://github.com/harmanibike/TataOffice/actions/runs/47481379554). This is not yet true paginated print layout.
- Sheets grouped toolbar patch: verified by GitHub Actions run [47479215130](https://github.com/harmanibike/TataOffice/actions/runs/47479215130).
- Sheets cell-edit Undo/Redo: implementation commit `82234d704bbdd2e710ec369ee3a9129be46a1061`; included in the successful later build [47480686003](https://github.com/harmanibike/TataOffice/actions/runs/47480686003). History is limited to cell edits; structural changes and formatting are not yet included.
- These CI checks prove source preparation and APK compilation, not physical tablet testing or complete Office-format compatibility.
