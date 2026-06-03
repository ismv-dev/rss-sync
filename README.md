# rss-sync

## Resumen

`rss-sync` es un servicio/daemon escrito en Rust para sincronizar feeds RSS en una base de datos. El punto de entrada es `src/main.rs` y el paquete está definido como `rss-sync` en `Cargo.toml`.

## Requisitos

- Rust y Cargo (https://www.rust-lang.org/tools/install)
- OpenRC (si se va a instalar como servicio) o equivalente
- Permisos de administrador para instalar el script en `/etc/init.d/`

## Instalación

### Instalación manual

1. Clonar el repositorio (se recomienda en `/opt`):

```bash
sudo git clone --depth=1 <repo-url> /opt/rss-sync
cd /opt/rss-sync
```

2. Compilar (modo release recomendado para producción):

```bash
cargo build --release
```

3. Ejecutar localmente (para pruebas):

```bash
cargo run
# o
./target/release/rss-sync
```

4. Instalar como servicio OpenRC (opcional). El repositorio incluye `openrc/rss-syncd` pensado para sistemas con OpenRC/`rc-update`:

```bash
sudo ln -s /opt/rss-sync/openrc/rss-syncd /etc/init.d/rss-syncd
sudo chmod +x /etc/init.d/rss-syncd
sudo rc-update add rss-syncd default
sudo rc-service rss-syncd start
```

El script `openrc/rss-syncd` espera un archivo de entorno en `/opt/rss-sync/.env` y utiliza `/opt/rss-sync/logs` para ficheros de log. Asegúrate de crear la carpeta de logs y ajustar permisos:

```bash
sudo mkdir -p /opt/rss-sync/logs
sudo chown -R <user>:<group> /opt/rss-sync
```

### Instalación con Docker (Dockerfile)

1. Construir la imagen desde la raíz del repositorio:

```bash
docker build -t rss .
```

2. Ejecutar la imagen pasando variables de entorno (recomendado) o montando el `.env`:

```bash
docker run --rm --env-file .env -e RUST_LOG=info rss

# O montando el .env en la ruta que el entrypoint espera
docker run --rm -v $(pwd)/.env:/opt/rss-sync/.env -e RUST_LOG=info rss
```

> Nota: el `Dockerfile` incluye un `docker-entrypoint.sh` que carga `/opt/rss-sync/.env` si existe. Evita bakear secretos en la imagen; usa `--env-file` o montajes en tiempo de ejecución.

### Instalación con docker-compose

El repositorio incluye `docker-compose.yml` que levanta una instancia de Postgres y la aplicación.

1. Levantar los servicios:

```bash
docker compose up --build -d
```

2. Variables de entorno (ejemplo `.env` para `docker-compose`):

```bash
DATABASE_URL=postgres://rss_user:rss_pass@db:5432/rss_db
```

3. Logs y parada:

```bash
docker compose logs -f rss
docker compose down -v
```

## Estructura mínima

- `src/main.rs` — punto de entrada
- `Cargo.toml` — metadatos y dependencias
- `Dockerfile` — imagen multi-stage para build/runtime
- `docker-entrypoint.sh` — carga `/opt/rss-sync/.env` si existe
- `docker-compose.yml` — compose para Postgres + servicio
- `openrc/rss-syncd` — script OpenRC (opcional)
- `env_example` — ejemplo de `.env`

## Notas

- **Estado:** La integración para usar una base de datos local (preparación/validación de consultas con `sqlx`) está en desarrollo; por ahora se recomienda usar **instalación con dockerfile**.
- Si clonas el repositorio en otra ruta, actualiza las rutas dentro de `openrc/rss-syncd`.
- Si tu sistema usa `systemd` en lugar de OpenRC, crea una unidad `systemd` equivalente.
- Revisa `openrc/rss-syncd` y `Cargo.toml` para detalles de configuración y variables de entorno.
