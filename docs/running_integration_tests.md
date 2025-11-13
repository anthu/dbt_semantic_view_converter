# Running Integration Tests

This guide describes how to execute the integration tests for the dbt Semantic View Converter package.

## Prerequisites

- **Python 3**: Required for creating virtual environments and installing dbt
- **Docker**: Required for running Postgres tests (if testing locally with Postgres)
- **Snowflake Access**: Required for running Snowflake tests (optional, with proper credentials configured)
- **bash**: The test scripts are written in bash

## Quick Start

The simplest way to run the integration tests is:

```bash
cd integration_tests
./scripts/run_tests.sh
```

This will run tests against Postgres using the default dbt versions (1.10.* and 1.11.0-rc1).

## Test Configuration

### Database Targets

The integration tests support two database targets:

1. **Postgres** (default): Runs tests in a local Docker container
2. **Snowflake**: Runs tests against a Snowflake instance

### Why Postgres for a Snowflake Package?

While this package is designed for Snowflake environments, Postgres is used as the default testing database for several practical reasons:

- **Accessibility**: Contributors and CI/CD pipelines can run tests without requiring Snowflake credentials or access
- **Speed**: Local Docker containers start quickly and execute tests faster than remote Snowflake instances
- **Cost**: Postgres tests are free to run, while Snowflake compute incurs costs
- **Isolation**: Each test run uses a fresh container, ensuring clean state without affecting shared Snowflake resources
- **Database-agnostic logic**: The core functionality of converting semantic models works similarly across SQL dialects

Snowflake-specific tests are still supported and recommended for final validation before releases, ensuring that the package works correctly in production Snowflake environments.

### Environment Configuration Files

Configuration is managed through environment files in the `integration_tests` directory:

- **`database.env`**: Default Postgres configuration
  - Container name, host, port, database name, user, and password
  - Default credentials: `postgres/postgres`

- **`database_snowflake.env`**: Snowflake connection details
  - Account, database, schema, user, role, warehouse, and key path
  - This file contains user-specific Snowflake credentials

- **`database_port.env`**: Dynamically generated file containing the Postgres port
  - Created automatically by `scripts/start_postgres.sh`
  - Contains the random port (20000-30000) assigned to the Postgres container

The `scripts/set_env.sh` script sources these files and exports the necessary environment variables for dbt and Docker.

## Running Tests

### Using the Test Runner Script (Recommended)

The `scripts/run_tests.sh` script orchestrates testing across multiple dbt versions:

```bash
# Test default versions (1.10.*, 1.11.0-rc1) on Postgres
./scripts/run_tests.sh

# Test specific dbt version on Postgres
./scripts/run_tests.sh postgres 1.10.*

# Test multiple versions on Postgres
./scripts/run_tests.sh postgres 1.11.* 1.10.*

# Test on Snowflake
./scripts/run_tests.sh snowflake 1.10.*
```

**Syntax:**
```bash
./scripts/run_tests.sh [DATABASE_TARGET] [DBT_VERSIONS...]
```

**Arguments:**
- `DATABASE_TARGET`: `postgres` (default) or `snowflake`
- `DBT_VERSIONS`: Space-separated list of dbt versions to test (e.g., `1.10.*`, `1.11.0-rc1`)

The script will:
1. Run tests for each specified dbt version
2. Track exit codes for each version
3. Display a summary showing which versions passed or failed

### Using Make Targets

You can also run tests directly using the Makefile:

```bash
# Run Postgres tests with default dbt version (1.10.*)
make postgres

# Run Postgres tests with specific dbt version
make postgres DBT_VERSION=1.11.*

# Run Snowflake tests
make snowflake

# Run Snowflake tests with specific dbt version
make snowflake DBT_VERSION=1.10.*
```

**Available Make Targets:**

