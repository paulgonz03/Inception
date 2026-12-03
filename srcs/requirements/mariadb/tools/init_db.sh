#!/bin/bash

set -e

echo "Starting MariaDB initialization..."

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
    chown -R mysql:mysql /var/lib/mysql
fi

# Init dev mode
echo "Starting dev mode"
mysqld_safe --skip-networking &
while ! mysqladmin ping --silent --password=root; do
    sleep 1
done

# Init the database if it isn't
echo "Checking if the database is created"
if [ ! -f "/var/lib/mysql/.db_init" ]; then
    echo "Configuring MariaDB (root and $MYSQL_USER users)"
    mysql -u root -proot << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '$MYSQL_ROOT_PASSWORD';
FLUSH PRIVILEGES;
EOF

    mysql -u root -p"$MYSQL_ROOT_PASSWORD" << EOF
CREATE DATABASE IF NOT EXISTS \`$MYSQL_DATABASE\`;
GRANT ALL PRIVILEGES ON \`$MYSQL_DATABASE\`.* TO '$MYSQL_USER'@'%' IDENTIFIED BY '$MYSQL_PASSWORD';
FLUSH PRIVILEGES;
EOF

    touch /var/lib/mysql/.db_init
else
    echo "MariaDB was configured previously"
fi

mysqladmin -u root -p"$MYSQL_ROOT_PASSWORD" shutdown

echo "Initializing MariaDB..."
exec mysqld
