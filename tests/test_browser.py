from playwright.sync_api import expect


def test_initial_form_is_accessible_and_disabled(registration_page):
    page = registration_page
    expect(page.get_by_role('button', name='Register', exact=True)).to_be_disabled()
    username = page.get_by_label('Username', exact=True)
    password = page.get_by_label('Password', exact=True)
    expect(username).to_have_attribute('required', '')
    expect(password).to_have_attribute('required', '')
    expect(password).to_have_attribute('type', 'password')
    expect(username).to_have_accessible_description('Only ASCII letters (A–Z, a–z) and numbers (0–9).')
    for requirement in ('At least 6 characters', 'One uppercase letter (A–Z)',
                        'One lowercase letter (a–z)', 'One number (0–9)',
                        'One special character (e.g. !, @, #)'):
        expect(page.get_by_text(requirement, exact=True)).to_be_visible()
    assert password.get_attribute('aria-describedby')


def test_register_is_disabled_without_javascript(browser, live_url):
    context = browser.new_context(java_script_enabled=False)
    try:
        page = context.new_page()
        page.goto(live_url)
        expect(page.get_by_role('button', name='Register', exact=True)).to_be_disabled()
    finally:
        context.close()


def test_register_tracks_validity_and_submits(registration_page):
    page = registration_page
    username = page.get_by_label('Username', exact=True)
    password = page.get_by_label('Password', exact=True)
    register = page.get_by_role('button', name='Register', exact=True)
    username.fill('Alice123')
    expect(register).to_be_disabled()
    password.fill('Ab1!xy')
    expect(register).to_be_enabled()
    username.fill('Alice_123')
    expect(register).to_be_disabled()
    expect(username).to_have_attribute('aria-invalid', 'true')
    username.fill('Alice123')
    expect(register).to_be_enabled()
    password.fill('Abcde1 ')
    expect(register).to_be_disabled()
    expect(password).to_have_attribute('aria-invalid', 'true')
    password.fill('Ab1!xy')
    expect(register).to_be_enabled()
    expect(password).to_have_attribute('aria-invalid', 'false')
    register.click()
    expect(page.get_by_role('status')).to_contain_text('Registration successful')
    expect(password).to_have_value('')
    expect(register).to_be_disabled()


def test_browser_matches_ascii_rules(registration_page):
    page = registration_page
    username = page.get_by_label('Username', exact=True)
    password = page.get_by_label('Password', exact=True)
    register = page.get_by_role('button', name='Register', exact=True)
    password.fill('Ab1!xy')
    for value, valid in [('Alice123', True), ('', False), ('Alice Smith', False),
                         ('alice_', False), ('éclair', False), ('用户1', False),
                         ('Ａlice', False), ('007', True)]:
        username.fill(value)
        assert register.is_enabled() is valid, value
    username.fill('Alice123')
    for value, valid in [('Ab1!xy', True), ('', False), ('Ab1!x', False),
                         ('abcdef1!', False), ('ABCDEF1!', False), ('Abcdef!', False),
                         ('Abcdef1', False), ('Abcde1 ', False), ('Abcde1💫', False),
                         ('Abcde1。', False), ('Äbcde1!', False), ('ABCDé1!', False),
                         ('Abcde١!', False), ('Ab1! x', True), ('A1!💫💫', False),
                         ('A1!💫💫x', True)]:
        password.fill(value)
        assert register.is_enabled() is valid, value
    import string
    for punctuation in string.punctuation:
        password.fill('Ab1xy' + punctuation)
        expect(register).to_be_enabled()


def test_password_visibility_toggle_preserves_value_and_validity(registration_page):
    page = registration_page
    password = page.get_by_label('Password', exact=True)
    password.fill('Ab1!xy')
    page.get_by_label('Username', exact=True).fill('Alice123')
    toggle = page.get_by_role('button', name='Show password', exact=True)
    toggle.click()
    expect(password).to_have_attribute('type', 'text')
    expect(password).to_have_value('Ab1!xy')
    toggle = page.get_by_role('button', name='Hide password', exact=True)
    expect(toggle).to_have_attribute('aria-pressed', 'true')
    expect(page.get_by_role('button', name='Register', exact=True)).to_be_enabled()
    toggle.press('Space')
    expect(password).to_have_attribute('type', 'password')
    expect(password).to_have_value('Ab1!xy')
    expect(page.get_by_role('button', name='Show password', exact=True)).to_have_attribute('aria-pressed', 'false')
    expect(page.get_by_role('status')).to_have_count(0)
