# Developer documentation

This document explains how to set up, build, run and maintain the Inception project.

## Prerequisites

- Linux virtual machine (Debian/Ubuntu recommended) with `sudo` rights.
- `docker`, the `docker compose` plugin and `make`.
- A free port 443 on the machine.
- The domain resolving to the machine. Add to `/etc/hosts`:

  ```
  127.0.0.1   paulgonz.42.fr
  ```

## Project layout

```
.
├── Makefile
├── README.md / USER_DOC.md / DEV_DOC.md
└── srcs
    ├── docker-compose.yml
    ├── .env.example          # template; real values go in srcs/.env (git-ignored)
    └── requirements
        ├── mariadb           # Dockerfile, conf/50-server.cnf, tools/init_db.sh
        ├── nginx             # Dockerfile, conf/nginx.conf, tools/generate_ssl.sh
        └── wordpress         # Dockerfile, conf/www.conf, tools/setup_wordpress.sh
```

## Configuration and secrets

1. Create the environment file:

   ```
   cp srcs/.env.example srcs/.env
   ```

2. Fill in every variable. Docker Compose reads `srcs/.env` automatically.

   | Variable              | Description                                |
   |-----------------------|--------------------------------------------|
   | `MYSQL_ROOT_PASSWORD` | Root password of MariaDB                   |
   | `MYSQL_DATABASE`      | Database created for WordPress             |
   | `MYSQL_USER`          | Database user for WordPress                |
   | `MYSQL_PASSWORD`      | Password of that user                      |

   The WordPress site settings (administrator and regular user, email, domain) are also read from `srcs/.env`; add them following `srcs/.env.example`. The administrator username must not contain "admin".

3. `srcs/.env` is listed in `.gitignore`. Never commit credentials.

The TLS certificate is generated automatically by `nginx/tools/generate_ssl.sh` when the nginx container starts (self-signed, valid for 365 days).

## Build and launch

With the Makefile (from the repository root):

```
make        # create /home/paulgonz/data/{mariadb,wordpress} and start the stack
make down   # stop and remove the containers
```

Or directly with Docker Compose:

```
docker compose -f srcs/docker-compose.yml up --build -d   # build and start in background
docker compose -f srcs/docker-compose.yml down            # stop and remove containers
docker compose -f srcs/docker-compose.yml down -v         # also remove the named volumes
```

The Makefile creates the host directories required by the volumes before starting the containers.

## Useful commands

Containers:

```
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f <service>      # mariadb | wordpress | nginx
docker compose -f srcs/docker-compose.yml restart <service>
docker compose -f srcs/docker-compose.yml build --no-cache <service>
docker exec -it <service> bash
```

Images, network and volumes:

```
docker images
docker network ls
docker network inspect srcs_inception
docker volume ls
docker volume inspect <volume_name>      # "device" must be /home/paulgonz/data/...
```

Database access:

```
docker exec -it mariadb mysql -u root -p
# then: SHOW DATABASES; USE <database>; SHOW TABLES;
```

Full clean-up (removes everything, use with care):

```
docker stop $(docker ps -qa); docker rm $(docker ps -qa)
docker rmi -f $(docker images -qa)
docker volume rm $(docker volume ls -q)
docker network rm $(docker network ls -q) 2>/dev/null
```

## Data storage and persistence

| Volume           | Container path     | Host path                       | Content                  |
|------------------|--------------------|---------------------------------|--------------------------|
| `mariadb_data`   | `/var/lib/mysql`   | `/home/paulgonz/data/mariadb`   | Database files           |
| `wordpress_data` | `/var/www/html`    | `/home/paulgonz/data/wordpress` | WordPress files, uploads |

- Both are named volumes using the `local` driver with `type: none` and `o: bind`, so Docker manages them as volumes while the data lives in `/home/paulgonz/data`.
- `wordpress_data` is shared by `wordpress` (PHP-FPM) and `nginx` (static files).
- Data survives `make down`, container rebuilds and VM reboots. To start from scratch, stop the stack and empty both host directories.
- MariaDB creates a marker file `.db_init` inside its data directory; while it exists, the database is not re-initialized.

## Service notes

- **mariadb**: `init_db.sh` initializes the data directory the first time, sets the root password, creates the database and the user from `.env`, and finally starts `mysqld` as the main process.
- **wordpress**: `setup_wordpress.sh` downloads WordPress if it is missing, writes `wp-config.php` from the environment, waits for MariaDB and starts `php-fpm` in the foreground on port 9000.
- **nginx**: `nginx.conf` listens only on 443 with TLSv1.2/1.3 and forwards `.php` requests to `wordpress:9000`.

## Troubleshooting

- *Container exits right away*: check `docker compose -f srcs/docker-compose.yml logs <service>`.
- *Cannot reach the site*: check the `/etc/hosts` entry and that port 443 is free.
- *Database credentials changed but WordPress cannot connect*: the database was initialized with the old values; empty `/home/paulgonz/data/mariadb` and start again.
