'use strict';
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const form = document.querySelector('form');
const feedback = document.querySelector('#feedback');
const usernameError = document.querySelector('#username-error');
const requirements = [...document.querySelectorAll('#password-requirements li')];
const requirementLabels = requirements.map(item => item.textContent);
let submitting = false;

const validUsername = value => value.length > 0 && !/[^A-Za-z0-9]/.test(value);
const passwordRules = value => [
  Array.from(value).length >= 6,
  /[A-Z]/.test(value),
  /[a-z]/.test(value),
  /[0-9]/.test(value),
  /[!-/:-@\[-`{-~]/.test(value)
];

function update() {
  const usernameValid = validUsername(username.value);
  const rules = passwordRules(password.value);
  const passwordValid = rules.every(Boolean);
  requirements.forEach((item, index) => {
    item.dataset.met = String(rules[index]);
    item.textContent = (rules[index] ? 'Met: ' : 'Needed: ') + requirementLabels[index];
  });
  username.setAttribute('aria-invalid', String(username.value !== '' && !usernameValid));
  password.setAttribute('aria-invalid', String(password.value !== '' && !passwordValid));
  usernameError.textContent = username.value !== '' && !usernameValid
    ? 'Use only ASCII letters and digits.' : '';
  register.disabled = submitting || !usernameValid || !passwordValid;
}
form.addEventListener('input', () => {
  feedback.textContent = '';
  update();
});
update();

form.addEventListener('submit', async event => {
  event.preventDefault();
  if (submitting) return;
  submitting = true;
  update();
  form.setAttribute('aria-busy', 'true');
  try {
    const response = await fetch('/register', {
      method: 'POST',
      body: new URLSearchParams(new FormData(form))
    });
    const result = await response.json();
    feedback.textContent = result.message;
    feedback.dataset.success = String(result.success);
  } catch {
    feedback.textContent = 'Unable to register. Please try again.';
    feedback.dataset.success = 'false';
  } finally {
    submitting = false;
    form.setAttribute('aria-busy', 'false');
    update();
  }
});

const toggle = document.querySelector('#toggle-password');
toggle.addEventListener('click', () => {
  const visible = password.type === 'password';
  password.type = visible ? 'text' : 'password';
  toggle.setAttribute('aria-label', visible ? 'Hide password' : 'Show password');
  toggle.setAttribute('aria-pressed', String(visible));
});
