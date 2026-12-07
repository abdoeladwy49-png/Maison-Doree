# syntax=docker/dockerfile:1

FROM nginx:alpine

LABEL org.opencontainers.image.title="Maison Doree" \
      org.opencontainers.image.description="Luxury jewelry static website served by Nginx" \
      org.opencontainers.image.source="https://github.com/YOUR_GITHUB_USERNAME/maison-doree"

# Copy the website into the Nginx document root.
# Paths are copied explicitly so build/deployment files never end up publicly served.
COPY index.html                  /usr/share/nginx/html/index.html
COPY templatemo-maison-style.css /usr/share/nginx/html/templatemo-maison-style.css
COPY templatemo-maison-doree.js  /usr/share/nginx/html/templatemo-maison-doree.js
COPY images/                     /usr/share/nginx/html/images/

# Web server port
EXPOSE 80

# Simple container health check (BusyBox wget ships with nginx:alpine)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1/ >/dev/null 2>&1 || exit 1

# Start Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]
