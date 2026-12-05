#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM="$REPO_ROOT/kern-upstream"
GRADLE_FILE="$UPSTREAM/build.gradle.kts"
STRINGS_FILE="$UPSTREAM/res/values/strings.xml"

test -f "$GRADLE_FILE"
test -f "$STRINGS_FILE"

# Keep Kotlin namespace dev.kern so upstream source imports and generated R
# references remain valid. Only the installed package ID changes here.
python3 - "$GRADLE_FILE" "$STRINGS_FILE" <<'PY'
from pathlib import Path
import re
import sys

gradle = Path(sys.argv[1])
strings = Path(sys.argv[2])

g = gradle.read_text()
updated, count = re.subn(
    r'applicationId\s*=\s*"[^"]+"',
    'applicationId = "com.tata.office"',
    g,
    count=1,
)
if count != 1:
    raise SystemExit("Expected exactly one applicationId declaration")
gradle.write_text(updated)

s = strings.read_text()
for key in ("app_name", "browser_title"):
    s, count = re.subn(
        rf'(<string name="{key}">).*?(</string>)',
        rf'\1Tata Office\2',
        s,
        count=1,
    )
    if count != 1:
        raise SystemExit(f"Expected exactly one {key} string")
strings.write_text(s)
PY

EDITOR_CHROME="$UPSTREAM/src/shared/ui/EditorChrome.kt"
test -f "$EDITOR_CHROME"

# Apply a small, deterministic Indonesian localization patch to shared editor
# status and error messages. Fail closed if upstream text changes unexpectedly.
python3 - "$EDITOR_CHROME" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
replacements = {
    '"Saved · on-device"': '"Tersimpan · di perangkat"',
    '"Exported"': '"Berhasil diekspor"',
    '"Export failed"': '"Ekspor gagal"',
    '"Unknown error"': '"Kesalahan tidak diketahui"',
    '"Save failed"': '"Gagal menyimpan"',
    '"This file is read-only. Use Export to save a copy."': '"Berkas ini hanya dapat dibaca. Gunakan Ekspor untuk menyimpan salinan."',
}
for old, new in replacements.items():
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"Expected exactly one occurrence of {old}, found {count}")
    source = source.replace(old, new, 1)
path.write_text(source)
PY

grep -q 'Tersimpan · di perangkat' "$EDITOR_CHROME"
grep -q 'Berhasil diekspor' "$EDITOR_CHROME"

grep -q 'applicationId = "com.tata.office"' "$GRADLE_FILE"
grep -q '<string name="app_name">Tata Office</string>' "$STRINGS_FILE"
grep -q '<string name="browser_title">Tata Office</string>' "$STRINGS_FILE"
echo "Prepared Tata Office package ID and visible labels in $UPSTREAM."

# Localize the document browser and settings UI while preserving upstream logic.
python3 - "$UPSTREAM/src/browser/FileBrowserScreen.kt" "$UPSTREAM/src/settings/SettingsScreen.kt" "$UPSTREAM/src/settings/SettingsGroups.kt" <<'PY'
from pathlib import Path
import sys

patches = {
    "FileBrowserScreen.kt": {
        '"kern"': '"Tata Office"',
        '"Settings"': '"Pengaturan"',
        '"Toggle layout"': '"Ubah tampilan"',
        '"Recent"': '"Terbaru"',
        '"All files"': '"Semua berkas"',
        '"Search Documents & Downloads"': '"Cari Dokumen & Unduhan"',
        '"Clear"': '"Hapus pencarian"',
        '"All"': '"Semua"',
        '"Pinned"': '"Disematkan"',
        '"More"': '"Lainnya"',
        '"View only"': '"Hanya baca"',
        '"No matches"': '"Tidak ditemukan"',
        '"No documents yet"': '"Belum ada dokumen"',
        '"Storage access needed"': '"Izin penyimpanan diperlukan"',
        '"Grant access"': '"Berikan izin"',
        '"Or open a single file"': '"Atau buka satu berkas"',
        '"Sort by"': '"Urutkan berdasarkan"',
        '"Tap the active field again to reverse direction."': '"Ketuk pilihan aktif lagi untuk membalik urutan."',
        '"Oldest first"': '"Terlama"',
        '"Newest first"': '"Terbaru"',
        '"A to Z"': '"A sampai Z"',
        '"Z to A"': '"Z sampai A"',
        '"Smallest first"': '"Ukuran terkecil"',
        '"Largest first"': '"Ukuran terbesar"',
        '"Open file"': '"Buka berkas"',
        '"Delete file?"': '"Hapus berkas?"',
        '"Deleted"': '"Berhasil dihapus"',
        '"Could not delete the file"': '"Berkas tidak dapat dihapus"',
        '"Delete"': '"Hapus"',
        '"Cancel"': '"Batal"',
        '"Unsupported file type"': '"Jenis berkas tidak didukung"',
        '"Open"': '"Buka"',
        '"Unpin"': '"Lepas sematan"',
        '"Pin to top"': '"Sematkan di atas"',
        '"Share a copy"': '"Bagikan salinan"',
        '"File info"': '"Info berkas"',
        '"Close"': '"Tutup"',
        '"Type"': '"Jenis"',
        '"Size"': '"Ukuran"',
        '"Modified"': '"Diubah"',
        '"Location"': '"Lokasi"',
    },
    "SettingsScreen.kt": {
        '"Back"': '"Kembali"',
        '"Settings"': '"Pengaturan"',
        '"Nothing leaves this device"': '"Data tetap di perangkat ini"',
        '"Kern has zero network permissions. No accounts, no sync, no analytics, ever."': '"Tata Office tidak meminta izin internet. Tanpa akun, sinkronisasi, atau analitik."',
    },
    "SettingsGroups.kt": {
        '"Appearance"': '"Tampilan"',
        '"Theme"': '"Tema"',
        '"Applies to this device"': '"Berlaku untuk perangkat ini"',
        '"Density"': '"Kepadatan"',
        '"Row height & spacing"': '"Tinggi baris dan jarak"',
        '"Accent"': '"Aksen"',
        '"Accent color"': '"Warna aksen"',
        '"Files & storage"': '"Berkas & penyimpanan"',
        '"Scan Documents"': '"Pindai folder Dokumen"',
        '"Scan Downloads"': '"Pindai folder Unduhan"',
        '"Open files in place"': '"Buka berkas di lokasi asal"',
        '"No app folder, files never copied"': '"Tanpa folder aplikasi; berkas tidak disalin"',
        '"Privacy & permissions"': '"Privasi & izin"',
        '"Network access"': '"Akses internet"',
        '"Not requested, guaranteed offline"': '"Tidak diminta; dapat digunakan offline"',
        '"Storage access"': '"Akses penyimpanan"',
        '"Documents & Downloads (scoped)"': '"Dokumen & Unduhan"',
        '"Tap to grant all-files access"': '"Ketuk untuk memberi akses semua berkas"',
        '"NOT GRANTED"': '"BELUM DIBERIKAN"',
        '"Analytics & telemetry"': '"Analitik & telemetri"',
        '"None collected"': '"Tidak ada data dikumpulkan"',
        '"About"': '"Tentang"',
        '"Version"': '"Versi"',
        '"Alpha"': '"Alfa"',
        '"License"': '"Lisensi"',
        '"Tap to read the full text"': '"Ketuk untuk membaca teks lengkap"',
        '"Notices"': '"Pemberitahuan"',
        '"Licences of the open source software in Kern"': '"Lisensi perangkat lunak sumber terbuka yang digunakan"',
        '"Source code"': '"Kode sumber"',
        '"PDF engine"': '"Mesin PDF"',
        '"Light"': '"Terang"',
        '"Dark"': '"Gelap"',
        '"Auto"': '"Otomatis"',
        '"Compact"': '"Ringkas"',
        '"Cozy"': '"Nyaman"',
    },
}

