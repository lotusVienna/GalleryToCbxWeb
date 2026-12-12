# Deployment architecture update

## Two-command deployment standard

Both supported deployment targets use only the native Docker Compose commands for routine deployment and updates:

```bash
docker compose pull
docker compose up -d
```

No custom startup or deployment helper scripts are part of the deployment workflow.

## Standalone Linux defaults

- Default Compose pulls `lotusvienna/gallerytocbx-web:latest`; no local source build is required.
- Uses Docker named volumes for `/config` and `/staging`.
- Default port is `8781`; bind address and host port are configurable.
- No host filesystem directory and no CB Server network are mounted by default.

## iStoreOS integration

- `docker-compose.istoreos.yml` overlays the default Compose configuration.
- Set `COMPOSE_FILE=docker-compose.yml:docker-compose.istoreos.yml` in `.env`; Compose then loads the overlay automatically while preserving the same two commands.
- Set `GTB_BIND_ADDRESS` to the actual LAN bridge IP before first deployment.
- The overlay binds the existing host `config` and `staging` directories, mounts `/mnt` at `/host-mnt`, and joins the existing `comicbox_default` network.
- Existing `config/` and `staging/` contents must be preserved and writable by UID/GID `10002`.
- The iStoreOS overlay is not the default for new Linux installations.

## Service token terminology

The Settings UI uses the generic label “Service Access Token”. The current backend still has one shared token; per-service token issuance/revocation remains future work.

## First-run administrator setup (2026-12-12)

- Removed automatic temporary administrator password generation and all startup-log password output.
- A fresh installation now opens a first-run setup page in the browser. The administrator chooses and confirms a password (minimum 12 characters).
- The password is stored as a salted PBKDF2 hash in persistent configuration. Subsequent visits use the normal login screen.
- Existing installations with a previously initialized password remain on the existing authentication flow; legacy `MustChangePassword` state remains supported.
- Daily deployment remains exactly `docker compose pull` followed by `docker compose up -d`.
