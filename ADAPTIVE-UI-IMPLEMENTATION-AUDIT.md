# Tata Office Adaptive UI — Source Integration Audit

Date: 2026-12-05

This audit checks the pinned Kern source used by the Tata Office CI build:
`verycareful/kern-android` at `f3530e84337695b8fcd18280b4c621edc3febf0b`.

## Confirmed integration points

| Feature | Actual source file | Current structure | Adaptive work required |
|---|---|---|---|
| Writer | `src/editors/word/WordEditorScreen.kt` | `WordEditorScreen` passes `WordToolbar` to shared `EditorChrome`; page is rendered in `WordPage`. | Keep the current phone toolbar; add a width-aware tablet command ribbon and optional outline/format panes around the page. |
| Sheets | `src/editors/excel/ExcelEditorScreen.kt` and `src/shared/ui/GridEditorScreen.kt` | Excel delegates to shared `GridEditorScreen`; grid, sheet tabs, cell reference/value bar, and bottom `EditorToolbar` are in one shared composable. | Add a width-aware desktop workspace in the shared grid screen so Excel does not fork its editing logic. Add formula/name bar and tablet command groups only when backed by real actions. |
| Slides | `src/editors/pptx/PptEditorScreen.kt` | Uses `EditorChrome`; current phone/landscape decision is based on device orientation. Landscape moves controls to a side rail; thumbnails open in a sheet. | Replace orientation-only decision with available-window-width classes. At expanded widths, show a persistent slide thumbnail pane and contextual formatting area while preserving the existing canvas and selection model. |
| Shared chrome | `src/shared/ui/EditorChrome.kt` | Shared title/save/export/find scaffold; optional toolbar is currently placed in the bottom bar. | Introduce a width-aware shell that can place phone controls compactly and expose a tablet top ribbon/title region without changing save/export callbacks. |

## Important implementation observations

1. The pinned upstream source has real Compose editor screens; the Tata starter `app/src/main/.../MainActivity.kt` is not the editor path used by the Kern build.
2. Writer and Slides already route through `EditorChrome`, making it the first shared integration point.
3. Sheets owns a separate Scaffold in `GridEditorScreen`; it must be adapted separately or refactored to reuse shared chrome. Do not assume a change to `EditorChrome` will change Sheets.
4. Slides currently uses `LocalConfiguration.current.orientation` for its compact/landscape switch. This is insufficient for split-screen, foldables, and resizable windows.
5. A tablet ribbon must not show placeholder buttons. Existing disabled Sort/Filter/Undo/Redo controls in Sheets must remain visibly unavailable or be omitted until functional.
6. Do not change the pinned upstream revision, document parsing, editing ViewModels, persistence, export, or round-trip logic as part of the first layout-only change.

## Implementation sequence

1. Add a shared window-width classification based on actual available Compose constraints (compact / medium / expanded); avoid device-name and orientation-only checks.
2. Adapt Writer's shared chrome first and verify phone behavior remains unchanged.
3. Apply the same width classification to Sheets' independent Scaffold and create its tablet workspace without duplicating grid state.
4. Replace Slides' orientation-only branching and add the tablet thumbnail/navigation pane.
5. Build the exact Tata Office CI workflow and inspect build logs before claiming success.
6. Test APK on a phone and a genuinely wide window/tablet; verify save, export, editing, selection, keyboard insets, and split-screen behavior.

## Scope guard

This audit is documentation only. It does not claim that adaptive UI code has been implemented or that a new APK contains tablet layouts. All source changes must be applied to the pinned Kern working tree used by CI, then validated by a successful build.


## First implementation increment (CI-time patch)

The build preparation script now patches the actual pinned Slides editor so its existing compact/side-rail workspace is selected by `LocalConfiguration.current.screenWidthDp >= 600`, rather than portrait/landscape orientation. This means a portrait tablet can use the wide layout, while split-screen/resizable windows can fall back to compact when their available width shrinks.

This is deliberately a first, limited increment:
- It reuses the existing Slides side-rail layout; it is not yet the full desktop-style ribbon and persistent thumbnail pane.
- Writer and Sheets have not yet received adaptive tablet shells.
- The change is applied in the CI checkout of the pinned Kern submodule; it is not yet a persistent fork of the upstream editor source.
- Build success and runtime behavior must be checked from the next Actions run before treating this as validated.


## Second implementation increment — Writer and Sheets toolbar placement

Commit: `1624d0748b618d61c25e1db365a1a639439311e8`

The CI preparation script now applies two additional width-based changes to the pinned upstream source:

- Shared `EditorChrome` places its toolbar in the upper command area when the available window width is at least 600 dp; on narrower windows it retains the bottom toolbar. This affects Writer and other screens using the shared chrome. Slides already supplies its own toolbar placement for wide workspaces.
- `GridEditorScreen` (used by Sheets) moves its existing command strip above the sheet controls on wide windows and keeps it below the grid on narrow windows.

