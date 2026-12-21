# Patched Home Assistant image — see patches.yaml for what/why and when to drop it.
ARG HA_VERSION=2026.12.3
ARG HA_IMAGE_UPSTREAM=ghcr.io/home-assistant/home-assistant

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

FROM ${HA_IMAGE_UPSTREAM}:${HA_VERSION}
COPY --from=kasa-wheel /dist/python_kasa-*.whl /tmp/
# TPAP adds passlib + ecdsa deps that stock HA does not ship; install them
# explicitly (2026-12-21: missing passlib killed the whole tplink integration).
RUN pip install --no-deps --force-reinstall /tmp/python_kasa-*.whl \
    && pip install passlib ecdsa \
    && rm -f /tmp/python_kasa-*.whl
# Smoke test at build time so a broken wheel never ships again:
RUN python3 -c "from kasa.transports.tpaptransport import TpapTransport; print('tpap ok')"
