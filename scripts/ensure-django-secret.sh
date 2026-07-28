#!/bin/sh
set -eu

ENV_FILE=${1:?Usage: ensure-django-secret.sh BACKEND_ENV_FILE}
PLACEHOLDER=replace-with-a-long-random-secret

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing backend environment file: $ENV_FILE. Run 'make init'." >&2
  exit 1
fi

if ! grep -q "^DJANGO_SECRET_KEY=$PLACEHOLDER$" "$ENV_FILE"; then
  exit 0
fi

if command -v openssl >/dev/null 2>&1; then
  secret=$(openssl rand -hex 32)
else
  secret=$(od -An -N32 -tx1 /dev/urandom | tr -d ' \n')
fi

tmp_file="$ENV_FILE.tmp.$$"
trap 'rm -f "$tmp_file"' EXIT HUP INT TERM

sed "s|^DJANGO_SECRET_KEY=$PLACEHOLDER$|DJANGO_SECRET_KEY=$secret|" "$ENV_FILE" > "$tmp_file"
mv "$tmp_file" "$ENV_FILE"
trap - EXIT HUP INT TERM

echo "Generated DJANGO_SECRET_KEY in $ENV_FILE."