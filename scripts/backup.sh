#!/bin/sh
set -eu

BACKUP_DIR=/backups
MINIO_DIR=/minio-data
RET=${DB_BACKUP_RETENTION_PERIOD:-14}
DB_HOST=${POSTGRES_HOST:-db}
DB_PORT=${POSTGRES_PORT:-5432}
DB_USER=${POSTGRES_USER:-postgres}
DB_NAME=${POSTGRES_DB:-care}
export PGPASSWORD=${POSTGRES_PASSWORD:?POSTGRES_PASSWORD is required}

run_backup() {
  timestamp=$(date +%Y%m%d-%H%M%S)
  mkdir -p "$BACKUP_DIR"
  echo "[backup] $timestamp: dumping PostgreSQL"
  pg_dump -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -Fc \
    -f "$BACKUP_DIR/care-$timestamp.dump"

  if [ -d "$MINIO_DIR" ]; then
    echo "[backup] $timestamp: archiving MinIO files"
    tar -czf "$BACKUP_DIR/files-$timestamp.tar.gz" -C "$MINIO_DIR" . 2>/dev/null || true
  fi

  find "$BACKUP_DIR" -name 'care-*.dump' -mtime +"$RET" -delete 2>/dev/null || true
  find "$BACKUP_DIR" -name 'files-*.tar.gz' -mtime +"$RET" -delete 2>/dev/null || true
  echo "[backup] complete; retention is ${RET} days"
}

echo "[backup] sidecar started; backups are stored in /backups"
while :; do
  run_backup || echo "[backup] FAILED; retrying at the next interval"
  sleep 86400
done
