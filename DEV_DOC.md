# Inception developer guide

## Configuration

Follow the [README](README.md#local-setup) to create `srcs/.env` and the five local secret files. Service Dockerfiles, configurations, and setup scripts live under [srcs/requirements](srcs/requirements/). The [Compose file](srcs/docker-compose.yml) describes the services, network, mounts, and secret paths.

`DOMAIN_NAME` is a bare hostname used for the development certificate and the WordPress HTTPS URL on a fresh installation. Build the Nginx image again after changing it. An existing WordPress installation retains its own site URL in its database.

## Lifecycle

```sh
make check
make up
make logs
make restart SERVICE=nginx
make down
```

`make up` creates the host data directories and builds the images before starting the containers. `make clean` is an alias for stopping the stack. `make fclean` also removes the stack's images. `make re` stops and rebuilds the stack.

## Persistence

Compose creates named Docker volumes backed by the `db` and `wordpress` subdirectories of `INCEPTION_DATA_DIR`, which defaults to `$HOME/data`. Keep the chosen path consistent across runs. Database files and WordPress content persist when containers are rebuilt.

Docker retains the original bind path as long as its named volume exists. To switch locations in an isolated VM, back up the existing content, run `make reset-volumes` to remove the stack's Docker volume registrations, and export the new absolute path before `make up`. The host directories stay in place. Keep one Inception stack per VM because the Compose file declares fixed development resource names and ports.

GitHub Actions runs `make check` against the sample configuration. Use a disposable VM to verify startup, the HTTPS response, and persistence after restarting the stack.
