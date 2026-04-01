#!/bin/sh
# setup.sh — Q3 VM1: Alpine (Nginx Proxy)
# This VM serves the static frontend via Nginx and proxies ALL /api/* 
# requests to VM2's Tomcat (which has String, Math, and CRUD servlets).

echo "🚀 Setting up Q3 VM1 Nginx Proxy..."
apk update
apk add nginx git curl

# Detect current user for the web root path
CURRENT_USER=$(whoami)

# Create Nginx config
cat <<EOF > /etc/nginx/http.d/alpine-proxy.conf
server {
    listen 80;
    server_name localhost;

    # Serve static frontend files
    location / {
        root /home/${CURRENT_USER}/alpine/q3-vm1-proxy/frontend;
        index index.html;
        try_files \$uri \$uri/ =404;
    }

    # Proxy ALL API requests to VM2's Tomcat
    # Frontend sends: /api/string, /api/math, /api/students
    # Tomcat expects: /alpine-webtech/api/string, /alpine-webtech/api/math, /alpine-webtech/api/students
    location /api/ {
        # Handle CORS preflight
        if (\$request_method = 'OPTIONS') {
            add_header 'Access-Control-Allow-Origin' '*' always;
            add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
            add_header 'Access-Control-Allow-Headers' 'Content-Type, Authorization, X-Requested-With' always;
            add_header 'Access-Control-Max-Age' '3600';
            return 204;
        }

        # Rewrite /api/* → /alpine-webtech/api/* and proxy to VM2
        rewrite ^/api/(.*)$ /alpine-webtech/api/\$1 break;
        proxy_pass http://<VM2_IP_HERE>:8080;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;

        # CORS headers on proxied responses
        add_header 'Access-Control-Allow-Origin' '*' always;
        add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
        add_header 'Access-Control-Allow-Headers' 'Content-Type, Authorization, X-Requested-With' always;
    }
}
EOF

# Restart Nginx
rc-update add nginx default
rc-service nginx restart

echo "✅ Q3 VM1 Proxy Ready! Visit http://<VM1_IP>/"
echo "⚠️ IMPORTANT: Edit /etc/nginx/http.d/alpine-proxy.conf and replace <VM2_IP_HERE> with VM2's IP address."
