const form = document.querySelector('form');
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');

function validUsername(value) {
  return value.length > 0 && !/[^A-Za-z0-9]/.test(value);
}
function validPassword(value) {
  return [...value].length >= 6 && /[A-Z]/.test(value) && /[a-z]/.test(value)
    && /[0-9]/.test(value) && /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value);
}
function update() {
  register.disabled = !(validUsername(username.value) && validPassword(password.value));
}
username.addEventListener('input', update);
password.addEventListener('input', update);
update();
