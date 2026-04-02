#!/usr/bin/env bash
# Blue-green deployment script with rollback
set -euo pipefail
IFS=$'\n\t'

APP_NAME="${APP_NAME:-app}"
IMAGE="${IMAGE:-nginx:latest}"
PORT="${PORT:-8080}"
TIMEOUT="${TIMEOUT:-30}"

log() { printf "[%s] INFO: %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }
error() { printf "[%s] ERROR: %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }

wait_healthy() {
    local url="$1"; local timeout="$2"; local elapsed=0
    while [[ $elapsed -lt $timeout ]]; do
        if curl -sf "$url" > /dev/null 2>&1; then
            log "Service healthy: $url"; return 0;
        fi
        sleep 2; elapsed=$((elapsed + 2))
    done
    error "Health check timeout: $url"; return 1;
}

main() {
    log "Starting blue-green deployment: $APP_NAME | Image: $IMAGE"
    docker pull "$IMAGE" || { error "Failed to pull image"; exit 1; }
    docker stop "${APP_NAME}-green" 2>/dev/null || true
    docker rm "${APP_NAME}-green" 2>/dev/null || true
    docker run -d --name "${APP_NAME}-green" --restart unless-stopped -p "${PORT}:80" "$IMAGE"
    local check_port=$((PORT + 1))
    docker run -d --name "${APP_NAME}-green-check" -p "${check_port}:80" "$IMAGE"
    if wait_healthy "http://localhost:${check_port}" "$TIMEOUT"; then
        docker stop "${APP_NAME}-blue" 2>/dev/null || true
        docker rm "${APP_NAME}-blue" 2>/dev/null || true
        log "Deployment successful"
    else
        docker stop "${APP_NAME}-green-check" 2>/dev/null || true
        docker rm "${APP_NAME}-green-check" 2>/dev/null || true
        docker stop "${APP_NAME}-green" 2>/dev/null || true
        docker rm "${APP_NAME}-green" 2>/dev/null || true
        error "Deployment failed - rolled back"; exit 1
    fi
}
main "$@"
