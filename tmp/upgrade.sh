#!/bin/bash

# Variables
BASE_PATH="./homeassistant"
COMPOSE_FILE="./compose.yaml"  # Path to your docker-compose file
CONFIG_PATH="${BASE_PATH}/config"      # Path to your Home Assistant config directory
BACKUP_PATH="${BASE_PATH}/backup"      # Path to your backup directory
TIMESTAMP=$(date +"%Y%m%d%H%M%S")  # Current timestamp for unique directory names

# Ensure backup directory exists
mkdir -p "$BACKUP_PATH"

# Get current Home Assistant version
if [[ -f "$CONFIG_PATH/.HA_VERSION" ]]; then
  HA_VERSION=$(cat "$CONFIG_PATH/.HA_VERSION")
else
  echo "Error: Unable to find .HA_VERSION file in $CONFIG_PATH."
  exit 1
fi

NEXT_STABLE_HA_VERSION=$(./get_current_stable_ha_version.sh)

sed -i "s|image: ghcr.io/home-assistant/home-assistant:$HA_VERSION|image: ghcr.io/home-assistant/home-assistant:$NEXT_STABLE_HA_VERSION|" compose.yaml

# Backup the config directory with timestamp and version
BACKUP_DIR="$BACKUP_PATH/${HA_VERSION}_${TIMESTAMP}"
echo "Creating backup in: $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"
cp -r "$CONFIG_PATH/"* "$BACKUP_DIR"

# Bring down the Home Assistant container
echo "Stopping and removing current Home Assistant container..."
docker compose -f "$COMPOSE_FILE" down

# Remove only the Home Assistant image
#echo "Cleaning up Home Assistant Docker image..."
#docker rmi ghcr.io/home-assistant/home-assistant:stable || echo "No existing image to remove."

# Pull the latest images and restart Home Assistant
echo "Pulling latest images and restarting Home Assistant..."
docker compose -f "$COMPOSE_FILE" pull
docker compose -f "$COMPOSE_FILE" up -d

# Confirm the update
echo "Home Assistant updated. Backup saved at: $BACKUP_DIR"

