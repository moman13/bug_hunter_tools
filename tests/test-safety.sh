#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
future=$(date -u -d '+1 hour' +%Y-%m-%dT%H:%M:%SZ)
cat >"$tmp/scope.env" <<EOF
TARGET=localhost
AUTHORIZATION_REF=test-only
WINDOW_END_UTC=$future
MAX_RATE=1
CONTACT=test@example.invalid
OUTPUT_DIR=evidence/test
EOF
out=$(scripts/authorized-recon.sh --scope "$tmp/scope.env" --stage passive)
grep -q 'mode=DRY_RUN' <<<"$out"
grep -q 'CMD: dig' <<<"$out"
! grep -q '^127\.0\.0\.1' <<<"$out"

cp "$tmp/scope.env" "$tmp/bad.env"
printf '\nUNKNOWN=value\n' >>"$tmp/bad.env"
if scripts/authorized-recon.sh --scope "$tmp/bad.env" --stage passive >/dev/null 2>&1; then
  echo 'FAIL: unknown scope key accepted'; exit 1
fi

if scripts/authorized-recon.sh --scope "$tmp/scope.env" --stage exploit >/dev/null 2>&1; then
  echo 'FAIL: unsafe stage accepted'; exit 1
fi

# Legacy repository should currently trigger the static warning detector.
if scripts/repository-audit.sh . >/dev/null 2>&1; then
  echo 'FAIL: legacy risks were not detected'; exit 1
fi

echo 'PASS: dry-run, scope validation, stage gate, and legacy-risk detector'
