# Example Backend

A minimal FastAPI service with a self-contained test foundation. This exists to demonstrate the recommended test structure for the agentic development workflow.

## Purpose

This is a disposable reference implementation. It shows how to structure a component with its own tests so that AI and human implementers can close validation loops during development. Follow this pattern for each component you build.

**Remove this directory once you have real components with their own test foundations.**

## Running

### Setup

```bash
cd example-backend/tests
uv venv
uv pip install -r requirements.txt
```

### Tests

```bash
# Via test runner
./scripts/run-tests.sh -e        # example-backend only
./scripts/run-tests.sh           # all tests (includes example-backend)

# Directly
cd example-backend/tests
.venv/bin/pytest unit/ -v
.venv/bin/pytest integration/ -v
```

### Lint

```bash
cd example-backend
ruff format . && ruff check .
```

## Structure

```
example-backend/
├── README.md           ← you are here
├── app.py              ← minimal FastAPI app (one health endpoint)
└── tests/
    ├── conftest.py     ← shared fixtures (server startup/teardown)
    ├── requirements.txt
    ├── unit/
    │   └── test_app.py         ← test the function directly
    └── integration/
        └── test_api.py         ← test via real HTTP against running server
```
