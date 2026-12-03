FROM debian:bullseye

RUN apt-get update && apt-get upgrade -y

RUN apt-get install -y \
    mariadb-server \
    && rm -rf /var/lib/apt/lists/*

# Configure the folder system
RUN mkdir -p /var/run/mysqld
RUN chown -R mysql:mysql /var/run/mysqld
RUN chmod 755 /var/run/mysqld

RUN mkdir -p /var/lib/mysqld
RUN chown -R mysql:mysql /var/lib/mysqld
RUN chmod 750 /var/lib/mysqld

RUN mkdir -p /var/log/mysqld
RUN chown -R mysql:mysql /var/log/mysqld
RUN chmod 755 /var/log/mysqld

# Copy the config
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/
RUN chmod 644 /etc/mysql/mariadb.conf.d/50-server.cnf

# Copy the init bash script
COPY tools/init_db.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/init_db.sh

EXPOSE 3306

ENTRYPOINT ["bash", "init_db.sh"]