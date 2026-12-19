'use strict';
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const form = document.querySelector('form');
const feedback = document.querySelector('#feedback');
let submitting = false;

const validUsername = value => value.length > 0 && !/[^A-Za-z0-9]/.test(value);
const validPassword = value => Array.from(value).length >= 6
  && /[A-Z]/.test(value) && /[a-z]/.test(value) && /[0-9]/.test(value)
  && /[!-/:-@\[-`{-~]/.test(value);

function update() {
  register.disabled = submitting || !validUsername(username.value) || !validPassword(password.value);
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
