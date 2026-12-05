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
