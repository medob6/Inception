# Inception developer guide

## Configuration

Follow the [README](README.md#local-setup) to create `srcs/.env` and the five local secret files. Service Dockerfiles, configurations, and setup scripts live under [srcs/requirements](srcs/requirements/). The [Compose file](srcs/docker-compose.yml) describes the services, network, mounts, and secret paths.

`DOMAIN_NAME` is a bare hostname used for the development certificate and the WordPress HTTPS URL on a fresh installation. Build the Nginx image again after changing it. An existing WordPress installation retains its own site URL in its database.

## Service exposure and secrets

The default host listener is `127.0.0.1:443`. Nginx mounts the WordPress volume read-only and provides HTTPS access to the site, Adminer, and the static site. Keep `INCEPTION_BIND_ADDRESS` on loopback or a private VM interface, since every enabled Nginx route shares that listener. MariaDB, Redis, PHP-FPM, the static site, and Adminer have no direct host port.

The `ftp` and `monitoring` profiles are for isolated VM exercises. FTP uses loopback port 21 and passive ports 30000–30009 and requires the local FTP password file. FTP credentials travel in plaintext. The monitoring profile exposes cAdvisor on loopback port 8080. cAdvisor can access host metadata and the Docker API. Mounting the Docker socket read-only does not restrict which API requests a process can send through it.

Compose mounts the required local secret files into the services that use them. The files are ignored by Git. WordPress needs its database credential in the persisted `wp-config.php`. Startup repairs the volume ownership for PHP-FPM and gives the configuration file owner-only access. The Nginx mount is read-only. A fresh MariaDB bootstrap creates a local root login and a separate networked WordPress account. Existing database accounts and passwords remain as initialized, so changing a bootstrap secret file does not rotate them.

## Existing credentials

For a VM initialized with older configuration, first identify the database accounts and WordPress accounts that are still in use. Plan a maintenance window and keep a private backup outside the checkout.

Change the database application password in MariaDB and update both the local secret file and the persisted WordPress database configuration before restarting WordPress. Rotate the database root password in MariaDB and update its local secret file. Review any remote root grants carried forward from an older database. Change both WordPress passwords through WordPress and sign those accounts out of other sessions when retiring exposed credentials.

After restarting the stack, check the site over HTTPS, sign in with the updated admin credential, and verify a database-backed write with synthetic content. Keep any environment-file backups outside Git.

## Lifecycle

```sh
make check
make up
make logs
make restart SERVICE=nginx
make down
```

`make up` creates the host data directories and builds the images before starting the containers. `make clean` is an alias for stopping the stack. `make fclean` also removes the stack's images. `make re` stops and rebuilds the stack. The stop and cleanup commands include enabled bonus containers even when no profile is set in your shell.

## Persistence

Compose creates named Docker volumes backed by the `db` and `wordpress` subdirectories of `INCEPTION_DATA_DIR`, which defaults to `$HOME/data`. Keep the chosen path consistent across runs. Database files and WordPress content persist when containers are rebuilt.

Docker retains the original bind path as long as its named volume exists. To switch locations in an isolated VM, back up the existing content, run `make reset-volumes` to remove the stack's Docker volume registrations, and export the new absolute path before `make up`. The host directories stay in place. Keep one Inception stack per VM because the Compose file declares fixed development resource names and ports.

GitHub Actions runs `make check` against the sample configuration. Use a disposable VM to verify startup, the HTTPS response, and persistence after restarting the stack.
