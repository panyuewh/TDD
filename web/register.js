'use strict';
const form = document.querySelector('form');
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const feedback = document.querySelector('#feedback');
let submitting = false;
const validUsername = value => /^[A-Za-z0-9]+$/.test(value);
const passwordRules = value => [
  Array.from(value).length >= 6,
  /[A-Z]/.test(value),
  /[a-z]/.test(value),
  /[0-9]/.test(value),
  /[!-/:-@\[-`{-~]/.test(value)
];
const requirements = [...document.querySelectorAll('#password-requirements li')];
const requirementLabels = requirements.map(item => item.textContent);
function update() {
  const rules = passwordRules(password.value);
  requirements.forEach((item, index) => {
    item.dataset.met = String(rules[index]);
    item.textContent = (rules[index] ? 'Met: ' : '') + requirementLabels[index];
  });
  username.setAttribute('aria-invalid', String(username.value !== '' && !validUsername(username.value)));
  password.setAttribute('aria-invalid', String(password.value !== '' && !rules.every(Boolean)));
  document.querySelector('#username-error').textContent = username.value !== '' && !validUsername(username.value)
    ? 'Use only ASCII letters and digits.' : '';
  feedback.textContent = '';
  register.disabled = submitting || !validUsername(username.value) || !passwordRules(password.value).every(Boolean);
}
form.addEventListener('input', update);
update();

form.addEventListener('submit', async event => {
  event.preventDefault();
  if (submitting) return;
  submitting = true;
  register.disabled = true;
  form.setAttribute('aria-busy', 'true');
  let message;
  try {
    const response = await fetch('/register', {
      method: 'POST',
      body: new URLSearchParams(new FormData(form))
    });
    const result = await response.json();
    message = result.message;
    feedback.dataset.success = String(result.success);
  } catch {
    message = 'Unable to register. Please try again.';
    feedback.dataset.success = 'false';
  } finally {
    submitting = false;
    form.setAttribute('aria-busy', 'false');
    update();
    feedback.textContent = message;
  }
});

const toggle = document.querySelector('#toggle-password');
toggle.addEventListener('click', () => {
  const visible = password.type === 'password';
  password.type = visible ? 'text' : 'password';
  toggle.setAttribute('aria-label', visible ? 'Hide password' : 'Show password');
  toggle.setAttribute('aria-pressed', String(visible));
});
