#!/bin/bash
#
# Run test suites with flexible options
#
# Usage:
#   ./scripts/run-tests.sh              # all tests, all components
#   ./scripts/run-tests.sh -u           # unit tests only
#   ./scripts/run-tests.sh -i           # integration tests only
#   ./scripts/run-tests.sh -e           # example-backend only
#   ./scripts/run-tests.sh -ue          # unit tests, example-backend only
#
# Options:
#   -u, --unit          Run unit tests only
#   -i, --integration   Run integration tests only
#   -e, --example       Run example-backend tests only
#   -h, --help          Show this help
#

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
BOLD='\033[1m'
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
RESET='\033[0m'

# Defaults
RUN_UNIT=false
RUN_INTEGRATION=false
RUN_EXAMPLE=false

show_help() {
    sed -n '3,15p' "$0" | sed 's/^# \?//'
    exit 0
}

# Parse long options, convert to short
ARGS=()
for arg in "$@"; do
    case $arg in
        --unit) ARGS+=("-u") ;;
        --integration) ARGS+=("-i") ;;
        --example) ARGS+=("-e") ;;
        --help) ARGS+=("-h") ;;
        *) ARGS+=("$arg") ;;
    esac
done

# Parse short options
while getopts "uieh" opt "${ARGS[@]}"; do
    case $opt in
        u) RUN_UNIT=true ;;
        i) RUN_INTEGRATION=true ;;
        e) RUN_EXAMPLE=true ;;
        h) show_help ;;
        *) show_help ;;
    esac
done

# If no test type specified, run both
if [ "$RUN_UNIT" = false ] && [ "$RUN_INTEGRATION" = false ]; then
    RUN_UNIT=true
    RUN_INTEGRATION=true
fi

# If no component specified, run all
if [ "$RUN_EXAMPLE" = false ]; then
    RUN_EXAMPLE=true
fi

# Track results: -1=skipped, 0=passed, >0=failed
EXAMPLE_UNIT_RESULT=-1
EXAMPLE_UNIT_SUMMARY=""
EXAMPLE_INTEGRATION_RESULT=-1
EXAMPLE_INTEGRATION_SUMMARY=""

# Secure temp directory
TEMP_DIR=$(mktemp -d -p "${XDG_RUNTIME_DIR:-/tmp}" run-tests.XXXXXX)
chmod 700 "$TEMP_DIR"
trap "rm -rf '$TEMP_DIR'" EXIT

run_pytest() {
    local test_dir="$1"
    shift
    local extra_args="$*"
    local log_file="$TEMP_DIR/output.log"
    local exit_file="$TEMP_DIR/exit_code"

    script -q -c "PYTHONPATH=.. .venv/bin/pytest $test_dir $extra_args -v; echo \$? > $exit_file" "$log_file"
    LAST_RESULT=$(cat "$exit_file" 2>/dev/null || echo 1)
    LAST_SUMMARY=$(grep -oE '[0-9]+ passed|[0-9]+ failed|[0-9]+ error' "$log_file" 2>/dev/null | tr '\n' ', ' | sed 's/, $//')
    rm -f "$log_file" "$exit_file"
}

print_header() {
    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${RESET}"
    echo -e " ${BOLD}$1${RESET}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${RESET}"
    echo ""
}

print_subheader() {
    echo ""
    echo -e "${CYAN}── $1 ──${RESET}"
    echo ""
}

# ============================================================================
# EXAMPLE BACKEND TESTS
# ============================================================================
if [ "$RUN_EXAMPLE" = true ]; then
    print_header "EXAMPLE BACKEND (example-backend/tests/)"
    cd "$PROJECT_ROOT/example-backend/tests"

    if [ "$RUN_UNIT" = true ]; then
        print_subheader "Unit Tests"
        run_pytest "unit/"
        EXAMPLE_UNIT_RESULT=$LAST_RESULT
        EXAMPLE_UNIT_SUMMARY=$LAST_SUMMARY
    fi

    if [ "$RUN_INTEGRATION" = true ]; then
        print_subheader "Integration Tests"
        run_pytest "integration/"
        EXAMPLE_INTEGRATION_RESULT=$LAST_RESULT
        EXAMPLE_INTEGRATION_SUMMARY=$LAST_SUMMARY
    fi
fi

# ============================================================================
# SUMMARY
# ============================================================================
print_header "SUMMARY"

FAILED=false

print_result() {
    local name="$1"
    local result="$2"
    local summary="$3"

    if [ "$result" -eq 0 ]; then
        echo -e "  ${GREEN}✓${RESET} $name: ${GREEN}$summary${RESET}"
    elif [ "$result" -gt 0 ]; then
        echo -e "  ${RED}✗${RESET} $name: ${RED}$summary${RESET}"
        FAILED=true
    fi
}

if [ $EXAMPLE_UNIT_RESULT -ge 0 ] || [ $EXAMPLE_INTEGRATION_RESULT -ge 0 ]; then
    echo -e "${BOLD}Example backend:${RESET}"
    [ $EXAMPLE_UNIT_RESULT -ge 0 ] && print_result "Unit" "$EXAMPLE_UNIT_RESULT" "$EXAMPLE_UNIT_SUMMARY"
    [ $EXAMPLE_INTEGRATION_RESULT -ge 0 ] && print_result "Integration" "$EXAMPLE_INTEGRATION_RESULT" "$EXAMPLE_INTEGRATION_SUMMARY"
    echo ""
fi

if [ "$FAILED" = true ]; then
    echo -e "${RED}Some tests failed${RESET}"
    exit 1
else
    echo -e "${GREEN}All tests passed!${RESET}"
    exit 0
fi
