#!/bin/bash
set -eu -o pipefail
set +x

# Script to orchestrate running integration tests across multiple dbt versions
# Usage: ./run_tests.sh [DATABASE_TARGET] [DBT_VERSIONS...]
# Examples:
#   ./run_tests.sh postgres 1.10.*        # Test single version
#   ./run_tests.sh postgres 1.11.* 1.10.* # Test multiple versions
#   ./run_tests.sh                        # Test default versions (1.10.*) on default target

# Get the project directory
PROJECT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Parse arguments
DATABASE_TARGET="${1:-postgres}"
shift || true

# Set default versions if none provided
if [ $# -eq 0 ]; then
    DBT_VERSIONS=("1.10.*" "1.11.0-rc1")
else
    DBT_VERSIONS=("$@")
fi

echo "========================================"
echo "Multi-Version Integration Test Runner"
echo "========================================"
echo "Database Target: ${DATABASE_TARGET}"
echo "dbt Versions: ${DBT_VERSIONS[*]}"
echo "========================================"
echo ""

# Track exit codes for each version
declare -A EXIT_CODES

# Run tests for each version
for DBT_VERSION in "${DBT_VERSIONS[@]}"; do
    echo ""
    echo "========================================"
    echo "Testing dbt ${DBT_VERSION}"
    echo "========================================"

    set +e  # Temporarily disable exit on error
    (cd "${PROJECT_DIRECTORY}" && make "${DATABASE_TARGET}" DBT_VERSION="${DBT_VERSION}")
    EXIT_CODES["${DBT_VERSION}"]="$?"
    set -e  # Re-enable exit on error
done

# Print summary
EXIT_CODE_SUM=0

echo ""
echo "========================================"
echo "Test Summary"
echo "========================================"
echo "Database Target: $DATABASE_TARGET"
echo ""

for DBT_VERSION in "${DBT_VERSIONS[@]}"; do
    EXIT_CODE_SUM=$((EXIT_CODE_SUM + EXIT_CODES["${DBT_VERSION}"]))
    echo "  $([ "${EXIT_CODES["${DBT_VERSION}"]}" -eq 0 ] && echo "✓" || echo "✗") dbt ${DBT_VERSION}"
done

echo ""
if [ "${EXIT_CODE_SUM}" -eq 0 ]; then echo "All versions passed!"; fi
echo "========================================"
