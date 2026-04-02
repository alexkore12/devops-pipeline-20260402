#!/usr/bin/env bash
# Volume backup with retention
set -euo pipefail
IFS=$'''
	'''
BACKUP_DIR="${BACKUP_DIR:-/tmp/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
mkdir -p "$BACKUP_DIR"
for vol in $(docker volume ls -q 2>/dev/null); do
    f="${BACKUP_DIR}/${vol}_$(date '+%Y%m%d_%H%M%S').tar.gz"
    docker run --rm -v "${vol}:/src" -v "${BACKUP_DIR}:/dest" alpine:latest         tar -czf "/dest/${vol}_$(date '+%Y%m%d_%H%M%S').tar.gz" -C /src . 2>/dev/null &&         echo "Backed up: $vol" || echo "Failed: $vol"
done
find "$BACKUP_DIR" -name "*.tar.gz" -mtime "+${RETENTION_DAYS}" -delete 2>/dev/null
echo "Done. Retention: ${RETENTION_DAYS} days"
