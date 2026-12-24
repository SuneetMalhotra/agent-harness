#!/usr/bin/env bash
# Offline verification. Runs on a temporary copy, so the working tree is never changed.
# Checks: published artifacts untouched, types, web example, mobile replay, metrics tests, McNemar p-values.
# FROZEN_OK=1 skips the published-artifact check (only when the author has approved the data change).
set -uo pipefail
ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"; cd "$ROOT"
FROZEN=(results.json results-mobile.json paper.md paper.pdf 'chaos/*.json' audit visual-corpus/images eval)
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
fail=0
step() { # step "name" command...
  local name="$1"; shift
  if "$@" >"$TMP/log" 2>&1; then echo "PASS  $name"; else echo "FAIL  $name"; tail -25 "$TMP/log" | sed 's/^/      /'; fail=1; fi
}

frozen() {
  local base changed
  base="$(git merge-base HEAD origin/main)" || { echo "origin/main not found: run git fetch origin main"; return 1; }
  changed="$( { git diff --name-only "$base" -- "${FROZEN[@]}"; git ls-files -o --exclude-standard -- "${FROZEN[@]}"; } | sort -u)"
  [ -z "$changed" ] || { echo "published artifacts differ from origin/main:"; echo "$changed"; return 1; }
}
if [ "${FROZEN_OK:-}" = 1 ]; then echo "SKIP  published artifacts unchanged (FROZEN_OK=1)"; else step "published artifacts unchanged" frozen; fi

mkdir "$TMP/repo"
git ls-files -co --exclude-standard -z | while IFS= read -r -d '' f; do [ -e "$f" ] && printf '%s\0' "$f"; done \
  | tar --null -T - -cf - | tar -xf - -C "$TMP/repo"
cd "$TMP/repo"
cp results-mobile.json "$TMP/mobile-before.json"; cp results.json "$TMP/web-before.json"

step "npm ci" env PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm ci --no-audit --no-fund
step "type check" npm run -s lint
step "web example, mobile replay and schema checks" npm run -s reproduce:paper
same_mobile() { # everything except the recorded Node version must match
  node -e 'const fs=require("fs"),r=f=>{const o=JSON.parse(fs.readFileSync(f));delete o.metadata.nodeVersion;return o};
    require("assert").deepStrictEqual(r(process.argv[1]),r(process.argv[2]))' "$TMP/mobile-before.json" results-mobile.json
}
step "mobile replay matches the committed result" same_mobile
step "reproduce:paper leaves results.json alone" cmp "$TMP/web-before.json" results.json
step "healing metrics tests" node --test chaos/metrics.test.mjs
paired() {
  local out p; out="$(python3 chaos/paired_tests.py)" || return 1; echo "$out"
  for p in 8.554e-04 5.821e-11 3.815e-06; do grep -q "p=$p" <<<"$out" || { echo "missing p=$p (ARTIFACTS.md)"; return 1; }; done
}
step "McNemar p-values match ARTIFACTS.md" paired

[ $fail = 0 ] && echo "VERIFIED" || echo "NOT VERIFIED"
exit $fail
