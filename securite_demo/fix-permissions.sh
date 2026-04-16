#!/bin/bash
set -e

echo "[entrypoint] Fixing SSL certificate permissions..."

SSL_DIR="/etc/ssl/postgres"

mkdir -p $SSL_DIR

cp /tmp/certs/server.crt "$SSL_DIR/server.crt"
cp /tmp/certs/server.key "$SSL_DIR/server.key"

chown postgres:postgres "$SSL_DIR/server.crt" "$SSL_DIR/server.key"
chmod 644 "$SSL_DIR/server.crt"
chmod 600 "$SSL_DIR/server.key"

echo "[entrypoint] Done."

exec docker-entrypoint.sh "$@"