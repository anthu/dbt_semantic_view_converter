#!/usr/bin/env bash
set -eu -o pipefail

# Get the project directory
PROJECT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Get the exposed port number if the container is already running and exit
if docker ps --filter "name=^/${POSTGRES_CONTAINER_NAME}$" --filter "status=running" --format '{{.Names}}' | grep -qw "${POSTGRES_CONTAINER_NAME}"; then
  EXPOSED_PORT="$(docker port "${POSTGRES_CONTAINER_NAME}" | awk -F':' '{print $2}' | tr -d ' ')"
  echo "POSTGRES_PORT=${EXPOSED_PORT}" > "${PROJECT_DIRECTORY}/database_port.env"
  echo "The Postgres database is already running on port ${EXPOSED_PORT}" >&2
  exit 0
fi

# The maximum number of port attempts
MAX_ATTEMPTS=10

# Iterate through the attempts
for _ in $(seq 1 "${MAX_ATTEMPTS}"); do
    PORT=$(shuf -i 20000-30000 -n 1)
    echo "Trying port ${PORT}..." >&2
    if docker run -d \
        --name "${POSTGRES_CONTAINER_NAME}" \
        -e POSTGRES_USER="${POSTGRES_USER}" \
        -e POSTGRES_PASSWORD="${POSTGRES_PASSWORD}" \
        -e POSTGRES_DB="${POSTGRES_DATABASE_NAME}" \
        -p "${PORT}:5432" \
        postgres:15-alpine > /dev/null 2>&1; then
        echo "POSTGRES_PORT=${PORT}" > "${PROJECT_DIRECTORY}/database_port.env"
        echo "The Postgres database is running on port ${PORT}" >&2
        exit 0
    else
        docker rm "${POSTGRES_CONTAINER_NAME}" > /dev/null 2>&1 || true
        # ^^^^ Clean up the container if it was created but failed to start properly
    fi
done

echo "Failed to find available port after ${MAX_ATTEMPTS} attempts." >&2
exit 1
