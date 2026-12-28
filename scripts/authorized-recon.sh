#!/usr/bin/env bash
set -Eeuo pipefail

usage(){ echo "Usage: $0 --scope FILE --stage passive|web|ports [--execute]"; }
die(){ echo "ERROR: $*" >&2; exit 2; }

scope=""; stage=""; execute=0
while (($#)); do
  case "$1" in
    --scope) (($# >= 2)) || die "--scope needs a file"; scope=$2; shift 2;;
    --stage) (($# >= 2)) || die "--stage needs a value"; stage=$2; shift 2;;
    --execute) execute=1; shift;;
    -h|--help) usage; exit 0;;
    *) die "unknown argument: $1";;
  esac
done
[[ -f "$scope" ]] || die "scope file not found"
[[ "$stage" =~ ^(passive|web|ports)$ ]] || die "invalid stage"

TARGET="" AUTHORIZATION_REF="" WINDOW_END_UTC="" MAX_RATE="" CONTACT="" OUTPUT_DIR=""
while IFS='=' read -r key value; do
  [[ -z "$key" || "$key" == \#* ]] && continue
  case "$key" in
    TARGET) TARGET=$value;; AUTHORIZATION_REF) AUTHORIZATION_REF=$value;;
    WINDOW_END_UTC) WINDOW_END_UTC=$value;; MAX_RATE) MAX_RATE=$value;;
    CONTACT) CONTACT=$value;; OUTPUT_DIR) OUTPUT_DIR=$value;;
    *) die "unknown scope key: $key";;
  esac
done < "$scope"

[[ "$TARGET" =~ ^([A-Za-z0-9][A-Za-z0-9.-]*|([0-9]{1,3}\.){3}[0-9]{1,3})$ ]] || die "TARGET must be one exact hostname or IPv4 address"
[[ -n "$AUTHORIZATION_REF" && -n "$WINDOW_END_UTC" && -n "$CONTACT" && -n "$OUTPUT_DIR" ]] || die "incomplete authorization scope"
[[ "$MAX_RATE" =~ ^[1-9][0-9]*$ ]] && ((MAX_RATE <= 10)) || die "MAX_RATE must be 1..10"
end_epoch=$(date -u -d "$WINDOW_END_UTC" +%s 2>/dev/null) || die "invalid WINDOW_END_UTC"
(( $(date -u +%s) < end_epoch )) || die "authorization window ended"
[[ "$OUTPUT_DIR" != /* && "$OUTPUT_DIR" != *".."* ]] || die "OUTPUT_DIR must be a safe relative path"

mkdir -p "$OUTPUT_DIR"
log="$OUTPUT_DIR/run-$(date -u +%Y%m%dT%H%M%SZ).log"
run(){
  printf 'CMD:' | tee -a "$log"
  printf ' %q' "$@" | tee -a "$log"
  echo | tee -a "$log"
  if ((execute)); then
    "$@" 2>&1 | tee -a "$log"
  fi
}

printf 'target=%s stage=%s authorization=%s mode=%s\n' "$TARGET" "$stage" "$AUTHORIZATION_REF" "$([[ $execute == 1 ]] && echo EXECUTE || echo DRY_RUN)" | tee -a "$log"
case "$stage" in
  passive)
    run dig +time=2 +tries=1 A "$TARGET"
    run curl --silent --show-error --head --max-time 8 --max-redirs 0 "https://$TARGET/"
    ;;
  web)
    run curl --silent --show-error --head --max-time 8 --max-redirs 0 -H 'User-Agent: authorized-security-review/1.0' "https://$TARGET/robots.txt"
    run curl --silent --show-error --head --max-time 8 --max-redirs 0 -H 'User-Agent: authorized-security-review/1.0' "https://$TARGET/.well-known/security.txt"
    ;;
  ports)
    command -v nmap >/dev/null || die "nmap missing"
    run nmap -n -Pn -T2 --max-retries 1 --host-timeout 2m -p 22,80,443,8080,8443 -- "$TARGET"
    ;;
esac

echo "Evidence log: $log"