for filename, replacements in patches.items():
    path = next(Path(p) for p in sys.argv[1:] if Path(p).name == filename)
    source = path.read_text()
    for old, new in replacements.items():
        count = source.count(old)
        if count < 1:
            raise SystemExit(f"{filename}: expected at least one {old}, found {count}")
        source = source.replace(old, new)
    path.write_text(source)
PY

grep -q '"Tata Office"' "$UPSTREAM/src/browser/FileBrowserScreen.kt"
grep -q '"Terbaru"' "$UPSTREAM/src/browser/FileBrowserScreen.kt"
grep -q '"Pengaturan"' "$UPSTREAM/src/settings/SettingsScreen.kt"
grep -q '"Tampilan"' "$UPSTREAM/src/settings/SettingsGroups.kt"
echo "Applied Indonesian browser and settings labels."

# Localize the primary editing toolbars and common spreadsheet controls.
python3 - "$UPSTREAM/src/editors/word/WordEditorScreen.kt" "$UPSTREAM/src/shared/ui/GridEditorScreen.kt" "$UPSTREAM/src/editors/pptx/PptEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

patches = {
    "WordEditorScreen.kt": {
        '"Document"': '"Dokumen"',
        '"Undo"': '"Urungkan"',
        '"Redo"': '"Ulangi"',
        '"Bold"': '"Tebal"',
        '"Italic"': '"Miring"',
        '"Underline"': '"Garis bawah"',
        '"Strikethrough"': '"Coret"',
        '"Font size"': '"Ukuran huruf"',
        '"Text colour"': '"Warna teks"',
        '"Paragraph style"': '"Gaya paragraf"',
        '"Alignment"': '"Perataan"',
        '"Bullet list"': '"Daftar berpoin"',
        '"Numbered list"': '"Daftar bernomor"',
        '"Increase indent"': '"Tambah inden"',
        '"Decrease indent"': '"Kurangi inden"',
        '"Title"': '"Judul"',
        '"Body"': '"Isi"',
    },
    "GridEditorScreen.kt": {
        '"● Unsaved changes"': '"● Perubahan belum disimpan"',
        '"Saved · on-device"': '"Tersimpan · di perangkat"',
        '"Exported"': '"Berhasil diekspor"',
        '"Export failed"': '"Ekspor gagal"',
        '"Unknown error"': '"Kesalahan tidak diketahui"',
        '"Save failed"': '"Gagal menyimpan"',
        '"This file is read-only. Use Export to save a copy."': '"Berkas ini hanya dapat dibaca. Gunakan Ekspor untuk menyimpan salinan."',
        '"Save"': '"Simpan"',
        '"Export a copy"': '"Ekspor salinan"',
        '"Empty cell"': '"Sel kosong"',
        '"Insert row"': '"Sisipkan baris"',
        '"Insert column"': '"Sisipkan kolom"',
        '"Row"': '"Baris"',
        '"Col"': '"Kolom"',
        '"Sort"': '"Urutkan"',
        '"Filter"': '"Filter"',
    },
    "PptEditorScreen.kt": {
        '"Presentation"': '"Presentasi"',
        '"Undo"': '"Urungkan"',
        '"Redo"': '"Ulangi"',
        '"Add slide"': '"Tambah slide"',
        '"Add text"': '"Tambah teks"',
        '"All slides"': '"Semua slide"',
        '"Bold"': '"Tebal"',
        '"Italic"': '"Miring"',
        '"Underline"': '"Garis bawah"',
        '"Font size"': '"Ukuran huruf"',
        '"Font color"': '"Warna huruf"',
        '"Paragraph alignment"': '"Perataan paragraf"',
        '"Left"': '"Kiri"',
        '"Center"': '"Tengah"',
        '"Right"': '"Kanan"',
        '"Justify"': '"Rata kiri-kanan"',
        '"Top"': '"Atas"',
        '"Middle"': '"Tengah"',
        '"Bottom"': '"Bawah"',
        '"Alignment"': '"Perataan"',
        '"Paragraph"': '"Paragraf"',
        '"Text in box"': '"Teks dalam kotak"',
    },
}

