const password = document.getElementById('password');
const toggle = document.getElementById('password-toggle');
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.textContent = show ? 'Hide password' : 'Show password';
});
const username = document.getElementById('username');
const register = document.querySelector('button[type="submit"]');
const validUsername = value => /^[A-Za-z0-9]+$/.test(value);
const validPassword = value => Array.from(value).length >= 6 &&
  /[A-Z]/.test(value) && /[a-z]/.test(value) && /[0-9]/.test(value) &&
  /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value);
function updateValidity() {
  register.disabled = !(validUsername(username.value) && validPassword(password.value));
}
username.addEventListener('input', updateValidity);
password.addEventListener('input', updateValidity);
updateValidity();
