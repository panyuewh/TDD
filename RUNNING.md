# Registration application

A responsive Flask registration form with matching browser and server validation,
live password requirements, and a password visibility toggle. Successful submissions
show a confirmation. No accounts or passwords are stored.

## Launch

From the project directory, use the existing environment:

```sh
source .venv/bin/activate
python -m flask --app app run
```

Open http://127.0.0.1:5000. Press Ctrl+C to stop the server.

## Test

```sh
source .venv/bin/activate
python -m pytest -v
```

Browser tests launch real Chromium through Playwright and start their own local
Flask server on an available port. No manually running server is needed.
The environment must allow local sockets and Chromium processes.

To watch the browser tests on a machine with a display:

```sh
python -m pytest tests/test_browser.py -v --headed
```

## TDD history

```sh
git log --oneline --reverse
```

Each feature has separate numbered RED and GREEN commits. Refactors are recorded
separately after passing tests.
