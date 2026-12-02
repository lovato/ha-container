#/bin/bash
curl -s https://version.home-assistant.io/stable.json | jq -r .homeassistant.default
