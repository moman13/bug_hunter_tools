#!/usr/bin/env bash
set -Eeuo pipefail
root=${1:-.}
fail=0
check(){
  local label=$1 pattern=$2
  if grep -RInE --exclude-dir=.git -- "$pattern" "$root"; then
    echo "WARN: $label" >&2; fail=1
  fi
}
check 'possible embedded credential' '(apikey=|bot[0-9]{6,}:|ghp_[A-Za-z0-9]+|Cookie:.*session)'
check 'high-noise or brute-force command' '(masscan .*1-65535|brutespray|sqlmap .*--dbs|xargs -P ?([1-9][0-9]{2,}))'
check 'hard-coded external target' '(https?://([A-Za-z0-9-]+\.)+[A-Za-z]{2,}/FUZZ)'
exit "$fail"
