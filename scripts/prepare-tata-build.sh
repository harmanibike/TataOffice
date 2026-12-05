#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GRADLE_FILE="$ROOT/build.gradle.kts"
STRINGS_FILE="$ROOT/res/values/strings.xml"

test -f "$GRADLE_FILE"
test -f "$STRINGS_FILE"

# Keep the upstream Kotlin namespace intact for now; change only the installed
# Android application ID. This avoids breaking generated R references while
# the source is still consumed as a pinned upstream submodule.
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
    raise SystemExit("Could not safely locate exactly one applicationId declaration")
gradle.write_text(updated)

s = strings.read_text()
s = re.sub(r'(<string name="app_name">).*?(</string>)', r'\1Tata Office\2', s, count=1)
s = re.sub(r'(<string name="browser_title">).*?(</string>)', r'\1Tata Office\2', s, count=1)
strings.write_text(s)
PY

grep -q 'applicationId = "com.tata.office"' "$GRADLE_FILE"
grep -q '<string name="app_name">Tata Office</string>' "$STRINGS_FILE"
grep -q '<string name="browser_title">Tata Office</string>' "$STRINGS_FILE"
echo "Prepared Tata Office application ID and visible app labels."
