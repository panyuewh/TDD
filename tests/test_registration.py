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


@pytest.mark.parametrize(('password', 'expected'), [
    ('Ab1!xy', True), ('LongerPassword9@', True), ('Ab1! x', True),
    ('Ab1!éx', True), ('', False), ('Ab1!x', False),
    ('abcdef1!', False), ('ABCDEF1!', False), ('Abcdef!', False),
    ('Abcdef1', False), ('Abcde1 ', False), ('Abcde1\t', False),
    ('Abcde1\n', False), ('Abcde1\u00a0', False),
    ('Abcde1💫', False), ('Abcde1。', False),
    ('Äbcde1!', False), ('ABCDé1!', False), ('Abcde١!', False),
])
def test_password_rules(password, expected):
    validator = getattr(registration, 'valid_password', None)
    assert callable(validator), 'Password validation is missing'
    assert validator(password) is expected


@pytest.mark.parametrize('special', __import__('string').punctuation)
def test_all_ascii_punctuation_is_accepted(special):
    validator = getattr(registration, 'valid_password', None)
    assert callable(validator), 'Password validation is missing'
    assert validator('Ab1xy' + special)
