# Inception

Inception is a 42 infrastructure project by mbousset. It runs Nginx with TLS, WordPress with PHP-FPM, and MariaDB on a Docker Compose network. It uses mounted secret files and keeps the database and WordPress files on the VM across container restarts.

![Docker](https://img.shields.io/badge/Docker_Compose-2496ED?logo=docker&logoColor=white) ![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white) ![MariaDB](https://img.shields.io/badge/MariaDB-003545?logo=mariadb&logoColor=white) ![Redis](https://img.shields.io/badge/Redis-DC382D?logo=redis&logoColor=white) ![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?logo=githubactions&logoColor=white)

## Highlights

- **Every image built from scratch.** Each service has its own Dockerfile on a minimal base image, with no prebuilt WordPress or MariaDB images.
- **TLS-only entry point.** Nginx is the single public service and terminates TLS 1.2/1.3. Everything else stays on an internal Compose network.
- **Secrets kept out of images and Git.** Passwords are mounted as Docker secret files, generated locally, and never written to the environment file.
- **Persistent data.** The database and site files live in host-mounted volumes, so they survive container rebuilds.
- **Opt-in extras.** Redis object cache, Adminer, a static site, FTP, and cAdvisor monitoring, with the riskier ones behind Compose profiles.
- **Checked in CI.** GitHub Actions validates the Compose configuration on every push.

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

Use a disposable Linux VM with Docker Engine, Docker Compose, Make, and OpenSSL. The default stack publishes only HTTPS on the VM’s loopback interface and generates a self-signed development certificate. Adminer and the static site are reached through Nginx. FTP and cAdvisor are opt-in services.

## Local setup

From the repository root, create the local configuration and secret files. Keep an existing local configuration if you are upgrading an installation.

```sh
test -f srcs/.env || cp srcs/.env.example srcs/.env
(
  umask 077
  mkdir -p secrets
  for secret in db_password db_root_password wp_admin_password wp_user_password ftp_password; do
    file="secrets/$secret.txt"
    test -f "$file" || openssl rand -hex 24 > "$file"
  done
)
```

On the VM, map `inception.test` to `127.0.0.1` in the hosts file. Set `DOMAIN_NAME` in `srcs/.env` before the first start if you use another hostname. To browse from your computer, set `INCEPTION_BIND_ADDRESS` to the VM’s private IP in `srcs/.env` and map the hostname to that address on your computer. The HTTPS endpoint also serves the bonus Adminer and static-site routes.

```sh
make check
make up
make logs
```

Open `https://inception.test/` to check WordPress or `https://inception.test/wp-admin/` to sign in with the local admin credentials. The browser will identify the self-signed certificate. For a command-line check, see the [user guide](USER_DOC.md).

## Operations

- Use `make down` to stop the project and `make up` to start it again.
- Use `make re` to stop and rebuild the project while keeping the host data.
- On an isolated VM, use `COMPOSE_PROFILES=ftp make up` or `COMPOSE_PROFILES=monitoring make up` to enable the corresponding bonus service. FTP is local plaintext and cAdvisor can access host metadata. See the [developer guide](DEV_DOC.md#service-exposure-and-secrets) for port and credential details.
- The default storage root is `$HOME/data`. Export `INCEPTION_DATA_DIR` with an absolute path to use a different location. See the [developer guide](DEV_DOC.md) before switching an existing stack to a new data directory.

[Developer guide](DEV_DOC.md) · [User guide](USER_DOC.md) · [Compose configuration](srcs/docker-compose.yml)

## AI usage

AI was used to draft the original README and understand the project requirements. A later AI-assisted maintenance pass updated the local setup, documentation, and Compose verification.
