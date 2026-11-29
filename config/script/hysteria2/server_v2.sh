#!/bin/bash

set -euo pipefail

port=443
domain=""

check_hysteria() {
    if ! command -v hysteria > /dev/null 2>&1; then 
        echo "Install hysteria..."
        bash <(curl -fsSL https://get.hy2.sh/)
        echo "Hysteria Installed!"
    fi
}

random_str() {
    if [ -c /dev/urandom ]; then
        echo $(LC_ALL=C tr -dc 'A-Za-z0-9[]()@!' < /dev/urandom | head -c $1)
    else 
        echo "/dev/urandom Not found!" >&2
        exit 1
    fi 
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -p|--port) 
                port="${2:?Error: $1 Need port arg.}"
                shift 2
            ;;
            -d|--domain)
                domain="${2:?Error: $1 Need domain arg.}"
            ;;
            *) echo default
            ;;
        esac
        
    done
}

server_config() {
cat > $1 << EOF
listen: :$port

acme: 
    domains:
        - $domain
    email: abc@abc.com

auth: 
    type: password
    password: $PASSWORD

masquerade:
    type: proxy
    proxy: 
        url: https://www.microsoft.com
        rewriteHost: true
    listenHTTP: :80
    listenHTTPS: :443
    forceHTTPS: true

obfs: 
    type: salamander
    salamander:
        password: $OBS_PASS
EOF
}

parse_args


PASSWORD=$(random_str 64)
OBS_PASS=$(random_str 64)
echo "Password generated!"

server_config "./server.yaml"
echo "Server config generated at ./server.yaml"



