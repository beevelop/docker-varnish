#!/bin/sh
set -eu
# Loopback keeps the origin and proxy isolated from the network.
docker run --rm --platform "$1" --network none --add-host backend:127.0.0.1 \
    -e BACKEND_PORT=8080 -e VARNISH_CACHE_SIZE=32m varnish:test sh -ec '
    printf "HTTP/1.1 200 OK\r\nContent-Length: 6\r\nConnection: close\r\n\r\ncached" | nc -l -p 8080 >/dev/null &
    ./start &
    for i in $(seq 1 30); do
        if wget -Y off -qO- http://127.0.0.1:80/ | grep -qx cached; then
            # The one-shot origin has exited. The second request must hit cache.
            wget -Y off -qO- http://127.0.0.1:80/ | grep -qx cached
            exit 0
        fi
        sleep 1
    done
    exit 1'
