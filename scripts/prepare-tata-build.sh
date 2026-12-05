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

grep -q 'applicationId = "com.tata.office"' "$GRADLE_FILE"
grep -q '<string name="app_name">Tata Office</string>' "$STRINGS_FILE"
grep -q '<string name="browser_title">Tata Office</string>' "$STRINGS_FILE"
echo "Prepared Tata Office package ID and visible labels in $UPSTREAM."
