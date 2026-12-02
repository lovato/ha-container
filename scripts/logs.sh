#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <service> [docker logs flags]" >&2
  exit 1
fi

exec docker logs "$@"