for filename, replacements in patches.items():
    path = next(Path(p) for p in sys.argv[1:] if Path(p).name == filename)
    source = path.read_text()
    for old, new in replacements.items():
        count = source.count(old)
        if count < 1:
            raise SystemExit(f"{filename}: expected at least one {old}, found {count}")
        source = source.replace(old, new)
    path.write_text(source)

print("Applied Indonesian editor toolbar labels.")
PY



# First adaptive-layout increment: Slides chooses its compact/side-rail workspace
# from the available window width, not the device orientation. This responds to
# portrait tablets, split-screen, and resizable windows as configuration width changes.
python3 - "$UPSTREAM/src/editors/pptx/PptEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
old = """    // Phones only for now, so orientation is the whole story. In landscape a bottom bar
    // would take a third of the height, so the controls move to a side rail instead and
    // the chrome's bottom slot is left empty.
    val landscape = LocalConfiguration.current.orientation == Configuration.ORIENTATION_LANDSCAPE
"""
new = """    // Choose the wide workspace from the available window width, not orientation.
    // This also adapts to portrait tablets, split-screen, and resizable windows.
    val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600
"""
if source.count(old) != 1:
    raise SystemExit("Expected the original Slides orientation-only layout selector exactly once")
source = source.replace(old, new, 1)
source = source.replace("toolbar = if (landscape) null else ({ PptToolbar(vm, onShowSlides = { showSlides = true }) }),",
                        "toolbar = if (wideWorkspace) null else ({ PptToolbar(vm, onShowSlides = { showSlides = true }) }),", 1)
source = source.replace("SlideEditor(vm, hue, landscape, onShowSlides = { showSlides = true }, modifier = modifier)",
                        "SlideEditor(vm, hue, wideWorkspace, onShowSlides = { showSlides = true }, modifier = modifier)", 1)
if "val landscape = LocalConfiguration.current.orientation" in source:
    raise SystemExit("Orientation-only Slides selector remains")
if source.count("wideWorkspace") != 3:
    raise SystemExit("Expected exactly three wideWorkspace references after patch")
path.write_text(source)
PY

grep -q 'val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600' "$UPSTREAM/src/editors/pptx/PptEditorScreen.kt"
grep -q 'SlideEditor(vm, hue, wideWorkspace' "$UPSTREAM/src/editors/pptx/PptEditorScreen.kt"
echo "Applied first width-adaptive Slides workspace increment."


# Second adaptive-layout increment: Writer and Sheets expose their command strip
# as a top ribbon on wide windows and retain the compact bottom toolbar on phones.
python3 - "$UPSTREAM/src/shared/ui/EditorChrome.kt" "$UPSTREAM/src/shared/ui/GridEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

chrome = Path(sys.argv[1])
source = chrome.read_text()
if "import androidx.compose.ui.platform.LocalConfiguration" not in source:
    anchor = "import androidx.compose.ui.graphics.Color\n"
    if source.count(anchor) != 1:
        raise SystemExit("EditorChrome: cannot locate import insertion point")
    source = source.replace(anchor, anchor + "import androidx.compose.ui.platform.LocalConfiguration\n", 1)

anchor = "    val colors = KernTheme.colors\n"
if source.count(anchor) != 1:
    raise SystemExit("EditorChrome: expected one colors declaration")
source = source.replace(anchor, anchor + "    val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600\n", 1)

anchor = "            find?.let { FindBar(it) }\n            }\n        },\n        bottomBar = { toolbar?.invoke() },\n"
replacement = "            find?.let { FindBar(it) }\n            if (wideWorkspace) toolbar?.invoke()\n            }\n        },\n        bottomBar = { if (!wideWorkspace) toolbar?.invoke() },\n"
if source.count(anchor) != 1:
    raise SystemExit("EditorChrome: expected top/bottom toolbar slots exactly once")
source = source.replace(anchor, replacement, 1)
chrome.write_text(source)

grid = Path(sys.argv[2])
source = grid.read_text()
if "import androidx.compose.ui.platform.LocalConfiguration" not in source:
    anchor = "import androidx.compose.ui.platform.LocalDensity\n"
    if source.count(anchor) != 1:
        raise SystemExit("GridEditorScreen: cannot locate import insertion point")
    source = source.replace(anchor, anchor + "import androidx.compose.ui.platform.LocalConfiguration\n", 1)

anchor = "    val zoom = rememberZoomState()\n"
if source.count(anchor) != 1:
    raise SystemExit("GridEditorScreen: expected one zoom state declaration")
source = source.replace(anchor, anchor + "    val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600\n", 1)

