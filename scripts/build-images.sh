#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BACKEND_ENV_FILE=${BACKEND_ENV_FILE:-"$ROOT_DIR/backend.env.local"}
FRONTEND_ENV_FILE=${FRONTEND_ENV_FILE:-"$ROOT_DIR/frontend.env.local"}

case "$BACKEND_ENV_FILE" in
  /*) ;;
  *) BACKEND_ENV_FILE="$ROOT_DIR/$BACKEND_ENV_FILE" ;;
esac

case "$FRONTEND_ENV_FILE" in
  /*) ;;
  *) FRONTEND_ENV_FILE="$ROOT_DIR/$FRONTEND_ENV_FILE" ;;
esac

for env_file in "$BACKEND_ENV_FILE" "$FRONTEND_ENV_FILE"; do
  if [ ! -f "$env_file" ]; then
    echo "Missing $env_file. Run 'make init' and set real values." >&2
    exit 1
  fi
done

set -a
. "$BACKEND_ENV_FILE"
. "$FRONTEND_ENV_FILE"
set +a

DOMAIN=${CARE_SERVER_DOMAIN:-${DOMAIN:?DOMAIN is required}}

: "${DOMAIN:?DOMAIN is required}"
: "${CARE_BE_REPO:?CARE_BE_REPO is required}"
: "${CARE_FE_REPO:?CARE_FE_REPO is required}"
: "${CARE_BE_REF:?CARE_BE_REF is required}"
: "${CARE_FE_REF:?CARE_FE_REF is required}"

case "$DOMAIN" in
  http://*|https://*|*/*)
    echo "DOMAIN must contain only a hostname, without scheme or path." >&2
    exit 1
    ;;
esac

SOURCE_DIR=${CARE_SOURCE_DIR:-"$ROOT_DIR/sources"}
BACKEND_DIR="$SOURCE_DIR/care"
FRONTEND_DIR="$SOURCE_DIR/care_fe"
BACKEND_IMAGE=${BACKEND_IMAGE:-care-server-backend:local}
FRONTEND_IMAGE=${FRONTEND_IMAGE:-care-server-frontend:local}
PUBLIC_URL=${CARE_SERVER_PUBLIC_URL:-"https://$DOMAIN"}

clone_or_update() {
  repo=$1
  directory=$2
  ref=$3

  if [ -d "$directory/.git" ]; then
    git -C "$directory" fetch --tags --prune origin
  else
    mkdir -p "$(dirname "$directory")"
    git clone "$repo" "$directory"
  fi

  git -C "$directory" fetch origin "$ref" || true
  git -C "$directory" checkout --force "$ref"
  git -C "$directory" reset --hard "origin/$ref" 2>/dev/null || true
}

echo "Updating CARE backend at $CARE_BE_REF"
clone_or_update "$CARE_BE_REPO" "$BACKEND_DIR" "$CARE_BE_REF"
echo "Updating CARE frontend at $CARE_FE_REF"
clone_or_update "$CARE_FE_REPO" "$FRONTEND_DIR" "$CARE_FE_REF"

frontend_i18n_file="$FRONTEND_DIR/src/i18n.ts"
if ! grep -q '  fr: "Français",' "$frontend_i18n_file"; then
  sed -i '/^export const LANGUAGES = {$/a\  fr: "Français",' "$frontend_i18n_file"
fi

frontend_config_file="$FRONTEND_DIR/care.config.ts"
if ! grep -q 'env.REACT_DEFAULT_COUNTRY || "IN").toUpperCase()' "$frontend_config_file"; then
  sed -i 's/(env.REACT_DEFAULT_COUNTRY || "IN") as CountryCode/(env.REACT_DEFAULT_COUNTRY || "IN").toUpperCase() as CountryCode/' "$frontend_config_file"
fi

backend_dockerfile="$BACKEND_DIR/docker/prod.Dockerfile"
if ! grep -q 'RUN pip install Faker==38.2.0' "$backend_dockerfile"; then
  sed -i '/RUN pipenv install --deploy --categories "packages"/a RUN pip install Faker==38.2.0' "$backend_dockerfile"
fi

frontend_env_file="$FRONTEND_DIR/.env.local"
awk '!/^(REACT_CARE_API_URL|REACT_CUSTOM_REMOTE_I18N_URL)=/' "$FRONTEND_ENV_FILE" > "$frontend_env_file"
printf 'REACT_CARE_API_URL=%s\n' "${CARE_SERVER_PUBLIC_URL:-${REACT_CARE_API_URL:-$PUBLIC_URL}}" >> "$frontend_env_file"
printf 'REACT_CUSTOM_REMOTE_I18N_URL=%s\n' "${CARE_SERVER_PUBLIC_URL:-${REACT_CUSTOM_REMOTE_I18N_URL:-$PUBLIC_URL}}" >> "$frontend_env_file"

echo "Building $BACKEND_IMAGE"
docker build \
  --file "$backend_dockerfile" \
  --tag "$BACKEND_IMAGE" \
  "$BACKEND_DIR"

echo "Building $FRONTEND_IMAGE"
docker build \
  --file "$FRONTEND_DIR/Dockerfile" \
  --tag "$FRONTEND_IMAGE" \
  "$FRONTEND_DIR"

echo "Images built successfully."
