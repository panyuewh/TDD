const form = document.querySelector('form');
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = form.querySelector('[type="submit"]');

function updateValidity(event) {
  const usernameValid = username.value.length > 0 && !/[^A-Za-z0-9]/.test(username.value);
  const passwordValid = Array.from(password.value).length >= 6
    && /[A-Z]/.test(password.value)
    && /[a-z]/.test(password.value)
    && /[0-9]/.test(password.value)
    && /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(password.value);

  register.disabled = !(usernameValid && passwordValid);
  for (const [field, valid] of [[username, usernameValid], [password, passwordValid]]) {
    if (field.value || event?.target === field) {
      field.setAttribute('aria-invalid', String(!valid));
    }
  }
}

form.addEventListener('input', updateValidity);
form.addEventListener('change', updateValidity);
form.addEventListener('submit', (event) => {
  updateValidity();
  if (register.disabled) event.preventDefault();
});
window.addEventListener('pageshow', updateValidity);
updateValidity();

const toggle = document.querySelector('#toggle-password');
toggle.addEventListener('click', () => {
  const visible = password.type === 'password';
  password.type = visible ? 'text' : 'password';
  toggle.textContent = visible ? 'Hide password' : 'Show password';
  toggle.setAttribute('aria-pressed', String(visible));
});
