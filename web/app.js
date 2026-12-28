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
  const validate = () => {
    register.disabled = !(/^[A-Za-z0-9]+$/.test(username.value)
      && passwordChecks(password.value).every(Boolean));
  };
  username.addEventListener('input', validate);
  password.addEventListener('input', validate);
  validate();
}
