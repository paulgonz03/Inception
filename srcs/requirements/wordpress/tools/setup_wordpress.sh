#!/bin/bash
set -e

WP_PATH="/var/www/html"

# Install/download Wordpress if it isn't downloaded
echo "Setting up WordPress..."
if [ ! -f "$WP_PATH/wp-config-sample.php" ]; then
    # Downloading
    echo "Downloading WordPress..."
    wget -q https://wordpress.org/latest.tar.gz -O /tmp/wordpress.tar.gz
    tar -xzf /tmp/wordpress.tar.gz -C /tmp
    rm /tmp/wordpress.tar.gz
    cp -rn /tmp/wordpress/* "$WP_PATH" || true
    rm -rf /tmp/wordpress

    # Perms
    find "$WP_PATH" -type d -exec chmod 750 {} \;
    find "$WP_PATH" -type f -exec chmod 640 {} \;
    chown -R www-data:www-data "$WP_PATH"

    echo "WordPress setup complete."
else
    echo "WordPress already initialized, skipping setup."
fi

# Set the env variables in a main config file
cp "$WP_PATH/wp-config-sample.php" "$WP_PATH/wp-config.php"
sed -i "s/define( 'DB_NAME', 'database_name_here' );/define( 'DB_NAME', '$WORDPRESS_DB_NAME' );/g" "$WP_PATH/wp-config.php"
sed -i "s/define( 'DB_USER', 'username_here' );/define( 'DB_USER', '$WORDPRESS_DB_USER' );/g" "$WP_PATH/wp-config.php"
sed -i "s/define( 'DB_PASSWORD', 'password_here' );/define( 'DB_PASSWORD', '$WORDPRESS_DB_PASSWORD' );/g" "$WP_PATH/wp-config.php"
sed -i "s/define( 'DB_HOST', 'localhost' );/define( 'DB_HOST', '$WORDPRESS_DB_HOST:3306' );/g" "$WP_PATH/wp-config.php"
chown www-data:www-data "$WP_PATH/wp-config.php"
chmod erf "$WP_PATH/wp-config.php"

# Check MariaDB connection
while true; do
    if mysql -h"$WORDPRESS_DB_HOST" -u"$WORDPRESS_DB_USER" --password="$WORDPRESS_DB_PASSWORD" -e "SHOW DATABASES;" >/dev/null 2>/dev/null; then
        break
    fi
    sleep 1
done

echo "Starting PHP-FPM..."
exec php-fpm7.4 -F
