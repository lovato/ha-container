#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://version.home-assistant.io/stable.json | jq -r '.homeassistant.default'
