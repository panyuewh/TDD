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
