# GTB quick start

Requirements: Linux, Docker Engine, Docker Compose plugin.

## Standalone Linux

Use `docker-compose.yml` with the default settings:

```bash
docker compose pull
docker compose up -d
```

Open `http://<server-lan-ip>:8781`. On the very first visit, GTB displays the administrator setup page. Create your own password (at least 12 characters) and confirm it. No temporary password is generated, printed, or required. The password is stored as a salted password hash in persistent configuration. Later visits show the normal login page.

The Service Access Token is generated and stored as a hash during initialization. It can be rotated in Settings; a newly generated token is shown only once.

## iStoreOS

Use the same two commands. Before the first deployment, prepare the `.env` file so Compose automatically loads both files:

```dotenv
COMPOSE_FILE=docker-compose.yml:docker-compose.istoreos.yml
GTB_BIND_ADDRESS=192.168.100.1
GTB_PORT=8781
```

Replace `192.168.100.1` with the actual LAN bridge IPv4 address. Keep the existing `config/` and `staging/` directories and their contents. They must be writable by the container user UID/GID `10002`. The iStoreOS overlay joins the existing `comicbox_default` network and mounts `/mnt` at `/host-mnt` for the directory browser. The default download destination remains `/staging`.

Then, from the directory containing these Compose files and `.env`, run:

```bash
docker compose pull
docker compose up -d
```

No deployment or startup helper script is required. Compose reads `COMPOSE_FILE` from `.env`, so the two commands select the iStoreOS overlay automatically.

## Persistence and safety

- Standalone Linux uses named volumes `gtb_config` and `gtb_staging`.
- iStoreOS uses the existing local `config/` and `staging/` directories to preserve its deployment data.
- Do not run `docker compose down -v` unless you intentionally want to delete named volumes.
- Restrict port `8781` to trusted LAN clients. Do not expose the GTB management UI to the public Internet or Cloudflare Tunnel.
- The iStoreOS `/mnt:/host-mnt:rw` mount grants broad read/write access. Use it only on the intended iStoreOS host and keep application path validation enabled.


### iStoreOS directory browser

The iStoreOS Compose overlay authorizes two directory roots: `/staging` (default download location) and `/host-mnt` (the host `/mnt` bind mount). The directory picker shows both roots as navigation choices. On standalone Linux, `/host-mnt` is not shown unless it is explicitly mounted and added to `BROWSE_ROOTS`. Access is limited to configured roots; symbolic-link traversal is rejected.
