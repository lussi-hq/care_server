# CARE Server

Standalone Docker deployment of CARE for a VPS, with Traefik as the reverse proxy and HTTPS termination.

## Architecture

The stack contains PostgreSQL, Redis, MinIO, the Django backend, Celery worker/beat, the frontend, Traefik, and a backup sidecar. Only Traefik ports `80` and `443` are published. Internal services communicate over the `care-server` Docker network.

Traefik routes the same domain to:

- `/api`, `/static`, `/ping`, `/health`, and `/admin` to the backend;
- `/patient-bucket` and `/facility-bucket` to MinIO;
- `/fr.json` to the dedicated Nginx translation service;
- all other routes to the frontend.

MinIO prefixes are not rewritten, so presigned S3 URLs remain valid.

The environment file split is documented in [docs/configuration.md](docs/configuration.md).

## Prerequisites

- A Linux VPS with Docker Engine and the Docker Compose plugin.
- A domain whose DNS record points to the VPS.
- TCP ports `80` and `443` accessible from the Internet for Let's Encrypt.
- At least 2 vCPUs, 4 GB of RAM, and enough disk space for PostgreSQL, files, and CARE images.

## Installation

From this directory, initialize the local files:

```sh
make init
```

Update `backend.env.local` and `frontend.env.local` before starting:


Generate secrets with, for example, `openssl rand -hex 32`. Never commit `*.env.local` files.

Build and start the stack:

```sh
make build
make up

If `DJANGO_SECRET_KEY` still has the template value `replace-with-a-long-random-secret`, `make config` generates a random local secret automatically. Existing secret values are left unchanged.
make ps
```

### Local HTTP mode

Use the local switch to test the stack without HTTPS or Let's Encrypt:

```sh
make local
```

Configure the local hostname and URL in `backend.env.local`:

```env
CARE_LOCAL_DOMAIN=care.local
CARE_LOCAL_PUBLIC_URL=http://care.local
```

Add the configured hostname to `/etc/hosts` before opening the local URL:

```text
127.0.0.1 care.local
```

This mode uses `docker-compose.local.yml`, routes Traefik through HTTP only, and rebuilds the frontend with `CARE_LOCAL_PUBLIC_URL` as its API and remote translation base URL. The regular `make up` command remains the HTTPS deployment mode.

The same operations are available through the Makefile:

```sh
make init
make build
make up
make ps
make logs
```

Run `make help` to see all targets. To use different paths, set `BACKEND_ENV_FILE` and `FRONTEND_ENV_FILE`.

The backend applies migrations through `start.sh`. Create the first administrator account using the procedure for the CARE version in use:

```sh
make shell
# then, inside the container: python manage.py createsuperuser
```

Open `https://$DOMAIN`. The first certificate may take a few seconds to be issued.

## Operations

```sh
# Follow proxy and backend logs
make logs-backend

# Validate the configuration without starting services
make config

# Redeploy after a build or an update
make up

# Check the main routes
curl -I "http://$DOMAIN/"
curl -I "https://$DOMAIN/health/"
curl -I "https://$DOMAIN/admin/"
curl -I "https://$DOMAIN/fr.json"
```

The domain must resolve before startup when using Let's Encrypt. The Traefik dashboard is disabled, and no PostgreSQL, Redis, backend, or MinIO port is exposed on the host.

## Updates

1. Choose and test the new refs in `backend.env.local` and `frontend.env.local`.
2. Run `make build`.
3. Run `make up`.
4. Check the backend logs, migrations, and HTTPS access.

The script force-checks out the refs specified in `sources/`. Previous local images remain available until explicitly removed.

## Backups and restore

The `backup` service creates a daily PostgreSQL dump and a MinIO volume archive in `${BACKUP_DIR:-./backups}`. Trigger an immediate backup with:

```sh
make backup-now
ls -lh "${BACKUP_DIR:-./backups}"
```

These files remain on the VPS. Copy them regularly to external storage or use encrypted volume snapshots. A local backup alone does not protect against VPS loss.

To restore PostgreSQL, temporarily stop the backend and workers, then use a PostgreSQL container compatible with the dump:

```sh
set -a
. ./backend.env.local
. ./frontend.env.local
set +a
docker compose stop backend celery-worker celery-beat
cat backups/care-YYYYMMDD-HHMMSS.dump | docker compose exec -T db pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists
# Restart services after verification
make up
```

Test this procedure on a copy before restoring production. Restoring MinIO files also requires stopping MinIO and extracting the archive into its volume.

## Security

Use HTTPS only, unique secrets, and a firewall that limits exposure to ports `80/443`. Do not publish the Docker socket, MinIO, or PostgreSQL. Rotating `DJANGO_SECRET_KEY` invalidates existing sessions. Initial MinIO credentials are persisted in the volume, so rotation requires a planned MinIO procedure and simultaneous updates to the CARE variables.