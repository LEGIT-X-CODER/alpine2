# Alpine 2 — Q3 Proxy (Nginx)

This VM acts as a **Reverse Proxy** (Nginx) to simulate a multi-VM architecture for Question 3. It serves the Frontend locally and proxies CRUD requests to VM 3.

### 🏗️ VM Setup
1.  **Clone** this repo to VM 2.
2.  **Edit**: `setup.sh` and replace `<VM3_IP_HERE>` with VM 3's IP.
3.  **Run**: `sh setup.sh`
    -   Installs Nginx.
    -   Configures the proxy rules.

### 🚀 Access
-   **URL**: `http://<VM2_IP>/`
-   **Scenario**: Feature 1 & 2 (String/Math) run on Port 80. Feature 3 (CRUD) calls are proxied to VM 3's Tomcat.

### 📁 Directory Paths
-   **Project**: `~/alpine/q3-vm1-proxy/`
-   **Nginx Conf**: `/etc/nginx/http.d/alpine-proxy.conf`
