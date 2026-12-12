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
GTB_HOST_DATA_DIR=/mnt/MyCloudHome/Download
```

Replace `192.168.100.1` with the actual LAN bridge IPv4 address. Keep the existing `config/` directory. Set `GTB_HOST_DATA_DIR` to the exact host directory GTB may use (default `/mnt/MyCloudHome/Download`). Ensure its intended output subdirectory is writable by container UID/GID `10002`. The iStoreOS overlay joins the existing `comicbox_default` network and mounts only the configured host download directory at `/data`. The default download destination is `/data`.

Then, from the directory containing these Compose files and `.env`, run:

```bash
docker compose pull
docker compose up -d
```

No deployment or startup helper script is required. Compose reads `COMPOSE_FILE` from `.env`, so the two commands select the iStoreOS overlay automatically.

## Persistence and safety

- Standalone Linux uses named volumes `gtb_config` and `gtb_data`.
- iStoreOS uses the existing local `config/` directory and the configured host data directory `GTB_HOST_DATA_DIR`.
- Do not run `docker compose down -v` unless you intentionally want to delete named volumes.
- Restrict port `8781` to trusted LAN clients. Do not expose the GTB management UI to the public Internet or Cloudflare Tunnel.
- The iStoreOS overlay exposes only `GTB_HOST_DATA_DIR` to the container as `/data`, rather than the whole host `/mnt`. Keep the host directory permissions restricted to the GTB service user.


### iStoreOS directory browser

The iStoreOS Compose overlay uses a single authorized root: `/data`. The selected host directory is mounted there. The directory picker cannot navigate outside `/data`; symbolic-link traversal is rejected.
