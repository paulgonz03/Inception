*This project has been created as part of the 42 curriculum by paulgonz.*

# Inception

## Description

Inception is a system administration project whose goal is to build a small web infrastructure using **Docker** and **Docker Compose**, running inside a virtual machine. Every service is built from its own Dockerfile, based on Debian (the penultimate stable release), without using any ready-made image from DockerHub.

The stack is made of three services, each one in its own container:

| Service     | Role                                                        |
|-------------|-------------------------------------------------------------|
| `nginx`     | Only entry point of the infrastructure. HTTPS on port 443, TLSv1.2 / TLSv1.3 only. |
| `wordpress` | WordPress running with PHP-FPM (no web server inside).      |
| `mariadb`   | MariaDB database used by WordPress.                         |

Two persistent volumes store the WordPress files and the database, and a dedicated Docker network connects the containers.

```
Browser --(443, TLS)--> nginx --(9000, FastCGI)--> wordpress --(3306)--> mariadb
                          |                            |                    |
                          +---- wordpress_data --------+              mariadb_data
```

## Instructions

### Prerequisites

- A Linux virtual machine with `docker`, `docker compose` and `make` installed, and `sudo` rights.
- The domain pointing to the local machine. Add this line to `/etc/hosts`:

  ```
  127.0.0.1   paulgonz.42.fr
  ```

### Configuration

Create `srcs/.env` from the provided template and fill in the values (this file is git-ignored and must never be committed):

```
cp srcs/.env.example srcs/.env
```

See [DEV_DOC.md](DEV_DOC.md) for the meaning of each variable.

### Run

```
make        # build the images and start the stack
make down   # stop and remove the containers
```

Then open <https://paulgonz.42.fr>. The browser will warn about the self-signed certificate; accept it to continue. Plain HTTP (port 80) is not available.

### More information

- [USER_DOC.md](USER_DOC.md): how to use and check the stack (end user / administrator).
- [DEV_DOC.md](DEV_DOC.md): how to set up, build, manage and debug the project (developer).

## Project description

### Use of Docker and sources included

All the configuration lives in `srcs/`, and the `Makefile` at the root drives `docker compose`:

```
.
├── Makefile
└── srcs
    ├── docker-compose.yml
    ├── .env.example
    └── requirements
        ├── mariadb     (Dockerfile, conf/50-server.cnf, tools/init_db.sh)
        ├── nginx       (Dockerfile, conf/nginx.conf, tools/generate_ssl.sh)
        └── wordpress   (Dockerfile, conf/www.conf, tools/setup_wordpress.sh)
```

- **Dockerfiles**: one per service, built from `debian:bookworm`, installing only what the service needs.
- **`tools/*.sh`**: entrypoint scripts. Each one prepares the service (database initialization, WordPress download and configuration, TLS certificate generation) and ends with `exec`, so the service runs as PID 1 in the foreground.
- **`conf/`**: configuration files copied into the images.
- **`docker-compose.yml`**: defines the services, the network, the volumes and the environment variables.

### Main design choices

- One process per container; NGINX is the only container exposed to the host (port 443).
- Self-signed TLS certificate generated at container start; only TLSv1.2 and TLSv1.3 are enabled.
- Database credentials are never written in the images or in git: they come from `srcs/.env`.
- Data is stored under `/home/paulgonz/data` on the host so it survives container removal and reboots.

### Comparisons

**Virtual Machines vs Docker**
A virtual machine emulates a full computer with its own kernel and operating system: it is heavy, slow to boot and uses a lot of RAM and disk. A Docker container shares the host kernel and isolates only the processes, filesystem and network, so it is lightweight, starts in seconds and is easy to reproduce. VMs give stronger isolation; containers give speed and density. Here, Docker runs inside a VM.

**Secrets vs Environment Variables**
Environment variables are simple, but they are visible with `docker inspect` and inherited by child processes, so they can leak in logs or dumps. Docker secrets are mounted as files in `/run/secrets/` and are only readable by the services that need them, which makes them the safer option for passwords. This project uses a git-ignored `.env` file for simplicity (allowed by the subject); secrets would be the next hardening step.

**Docker Network vs Host Network**
With a Docker (bridge) network, containers get their own isolated network, can reach each other by service name (`mariadb`, `wordpress`) and only the ports explicitly published are reachable from outside. With the host network, the container shares the host's network stack: no isolation and possible port conflicts. This project uses a dedicated bridge network (`inception`); `network: host` is forbidden.

**Docker Volumes vs Bind Mounts**
A bind mount maps an arbitrary host path into the container and depends on the host's directory layout. A Docker volume is managed by Docker, is portable and is the recommended way to persist data. This project uses named volumes configured with `driver_opts` pointing to `/home/paulgonz/data/...`, so Docker manages them as volumes while the data is stored at the location required by the subject.

## Resources

### References

- [Docker documentation](https://docs.docker.com/)
- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [Docker networking overview](https://docs.docker.com/engine/network/)
- [Docker volumes](https://docs.docker.com/engine/storage/volumes/)
- [NGINX documentation](https://nginx.org/en/docs/) and [ngx_http_ssl_module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [WordPress documentation](https://wordpress.org/documentation/) and [WP-CLI](https://wp-cli.org/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)
- [Debian releases](https://www.debian.org/releases/)

### Use of AI

AI assistance was used as a review and documentation helper, not to replace understanding of the project:

- **Documentation**: drafting this `README.md`, `USER_DOC.md` and `DEV_DOC.md`.
