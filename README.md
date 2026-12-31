# CARE Server

Standalone Docker deployment of CARE for a VPS, with Traefik as the reverse proxy and HTTPS termination.

This README is the Markdown deployment and workflow guide; an equivalent
[PDF](CARE-server-guide.pdf) is provided for offline use. Follow Installation,
Operations, Initial administration, then the three scenarios in order.

### CARE sign-in page

The screenshot below was captured from the locally running CARE frontend using
the configured `develop` refs. It shows the public sign-in page, not clinical
or patient data. This screenshot run did not start MinIO because the configured
Docker Hub image was unavailable and this environment could not pull it from
Quay; it is illustrative of the frontend, not a fully operational deployment.

![CARE sign-in page running locally](docs/assets/care-login.png)

## Architecture

The stack contains PostgreSQL, Redis, MinIO, the Django backend, Celery worker/beat, the frontend, Traefik, and a backup sidecar. Only Traefik ports `80` and `443` are published. Internal services communicate over the `care-server` Docker network.

Traefik routes the same domain to:

- `/api`, `/static`, `/ping`, `/health`, and `/admin` to the backend;
- `/patient-bucket` and `/facility-bucket` to MinIO;
- `/fr.json` to the dedicated Nginx translation service;
- all other routes to the frontend.

MinIO prefixes are not rewritten, so presigned S3 URLs remain valid.

## References and related projects

