#!/usr/bin/env bash
# Updates Formula/missionbase.rb with version and SHA-256 hashes from a release checksums.txt.
# Usage: ./scripts/update-formula.sh <version-without-v> <path-to-checksums.txt>
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <version> <checksums.txt>" >&2
  exit 2
fi

VERSION="${1#v}"
CHECKSUMS="$2"
FORMULA="$(cd "$(dirname "$0")/.." && pwd)/Formula/missionbase.rb"

lookup_sha() {
  local asset="$1"
  local sha
  sha="$(awk -v target="$asset" '{
    name = $2
    sub(/^\*/, "", name)
    sub(/^.*\//, "", name)
    if (name == target) { print tolower($1); exit }
  }' "$CHECKSUMS")"
  if [[ -z "$sha" ]]; then
    echo "Missing checksum for $asset in $CHECKSUMS" >&2
    exit 1
  fi
  echo "$sha"
}

DARWIN_ARM64="$(lookup_sha missionbase-agent-darwin-arm64)"
DARWIN_AMD64="$(lookup_sha missionbase-agent-darwin-amd64)"
LINUX_ARM64="$(lookup_sha missionbase-agent-linux-arm64)"
LINUX_AMD64="$(lookup_sha missionbase-agent-linux-amd64)"
RUNNER_SHA="$(lookup_sha missionbase-runner)"

python3 - "$FORMULA" "$VERSION" "$DARWIN_ARM64" "$DARWIN_AMD64" "$LINUX_ARM64" "$LINUX_AMD64" "$RUNNER_SHA" <<'PY'
import pathlib, re, sys
formula, ver, d_arm, d_amd, l_arm, l_amd, r_sha = sys.argv[1:]
text = pathlib.Path(formula).read_text()
text = re.sub(r'version "[^"]+"', f'version "{ver}"', text, count=1)
text = re.sub(r'(releases/download/v)[^/]+(/missionbase-runner")', rf'\g<1>{ver}\g<2>', text)
replacements = [
    (r'(missionbase-agent-darwin-arm64"\n\s+sha256 ")[^"]+"', rf'\g<1>{d_arm}"'),
    (r'(missionbase-agent-darwin-amd64"\n\s+sha256 ")[^"]+"', rf'\g<1>{d_amd}"'),
    (r'(missionbase-agent-linux-arm64"\n\s+sha256 ")[^"]+"', rf'\g<1>{l_arm}"'),
    (r'(missionbase-agent-linux-amd64"\n\s+sha256 ")[^"]+"', rf'\g<1>{l_amd}"'),
    (r'(missionbase-runner"\n\s+sha256 ")[^"]+"', rf'\g<1>{r_sha}"'),
]
for pat, rep in replacements:
    text, n = re.subn(pat, rep, text, count=1)
    if n != 1:
        raise SystemExit(f"Failed to update pattern: {pat}")
pathlib.Path(formula).write_text(text)
print(f"Updated {formula} to v{ver}")
PY