import re
pattern = r"(?m)^                    EditorToolbar \{\n.*?^                    \}"
matches = list(re.finditer(pattern, source, re.S))
if len(matches) != 1:
    raise SystemExit(f"GridEditorScreen: expected one command strip, found {len(matches)}")
toolbar = matches[0].group(0)
source = source[:matches[0].start()] + "                    if (!wideWorkspace) {\n" + toolbar + "\n                    }" + source[matches[0].end():]

anchor = "                else -> Column(Modifier.fillMaxSize()) {\n                    val revealKey"
replacement = "                else -> Column(Modifier.fillMaxSize()) {\n                    if (wideWorkspace) {\n" + toolbar + "\n                    }\n                    val revealKey"
if source.count(anchor) != 1:
    raise SystemExit("GridEditorScreen: expected content column anchor exactly once")
source = source.replace(anchor, replacement, 1)
grid.write_text(source)
PY

grep -q 'val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600' "$UPSTREAM/src/shared/ui/EditorChrome.kt"
grep -q 'bottomBar = { if (!wideWorkspace) toolbar?.invoke() }' "$UPSTREAM/src/shared/ui/EditorChrome.kt"
grep -q 'if (wideWorkspace)' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
echo "Applied width-adaptive Writer and Sheets command-strip placement."


# Third adaptive-layout increment: show descriptive labels for icon-first toolbar
# actions on wide workspaces while preserving compact phone controls.
python3 - "$UPSTREAM/src/shared/ui/KernComponents.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
import_line = "import androidx.compose.ui.platform.LocalConfiguration"
if import_line not in source:
    lines = source.splitlines(keepends=True)
    import_index = next((i for i, line in enumerate(lines) if line.startswith("import ")), None)
    if import_index is None:
        raise SystemExit("KernComponents: cannot locate Kotlin import section")
    lines.insert(import_index, import_line + "\n")
    source = "".join(lines)

start = source.find("fun ToolbarButton(")
end = source.find("/** A thin vertical separator", start)
if start < 0 or end < 0:
    raise SystemExit("KernComponents: cannot locate ToolbarButton function")
block = source[start:end]

anchor = "    val colors = KernTheme.colors"
if "val showToolbarLabels" not in block:
    if block.count(anchor) != 1:
        raise SystemExit("KernComponents: cannot locate toolbar color declaration")
    block = block.replace(
        anchor,
        anchor + "\n    val showToolbarLabels = LocalConfiguration.current.screenWidthDp >= 600"
        + "\n    val displayLabel = label ?: contentDescription?.takeIf { showToolbarLabels }.orEmpty()",
        1,
    )

if "if (label != null)" in block:
    block = block.replace("if (label != null)", "if (displayLabel.isNotEmpty())", 1)
if "Text(label," in block:
    block = block.replace("Text(label,", "Text(displayLabel,", 1)
if "if (displayLabel.isNotEmpty())" not in block or "Text(displayLabel," not in block:
    raise SystemExit("KernComponents: could not update optional toolbar label")

block = block.replace(
    ".padding(horizontal = if (label != null) 12.dp else 9.dp)",
    ".padding(horizontal = if (displayLabel.isNotEmpty()) 12.dp else 9.dp)",
    1,
)
source = source[:start] + block + source[end:]
path.write_text(source)
PY

grep -q 'val showToolbarLabels = LocalConfiguration.current.screenWidthDp >= 600' "$UPSTREAM/src/shared/ui/KernComponents.kt"
grep -q 'Text(displayLabel,' "$UPSTREAM/src/shared/ui/KernComponents.kt"
echo "Applied tablet-readable labels to shared editor toolbar actions."


# Fourth adaptive-layout increment: turn the existing Writer commands into
# genuine tablet ribbon groups. Every control remains wired to its real ViewModel
# action; phones keep the existing single-row compact toolbar.
python3 - "$UPSTREAM/src/editors/word/WordEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
import_line = "import androidx.compose.ui.platform.LocalConfiguration"
if import_line not in source:
    lines = source.splitlines(keepends=True)
    import_index = next((i for i, line in enumerate(lines) if line.startswith("import ")), None)
    if import_index is None:
        raise SystemExit("WordEditorScreen: cannot locate Kotlin import section")
    lines.insert(import_index, import_line + "\n")
    source = "".join(lines)

helper = '''
/** A labeled command group on wide workspaces; a transparent pass-through on phones. */
@Composable
private fun WordRibbonGroup(
    title: String,
    content: @Composable () -> Unit,
) {
    val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600
    if (wideWorkspace) {
        Column(
            modifier = Modifier
                .clip(RoundedCornerShape(KernRadius.innerSmall))
                .background(KernTheme.colors.sunken.copy(alpha = 0.42f))
                .padding(horizontal = 5.dp, vertical = 3.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(2.dp),
        ) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(1.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) { content() }
            Text(title, style = KernType.meta, color = KernTheme.colors.textMid)
        }
    } else {
        content()
    }
}

'''
toolbar_decl = source.find("private fun WordToolbar(")
if toolbar_decl < 0 or source.find("private fun WordToolbar(", toolbar_decl + 1) >= 0:
    raise SystemExit("WordEditorScreen: expected one WordToolbar declaration")
composable_start = source.rfind("@Composable", 0, toolbar_decl)
if composable_start < 0:
    raise SystemExit("WordEditorScreen: cannot locate WordToolbar composable annotation")
if "private fun WordRibbonGroup(" not in source:
    source = source[:composable_start] + helper + source[composable_start:]

