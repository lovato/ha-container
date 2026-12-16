# Patched Home Assistant image — see patches.yaml for what/why and when to drop it.
#
# Global build args: ARGs used in a FROM must be declared before the first
# FROM, otherwise they are empty at parse time.
ARG HA_VERSION=2026.12.2
ARG HA_IMAGE_UPSTREAM=ghcr.io/home-assistant/home-assistant

# Stage 1: build the python-kasa wheel from the TPAP PR branch (pure Python,
# arch-independent, so this stage does not need QEMU/arm64).
FROM python:3.13-slim AS kasa-wheel
ARG KASA_REPO=https://github.com/python-kasa/python-kasa.git
ARG KASA_PR=1592
ARG KASA_COMMIT=a1e4120494ea07c8c64e508ba4afca08f3ea0065
RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --filter=blob:none "${KASA_REPO}" . \
    && git fetch origin "pull/${KASA_PR}/head:tpap" \
    && git checkout "${KASA_COMMIT}" \
    && pip wheel --no-deps -w /dist .

# Stage 2: upstream HA + the patched wheel on top.
FROM ${HA_IMAGE_UPSTREAM}:${HA_VERSION}
COPY --from=kasa-wheel /dist/python_kasa-*.whl /tmp/
RUN pip install --no-deps --force-reinstall /tmp/python_kasa-*.whl \
    && rm -f /tmp/python_kasa-*.whl
# VERIFY ON FIRST BUILD: HA's image may install into a venv, so confirm the
# running container actually imports this wheel, not the stock library:
#   docker exec homeassistant python3 -c \
#     "from kasa.transports.tpaptransport import TpapTransport; print('tpap ok')"
# If that fails, install the wheel with the venv's pip instead of `pip`.