- [CARE backend](https://github.com/ohcnetwork/care): the Django API, database models, authentication, background jobs, and clinical domain logic used by this deployment.
- [CARE frontend](https://github.com/ohcnetwork/care_fe): the Vite/React user interface built by `scripts/build-images.sh` and served by the frontend container.
- [CARE Desktop](https://github.com/ohcnetwork/care_desktop): the desktop and CLI distribution for running the CARE stack on a local computer or clinic network. It is an alternative distribution to this VPS-oriented deployment, not a runtime dependency of `care_server`.
- [Open Healthcare Network](https://ohc.network): the organization and public-health technology initiative behind CARE.
- [Open Healthcare Network GitHub](https://github.com/ohcnetwork): source repositories, issue trackers, releases, and related projects.

This repository, `care_server`, provides the standalone VPS packaging around CARE: Docker Compose, Traefik routing, PostgreSQL, Redis, MinIO, backups, local HTTP development, and the remote French translation endpoint. The versions of the backend and frontend are selected independently through `CARE_BE_REF` and `CARE_FE_REF` in the local environment files. When troubleshooting application behavior, check the corresponding upstream CARE repository and ref before changing the deployment layer.

## Prerequisites

### Host operating system

- A supported 64-bit Linux distribution with a current kernel. Debian 12+, Ubuntu 22.04/24.04 LTS, or an equivalent server distribution is recommended.
- x86_64/amd64 is the reference platform. ARM64 can work when all selected images and CARE dependencies support it, but it is not the default deployment target.
- A dedicated VPS or server with permission to run Docker and create bind mounts and volumes.

### Required tools

Install and verify Docker Engine 24+, the Docker Compose plugin 2.20+ (`docker compose version`), GNU Make, Git, OpenSSL, and `curl`. Git fetches the CARE repositories, OpenSSL generates secrets, and `curl` checks health and application routes.

The Docker daemon must be running, and the deployment user must either be in the `docker` group or be allowed to invoke Docker. Docker Compose is the source of truth for the `!reset` and `!override` tags in `docker-compose.local.yml`; generic YAML validators in IDEs may report these tags as unknown.

### Network and DNS

- Production `A` and, where applicable, `AAAA` records must point the CARE hostname to the VPS before `make up`.
- Allow inbound TCP `80` and `443` for Traefik and Let's Encrypt HTTP-01 validation.
- Allow outbound HTTPS so Docker can pull images and the build script can fetch the CARE repositories.
- Do not expose PostgreSQL, Redis, MinIO, the backend, or the Docker socket publicly.

### Compute and storage

The minimum practical starting point is 2 vCPUs and 4 GB RAM. For production, 4 vCPUs and 8 GB RAM are recommended when PostgreSQL, Celery, image builds, and normal traffic share the VPS. Increase resources according to patient volume, concurrent users, background jobs, and file traffic.

Reserve at least 40 GB of SSD storage for the operating system, Docker layers, CARE images, PostgreSQL, Redis, MinIO data, and logs. Use 80 GB or more for a real deployment with uploaded files and backups. Storage grows with PostgreSQL data, MinIO objects, retained backup archives, and old Docker images. Monitor disk usage and configure `BACKUP_DIR` on a filesystem with enough free space.

Use reliable SSD-backed storage, regular filesystem backups or snapshots, and host time synchronization. Database and MinIO volumes must survive container recreation. Do not place production data on an ephemeral disk.

## Configuration

Configuration is split between two versioned templates and their local copies, created by `make init`:

```text
backend.env        # versioned backend template
frontend.env       # versioned frontend template
backend.env.local  # backend/runtime secrets and services
frontend.env.local # frontend build configuration
```

The `*.env.local` files are ignored by Git. Create them on each server and never commit them.

### Backend configuration

`backend.env.local` is loaded by PostgreSQL, MinIO, the backend, Celery, and the backup service. It also supplies variables used to interpolate Traefik labels.

Important variables include `DOMAIN`, `ACME_EMAIL`, image tags, `DJANGO_*`, `CSRF_TRUSTED_ORIGINS`, `DATABASE_URL`, `POSTGRES_*`, `REDIS_URL`, `CELERY_BROKER_URL`, `BUCKET_*`, MinIO credentials, `CARE_BE_REPO`, `CARE_BE_REF`, `CARE_SOURCE_DIR`, `BACKUP_DIR`, and `DB_BACKUP_RETENTION_PERIOD`.

Keep `POSTGRES_PASSWORD` and the password in `DATABASE_URL` consistent. Keep `BUCKET_KEY`, `BUCKET_SECRET`, `MINIO_ACCESS_KEY`, and `MINIO_SECRET_KEY` consistent as well. Initial MinIO credentials are persisted in its volume.

### Frontend configuration

`frontend.env.local` is loaded by the frontend service and by `scripts/build-images.sh`. CARE Frontend is a Vite application, so these variables are embedded into the static image at build time.

Important variables include `REACT_CARE_API_URL`, `REACT_CUSTOM_REMOTE_I18N_URL`, `CARE_FE_REPO`, `CARE_FE_REF`, `FRONTEND_IMAGE`, `REACT_ALLOWED_LOCALES`, and `REACT_DEFAULT_COUNTRY`.

Example:

```env
REACT_ALLOWED_LOCALES=fr,en
REACT_DEFAULT_COUNTRY=cd
```

The image build preserves frontend variables, adds French to the upstream CARE language registry when the selected ref does not declare it, and normalizes `REACT_DEFAULT_COUNTRY` to uppercase. Lowercase `cd` therefore becomes `CD` in the generated frontend configuration.

The frontend appends `/<language>.json` to `REACT_CUSTOM_REMOTE_I18N_URL`. Set the base URL to `https://care.example.com`, not to `https://care.example.com/fr.json`; Nginx serves French at the latter path.

After changing any frontend variable, run `make build` or `make local-build`, restart the frontend, and force-refresh the browser. Vite variables are not read from the browser at runtime.

## Installation

From this directory, initialize the local files:

```sh
make init
```

Update `backend.env.local` and `frontend.env.local` before starting:

Generate secrets with commands such as `openssl rand -hex 32`, or let `make config` generate `DJANGO_SECRET_KEY` when it still has the template value `replace-with-a-long-random-secret`. Existing secret values are left unchanged. Never commit `*.env.local` files.

Set `DOMAIN` to the public hostname and `ACME_EMAIL` to the certificate contact.
Replace the example hostname in `DJANGO_ALLOWED_HOSTS`, `CSRF_TRUSTED_ORIGINS`,
`BUCKET_EXTERNAL_ENDPOINT`, `REACT_CARE_API_URL`, and
`REACT_CUSTOM_REMOTE_I18N_URL` with the correct hostname or HTTPS origin as
appropriate. Replace all placeholder database and MinIO credentials, keeping
the paired values described above in sync. Set `DJANGO_DEBUG=False` for
production, review the source refs and optional SMS/email settings for the
chosen CARE version, and restrict local environment files to authorized users.
The Makefile sources these files as shell files; values must use valid shell
syntax. Do not use the development OTP in production.

Build and start the stack:

```sh
make config
make build
make up
make ps
```

### Local HTTP mode

To test without HTTPS or Let's Encrypt, first configure the local hostname and
URL in `backend.env.local`:

```env
CARE_LOCAL_DOMAIN=care.local
CARE_LOCAL_PUBLIC_URL=http://care.local
```

Add the configured hostname to `/etc/hosts` before opening the local URL:

```text
127.0.0.1 care.local
```

Then build and start the local stack:

```sh
make local
```

This mode uses `docker-compose.local.yml`, routes Traefik through HTTP only, and rebuilds the frontend with `CARE_LOCAL_PUBLIC_URL` as its API and remote translation base URL. The regular `make up` command remains the HTTPS deployment mode.

The patient login flow works locally without an SMS provider. Use a valid phone number, request an OTP, and enter `45612`, the development OTP generated when SMS delivery is disabled. Production must configure SMS delivery and must not rely on this development OTP.

The same operations are available through the Makefile:

```sh
make init
make build
make up
make ps
make logs
```

Run `make help` to see all targets. To use different paths, set `BACKEND_ENV_FILE` and `FRONTEND_ENV_FILE`.

For example, to keep local configuration outside the repository:

```sh
make \
	BACKEND_ENV_FILE=/etc/care/backend.env.local \
	FRONTEND_ENV_FILE=/etc/care/frontend.env.local \
	config
```

The backend applies migrations through `start.sh`. Create the first administrator account using the procedure for the CARE version in use:

```sh
make superuser
```

Open `https://$DOMAIN`. The first certificate may take a few seconds to be issued.

## Operations

```sh
# Follow proxy and backend logs
make logs-backend

# Validate the configuration without starting services
make config
make load-fixtures

# Redeploy after a build or an update
make up

# Set DOMAIN to the configured public hostname in this shell, then check routes
DOMAIN=care.example.com
curl -I "https://$DOMAIN/"
curl -I "https://$DOMAIN/health/"
curl -I "https://$DOMAIN/admin/"
curl -I "https://$DOMAIN/fr.json"
```

The domain must resolve before startup when using Let's Encrypt. The Traefik dashboard is disabled, and no PostgreSQL, Redis, backend, or MinIO port is exposed on the host.

Replace the example hostname above. Check `make ps` for running services and
healthy database, Redis, MinIO and backend; check `make logs-backend` for
migration or startup errors. Confirm that HTTPS has a valid certificate, the
frontend loads, `/health/` succeeds, `/admin/` responds, and `/fr.json` returns
the translation file. A redirect from an unauthenticated admin page is normal.
Inspect `make logs` for proxy, worker and backup errors, and verify a backup
exists. HTTP responses alone do not prove clinical workflows work.

## Initial administration

**Role:** system administrator, followed by a facility administrator.
**Prerequisites:** a healthy deployment, the superuser created above, and
approved facility, user and access details. Use test data for the first
verification; do not load development fixtures into production.

1. Open the frontend at `https://<DOMAIN>` and sign in with the superuser
   credentials. The Django administration page is at
   `https://<DOMAIN>/admin/` with the template's `DJANGO_ADMIN_URL=admin`.
   A custom admin path also needs matching proxy routing. Do not use Django
   admin as a substitute for clinical workflows.
2. In the application, create the healthcare facility with its required
   identifying and location details. Save it and open the new facility.
3. Create or assign individual staff accounts to the facility and grant the
   least privileges needed for facility administration, nursing, medical,
   laboratory and pharmacy work. Confirm each person can sign in and access
   only the appropriate facility and tasks.
4. Configure the facility's laboratory location/service and examination
   definitions, including appropriate LOINC codes, specimen requirements and
   result forms. Configure a pharmacy/inventory location, medication catalog,
   units and stock receipt process. Assign the laboratory and pharmacy staff to
   the relevant facility/location and grant the required permissions.
5. Confirm the facility and locations appear to the intended users, a test
   examination can be ordered, and the pharmacy can view its inventory. If a
   control, role, terminology, or form is absent, stop and configure or obtain
   it for the selected CARE version before using the corresponding scenario.

**Outcome:** a facility with authorized staff and prepared laboratory and
pharmacy workflows, subject to the feature checks below. Names of screens and
permissions depend on the selected backend/frontend refs and deployment
configuration; this repository does not provision these clinical settings.

## End-to-end workflows

The following are a practical workflow and acceptance checklist, **not a
guarantee that every step is implemented or configured** in a particular
deployment. This repository packages independently selected upstream CARE
backend and frontend refs; it does not contain their clinical implementation.
The templates select moving `develop` refs. Record and test the exact backend
and frontend commits together before production use. Labels, permissions and
available forms may differ.

For orientation, the upstream frontend snapshot
[`850077e`](https://github.com/ohcnetwork/care_fe/tree/850077e0c89c30ef59b6df4fec9d59183e4f4b2e)
contains a [location-specific service-request list](https://github.com/ohcnetwork/care_fe/blob/850077e0c89c30ef59b6df4fec9d59183e4f4b2e/src/pages/Facility/services/serviceRequests/ServiceRequestList.tsx),
[request and report workflow](https://github.com/ohcnetwork/care_fe/blob/850077e0c89c30ef59b6df4fec9d59183e4f4b2e/src/pages/Facility/services/serviceRequests/ServiceRequestShow.tsx),
and [pharmacy screens](https://github.com/ohcnetwork/care_fe/tree/850077e0c89c30ef59b6df4fec9d59183e4f4b2e/src/pages/Facility/services/pharmacy).
That snapshot is evidence of those screens, not a guarantee about the installed
version, terminology content, permissions, or stock accounting. If a step is
unavailable, use the facility's approved fallback and do not claim it was
completed electronically.

### A. Outpatient consultation and prescription

**Roles:** registration staff, nurse and physician.
**Prerequisites:** configured facility and staff; patient-search access;
encounter, vital-sign, diagnosis and prescription permissions and forms;
appropriate terminology content.

1. Registration staff search the patient registry using the available
   identifiers. Confirm identity before selecting a match. If no match exists,
   create a patient record with the required details and verify it was saved;
   do not create a duplicate.
2. The nurse opens the patient in the facility, starts an outpatient encounter,
   and uses the configured FHIR vital-sign form to record pulse and systolic and
   diastolic blood pressure with units. Save and reopen the encounter to verify
   the values.
3. The physician reviews the encounter and vitals, records observations with
   the appropriate SNOMED concepts, and records the diagnosis with the
   appropriate ICD-10 code where those code systems are available.
4. The physician creates and signs/issues the electronic prescription,
   including medication, dose, route, frequency and duration as appropriate.
   Verify it is visible in the encounter and available to the pharmacy.

**Expected outcome:** one patient record and an outpatient encounter containing
saved vitals, observations, diagnosis and prescription. The dedicated form,
SNOMED and ICD-10 selection, signing and central-registry scope are not
established by this deployment bundle; verify them in the installed version.
If the needed code or form is unavailable, do not substitute a different code
and claim compliance.

### B. Laboratory request and results

**Roles:** physician and laboratory technician; a permitted reviewer validates
the report according to local policy.
**Prerequisites:** scenario A's patient and encounter, an available examination
definition with the intended LOINC code, a laboratory location, result form and
appropriate access.

1. The physician opens the encounter and orders the examination as a service
   request, selecting the configured LOINC-coded examination and laboratory
   location. Confirm the request was saved and is active.
2. The technician opens the facility and laboratory location, then its
   **Service Requests** list. Filter for active requests and the patient or
   examination, and open the matching request. Check patient and specimen
   identifiers and collect/receive any required specimen.
3. Enter results in the available report/form and save them. The authorized
   reviewer checks and finalizes the report; complete the service request when
   permitted. In the referenced frontend snapshot, completion for a diagnostic
   request requires a finalized report, and pending reports block completion.
4. The physician reopens the patient's encounter or request and checks the
   finalized report. Refresh if necessary and verify the actual result and
   status, not merely the existence of the request.

**Expected outcome:** a completed request linked to a validated report visible
to the physician. Immediate automatic refresh/notification and LOINC catalog
availability are not guaranteed by this deployment; test them with the
installed refs. Escalate missing or delayed results through the facility's
approved process.

### C. Medication dispensing and inventory

**Roles:** inventory receiver and pharmacist.
**Prerequisites:** scenario A's issued prescription, configured pharmacy
location and medication catalog, stock receipt and dispensing permissions,
and a non-expired medication batch.

1. The inventory receiver records receipt into the pharmacy's inventory
   location, selecting the medication/product and entering the lot or batch
   number, expiration date, quantity and unit. Complete the receipt and reopen
   inventory to verify the batch and quantity.
2. The pharmacist opens the location's prescription queue, finds the patient
   and prescription, and checks the medication, dose, quantity, allergies,
   expiry and authorization under local policy.
3. Select the intended non-expired batch and quantity, record and complete the
   dispense, and verify the saved dispense against the prescription. Dispensing
   is distinct from recording a medication administration to a patient; do
   not represent a dispense as an administration.
4. Reopen or refresh inventory and compare the selected batch's quantity with
   the pre-dispense balance minus the dispensed quantity. Investigate any
   discrepancy before relying on the displayed stock.

**Expected outcome:** a traceable dispense and a correct remaining batch
balance. The referenced frontend contains dispense and inventory screens, but
this bundle does not establish that completing a dispense automatically
deducts that batch or updates stock in real time. Verify both with a test
transaction on the installed refs; until confirmed, reconcile stock using the
approved local process.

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

## Secret rotation

1. Stop the affected services with `make down`.
2. Update the local environment files.
3. When changing the PostgreSQL password, update `POSTGRES_PASSWORD` and `DATABASE_URL` together and follow the PostgreSQL procedure for an initialized database.
4. For MinIO credentials, plan a bucket and credential migration because the initial credentials are persisted in the volume.
5. Run `make config`, then `make up`.

Changing `DJANGO_SECRET_KEY` invalidates existing sessions.

## Security

Use HTTPS only, unique secrets, and a firewall that limits exposure to ports `80/443`. Do not publish the Docker socket, MinIO, PostgreSQL, Redis, or the backend. Keep the Traefik dashboard disabled unless it is deliberately secured. Review image updates and Git refs before rebuilding, and monitor authentication, backup, disk, and service health logs.