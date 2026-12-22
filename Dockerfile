# Même environnement Unraid et même point d'entrée, avec le paquet officiel d'Orca.
FROM originalbyteme/unraid-orca:1.4.311@sha256:cde236dbc4c9725f9abd0622365d3271a16f83a87c2dd82deb6107018a929520
ARG ORCA_VERSION
ARG ORCA_SHA256
RUN set -eu; \
    echo "$ORCA_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; \
    echo "$ORCA_SHA256" | grep -Eq '^[0-9a-f]{64}$'; \
    curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 --connect-timeout 15 --max-time 300 \
      -o /tmp/orca.deb "https://github.com/stablyai/orca/releases/download/v${ORCA_VERSION}/orca-ide_${ORCA_VERSION}_amd64.deb"; \
    printf '%s  /tmp/orca.deb\n' "$ORCA_SHA256" | sha256sum -c -; \
    test "$(dpkg-deb -f /tmp/orca.deb Package)" = orca-ide; \
    test "$(dpkg-deb -f /tmp/orca.deb Architecture)" = amd64; \
    test "$(dpkg-deb -f /tmp/orca.deb Version)" = "$ORCA_VERSION"; \
    dpkg -i /tmp/orca.deb; \
    rm -f /tmp/orca.deb; \
    test "$(/usr/bin/orca-ide --version)" = "$ORCA_VERSION"
LABEL org.opencontainers.image.version="${ORCA_VERSION}" \
      org.opencontainers.image.url="https://github.com/stablyai/orca/releases/tag/v${ORCA_VERSION}" \
      org.opencontainers.image.base.name="originalbyteme/unraid-orca:1.4.311" \
      local.orca.deb.sha256="${ORCA_SHA256}"
