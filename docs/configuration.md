# Configuration

Configuration is no longer stored in one global `.env` file. It is split between two versioned templates and their local copies, created by `make init`:

```text
backend.env        # versioned backend template
frontend.env       # versioned frontend template
backend.env.local  # backend/runtime secrets and services
frontend.env.local # frontend build configuration
```

These files are ignored by Git through `*.env.local`. They must be created on each server and must never be committed.

## backend.env.local

This file is loaded by PostgreSQL, MinIO, the backend, the Celery workers, and the backup service. It also contains the variables Compose uses to interpolate the Traefik labels:

- `DOMAIN` and `ACME_EMAIL` for Traefik and Let's Encrypt;
- `BACKEND_IMAGE`, `POSTGRES_IMAGE`, `REDIS_IMAGE`, `MINIO_IMAGE`, and `NGINX_IMAGE`;
- `DJANGO_*`, `CSRF_TRUSTED_ORIGINS`, and `DATABASE_URL`;
- `POSTGRES_*`, `REDIS_URL`, and `CELERY_BROKER_URL`;
- `BUCKET_*` and the MinIO credentials;
- `CARE_BE_REPO`, `CARE_BE_REF`, and `CARE_SOURCE_DIR`;
- `BACKUP_DIR` and `DB_BACKUP_RETENTION_PERIOD`.

The `POSTGRES_PASSWORD` and `DATABASE_URL` values must stay consistent. The four values `BUCKET_KEY`, `BUCKET_SECRET`, `MINIO_ACCESS_KEY`, and `MINIO_SECRET_KEY` must also stay consistent.

## frontend.env.local

This file is loaded by the frontend service and by `scripts/build-images.sh`. CARE Frontend is a Vite application: its variables are embedded into the image at build time.

Main variables:

- `REACT_CARE_API_URL`: the public HTTPS URL of CARE, without the `/api` suffix;
- `REACT_CUSTOM_REMOTE_I18N_URL`: the public base URL for remote translations;
- `CARE_FE_REPO` and `CARE_FE_REF`: the frontend repository and Git ref;
- `FRONTEND_IMAGE`: the frontend image tag;
- `REACT_ALLOWED_LOCALES`: comma-separated locale codes available in the language selector;
- `REACT_DEFAULT_COUNTRY`: ISO 3166-1 alpha-2 country code used by the patient phone input;
- optional Vite settings supported by the CARE frontend.

For example, the local French configuration is:

```env
REACT_ALLOWED_LOCALES=fr,en
REACT_DEFAULT_COUNTRY=cd
```

The image build preserves frontend variables from `frontend.env.local`. It also
adds French to the upstream CARE frontend language registry when the selected
CARE ref does not declare it, and normalizes `REACT_DEFAULT_COUNTRY` to
uppercase before passing it to the phone input. Lowercase values such as `cd`
therefore work as expected and become `CD` in the generated frontend config.

After changing frontend variables, run `make build` (or `make local-build` for
HTTP development), restart the frontend, and force-refresh the browser so it
loads the new build-time configuration. Vite variables are embedded in the
static image and are not read from the browser at runtime.

The frontend appends `/<language>.json` to `REACT_CUSTOM_REMOTE_I18N_URL`. Keep the value as `https://care.example.com`, not `https://care.example.com/fr.json`; French translations are served by the Nginx service at `https://care.example.com/fr.json`.

After changing `REACT_CARE_API_URL` or another frontend variable, run `make build`, then `make up`.

## Mode local HTTP

For local testing without HTTPS or Let's Encrypt:

```sh
make local
```

Set `CARE_LOCAL_DOMAIN` and `CARE_LOCAL_PUBLIC_URL` in `backend.env.local`, for example:

```env
CARE_LOCAL_DOMAIN=care.local
CARE_LOCAL_PUBLIC_URL=http://care.local
```

Add `127.0.0.1 <CARE_LOCAL_DOMAIN>` to `/etc/hosts`, then open `CARE_LOCAL_PUBLIC_URL`. The `local` target uses `docker-compose.local.yml`, replaces the production TLS routes with HTTP routes, and rebuilds the frontend with `CARE_LOCAL_PUBLIC_URL`. The regular `make up` target remains unchanged for HTTPS deployments.

The patient login endpoint is available in local mode without an SMS provider.
Use a valid phone number with the configured country selector, request an OTP,
then enter `45612`, which is the development OTP generated when SMS delivery is
disabled. A production deployment must configure SMS delivery and must not rely
on this development OTP.

## Chargement par Makefile

The Makefile sources both files before calling Docker Compose. This is required so variables from `backend.env.local` are available when Compose interpolates the Traefik labels in `docker-compose.yml`.

```sh
make init
make config
make build
make up
```

To use different paths:

```sh
make \
  BACKEND_ENV_FILE=/etc/care/backend.env.local \
  FRONTEND_ENV_FILE=/etc/care/frontend.env.local \
  config
```

Compose then loads the same local files through `env_file`, making the variables available inside the containers.

## Rotation des secrets

1. Stop the affected services with `make down`.
2. Update the values in the local files.
3. When changing the PostgreSQL password, update `POSTGRES_PASSWORD` and `DATABASE_URL` together and follow the appropriate PostgreSQL procedure for an already initialized database.
4. For MinIO credential rotation, plan a bucket and credential migration: the initial credentials are persisted in the MinIO volume.
5. Run `make config`, then `make up`.

Changing `DJANGO_SECRET_KEY` invalidates existing sessions. The `backend.env` template uses a placeholder; the first `make config` or `make up` generates the local secret automatically.