start = source.index("    EditorToolbar {", source.index("private fun WordToolbar("))
end = source.index("\n    }", start) + len("\\n    }")
new = '''    EditorToolbar {
        WordRibbonGroup("Riwayat") {
            ToolbarButton(KernIcons.Undo, "Undo", onClick = vm::undo, enabled = vm.canUndo)
            ToolbarButton(KernIcons.Redo, "Redo", onClick = vm::redo, enabled = vm.canRedo)
        }
        WordRibbonGroup("Huruf") {
            ToolbarButton(KernIcons.Bold, "Bold", onClick = vm::toggleBold, active = style?.bold == true, enabled = enabled)
            ToolbarButton(KernIcons.Italic, "Italic", onClick = vm::toggleItalic, active = style?.italic == true, enabled = enabled)
            ToolbarButton(KernIcons.Underline, "Underline", onClick = vm::toggleUnderline, active = style?.underline == true, enabled = enabled)
            ToolbarButton(KernIcons.Strikethrough, "Strikethrough", onClick = vm::toggleStrike, active = style?.strike == true, enabled = enabled)
            ToolbarButton(KernIcons.FontSize, "Font size", onClick = onSize, label = sizeLabel, enabled = enabled)
            ToolbarButton(KernIcons.FontColor, "Text colour", onClick = onColor, active = style?.colorHex != null, enabled = enabled)
        }
        WordRibbonGroup("Paragraf") {
            ToolbarButton(KernIcons.Text, "Paragraph style", onClick = onStyles, label = kindLabel, enabled = enabled)
            ToolbarButton(KernIcons.AlignLeft, "Alignment", onClick = onAlign, enabled = enabled)
            ToolbarButton(KernIcons.Bullet, "Bullet list", onClick = vm::toggleBulletList, active = props?.listType == WordDocument.ListType.BULLET, enabled = enabled)
            ToolbarButton(KernIcons.NumberedList, "Numbered list", onClick = vm::toggleNumberedList, active = props?.listType == WordDocument.ListType.NUMBER, enabled = enabled)
            ToolbarButton(KernIcons.IndentIncrease, "Increase indent", onClick = vm::increaseIndent, enabled = enabled)
            ToolbarButton(KernIcons.IndentDecrease, "Decrease indent", onClick = vm::decreaseIndent, enabled = enabled)
        }
    }'''
source = source[:start] + new + source[end:]
path.write_text(source)
PY

grep -q 'private fun WordRibbonGroup' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'WordRibbonGroup("Riwayat")' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'WordRibbonGroup("Huruf")' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'WordRibbonGroup("Paragraf")' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
echo "Applied functional Writer ribbon groups for wide workspaces."

# Fourth adaptive-layout increment: organize the existing Sheets actions into
# named ribbon groups on wide windows. Phone controls remain a compact strip.
python3 - "$UPSTREAM/src/shared/ui/GridEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()

helper = '''@Composable
private fun GridRibbonGroup(
    title: String,
    content: @Composable () -> Unit,
) {
    val wideWorkspace = LocalConfiguration.current.screenWidthDp >= 600
    if (wideWorkspace) {
        Column(
            modifier = Modifier
                .clip(RoundedCornerShape(KernRadius.innerSmall))
                .background(KernTheme.colors.sunken.copy(alpha = 0.42f))
                .padding(horizontal = 5.dp, vertical = 3.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(2.dp),
        ) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(1.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) { content() }
            Text(title, style = KernType.meta, color = KernTheme.colors.textMid)
        }
    } else {
        content()
    }
}

'''
marker = "@OptIn(ExperimentalMaterial3Api::class)\n@Composable\nfun GridEditorScreen("
if source.count(marker) != 1:
    raise SystemExit("GridEditorScreen: cannot locate unique composable declaration")
if "private fun GridRibbonGroup(" not in source:
    source = source.replace(marker, helper + marker, 1)

replacement = '''EditorToolbar {
                        GridRibbonGroup("Riwayat") {
                            ToolbarButton(KernIcons.Undo, "Urungkan", onClick = {}, enabled = false)
                            ToolbarButton(KernIcons.Redo, "Ulangi", onClick = {}, enabled = false)
                        }
                        GridRibbonGroup("Sisipkan") {
                            ToolbarButton(KernIcons.Plus, "Sisipkan baris", onClick = onAddRow, label = "Baris")
                            ToolbarButton(KernIcons.Plus, "Sisipkan kolom", onClick = onAddColumn, label = "Kolom")
                        }
                        GridRibbonGroup("Data") {
                            ToolbarButton(KernIcons.Sort, "Urutkan", onClick = {}, enabled = false)
                            ToolbarButton(KernIcons.Filter, "Filter", onClick = {}, enabled = false)
                        }
                    }'''

# Replace each existing EditorToolbar block with brace-aware extraction. There
# are two copies after the earlier narrow/wide placement patch.
occurrences = []
cursor = 0
while True:
    start = source.find("EditorToolbar {", cursor)
    if start < 0:
        break
    open_brace = source.find("{", start)
    depth = 0
    end = None
    for i in range(open_brace, len(source)):
        if source[i] == "{":
            depth += 1
        elif source[i] == "}":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
    if end is None:
        raise SystemExit("GridEditorScreen: unmatched EditorToolbar braces")
    line_start = source.rfind("\\n", 0, start) + 1
    indent = source[line_start:start]
    occurrences.append((start, end, indent))
    cursor = end

if len(occurrences) != 2:
    raise SystemExit(f"GridEditorScreen: expected two responsive toolbar copies, found {len(occurrences)}")

for start, end, indent in reversed(occurrences):
    block = replacement.replace("\\n", "\\n" + indent)
    source = source[:start] + block + source[end:]

