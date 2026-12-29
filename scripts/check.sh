#!/bin/sh
set -eu

docker build --target tests .
image=$(docker build --quiet --target runtime .)
container=$(docker run --detach --publish 127.0.0.1::5000 "$image")
trap 'docker rm --force "$container" >/dev/null' EXIT
port=$(docker port "$container" 5000/tcp)
url="http://$port"

# Wait for Flask to start. A different page or an error must fail the check.
for attempt in $(seq 1 20); do
    if curl --silent --fail --max-time 2 "$url/health" | grep -Fxq '{"status":"ok"}'; then
        curl --silent --fail --max-time 2 "$url/" | grep -Fxq 'Hello from Flask + Jenkins Pipeline!'
        echo "Smoke check passed for /health and /"
        exit 0
    fi
    sleep 1
done
echo "Health check timed out" >&2
exit 1
