# ha-container

Home Assistant + services on a Raspberry Pi 5 (linux/arm64), run with Docker Compose.

Repo root **is** the folder on the Pi: compose, scripts and the services' data
folders live side by side. Data folders are never committed (see `.gitignore`).

```
ha-container/
├── compose.yaml          # all services
├── .env                  # local only — image switch, tag, secrets
├── Taskfile.yml          # task up / down / upgrade / ...
├── scripts/
├── ha-image/             # patched Home Assistant image (optional, see below)
├── homeassistant/        # data — NOT in git
├── mosquitto/            # data — NOT in git
├── nodered/              # data — NOT in git
├── vscode/               # data — NOT in git
├── frigate/              # data — NOT in git (service not enabled yet)
└── flaresolverr/         # data — NOT in git
```

## Bootstrap on the Pi

```bash
git clone https://github.com/lovato/ha-container.git
cd ha-container
cp .env.example .env    # then edit .env: set VSCODE_PASSWORD at minimum
# If the data folders already exist elsewhere on the Pi, move/symlink them
# here with these exact names — compose uses relative paths (./homeassistant/…).
task up
```

Requires Docker with the Compose plugin and [Task](https://taskfile.dev)
(`task` alone lists every available task).

## Stock vs patched Home Assistant

One switch, in `.env` — there is no second compose file:

```ini
# Stock (default): pull straight from upstream
HA_IMAGE=ghcr.io/home-assistant/home-assistant
HA_TAG=stable

# Patched: pull my own image from GHCR (same HA version + patches)
HA_IMAGE=ghcr.io/lovato/home-assistant
HA_TAG=2026.11.3-tpap1
```

Then `task pull && task restart`. Switching back is the same two lines in
reverse — config in `/config` is untouched either way.

## How patches work

`ha-image/Dockerfile` builds a thin derived image: upstream HA as the base,
plus the patches listed in `ha-image/patches.yaml` installed on top.
Currently: the TPAP fix for Kasa HS200 switches on firmware 1.4.0
(python-kasa PR #1592, unmerged upstream).

- Push to `main` touching `ha-image/**` — or run the
  *Build HA image* workflow manually — and GitHub Actions builds
  linux/arm64 and pushes `ghcr.io/lovato/home-assistant:<version>-tpap1`
  and `:tpap`. No schedule: it builds only when asked.
- Each patch in `patches.yaml` has a removal condition. When upstream
  ships the fix, delete the patch, rebuild once to confirm, then flip
  `.env` back to stock and stop using this image.

## Upgrading stock HA

```bash
task upgrade
```

Pins `HA_TAG` in `.env` to the latest stable, backs up
`homeassistant/config` to `backups/`, then pulls and restarts.
In patched mode, upgrade upstream first, then rebuild the patched image
for the new version (workflow input `ha_version`) and bump `HA_TAG`.
