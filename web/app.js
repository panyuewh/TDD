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
