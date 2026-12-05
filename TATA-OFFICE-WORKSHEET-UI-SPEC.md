# Tata Office Worksheet UI Specification

## Direction
Build a native Android office workspace inspired by familiar desktop/mobile office conventions, without copying Microsoft branding or assets. Keep the existing Kotlin/Jetpack Compose editing engines, offline-first behavior, local files, and single APK. Do not add WebView, API, account, sync, or network dependencies.

## Shared editor shell
- Compact top bar: back, editable filename, save state, save, search, overflow.
- A scrollable ribbon directly below the title bar. Text tabs select a group of related commands.
- Keep the editing canvas as the largest part of the screen. Put secondary commands in overflow or bottom sheets.
- Consistent typography, spacing, touch targets, focus states, and Indonesian labels.
- Restrained format accents: Writer blue, Sheets green, Slides orange, PDF red, Reader purple.
- On narrow phones, horizontally scroll the ribbon instead of shrinking labels. In landscape, use a compact side rail or top ribbon.
- Respect keyboard insets, portrait/landscape, accessibility descriptions, and 4 GB device constraints.

## Writer / DOCX
- White paper page centered on a neutral grey workspace, realistic margins and page proportions.
- Home ribbon: font, size, bold, italic, underline, strike, text/highlight colour, paragraph style, alignment, bullets, numbering, indent.
- Insert: page break, table, image, link only where supported.
- Layout: margins, orientation, page size only where supported.
- Review: find, replace, word count, undo, redo; comments only if implemented.
- Keep caret and selection handles visible above the keyboard.

## Sheets / XLSX and CSV
- Spreadsheet grid with frozen column letters and row numbers, subtle cell borders, active-cell outline, and selection range.
- Formula bar above the grid: active cell reference (e.g. B4), formula/value field, tap-to-edit.
- Sheet tabs along bottom and a clear add-sheet action.
- Home ribbon: number format, font emphasis, text/fill colour, alignment, borders, wrap.
- Insert: row, column, sheet, chart only when supported.
- Data: sort and filter. Formulas: helper for common functions only when supported.
- Row/column resize affordances must be discoverable without oversized headers.

## Slides / PPTX
- Main slide canvas centered on a neutral work surface, preserving aspect ratio.
- Navigable slide thumbnails in a compact bottom strip or collapsible sheet.
- Selected objects show clear handles; text edit mode must be distinct from drag/move mode.
- Home: text formatting and alignment. Insert: text box, image, shape, table only where safe round-trip is supported. Slide: add, duplicate, reorder, delete.
- Known limitation: upstream image, shape, table, and placeholder editing/round-trip is incomplete. Keep unsupported objects read-only until preservation and editing are verified.

## PDF and EPUB Reader
- PDF: page canvas, page thumbnails/navigation, search, zoom, share/export; annotation controls only where supported.
- EPUB: reading page, adjustable text size, themes, table of contents, reading progress.
- Keep these consistent with the shared shell but preserve reading-focused layouts.

## Implementation order
1. Shared shell and ribbon primitives.
2. Writer Home ribbon and page surface.
3. Sheets formula bar, grid headers, sheet tabs, Home/Data ribbons.
4. Slides thumbnails, canvas scaling, selection and Home/Slide ribbons.
5. PDF and EPUB navigation polish.
6. Device checks: 4 GB RAM, portrait/landscape, keyboard insets, large files, save/reopen.

## Acceptance
- Current file and format are obvious; common commands are easy to find.
- Ribbon controls remain usable on narrow phones without clipping or overlap.
- Writer, Sheets, and Slides have distinct, format-appropriate workspaces.
- Save/export/undo/redo/selection and document round-trip remain intact.
- Unsupported objects and formulas are not presented as fully supported.
- No network/API/account dependency is introduced.
