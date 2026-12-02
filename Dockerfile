# Werkzeug-Image für die Backup-Workflows (dsapservices/backup-*).
# Enthält nur öffentliche Programme, keine Zugangsdaten: PostgreSQL-17-Client, age, rclone, jq, git.
# Gebaut von .github/workflows/build.yml (bei jeder Änderung und jeden Montag). Die Backups laden das fertige
# Image, statt bei jedem Lauf Pakete zu installieren: so kann ein Netzabbruch beim Download keine Sicherung mehr ausfallen lassen.
FROM ubuntu:24.04
LABEL org.opencontainers.image.source="https://github.com/dsapservices/backup-tools"
LABEL org.opencontainers.image.description="PostgreSQL 17 Client, age, rclone, jq, git für die Backup-Workflows"
ENV DEBIAN_FRONTEND=noninteractive
RUN set -eux; \
    for i in 1 2 3 4 5; do apt-get update -qq && break || sleep 20; done; \
    apt-get install -y -qq --no-install-recommends ca-certificates curl gnupg lsb-release jq git age rclone sudo zstd xz-utils openssh-client; \
    for i in 1 2 3 4 5; do curl -fsSL --retry 5 --retry-all-errors -o /usr/share/keyrings/pgdg.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc && break || sleep 20; done; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.asc] https://apt.postgresql.org/pub/repos/apt noble-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    for i in 1 2 3 4 5; do apt-get update -qq && apt-get install -y -qq --no-install-recommends postgresql-client-17 && break || sleep 20; done; \
    rm -rf /var/lib/apt/lists/*; \
    /usr/lib/postgresql/17/bin/pg_dump --version; age --version; rclone version | head -1; jq --version
ENV PATH_PG=/usr/lib/postgresql/17/bin
ENV PATH="/usr/lib/postgresql/17/bin:${PATH}"