if source.count('GridRibbonGroup("Riwayat")') != 2:
    raise SystemExit("GridEditorScreen: ribbon group insertion count mismatch")
if source.count('GridRibbonGroup("Sisipkan")') != 2:
    raise SystemExit("GridEditorScreen: insert group insertion count mismatch")
path.write_text(source)
PY

grep -q 'private fun GridRibbonGroup' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
grep -q 'GridRibbonGroup("Sisipkan")' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
echo "Applied functional Sheets ribbon groups for wide workspaces."

# Fifth increment: implement real cell-edit Undo/Redo in the spreadsheet ViewModel.
# Structural operations are deliberately not wired to these history buttons yet.
python3 - "$UPSTREAM/src/editors/excel/ExcelEditorViewModel.kt" "$UPSTREAM/src/editors/excel/ExcelEditorScreen.kt" "$UPSTREAM/src/shared/ui/GridEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

vm_path, screen_path, grid_path = map(Path, sys.argv[1:])
vm = vm_path.read_text()

anchor = "    private val edits = mutableMapOf<Triple<Int, Int, Int>, String>()"
history = '''
    private data class CellHistory(
        val ref: CellRef,
        val beforeValue: String,
        val afterValue: String,
        val beforeEdit: String?,
        val beforeWasFormula: Boolean,
    )

    private val undoStack = ArrayDeque<CellHistory>()
    private val redoStack = ArrayDeque<CellHistory>()
    var canUndo by mutableStateOf(false)
        private set
    var canRedo by mutableStateOf(false)
        private set

    private fun updateHistoryFlags() {
        canUndo = undoStack.isNotEmpty()
        canRedo = redoStack.isNotEmpty()
    }

    private fun applyCellValue(ref: CellRef, value: String, editValue: String?, isFormula: Boolean) {
        val row = sheetGrids.getOrNull(ref.sheet)?.getOrNull(ref.row) ?: return
        if (ref.col !in row.indices) return
        row[ref.col] = value
        val key = Triple(ref.sheet, ref.row, ref.col)
        if (editValue == null) edits.remove(key) else edits[key] = editValue
        formulaCells.getOrNull(ref.sheet)?.let { cells ->
            if (isFormula) cells.add(ref.row to ref.col) else cells.remove(ref.row to ref.col)
        }
        dirty = true
    }

    fun undo() {
        val item = undoStack.removeLastOrNull() ?: return
        redoStack.addLast(item)
        applyCellValue(item.ref, item.beforeValue, item.beforeEdit, item.beforeWasFormula)
        updateHistoryFlags()
    }

    fun redo() {
        val item = redoStack.removeLastOrNull() ?: return
        undoStack.addLast(item)
        applyCellValue(item.ref, item.afterValue, item.afterValue, false)
        updateHistoryFlags()
    }
'''
if vm.count(anchor)!=1:
    raise SystemExit("Excel ViewModel: edit map anchor not unique")
vm=vm.replace(anchor,anchor+history,1)

old_set='''    private fun setCell(ref: CellRef, value: String) {
        val row = sheetGrids.getOrNull(ref.sheet)?.getOrNull(ref.row) ?: return
        if (ref.col !in row.indices || row[ref.col] == value) return
        row[ref.col] = value
        edits[Triple(ref.sheet, ref.row, ref.col)] = value
        formulaCells.getOrNull(ref.sheet)?.remove(ref.row to ref.col)
        dirty = true
    }'''
new_set='''    private fun setCell(ref: CellRef, value: String) {
        val row = sheetGrids.getOrNull(ref.sheet)?.getOrNull(ref.row) ?: return
        if (ref.col !in row.indices || row[ref.col] == value) return
        val key = Triple(ref.sheet, ref.row, ref.col)
        val beforeValue = row[ref.col]
        val beforeEdit = edits[key]
        val beforeWasFormula = isFormula(ref)
        undoStack.addLast(CellHistory(ref, beforeValue, value, beforeEdit, beforeWasFormula))
        while (undoStack.size > 100) undoStack.removeFirst()
        redoStack.clear()
        applyCellValue(ref, value, value, false)
        updateHistoryFlags()
    }'''
if vm.count(old_set)!=1:
    raise SystemExit("Excel ViewModel: setCell implementation mismatch")
vm=vm.replace(old_set,new_set,1)
vm_path.write_text(vm)

screen=screen_path.read_text()
if "onUndo = vm::undo" not in screen:
    marker="        onAddColumn = vm::addColumn,"
    if screen.count(marker)!=1: raise SystemExit("Excel screen: cannot locate add-column callback")
    screen=screen.replace(marker,marker+'''
        onUndo = vm::undo,
        canUndo = vm.canUndo,
        onRedo = vm::redo,
        canRedo = vm.canRedo,''',1)
screen_path.write_text(screen)

grid=grid_path.read_text()
marker="    onAddColumn: () -> Unit,"
if grid.count(marker)!=1: raise SystemExit("Grid screen: cannot locate add-column parameter")
grid=grid.replace(marker,marker+'''
    onUndo: () -> Unit = {},
    canUndo: Boolean = false,
    onRedo: () -> Unit = {},
    canRedo: Boolean = false,''',1)
grid=grid.replace('ToolbarButton(KernIcons.Undo, "Urungkan", onClick = {}, enabled = false)',
                  'ToolbarButton(KernIcons.Undo, "Urungkan", onClick = onUndo, enabled = canUndo)')
grid=grid.replace('ToolbarButton(KernIcons.Redo, "Ulangi", onClick = {}, enabled = false)',
                  'ToolbarButton(KernIcons.Redo, "Ulangi", onClick = onRedo, enabled = canRedo)')
