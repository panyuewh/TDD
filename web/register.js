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
function update() {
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
