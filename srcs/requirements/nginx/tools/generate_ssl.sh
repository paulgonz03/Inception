#!/bin/bash
set -e

# Generate certs
mkdir -p /etc/nginx/ssl
if [ ! -f /etc/nginx/ssl/nginx.crt ]; then
    echo "Generating self-signed SSL certificate for paulgonz..."

    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/key.pem \
        -out /etc/nginx/ssl/cert.pem \
        -subj "/C=ES/ST=State/L=Madrid/O=Organization/CN=paulgonz"

    chmod 600 /etc/nginx/ssl/key.pem
    chmod 644 /etc/nginx/ssl/cert.pem

    echo "SSL certificate generated at /etc/nginx/ssl/"
else
    echo "SSL certificate already exists. Skipping generation."
fi

# Check if the nginx config is valid
echo "Testing nginx configuration..."
nginx -t
echo "Nginx configuration test passed."

# Start the main process
echo "Starting Nginx..."
exec nginx -g "daemon off;"
