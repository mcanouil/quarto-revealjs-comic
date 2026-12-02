#!/usr/bin/env bash
# Render the fixtures and check the `enabled` switch of the comic extension.
# Run from any directory: bash tests/run.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p _extensions
rsync -a --delete ../_extensions/comic/ _extensions/comic/
quarto render . --quiet

failures=0
check() {
  local file=$1 pattern=$2 expected=$3 count
  count=$(grep -c "${pattern}" "_site/${file}.html" || true)
  if [ "${count}" != "${expected}" ]; then
    echo "FAIL ${file}: expected ${expected} match(es) of '${pattern}', found ${count}" >&2
    failures=$((failures + 1))
  else
    echo "ok   ${file} (${pattern})"
  fi
}

for context in block inline; do
  check "enabled-${context}" 'class="action-callout' 1
  check "enabled-${context}" 'class="boom-callout' 1
  check "disabled-${context}" 'action-callout' 0
  check "disabled-${context}" 'boom-callout' 0
  # A disabled shortcode leaves no placeholder behind.
  check "disabled-${context}" '?bam\|?boom' 0
done
check enabled-filter 'speech-bubble' 1
check disabled-filter 'speech-bubble' 0

exit "${failures}"
