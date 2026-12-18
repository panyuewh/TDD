import importlib.util


def test_registration_page():
    assert importlib.util.find_spec('app') is not None, 'Registration application is missing'
    from app import app

    response = app.test_client().get('/')
    assert response.status_code == 200
    html = response.get_data(as_text=True)
    for text in ('Create account', 'Username', 'Password', 'Register'):
        assert text in html
