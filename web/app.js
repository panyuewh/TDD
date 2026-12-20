const password = document.querySelector('#password');
const toggle = document.querySelector('#toggle-password');
toggle.addEventListener('click', () => {
  const visible = password.type === 'password';
  password.type = visible ? 'text' : 'password';
  toggle.setAttribute('aria-label', visible ? 'Hide password' : 'Show password');
  toggle.setAttribute('aria-pressed', String(visible));
  document.querySelector('#eye-slash').toggleAttribute('hidden', !visible);
});

const username = document.querySelector('#username');
const register = document.querySelector('#register');
const usernameHint = document.querySelector('#username-hint');
const requirements = [...document.querySelectorAll('#password-requirements li')];
const rules = [
  value => [...value].length >= 6,
  value => /[A-Z]/.test(value),
  value => /[a-z]/.test(value),
  value => /[0-9]/.test(value),
  value => /[!-/:-@\[-`{-~]/.test(value)
];
function validate() {
  const usernameValid = /^[A-Za-z0-9]+$/.test(username.value);
  const states = rules.map(rule => rule(password.value));
  const passwordValid = states.every(Boolean);
  username.setAttribute('aria-invalid', String(!usernameValid));
  password.setAttribute('aria-invalid', String(!passwordValid));
  usernameHint.textContent = usernameValid
    ? 'Username looks good.'
    : 'Use only A–Z, a–z and 0–9. No spaces.';
  usernameHint.classList.toggle('valid', usernameValid);
  requirements.forEach((item, index) => {
    item.dataset.valid = String(states[index]);
  });
  register.disabled = !(usernameValid && passwordValid);
}
username.addEventListener('input', validate);
password.addEventListener('input', validate);
