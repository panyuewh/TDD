from threading import Thread

import pytest
from werkzeug.serving import make_server

from app import app


@pytest.fixture
def client():
    app.config.update(TESTING=True)
    return app.test_client()


@pytest.fixture(scope='session')
def browser_type_launch_args(browser_type_launch_args):
    return {**browser_type_launch_args, 'channel': 'chromium'}


@pytest.fixture(scope='session')
def live_url():
    server = make_server('127.0.0.1', 0, app, threaded=True)
    thread = Thread(target=server.serve_forever, daemon=True)
    thread.start()
    yield f'http://127.0.0.1:{server.server_port}'
    server.shutdown()
    thread.join()
    server.server_close()


@pytest.fixture
def registration_page(page, live_url):
    page.goto(live_url)
    return page
