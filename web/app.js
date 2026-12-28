const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const toggle = document.querySelector('#toggle-password');
if (toggle) {
  toggle.addEventListener('click', () => {
    const show = password.type === 'password';
    password.type = show ? 'text' : 'password';
    toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
    toggle.setAttribute('aria-pressed', String(show));
  });
}
if (username && password && register) {
  const passwordChecks = value => [
    Array.from(value).length >= 6,
    /[A-Z]/.test(value),
    /[a-z]/.test(value),
    /[0-9]/.test(value),
    /[!-\/:-@\[-`{-~]/.test(value)
  ];
  const rules = [...document.querySelectorAll('#password-rules li')];
  rules.forEach(rule => {
    const status = document.createElement('span');
    status.className = 'rule-status';
    rule.append(status);
  });
  let usernameTouched = false;
  let passwordTouched = false;
  const validate = () => {
    const userValid = /^[A-Za-z0-9]+$/.test(username.value);
    const checks = passwordChecks(password.value);
    register.disabled = !(userValid && checks.every(Boolean));
    if (usernameTouched) {
      username.setAttribute('aria-invalid', String(!userValid));
      document.querySelector('#username-feedback').textContent = !username.value
        ? 'Username is required.' : userValid ? 'Username looks good.'
        : 'Use only ASCII letters and numbers, without spaces.';
    }
    if (passwordTouched) password.setAttribute('aria-invalid', String(!checks.every(Boolean)));
    rules.forEach((rule, index) => {
      rule.classList.toggle('met', checks[index]);
      rule.querySelector('.rule-marker').textContent = checks[index] ? '✓' : '○';
      rule.querySelector('.rule-status').textContent = passwordTouched ? (checks[index] ? 'Met' : 'Not met') : '';
    });
  };
  username.addEventListener('input', () => { usernameTouched = true; validate(); });
  password.addEventListener('input', () => { passwordTouched = true; validate(); });
  validate();
}
