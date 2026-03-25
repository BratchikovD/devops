upstream flower_backend {
    server 127.0.0.1:8091;
}

upstream flower_frontend {
    server 127.0.0.1:3000;
}

# HTTP → HTTPS редирект
server {
    listen 80;
    server_name flowerdemo.bratchikov.pro;
    return 301 https://$host$request_uri;
}

# Основной HTTPS сервер
server {
    listen 443 ssl;
    server_name flowerdemo.bratchikov.pro;

    ssl_certificate     /etc/letsencrypt/live/flowerdemo.bratchikov.pro/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/flowerdemo.bratchikov.pro/privkey.pem;

    ssl_protocols       TLSv1.2 TLSv1.3;
    ssl_ciphers         ECDHE-RSA-AES256-GCM-SHA512:DHE-RSA-AES256-GCM-SHA512:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers on;
    client_max_body_size 15M;
    # Статика uploads — отдаём напрямую с диска
    location /uploads/ {
        alias /var/www/flowerdemo/uploads/;
        expires 30d;
        add_header Cache-Control "public, immutable";
        access_log off;
    }

    # API — проксируем на backend
    location /api/ {
        proxy_pass         http://flower_backend;
        proxy_http_version 1.1;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
       proxy_read_timeout 60s;
    }

    location /ws {
        proxy_pass             http://flower_frontend;
        proxy_http_version     1.1;
        proxy_set_header       Upgrade    $http_upgrade;
        proxy_set_header       Connection "upgrade";
        proxy_set_header       Host       $host;
        proxy_read_timeout     86400s;
    }

    # Фронтенд — проксируем на dev-сервер
    location / {
        proxy_pass             http://flower_frontend;
        proxy_http_version     1.1;
        proxy_set_header       Upgrade    $http_upgrade;
        proxy_set_header       Connection "upgrade";
        proxy_set_header       Host       $host;
        proxy_set_header       X-Real-IP  $remote_addr;
        proxy_read_timeout     60s;
    }

    location ~ /\.ht {
        deny all;
    }
}
