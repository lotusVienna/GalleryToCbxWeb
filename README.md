# GalleryToCbxWeb (GTB)

GTB is a standalone gallery downloader and CBX packager. The default Docker Compose deployment is designed for a fresh Linux host with Docker Engine and the Docker Compose plugin.

## Quick start — standalone Linux

```bash
docker compose pull
docker compose up -d
```

Open `http://SERVER-IP:8781` from a trusted LAN. On the first visit, GTB displays a one-time administrator setup page. Choose and confirm a password of at least 12 characters; no temporary password is generated or written to logs. After setup, the normal login page is used. The initial Service Access Token is generated automatically as a random value and only its salted hash is persisted; to obtain a usable token, sign in and rotate it in Settings. The newly generated token is shown only once.

### Persistence

The default Compose file uses Docker named volumes:

- `gtb_config`: authentication, settings and configuration.
- `gtb_staging`: downloaded files and temporary work.

These volumes survive container recreation and image upgrades. Do not run `docker compose down -v` unless you intentionally want to delete persistent GTB data.

### Network exposure

The default bind address is `0.0.0.0` on port `8781`. This makes the web UI reachable on host interfaces. Restrict access with the host firewall to trusted LAN clients. Do not expose port 8781 to the public Internet or put it behind a public tunnel without an additional access-control layer. To bind to one address, set `GTB_BIND_ADDRESS` in `.env`.

## Optional host-directory browsing

The standalone default intentionally does not mount the host's `/mnt` or other arbitrary host directories. If you want GTB to browse and write to a host directory, add an explicit bind mount and configure it as an allowed root. Example Compose override:

```yaml
services:
  gallerytocbx:
    environment:
      BROWSE_ROOTS: "/staging;/host-downloads"
      BROWSE_START_PATH: "/host-downloads"
    volumes:
      - /srv/downloads:/host-downloads:rw
```

Use only directories you intentionally authorize. GTB rejects paths outside configured roots and rejects symlink traversal. The application process runs as UID/GID `10002`; ensure the selected host directory is writable by that identity before enabling it.

## iStoreOS + CB Server integration

The iStoreOS deployment uses the same two native Docker Compose commands as standalone Linux. Before first deployment, set these values in `.env` (use the actual `br-lan` IPv4 address):

```dotenv
COMPOSE_FILE=docker-compose.yml:docker-compose.istoreos.yml
GTB_BIND_ADDRESS=192.168.100.1
GTB_PORT=8781
```

Keep the existing `config/` and `staging/` directories and their contents. They must be writable by container UID/GID `10002`. The overlay attaches GTB to the existing `comicbox_default` network and mounts `/mnt` at `/host-mnt`; the default download destination remains `/staging`.

From the directory containing the Compose files and `.env`, deploy or update with:

```bash
docker compose pull
docker compose up -d
```

Compose reads `COMPOSE_FILE` from `.env` and automatically loads the iStoreOS overlay. No custom deployment or startup script is required. The `/mnt` mount is read/write and grants broad filesystem access; keep this configuration limited to the intended iStoreOS host and do not expose the GTB management UI to the public Internet.

## Service Access Token

The Settings page calls this **Service Access Token** so it is not tied to CB Server. The current implementation maintains one shared service token. It is not a per-service token manager yet. Rotating it immediately invalidates the previous token; every connected service must be updated.

Service API requests use:

```http
X-GTB-Service-Token: <service-access-token>
```

The management web APIs require the HttpOnly login cookie. The `/api/v1/*` service APIs require the service token; the two authentication methods are not interchangeable.

## API v1

- `GET /api/v1/health`
- `GET /api/v1/info`
- `GET /api/v1/state`
- `POST /api/v1/jobs`
- `POST /api/v1/jobs/{id}/pause`
- `POST /api/v1/jobs/{id}/resume`
- `POST /api/v1/jobs/{id}/remove`
- `GET /api/v1/settings`
- `POST /api/v1/settings`

## Build and verification

The GitHub Actions workflow builds and publishes `lotusvienna/gallerytocbx-web:latest` for the default branch and tagged releases. A deployment can only `docker compose pull` the newly changed application after that image has been successfully published.

The source package must pass a .NET 8 build, container build, API tests, and iStoreOS acceptance tests before being treated as production-ready. No source-only or static check should be represented as a successful live deployment.


### iStoreOS directory browser

The iStoreOS Compose overlay authorizes two directory roots: `/staging` (default download location) and `/host-mnt` (the host `/mnt` bind mount). The directory picker shows both roots as navigation choices. On standalone Linux, `/host-mnt` is not shown unless it is explicitly mounted and added to `BROWSE_ROOTS`. Access is limited to configured roots; symbolic-link traversal is rejected.
