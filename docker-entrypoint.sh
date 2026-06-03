#!/bin/sh
set -eu

# Si existe /opt/rss-sync/.env, exporta sus variables al entorno
if [ -f /opt/rss-sync/.env ]; then
  set -a
  . /opt/rss-sync/.env
  set +a
fi

exec /usr/local/bin/rss-sync "$@"
