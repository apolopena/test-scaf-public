# Setup

[← Back to Agentic Workflow](README.md)

How to set up the development environment for testing and linting.

## Prerequisites

### uv

[uv](https://docs.astral.sh/uv/) is used for Python package management. Install it:

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

## Test Foundations

Each component has its own self-contained test directory with its own virtual environment and dependencies. This keeps test environments isolated and dependencies explicit.

### Creating a venv

From the component's test directory:

```bash
cd example-backend/tests
uv venv
uv pip install -r requirements.txt
```

### Running tests

With the test runner:

```bash
./scripts/run-tests.sh           # all tests, all components
./scripts/run-tests.sh -u        # unit tests only
./scripts/run-tests.sh -i        # integration tests only
./scripts/run-tests.sh -e        # example-backend only
```

Or directly with pytest:

```bash
cd example-backend/tests
.venv/bin/pytest unit/ -v
.venv/bin/pytest integration/ -v
```

## Ruff (Linting & Formatting)

Ruff is included as a test dependency. It runs with default configuration — no config file needed.

**Always format before checking. Never use `--check` on format:**

```bash
ruff format . && ruff check .
```

This is enforced by CLAUDE.md directives. AI models are trained to follow this convention.

## Adding a New Component

When you build a new component (backend, service, library):

1. Create the component directory with a `tests/` subdirectory
2. Add `tests/conftest.py` with path discovery and shared fixtures
3. Add `tests/requirements.txt` with pytest, ruff, and component-specific deps
4. Create `tests/unit/` and `tests/integration/` directories
5. Create a venv: `cd component/tests && uv venv && uv pip install -r requirements.txt`
6. The test runner will discover it automatically

See `example-backend/` for a working reference of this pattern.