grid_path.write_text(grid)
PY

grep -q 'fun undo()' "$UPSTREAM/src/editors/excel/ExcelEditorViewModel.kt"
grep -q 'onUndo = vm::undo' "$UPSTREAM/src/editors/excel/ExcelEditorScreen.kt"
grep -q 'onClick = onUndo, enabled = canUndo' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
echo "Implemented spreadsheet cell-edit Undo/Redo and connected ribbon actions."




# Sixth increment: give spreadsheet canvases a clean white, thin-gridline
# appearance and use the document format hue (Excel green) for selection,
# formula reference, caret, and save-state accents instead of the global brand.
python3 - "$UPSTREAM/src/shared/ui/GridEditorScreen.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()

def replace_once(old: str, new: str, label: str) -> None:
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"Grid theme: expected one {label}, found {count}")
    source = source.replace(old, new, 1)

# Column and row headers remain neutral; only the active header gets a soft
# green/format tint. Grid cells remain white with the existing hairline border.
replace_once(
    '.background(if (selected) colors.accentSoft else colors.sunken)',
    '.background(if (selected) hue.copy(alpha = if (colors.dark) 0.20f else 0.12f) else colors.sunken)',
    "selected header background",
)
replace_once(
    'color = if (selected) colors.accent else colors.textMid,',
    'color = if (selected) hue else colors.textMid,',
    "selected header text",
)
replace_once(
    'selected -> colors.accentSoft',
    'selected -> hue.copy(alpha = if (colors.dark) 0.20f else 0.12f)',
    "selected cell background",
)
replace_once(
    '.border(width = if (selected) 2.dp else 0.5.dp, color = if (selected) colors.accent else colors.borderSoft)',
    '.border(width = if (selected) 2.dp else 0.5.dp, color = if (selected) hue else colors.borderSoft)',
    "selected cell outline",
)

# Keep the formula/name bar white and make its reference label and insertion
# caret use the spreadsheet's green identity.
start = source.index('private fun CellReferenceBar(')
end = source.index('\n@Composable', start + 1)
bar = source[start:end]
if bar.count('color = colors.accent') != 1:
    raise SystemExit("Grid theme: expected one formula reference accent")
bar = bar.replace('color = colors.accent', 'color = hue', 1)
if bar.count('SolidColor(colors.accent)') != 1:
    raise SystemExit("Grid theme: expected one formula caret accent")
bar = bar.replace('SolidColor(colors.accent)', 'SolidColor(hue)', 1)
source = source[:start] + bar + source[end:]

# The top status and save action should follow the active spreadsheet hue too.
start = source.index('fun GridEditorScreen(')
end = source.index('\n@Composable\nprivate fun SheetBar', start)
screen = source[start:end]
if screen.count('subtitleColor = if (dirty) KernTheme.colors.accent else null') != 1:
    raise SystemExit("Grid theme: expected one dirty subtitle accent")
screen = screen.replace(
    'subtitleColor = if (dirty) KernTheme.colors.accent else null',
    'subtitleColor = if (dirty) hue else null',
    1,
)
if screen.count('tint = if (dirty) KernTheme.colors.accent else null') != 1:
    raise SystemExit("Grid theme: expected one save button accent")
screen = screen.replace(
    'tint = if (dirty) KernTheme.colors.accent else null',
    'tint = if (dirty) hue else null',
    1,
)
source = source[:start] + screen + source[end:]

path.write_text(source)
PY

grep -q 'selected -> hue.copy(alpha = if (colors.dark) 0.20f else 0.12f)' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
grep -q 'color = if (selected) hue else colors.textMid' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
grep -q 'SolidColor(hue)' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
grep -q 'subtitleColor = if (dirty) hue else null' "$UPSTREAM/src/shared/ui/GridEditorScreen.kt"
echo "Applied minimalist light spreadsheet canvas and green format accents."


# Seventh increment: Writer document canvas and action bar. Preserve the existing
# rich-text editing engine while giving the page a centered A4-width paper surface,
# visible margins, and a compact top action bar with real document sharing.
python3 - "$UPSTREAM/src/editors/word/WordEditorScreen.kt" "$UPSTREAM/src/editors/word/WordEditorViewModel.kt" <<'PY'
from pathlib import Path
import sys

screen_path, vm_path = map(Path, sys.argv[1:])
screen = screen_path.read_text()
vm = vm_path.read_text()

def add_import(source: str, anchor: str, line: str, label: str) -> str:
    if line in source:
        return source
    if source.count(anchor) != 1:
        raise SystemExit(f"Writer UI: cannot locate {label} import anchor")
    return source.replace(anchor, anchor + line + "\n", 1)

# Screen imports and local state for the two actual canvas modes.
screen = add_import(screen, "import androidx.compose.foundation.layout.width\n",
                    "import androidx.compose.foundation.layout.widthIn", "widthIn")
screen = add_import(screen, "import androidx.compose.material3.Text\n",
                    "import androidx.compose.material3.DropdownMenu", "DropdownMenu")
screen = add_import(screen, "import androidx.compose.material3.DropdownMenu\n",
                    "import androidx.compose.material3.DropdownMenuItem", "DropdownMenuItem")
screen = add_import(screen, "import androidx.compose.ui.unit.TextUnit\n",
                    "import androidx.compose.ui.unit.Dp", "Dp")
screen = add_import(screen, "import androidx.compose.ui.unit.sp\n",
                    "import androidx.compose.ui.platform.LocalContext", "LocalContext")

