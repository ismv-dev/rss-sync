# Multi-stage Dockerfile para construir y ejecutar `rss-sync`

# --- Build stage -----------------------------------------------------------
FROM rust:bullseye AS builder
WORKDIR /usr/src/rss-sync

# Instala dependencias del sistema necesarias para compilar (p. ej. libpq)
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       pkg-config \
       libssl-dev \
       libpq-dev \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copia el proyecto y compila en modo release
COPY . .
## Opcional: si existe un `.env` en el contexto de build, lo colocamos en un directorio intermedio
RUN mkdir -p /usr/src/rss-sync/baked_env \
    && if [ -f .env ]; then cp .env /usr/src/rss-sync/baked_env/.env; else echo -n "" > /usr/src/rss-sync/baked_env/.env; fi

RUN cargo build --release


# --- Runtime stage ---------------------------------------------------------
FROM debian:bullseye-slim

# Dependencias en tiempo de ejecución (libpq para Postgres, certificados)
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       libpq5 \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 rss || true
WORKDIR /opt/rss-sync

# Copia el binario compilado desde la fase de build
COPY --from=builder /usr/src/rss-sync/target/release/rss-sync /usr/local/bin/rss-sync

# Copiamos el .env "baked" si fue incluido durante el build
COPY --from=builder /usr/src/rss-sync/baked_env/.env /opt/rss-sync/.env

# Copia el entrypoint que carga /opt/rss-sync/.env si existe
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Crea directorios esperados por el servicio y fija permisos
RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p /opt/rss-sync/logs \
    && chown -R rss:rss /opt/rss-sync /usr/local/bin/rss-sync /usr/local/bin/docker-entrypoint.sh

USER rss

# Ejecutable por defecto (wrapper que carga .env)
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
