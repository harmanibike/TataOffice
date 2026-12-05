# Tata Office Worksheet UI Specification

## Product direction
Build a native Android office workspace inspired by familiar desktop/mobile office conventions, without copying Microsoft branding or assets. Keep the existing Kotlin/Jetpack Compose editing engines, offline-first behavior, local files, and single APK. Do not add WebView, API, account, sync, or network dependencies.

## Adaptive layouts: phone vs tablet
The same editor must adapt its layout to the available window width, not simply the device label or orientation. Use Android window size classes (or equivalent Compose window-width breakpoints) and allow resizing/foldables to switch layouts dynamically.

### Phone layout — compact
- Prioritize the document/workbook/slide canvas.
- Use a compact title bar and a short, horizontally scrollable command ribbon.
- Show only frequent commands directly; put less-used commands in overflow menus or bottom sheets.
- Use compact sheet tabs and collapsible slide thumbnails.
- Avoid permanent side panels. Keep touch targets comfortable and controls reachable.
- In portrait, the keyboard and editing canvas take priority; toolbars must not cover the caret or active cell.
- A landscape phone may gain horizontal space, but should remain in compact mode until the available width genuinely supports the tablet layout.

### Tablet layout — desktop-style Office workspace
- At expanded widths, switch to a desktop-inspired workspace with a full-width ribbon, not an enlarged phone toolbar.
- Use a top title bar with filename, save status, quick-access actions, and window-level commands.
- Place named ribbon tabs across the top (for example File, Home, Insert, Layout, Review, View; format-specific tabs may differ). Selecting a tab reveals grouped commands with icons and visible text labels.
- Use multi-column layouts where appropriate: navigation/thumbnails or document outline on the left, large editing canvas in the center, and contextual formatting/properties pane on the right when useful.
- Keep a persistent status bar at the bottom with page/sheet/slide information, view controls, and zoom where supported.
- Support keyboard and mouse/trackpad input, hover/focus states, right-click/context menus where feasible, and precise selection/resize handles.
- Use wider command groups, visible labels, and larger workspace margins. Do not merely scale up the phone UI.
- For split-screen, foldables, and resizable windows, recalculate the layout from current available width.

The tablet target is a close visual and interaction match to the familiar Microsoft Office PC workflow (ribbon, command groups, panes, canvas, status bar), while retaining Tata Office branding and only exposing functions actually implemented. It is not a promise of binary or feature-for-feature compatibility with Microsoft Office.

## Shared editor shell
- Compact phone top bar: back, editable filename, save state, save, search, overflow.
- Tablet top bar: title/filename, save state, quick access, and window-level actions.
- A scrollable ribbon on phones; a full-width, tabbed, grouped ribbon on tablets.
- Keep the editing canvas as the largest part of the screen.
- Consistent typography, spacing, touch targets, focus states, and Indonesian labels.
- Restrained format accents: Writer blue, Sheets green, Slides orange, PDF red, Reader purple.
- Respect keyboard insets, accessibility descriptions, portrait/landscape, and low-memory device constraints.

## Writer / DOCX
- Phone: a centered white page on a neutral grey work surface, compact Home commands, secondary commands in sheets.
- Tablet: desktop-style ribbon with grouped Home/Insert/Layout/Review/View commands; optional left document navigation/outline; centered multi-page canvas; right formatting pane when useful; bottom page/word-count/zoom status.
- Home: font, size, bold, italic, underline, strike, text/highlight colour, paragraph style, alignment, bullets, numbering, indent.
- Insert: page break, table, image, link only where supported.
- Layout: margins, orientation, page size only where supported.
- Review: find, replace, word count, undo, redo; comments only if implemented.
- Keep caret and selection handles visible above the keyboard.

## Sheets / XLSX and CSV
- Phone: spreadsheet grid, formula bar, compact sheet tabs, frequent commands only.
- Tablet: desktop-style ribbon with Home/Insert/Data/Formulas/View groups; formula bar and name box above the grid; frozen row/column headers; persistent sheet tabs; optional task pane for formatting/chart properties; bottom status and zoom controls.
- Grid has subtle cell borders, active-cell outline, and clear selection range.
- Formula bar shows active cell reference (e.g. B4) and formula/value field.
- Home: number format, font emphasis, text/fill colour, alignment, borders, wrap.
- Insert: row, column, sheet, chart only when supported.
- Data: sort and filter. Formulas: helper for common functions only when supported.
- Row/column resize affordances must be discoverable without oversized headers.

## Slides / PPTX
- Phone: large slide canvas with compact bottom thumbnail strip or collapsible slide sheet.
- Tablet: desktop-style ribbon with Home/Insert/Design/Transitions/Animations/Slide Show/View tabs only where supported; left slide thumbnail/navigation pane; central slide canvas; right formatting pane for selected objects; bottom slide/status/zoom controls.
- Preserve slide aspect ratio and provide clear selection handles.
- Text edit mode must be distinct from drag/move mode.
- Home: text formatting and alignment. Insert: text box, image, shape, table only where safe round-trip is supported. Slide: add, duplicate, reorder, delete.
- Known limitation: upstream image, shape, table, and placeholder editing/round-trip is incomplete. Keep unsupported objects read-only until preservation and editing are verified.

## PDF and EPUB Reader
- PDF phone: page canvas, compact page navigation, search and zoom.
- PDF tablet: page thumbnails/navigation pane, large page canvas, optional annotation/properties pane, bottom page and zoom status.
- EPUB phone: reading-focused page and compact controls.
- EPUB tablet: optional table-of-contents pane beside a wide reading page.
- Annotation/edit controls only where supported.

## Implementation order
1. Add adaptive window-width layout selection and shared phone/tablet editor shells.
2. Implement the tablet ribbon and command-group primitives.
3. Polish Writer phone and tablet layouts.
4. Add Sheets formula bar/name box, grid headers, sheet tabs, and tablet task pane.
5. Add Slides thumbnail pane, canvas scaling, selection, and tablet formatting pane.
6. Polish PDF and EPUB navigation layouts.
7. Test phone, tablet, split-screen, foldables/resizing, keyboard/mouse, large files, save/reopen, and low-memory behavior.

## Acceptance
- Phone layout is compact and canvas-first; tablet layout is genuinely desktop-inspired, not merely a stretched phone UI.
- Layout switches correctly when the available window width changes.
- Tablet ribbon has tabs, grouped commands, visible labels, and contextual panes.
- Writer, Sheets, and Slides have distinct, format-appropriate workspaces.
- Keyboard, mouse/trackpad, touch, and accessibility interactions are usable where supported.
- Save/export/undo/redo/selection and document round-trip remain intact.
- Unsupported objects and formulas are not presented as fully supported.
- No network/API/account dependency is introduced.
