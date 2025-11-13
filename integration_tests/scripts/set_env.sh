#!/bin/bash

PROJECT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

set -a
for env_file in "${PROJECT_DIRECTORY}"/database_*.env; do
  # shellcheck disable=SC1090
  [ -e "${env_file}" ] && source "${env_file}"
done
source "${PROJECT_DIRECTORY}/database.env"
set +a

export PGHOST="${POSTGRES_HOST}"
export PGPORT="${POSTGRES_PORT:-5432}"
export PGUSER="${POSTGRES_USER}"
export PGPASSWORD="${POSTGRES_PASSWORD}"
export PGDATABASE="${POSTGRES_DATABASE_NAME}"
