const password = document.getElementById('password');
const toggle = document.getElementById('password-toggle');
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  toggle.setAttribute('aria-pressed', String(show));
});
const username = document.getElementById('username');
const register = document.querySelector('button[type="submit"]');
const validUsername = value => /^[A-Za-z0-9]+$/.test(value);
const passwordRules = [
  ['length', value => Array.from(value).length >= 6],
  ['upper', value => /[A-Z]/.test(value)],
  ['lower', value => /[a-z]/.test(value)],
  ['digit', value => /[0-9]/.test(value)],
  ['symbol', value => /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value)]
];
const validPassword = value => passwordRules.every(([, check]) => check(value));
function updateValidity() {
  register.disabled = !(validUsername(username.value) && validPassword(password.value));
}
username.addEventListener('input', () => {
  const valid = validUsername(username.value);
  username.setAttribute('aria-invalid', String(!valid));
  document.getElementById('username-feedback').textContent = valid ? '' :
    username.value ? 'Use only letters and digits.' : 'Enter a username.';
  updateValidity();
});
password.addEventListener('input', () => {
  password.setAttribute('aria-invalid', String(!validPassword(password.value)));
  for (const [id, check] of passwordRules) {
    const rule = document.getElementById(`rule-${id}`);
    const met = check(password.value);
    rule.dataset.met = String(met);
    rule.querySelector('.rule-state').textContent = met ? '✓' : '○';
    rule.setAttribute('aria-label', `${met ? 'Met' : 'Needed'}: ${rule.querySelector('span:last-child').textContent}`);
  }
  updateValidity();
});
updateValidity();
