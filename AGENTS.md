# Agent guidance

## Project scope

This repository packages CARE for Docker-based deployment. It owns the Compose
stack, Traefik routing, deployment configuration, backup scripts, and French
translation endpoint; the CARE backend and frontend are maintained upstream.
Check `CARE_BE_REF` and `CARE_FE_REF` in the local environment files before
making claims about application behavior.

## Repository conventions

- Treat `docker-compose.yml` and its local/Dokploy overrides as the source of
  truth for services, networking, routing, and health checks.
- Treat `backend.env` and `frontend.env` as versioned templates. Do not add
  credentials or local values to them; `*.env.local` files contain
  machine-specific configuration and secrets.
- Keep operational documentation in `README.md` aligned with the Makefile,
  Compose files, environment templates, and scripts when changing deployment
  behavior.
- Shell scripts use POSIX `sh`; preserve their existing strict error handling
  and quoting conventions.
- Keep PostgreSQL, Redis, MinIO, backend, and Docker socket access private;
  only the intended reverse-proxy ports should be exposed.

## Safe workflow

- Prefer the documented Makefile targets over ad hoc Compose commands.
- Be aware that `make config` can generate and write `DJANGO_SECRET_KEY` to
  the backend environment file when its template placeholder is present.
- `make build` fetches the configured CARE refs and force-checks out and resets
  the clones under `CARE_SOURCE_DIR` (default: `sources/`). Do not run it if
  those directories may contain local changes that need to be kept.
- `make up`, `make down`, `make local`, and backup/restore commands affect
  running services or persistent data; inspect the environment and state
  before using them.
- Do not print, copy into tracked files, or expose values from local
  environment files, credentials, or backup contents.

## Validation

- Use `make help` to inspect available project commands.
- Use `make config` to validate Compose configuration only when local
  environment files are available and its secret-generation side effect is
  understood.
- For changes to shell scripts, run a POSIX shell syntax check on the changed
  script. For deployment changes, validate the Compose configuration and
  update the relevant operational documentation.
- This repository does not contain the CARE backend/frontend application
  tests; validate application-level behavior against the configured upstream
  source refs rather than assuming it from deployment configuration.
