#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

ENV_FILE=".env"
CONFIG_DIR="homeassistant/config"

[[ -f "$ENV_FILE" ]] || { echo "missing $ENV_FILE — cp .env.example .env first" >&2; exit 1; }

old_tag="$(grep -E '^HA_TAG=' "$ENV_FILE" | cut -d= -f2- || true)"
old_tag="${old_tag:-stable}"
new_tag="$("./scripts/get_current_stable_ha_version.sh")"

echo "HA version: ${old_tag} -> ${new_tag}"
if [[ "$old_tag" == "$new_tag" ]]; then
  echo "already on the latest stable; nothing to do"
  exit 0
fi

# Back up before touching anything.
backup_dir="backups/config-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"
cp -a "$CONFIG_DIR/." "$backup_dir/"
echo "backup: $backup_dir"

# Compose is parametrized — the version lives in .env, not in compose.yaml.
if grep -qE '^HA_TAG=' "$ENV_FILE"; then
  sed -i "s|^HA_TAG=.*|HA_TAG=${new_tag}|" "$ENV_FILE"
else
  echo "HA_TAG=${new_tag}" >>"$ENV_FILE"
fi

# In patched mode (HA_IMAGE=ghcr.io/lovato/home-assistant) this only moves the
# pin — rebuild the patched image for ${new_tag} before running this, or the
# pull below will fail / fall behind upstream.
docker compose down
docker compose pull
docker compose up -d

echo "done: HA ${new_tag} running (was ${old_tag})"