anchor = '    var showAlign by remember { mutableStateOf(false) }\n'
if screen.count(anchor) != 1:
    raise SystemExit("Writer UI: cannot locate alignment sheet state")
screen = screen.replace(anchor, anchor + '''    var printLayout by remember { mutableStateOf(true) }
    var mobileView by remember { mutableStateOf(false) }
    var showMoreActions by remember { mutableStateOf(false) }
    val context = LocalContext.current
''', 1)

anchor = '''        find = vm,
        toolbar = {
'''
replacement = '''        find = vm,
        extraActions = {
            KernIconButton(KernIcons.Undo, "Undo", onClick = vm::undo, enabled = vm.canUndo)
            KernIconButton(KernIcons.Redo, "Redo", onClick = vm::redo, enabled = vm.canRedo)
            KernIconButton(
                KernIcons.Page,
                "Print Layout",
                onClick = { printLayout = true; mobileView = false },
                active = printLayout,
            )
            KernIconButton(
                KernIcons.Grid,
                "Mobile View",
                onClick = { mobileView = true; printLayout = false },
                active = mobileView,
            )
            KernIconButton(KernIcons.Share, "Share", onClick = { vm.share(context) })
            Box {
                KernIconButton(KernIcons.More, "More actions", onClick = { showMoreActions = true })
                DropdownMenu(
                    expanded = showMoreActions,
                    onDismissRequest = { showMoreActions = false },
                ) {
                    DropdownMenuItem(
                        text = { Text("Print Layout") },
                        onClick = { printLayout = true; mobileView = false; showMoreActions = false },
                    )
                    DropdownMenuItem(
                        text = { Text("Mobile View") },
                        onClick = { mobileView = true; printLayout = false; showMoreActions = false },
                    )
                    DropdownMenuItem(
                        text = { Text("Share document") },
                        onClick = { showMoreActions = false; vm.share(context) },
                    )
                }
            }
        },
        toolbar = {
'''
if screen.count(anchor) != 1:
    raise SystemExit("Writer UI: cannot locate EditorChrome action slot")
screen = screen.replace(anchor, replacement, 1)

screen = screen.replace(
    'WordPage(vm, hue, modifier.fillMaxSize())',
    'WordPage(vm, hue, printLayout && !mobileView, modifier.fillMaxSize())',
    1,
)
if screen.count('WordPage(vm, hue, printLayout && !mobileView') != 1:
    raise SystemExit("Writer UI: failed to pass page layout mode")

# Constrain the white page to A4's approximate 595dp width in Print Layout.
# Mobile View uses the full available width while preserving editable margins.
screen = screen.replace(
    'private fun WordPage(vm: WordEditorViewModel, hue: Color, modifier: Modifier) {',
    'private fun WordPage(vm: WordEditorViewModel, hue: Color, printLayout: Boolean, modifier: Modifier) {',
    1,
)
old = '''            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 18.dp, vertical = 16.dp),
'''
new = '''            modifier = Modifier
                .widthIn(max = if (printLayout) 595.dp else Dp.Infinity)
                .fillMaxSize()
                .align(Alignment.CenterHorizontally)
                .background(if (colors.dark) colors.raised else Color.White)
                .padding(horizontal = if (printLayout) 0.dp else 8.dp, vertical = 16.dp),
'''
if screen.count(old) != 1:
    raise SystemExit("Writer UI: expected one Word page LazyColumn modifier")
screen = screen.replace(old, new, 1)
# Print Layout retains visible paper margins; Mobile View reduces side padding.
screen = screen.replace(
    '.padding(horizontal = 26.dp),',
    '.padding(horizontal = if (printLayout) 26.dp else 14.dp),',
)
screen = screen.replace(
    '.padding(top = 28.dp, start = 26.dp, end = 26.dp),',
    '.padding(top = 28.dp, start = if (printLayout) 26.dp else 14.dp, end = if (printLayout) 26.dp else 14.dp),',
)
screen = screen.replace(
    '.padding(bottom = 28.dp, start = 26.dp, end = 26.dp),',
    '.padding(bottom = 28.dp, start = if (printLayout) 26.dp else 14.dp, end = if (printLayout) 26.dp else 14.dp),',
)
screen_path.write_text(screen)

# Share the currently opened document through Android's native share sheet.
vm = add_import(vm, "import android.app.Application\n",
                "import android.content.Context", "Context")
vm = add_import(vm, "import android.content.Context\n",
                "import android.content.Intent", "Intent")
anchor = "    fun start(routeArgument: String?) {\n"
if vm.count(anchor) != 1:
    raise SystemExit("Writer UI: cannot locate ViewModel start method")
share_method = '''    fun share(context: Context) {
        val current = uri ?: return
        val send = Intent(Intent.ACTION_SEND).apply {
            type = context.contentResolver.getType(current)
                ?: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            putExtra(Intent.EXTRA_STREAM, current)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        context.startActivity(Intent.createChooser(send, "Bagikan dokumen"))
    }

'''
vm = vm.replace(anchor, share_method + anchor, 1)
vm_path.write_text(vm)
PY

grep -q 'WordPage(vm, hue, printLayout && !mobileView' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'widthIn(max = if (printLayout) 595.dp else Dp.Infinity)' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'KernIconButton(KernIcons.Share, "Share", onClick = { vm.share(context) })' "$UPSTREAM/src/editors/word/WordEditorScreen.kt"
grep -q 'fun share(context: Context)' "$UPSTREAM/src/editors/word/WordEditorViewModel.kt"
echo "Applied Writer A4 paper canvas, mobile/print layout modes, and native share action."
