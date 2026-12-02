#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <service>" >&2
  exit 1
fi

exec docker exec -it "$1" bash
