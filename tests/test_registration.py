import importlib.util


def test_registration_page():
    assert importlib.util.find_spec('app') is not None, 'Registration application is missing'
    from app import app

    response = app.test_client().get('/')
    assert response.status_code == 200
    html = response.get_data(as_text=True)
    for text in ('Create account', 'Username', 'Password', 'Register'):
        assert text in html


import pytest
import app as registration


@pytest.mark.parametrize(('username', 'expected'), [
    ('Alice123', True), ('A', True), ('007', True),
    ('', False), ('Alice Smith', False), ('alice_', False),
    ('alice!', False), ('éclair', False), ('用户1', False),
    ('Ａlice', False), ('alice\n', False), ('a\tb', False),
])
def test_username_rules(username, expected):
    validator = getattr(registration, 'valid_username', None)
    assert callable(validator), 'Username validation is missing'
    assert validator(username) is expected
