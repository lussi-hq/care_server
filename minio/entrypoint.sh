#!/bin/sh
set -eu

minio server /data --console-address ":9001" &
MINIO_PID=$!

until curl -sf http://localhost:9000/minio/health/ready >/dev/null 2>&1; do
  sleep 2
done

mc alias set local http://localhost:9000 "${MINIO_ACCESS_KEY:?MINIO_ACCESS_KEY is required}" "${MINIO_SECRET_KEY:?MINIO_SECRET_KEY is required}"
mc mb -p local/patient-bucket || true
mc mb -p local/facility-bucket || true
mc anonymous set public local/facility-bucket || true

echo "[minio] buckets ready"
wait "$MINIO_PID"
