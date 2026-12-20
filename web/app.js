const password = document.getElementById('password');
const toggle = document.getElementById('toggle-password');
const username = document.getElementById('username');
const register = document.getElementById('register');
const validPassword = value => Array.from(value).length >= 6
  && /[A-Z]/.test(value) && /[a-z]/.test(value) && /[0-9]/.test(value)
  && /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value);
const update = () => {
  register.disabled = !(/^[A-Za-z0-9]+$/.test(username.value) && validPassword(password.value));
};
username.addEventListener('input', update);
password.addEventListener('input', update);
update();
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
});
