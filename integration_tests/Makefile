.PHONY: all help clean postgres snowflake start-postgres stop-postgres wait-for-postgres dbt-version install install-dbt-fusion deps build

# Configuration
DBT_VERSION ?= 1.10.*
VENV := .venv$(shell echo "$(DBT_VERSION)" | grep -oE '^[0-9]+\.[0-9]+')
DATABASE_TARGET := $(shell [ -f database_snowflake.env ] || [ -n "$$SNOWFLAKE_ACCOUNT" ] && echo "snowflake" || echo "postgres")
DBT := $(VENV)/bin/dbt
DBT_BUILD_ARGS ?=
PYTHON := $(VENV)/bin/python

ifeq ($(shell echo $(DBT_VERSION) | grep -E '^1\.'),$(DBT_VERSION))
    DBT := $(VENV)/bin/dbt
    INSTALL_TARGET_DEPENDENCIES := $(VENV)/bin/activate
else
    DBT := dbt
    INSTALL_TARGET_DEPENDENCIES := install-dbt-fusion
endif

all: $(DATABASE_TARGET)

help:
	@echo "Available targets:"
	@echo "  all               - Run complete test suite for a database (default: ${DATABASE_TARGET})"
	@echo "  postgres          - Run complete test suite for Postgres with specified DBT_VERSION"
	@echo "  snowflake         - Run complete test suite for Snowflake with specified DBT_VERSION"
	@echo ""
	@echo "dbt-specific targets:"
	@echo "  deps              - Install dbt dependencies"
	@echo "  build             - Run models and tests together"
	@echo ""
	@echo "Postgres-specific targets:"
	@echo "  start-postgres    - Start Postgres database container"
	@echo "  stop-postgres     - Stop Postgres database container"
	@echo "  wait-for-postgres - Wait for Postgres to be ready"
	@echo ""
	@echo "Environment-specific targets:"
	@echo "  clean             - Remove any directories or files created by this make file (excluding the virtual environment)"
	@echo "  venv              - Create virtual environment and install Python dependencies"

clean:
	$(DBT) clean
	rm -rf dbt_packages logs database_port.env package-lock.yml .*.yml

$(VENV)/bin/activate:
	@echo "Creating virtual environment for dbt $(DBT_VERSION)..."
	python3 -m venv $(VENV)
	@echo "Upgrading pip..."
	$(PYTHON) -m pip install --upgrade pip --index-url https://pypi.org/simple
	@echo "Installing dbt $(DBT_VERSION) and adapters..."
	$(PYTHON) -m pip install "$$( [[ "$${DBT_VERSION}" == 1* ]] && echo "dbt-core==$${DBT_VERSION}" || "" )" "dbt-postgres" "dbt-snowflake" --index-url https://pypi.org/simple
	@echo "Virtual environment ready!"

# Database-specific targets
postgres: DATABASE_TARGET=postgres
postgres: install start-postgres wait-for-postgres dbt-version deps build stop-postgres

snowflake: DATABASE_TARGET=snowflake
snowflake: install dbt-version deps build

# Postgres-specific targets
start-postgres:
	@echo "Starting Postgres database..."
	@source ./scripts/set_env.sh && ./scripts/start_postgres.sh

stop-postgres:
	@echo "Stopping Postgres database..."
	@source ./scripts/set_env.sh && docker stop "$${POSTGRES_CONTAINER_NAME}" > /dev/null || true
	@source ./scripts/set_env.sh && docker rm "$${POSTGRES_CONTAINER_NAME}" > /dev/null || true
	@echo "Stopped"

wait-for-postgres:
	@echo "Waiting for Postgres to be ready..."
	@for i in {1..30}; do \
		source ./scripts/set_env.sh && docker exec "$${POSTGRES_CONTAINER_NAME}" pg_isready -U "$${POSTGRES_USER}" > /dev/null 2>&1 && break || sleep 1; \
	done
	@echo "Postgres is ready!"

# dbt-specific targets
dbt-version:
	$(DBT) --version

install: $(INSTALL_TARGET_DEPENDENCIES)

install-dbt-fusion:
	curl -fsSL https://public.cdn.getdbt.com/fs/install/install.sh | sh -s -- --update

deps:
	@echo "Installing dbt dependencies..."
	source ./scripts/set_env.sh && $(DBT) deps

build:
	@echo "Building and testing..."
	source ./scripts/set_env.sh && $(DBT) -t $(DATABASE_TARGET) build $(DBT_BUILD_ARGS)