This is a first adaptive placement pass, not yet a complete Microsoft Office desktop ribbon. The available commands remain limited to the upstream controls; Sheets Undo/Redo, Sort, and Filter are still disabled in the pinned source. The patch is guarded against unexpected upstream source changes.

Validation: GitHub Actions run [47471040872](https://github.com/harmanibike/TataOffice/actions/runs/47471040872) was queued after the change. Do not treat the change as build-verified until the patch step and APK compilation both pass.


## Third implementation increment — tablet-readable toolbar labels

Commit: `12dbe854244a970ca7f4906df2be5e08c21de503` with validation-guard correction in `b3bddc27b48f80018500788c79a2436561211b83`.

The shared `ToolbarButton` now derives a visible label from its content description on wide workspaces when no explicit short label is supplied. Existing explicit labels remain unchanged. Narrow workspaces retain the icon-first compact presentation.

Validation: GitHub Actions run [47474413609](https://github.com/harmanibike/TataOffice/actions/runs/47474413609) completed successfully, including the source preparation step, Kotlin/Gradle debug APK compilation, and artifact upload. The `tata-office-debug` artifact was uploaded on 2026-12-05 and expires 2026-12-19.

## Current verified scope and remaining work

Verified in the build:
- Width-aware placement of the shared Writer toolbar.
- Width-aware placement of the Sheets command strip.
- Width-aware compact/side-rail choice in Slides.
- Descriptive toolbar labels on wide workspaces.
- Existing Indonesian labels and Tata Office application ID.

Not yet implemented:
- A true tabbed desktop ribbon with functional File/Home/Insert/Layout/Review/View tabs and grouped commands.
- Persistent Writer outline/navigation and contextual formatting panes.
- Sheets name box, expanded formula workflow, and tablet task pane. The current selected-cell reference/value bar already exists; it is not yet a full desktop formula bar.
- Persistent Slides thumbnail pane and contextual formatting pane.
- Runtime validation on a physical tablet, split-screen, keyboard/mouse, and large documents.

Next implementation should add real ribbon tabs only when each tab can expose actual supported commands; do not create decorative or inert tabs. Continue to apply changes through `scripts/prepare-tata-build.sh` until the upstream editor source is vendored into Tata Office.


## Fourth implementation increment — Writer ribbon groups

Commit: `309b2d45ade0ee57f071a8e731375ac2886fe57e`.

The CI preparation script now groups the existing Writer commands into named ribbon sections on wide windows:
- **Riwayat** — Undo and Redo.
- **Huruf** — Bold, Italic, Underline, Strikethrough, font size, and text colour.
- **Paragraf** — paragraph style, alignment, bullets, numbering, and indent controls.

The groups collapse back to their existing compact command sequence on narrow windows. This is a real grouping of existing actions, not a set of placeholder tab buttons.

Validation: GitHub Actions run [47478595481](https://github.com/harmanibike/TataOffice/actions/runs/47478595481) completed successfully, including source preparation, Kotlin/Gradle debug APK compilation, and artifact upload on 2026-12-05.

## Fifth implementation increment — Sheets ribbon groups (validation pending)

Commit: `2579138897e25e489a2c9c159799cc2d8fec8ad6`.

The preparation script now groups the existing Sheets command strip into:
- **Riwayat** — Undo/Redo remain disabled because the pinned upstream editor has no wired actions.
- **Sisipkan** — functional row and column insertion.
- **Data** — Sort and Filter remain disabled because the pinned upstream editor has no wired actions.

The groups are intended to appear as labeled sections on wide windows and retain the compact sequence on phones. This patch must not be called build-verified until Actions run [47479215130](https://github.com/harmanibike/TataOffice/actions/runs/47479215130) completes successfully. The existing disabled actions are intentionally not presented as functional.


## Sixth implementation increment — Writer document canvas and action bar

Commit: `1e5b66487370f859858616b5aa4ccc15881dc327`.

The CI preparation script now extends Writer's existing editor chrome with:
- Undo and Redo actions in the top action area, connected to the Writer ViewModel.
- Print Layout and Mobile View switches. Print Layout constrains the editable paper canvas to an A4-like width (595 dp); Mobile View uses the available width and tighter horizontal margins.
- Native Android Share using the currently opened document URI and the system Sharesheet.
- An overflow menu that repeats the view switches and Share action.
- A white page surface in light theme, with document margins retained in Print Layout.

The existing shared top bar already supplies Back, document title, Find, Save, and Export. The editable paragraph remains a Compose text field, so the normal blinking insertion cursor is retained.

Validation: GitHub Actions run [47481379554](https://github.com/harmanibike/TataOffice/actions/runs/47481379554) completed successfully, including source preparation, Kotlin/Gradle debug APK compilation, and artifact upload. Artifact `tata-office-debug` was uploaded on 2026-12-05 (32,521,925 bytes; expires 2026-12-19).

Important limitation: this is an A4-width continuous canvas, not yet true paginated A4 print layout. Automatic page breaks, page numbering, configurable paper size/orientation/margins, and print preview still require implementation. CI success does not replace on-device UI testing.
