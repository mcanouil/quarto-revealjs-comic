#!/usr/bin/env bash
# Render the fixtures, check the `enabled` switch of the comic extension, and
# check how often a broken schema is reported: once under Quarto 1, and twice
# under q2 for a comic-revealjs document that uses a shortcode.
# Run from any directory: bash tests/run.sh
# Set QUARTO to another renderer command, for example "q2".
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p _extensions
rsync -a --delete ../_extensions/comic/ _extensions/comic/
QUARTO=${QUARTO:-quarto}
"${QUARTO}" render . --quiet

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
# Outside Reveal.js the result is empty: no callout and no placeholder.
check empty-result 'action-callout' 0
check empty-result 'boom-callout' 0
check empty-result '?bam\|?boom' 0
check enabled-filter 'speech-bubble' 1
check disabled-filter 'speech-bubble' 0

# A schema that cannot be read is reported once for each Lua state. Quarto 1
# runs the filter and the shortcodes in one state, q2 in separate ones.
broken=$(mktemp -d)
trap 'rm -rf "${broken}"' EXIT
mkdir -p "${broken}/_extensions"
cp -R ../_extensions/comic "${broken}/_extensions/comic"
printf 'options: [unclosed\n  enabled: {\n' >"${broken}/_extensions/comic/_schema.yml"
printf -- '---\ntitle: broken\n---\n\n## Slide {.speech}\n\n{{< bam "POW!" >}} and {{< boom "BOOM!" >}}\n' >"${broken}/shortcodes.qmd"
printf -- '---\ntitle: broken\nformat: comic-revealjs\n---\n\n## Slide {.speech}\n\nText.\n' >"${broken}/filter.qmd"
printf -- '---\ntitle: broken\nformat: comic-revealjs\n---\n\n## Slide {.speech}\n\n{{< bam "POW!" >}} and {{< boom "BOOM!" >}}\n' >"${broken}/both.qmd"

# `q2 --version` prints "q2 (quarto 2) 2.x.y"; Quarto 1 prints "1.x.y".
engine_two=0
version=$("${QUARTO}" --version 2>/dev/null || true)
if [[ "${version}" =~ (^|[[:space:]])2\. ]]; then
  engine_two=1
fi

check_reports() {
  local name=$1 expected=$2 count
  shift 2
  (cd "${broken}" && "${QUARTO}" render "$@" 2>&1 </dev/null) >"${broken}/${name}.log" || true
  count=$(grep -c 'Could not parse schema file' "${broken}/${name}.log" || true)
  if [ "${count}" != "${expected}" ]; then
    echo "FAIL broken schema ${name}: expected ${expected} report(s), found ${count}" >&2
    failures=$((failures + 1))
  else
    echo "ok   broken schema ${name} (${expected})"
  fi
}

check_reports shortcodes 1 shortcodes.qmd --to revealjs
check_reports filter 1 filter.qmd
# q2 runs the filter and the shortcodes in separate Lua states, so each reports.
check_reports both $((1 + engine_two)) both.qmd

exit "${failures}"
