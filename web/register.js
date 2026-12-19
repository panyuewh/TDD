'use strict';
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');

const validUsername = value => value.length > 0 && !/[^A-Za-z0-9]/.test(value);
const validPassword = value => Array.from(value).length >= 6
  && /[A-Z]/.test(value) && /[a-z]/.test(value) && /[0-9]/.test(value)
  && /[!-/:-@\[-`{-~]/.test(value);

function update() {
  register.disabled = !validUsername(username.value) || !validPassword(password.value);
}
document.querySelector('form').addEventListener('input', update);
update();
