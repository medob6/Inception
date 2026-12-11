# Inception

Inception is a 42 infrastructure project by mbousset. It runs Nginx with TLS, WordPress with PHP-FPM, and MariaDB on a Docker Compose network. It uses mounted secret files and keeps the database and WordPress files on the VM across container restarts.

## Architecture

```mermaid
flowchart LR
    Browser["Browser over HTTPS"] --> Nginx["Nginx"]
    Nginx --> WordPress["WordPress and PHP-FPM"]
    WordPress --> MariaDB["MariaDB"]
    WordPress --> Redis["Redis cache"]
    WordPress --> SiteFiles[("WordPress data directory")]
    MariaDB --> DatabaseFiles[("Database data directory")]
```

Compose also starts the project’s bonus services for administration, monitoring, FTP, and a static site. Use a disposable Linux VM with Docker Engine, Docker Compose, Make, and OpenSSL. The stack publishes ports for several services and generates a self-signed development certificate.

## Local setup

From the repository root, create the local configuration and secret files. Keep an existing local configuration if you are upgrading an installation.

```sh
test -f srcs/.env || cp srcs/.env.example srcs/.env
umask 077
mkdir -p secrets
for secret in db_password db_root_password wp_admin_password wp_user_password ftp_password; do
  file="secrets/$secret.txt"
  test -f "$file" || openssl rand -hex 24 > "$file"
done
```

The default host is `inception.test`. Add it to the hosts file of the machine you browse from with the VM's IP address. When browsing on the VM itself, use `127.0.0.1 inception.test`. Set `DOMAIN_NAME` in `srcs/.env` before the first start if you use another hostname.

```sh
make check
make up
make logs
```

Open `https://inception.test/` to check WordPress or `https://inception.test/wp-admin/` to sign in with the local admin credentials. The browser will identify the self-signed certificate. For a command-line check, see the [user guide](USER_DOC.md).

## Operations

- Use `make down` to stop the project and `make up` to start it again.
- Use `make re` to stop and rebuild the project while keeping the host data.
- The default storage root is `$HOME/data`. Export `INCEPTION_DATA_DIR` with an absolute path to use a different location. See the [developer guide](DEV_DOC.md) before switching an existing stack to a new data directory.

[Developer guide](DEV_DOC.md) · [User guide](USER_DOC.md) · [Compose configuration](srcs/docker-compose.yml)

## AI usage

AI was used to draft the original README and understand the project requirements. A later AI-assisted maintenance pass updated the local setup, documentation, and Compose verification.
