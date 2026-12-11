# Inception user guide

Follow the [local setup](README.md#local-setup), then run `make up` from the repository root. With the example hostname, the local site is `https://inception.test/` and the admin page is `https://inception.test/wp-admin/`.

For an HTTPS check from the VM, use the development hostname and loopback address. The command allows the generated self-signed certificate for this local request.

```sh
curl --fail --insecure --resolve inception.test:443:127.0.0.1 https://inception.test/
```

The WordPress admin username comes from `WP_ADMIN` in `srcs/.env`. The initial password is in `secrets/wp_admin_password.txt`. Use local accounts in your disposable VM.

Run `make logs` to follow the project logs or `make down` to stop the project. To check persistence, create a test post, then run `make restart SERVICE=wordpress` and verify it is still visible. Run `make re` to repeat the check after rebuilding the stack.