- `postgres`: Complete Postgres test suite (starts container, runs tests, stops container)
- `snowflake`: Complete Snowflake test suite
- `deps`: Install dbt dependencies only
- `build`: Run dbt build (models and tests)
- `start-postgres`: Start Postgres Docker container
- `stop-postgres`: Stop and remove Postgres Docker container
- `wait-for-postgres`: Wait for Postgres to be ready
- `clean`: Remove generated files and directories (dbt_packages, logs, etc.)
- `help`: Display available targets and descriptions

**Environment Variables:**

- `DBT_VERSION`: Specify the dbt version to test (default: `1.10.*`)
- `DBT_BUILD_ARGS`: Additional arguments to pass to `dbt build`

**Examples:**
```bash
# Test with specific dbt version
make postgres DBT_VERSION=1.11.0-rc1

# Run build with specific arguments
make build DBT_BUILD_ARGS="--select my_model"
```

## How It Works

### Virtual Environment Management

The Makefile creates version-specific virtual environments to avoid conflicts:

- dbt 1.10.* uses `.venv1.10`
- dbt 1.11.* uses `.venv1.11`
- etc.

Each virtual environment includes:
- dbt-core (at the specified version)
- dbt-postgres adapter
- dbt-snowflake adapter

### Postgres Test Flow

When running `make postgres`:

1. **Install**: Creates virtual environment and installs dbt + adapters
2. **Start Postgres**: Launches a Postgres 15 Docker container on a random port (20000-30000)
3. **Wait**: Polls the container until it's ready to accept connections
4. **Deps**: Installs dbt package dependencies
5. **Build**: Runs `dbt build` to execute models, seeds, and tests
6. **Stop**: Stops and removes the Postgres container

### Snowflake Test Flow

When running `make snowflake`:

1. **Install**: Creates virtual environment and installs dbt + adapters
2. **Deps**: Installs dbt package dependencies
3. **Build**: Runs `dbt build` against Snowflake using credentials from `database_snowflake.env`

## Troubleshooting

### Postgres Container Issues

**Container already running:**
```bash
# Stop the existing container
make stop-postgres
```

**Port conflicts:**
The `start_postgres.sh` script automatically tries random ports (20000-30000) to avoid conflicts. If all attempts fail after 10 tries, you may need to free up ports or adjust the range in the script.

**Connection issues:**
Check that Docker is running and that you have permission to create containers.

### Snowflake Connection Issues

**Authentication errors:**
- Verify that `database_snowflake.env` has the correct credentials
- Ensure the `SNOWFLAKE_KEY` path points to a valid private key file
- Check that your Snowflake user has the necessary permissions

**Missing environment file:**
If `database_snowflake.env` doesn't exist, the Makefile will default to Postgres. Create the file with your Snowflake credentials if you want to test against Snowflake.

### dbt Version Issues

**Version not found:**
Ensure you're using a valid dbt version available on PyPI. Check available versions at https://pypi.org/project/dbt-core/

**Virtual environment conflicts:**
Clean up and recreate the virtual environment:
```bash
rm -rf .venv1.10  # or whichever version is causing issues
make postgres DBT_VERSION=1.10.*
```

### General Cleanup

To clean up generated files and start fresh:

```bash
make clean
```

This removes:
- `dbt_packages/` directory
- `logs/` directory
- `database_port.env` file
- `package-lock.yml` file
- Hidden `.*.yml` files

Note: Virtual environments are not removed by `make clean`.

## File Structure

```
integration_tests/
├── Makefile                          # Main automation script
├── dbt_project.yml                   # dbt project configuration
├── packages.yml                      # dbt package dependencies
├── database.env                      # Default Postgres configuration
├── database_snowflake.env            # Snowflake credentials (user-specific)
├── database_port.env                 # Generated Postgres port (created by scripts)
├── scripts/
│   ├── run_tests.sh                  # Multi-version test orchestrator
│   ├── set_env.sh                    # Environment setup script
│   └── start_postgres.sh             # Postgres container startup script
├── models/
│   └── model_fixtures/               # Test fixture models
├── seeds/
│   └── model_fixtures/               # Test fixture seed data
└── tests/                            # dbt test definitions
```
