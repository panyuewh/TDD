'use strict';
const form = document.querySelector('form');
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const validUsername = value => /^[A-Za-z0-9]+$/.test(value);
const passwordRules = value => [
  Array.from(value).length >= 6,
  /[A-Z]/.test(value),
  /[a-z]/.test(value),
  /[0-9]/.test(value),
  /[!-/:-@\[-`{-~]/.test(value)
];
function update() {
  register.disabled = !validUsername(username.value) || !passwordRules(password.value).every(Boolean);
}
form.addEventListener('input', update);
update();
