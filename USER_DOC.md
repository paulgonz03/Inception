# User documentation

This document explains how to use the Inception stack as an end user or administrator.

## Services provided

| Service     | What it does                                              | Reachable from outside |
|-------------|-----------------------------------------------------------|------------------------|
| `nginx`     | Web server and HTTPS entry point (TLSv1.2 / TLSv1.3).     | Yes, port 443 only     |
| `wordpress` | The WordPress website and its administration panel (PHP-FPM). | No (through nginx) |
| `mariadb`   | Database where WordPress stores its content and users.    | No (internal network)  |

## Start and stop

From the root of the repository:

```
make        # build (first time) and start all the services
make down   # stop and remove the containers (data is kept)
```

Your data is **not** deleted when you stop the stack: it is stored in `/home/paulgonz/data` (see [DEV_DOC.md](DEV_DOC.md)).

## Access the website and the administration panel

1. Make sure `/etc/hosts` contains:

   ```
   127.0.0.1   paulgonz.42.fr
   ```

2. Open in a browser:
   - Website: <https://paulgonz.42.fr>
   - Administration panel: <https://paulgonz.42.fr/wp-admin>

3. The browser will show a security warning because the certificate is self-signed. Accept the risk to continue.

Plain HTTP (`http://paulgonz.42.fr`) is not available on purpose.

## Credentials

Credentials are **not** stored in the repository. They are defined in the file `srcs/.env`, which is created locally from `srcs/.env.example` and ignored by git.

| Variable              | Used for                                  |
|-----------------------|-------------------------------------------|
| `MYSQL_ROOT_PASSWORD` | Administrator (root) of the database      |
| `MYSQL_DATABASE`      | Name of the WordPress database            |
| `MYSQL_USER`          | Database user used by WordPress           |
| `MYSQL_PASSWORD`      | Password of that database user            |

The WordPress administrator and the regular user (name, email and password) are also configured in `srcs/.env`; see `srcs/.env.example` for the exact variable names.

To change a credential, edit `srcs/.env`, then remove the old data (`make down`, then delete the contents of `/home/paulgonz/data/mariadb` and `/home/paulgonz/data/wordpress`) and start again with `make`. Changing a database password only in `.env` does not update an already initialized database.

Keep `srcs/.env` private and never commit it.

## Check that the services are running

List the containers (all three must be `Up`):

```
docker compose -f srcs/docker-compose.yml ps
```

Read the logs of a service:

```
docker compose -f srcs/docker-compose.yml logs nginx
docker compose -f srcs/docker-compose.yml logs wordpress
docker compose -f srcs/docker-compose.yml logs mariadb
```

Quick checks:

- The website loads at <https://paulgonz.42.fr> and does not show the WordPress installation page.
- `curl -k -I https://paulgonz.42.fr` returns an HTTP response (`-k` accepts the self-signed certificate).
- `curl -I http://paulgonz.42.fr` fails to connect (port 80 is closed).
- You can log in at `/wp-admin` with the administrator account.
- The database is reachable and not empty:

  ```
  docker exec -it mariadb mysql -u root -p -e "SHOW DATABASES;"
  ```

If something does not work, check the logs above or see the troubleshooting hints in [DEV_DOC.md](DEV_DOC.md).
