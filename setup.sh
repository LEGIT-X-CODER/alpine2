#!/bin/sh
# setup.sh — VM 2: Alpine 2 (Nginx Proxy) 
# VM 1 & 2 handle Features 1 & 2. VM 3 handles Feature 3 (CRUD).

echo "🚀 Setting up VM 2 Nginx Proxy..."
apk update
apk add nginx git curl

# Create Nginx config
cat <<EOF > /etc/nginx/http.d/alpine-proxy.conf
server {
    listen 80;
    server_name localhost;

    # Serve static frontend (cloned here too)
    location / {
        root /home/\$(whoami)/alpine/q3-vm1-proxy/frontend;
        index index.html;
    }

    # Proxy CRUD requests to VM 3 (Alpine 3)
    location /alpine-webtech/api/students {
        proxy_pass http://<VM3_IP_HERE>:8080/alpine-webtech/api/students;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        add_header 'Access-Control-Allow-Origin' '*' always;
    }
    
    # Feature 1 & 2 can be local or proxied to VM1
}
EOF

# Restart Nginx
rc-update add nginx default
rc-service nginx restart

echo "✅ VM 2 Proxy Ready! Visit http://<VM2_IP>/"
echo "⚠️ IMPORTANT: Edit /etc/nginx/http.d/alpine-proxy.conf and replace <VM3_IP_HERE> with VM 3's IP."
