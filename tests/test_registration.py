import importlib.util
import string

import pytest

import app as registration


def test_registration_page():
    assert importlib.util.find_spec('app') is not None, 'Registration application is missing'
    from app import app

    response = app.test_client().get('/')
    assert response.status_code == 200
    html = response.get_data(as_text=True)
    for text in ('Create account', 'Username', 'Password', 'Register'):
        assert text in html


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


@pytest.mark.parametrize('special', string.punctuation)
def test_all_ascii_punctuation_is_accepted(special):
    validator = getattr(registration, 'valid_password', None)
    assert callable(validator), 'Password validation is missing'
    assert validator('Ab1xy' + special)


@pytest.mark.parametrize('data', [
    {}, {'username': 'Alice123'}, {'password': 'Ab1!xy'},
    {'username': '', 'password': 'Ab1!xy'},
    {'username': 'Alice Smith', 'password': 'Ab1!xy'},
    {'username': 'éclair', 'password': 'Ab1!xy'},
    {'username': 'Alice123', 'password': ''},
    {'username': 'Alice123', 'password': 'Ab1!x'},
    {'username': 'Alice123', 'password': 'abcdef1!'},
    {'username': 'Alice123', 'password': 'ABCDEF1!'},
    {'username': 'Alice123', 'password': 'Abcdef!'},
    {'username': 'Alice123', 'password': 'Abcde1 '},
    {'username': 'Alice123', 'password': 'Abcde1💫'},
])
def test_server_rejects_invalid_submissions(client, data):
    response = client.post('/', data=data)
    assert response.status_code == 400
    html = response.get_data(as_text=True)
    assert 'Please correct the highlighted fields.' in html
    assert 'Registration successful' not in html


def test_server_confirms_valid_submission_without_echoing_password(client):
    response = client.post('/', data={'username': 'Alice123', 'password': 'Ab1!xy'})
    assert response.status_code == 200
    html = response.get_data(as_text=True)
    assert 'Registration successful' in html
    assert 'Alice123' in html
    assert 'Ab1!xy' not in html


def test_invalid_submission_retains_escaped_username_and_field_error(client):
    response = client.post('/', data={'username': '<script>alert(1)</script>', 'password': 'Ab1!xy'})
    html = response.get_data(as_text=True)
    assert '&lt;script&gt;' in html
    assert '<script>alert(1)</script>' not in html
    assert 'Use only ASCII letters and numbers.' in html
    assert 'Ab1!xy' not in html


def test_invalid_password_displays_field_error(client):
    response = client.post('/', data={'username': 'Alice123', 'password': 'short'})
    assert 'Password must meet all five requirements.' in response.get_data(as_text=True)
