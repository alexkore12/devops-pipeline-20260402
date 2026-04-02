#!/usr/bin/env bash
# Service health check with alerting
set -euo pipefail
IFS=$'''
	'''

RED='''[0;31m'''; GREEN='''[0;32m'''; NC='''[0m'''

check_http() {
    local name="$1"; local url="$2"
    if curl -sf --max-time 5 "$url" > /dev/null 2>&1; then
        printf "${GREEN}OK${NC} %s healthy
" "$name"; return 0
    else
        printf "${RED}FAIL${NC} %s DOWN
" "$name"; return 1
    fi
}

main() {
    echo "=== Health Check: $(date '+%Y-%m-%d %H:%M:%S') ==="
    failures=0
    check_http "nginx" "http://localhost:80" || ((failures++)) || true
    echo ""
    [[ $failures -gt 0 ]] && { echo "$failures service(s) DOWN"; exit 1; }
    echo "All services healthy"
}
main "$@"
