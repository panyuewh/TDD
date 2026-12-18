const form = document.querySelector('form');
const username = document.querySelector('#username');
const password = document.querySelector('#password');
const register = document.querySelector('#register');
const feedback = document.querySelector('#feedback');
let submitting = false;

function validUsername(value) {
  return value.length > 0 && !/[^A-Za-z0-9]/.test(value);
}
function passwordRequirements(value) {
  return [[...value].length >= 6, /[A-Z]/.test(value), /[a-z]/.test(value),
    /[0-9]/.test(value), /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value)];
}
function validPassword(value) {
  return passwordRequirements(value).every(Boolean);
}
function update() {
  const usernameInvalid = username.value !== '' && !validUsername(username.value);
  username.setAttribute('aria-invalid', String(usernameInvalid));
  password.setAttribute('aria-invalid', String(password.value !== '' && !validPassword(password.value)));
  document.querySelector('#username-error').textContent = usernameInvalid
    ? 'Use only ASCII letters and digits.' : '';
  const requirements = passwordRequirements(password.value);
  document.querySelectorAll('#password-requirements li').forEach((item, index) => {
    item.dataset.met = String(requirements[index]);
    item.querySelector('.requirement-state').textContent = requirements[index] ? 'Met: ' : 'Required: ';
  });
  register.disabled = submitting || !(validUsername(username.value) && validPassword(password.value));
}
function edited() {
  feedback.textContent = '';
  feedback.removeAttribute('data-state');
  update();
}
username.addEventListener('input', edited);
password.addEventListener('input', edited);
update();

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  if (submitting) return;
  submitting = true;
  update();
  feedback.textContent = 'Registering…';
  try {
    const response = await fetch(form.action, {
      method: 'POST',
      body: new URLSearchParams(new FormData(form))
    });
    const result = await response.json();
    feedback.textContent = result.message;
    feedback.dataset.state = response.ok ? 'success' : 'error';
  } catch {
    feedback.textContent = 'Unable to register. Please try again.';
    feedback.dataset.state = 'error';
  } finally {
    submitting = false;
    update();
  }
});

const toggle = document.querySelector('#toggle-password');
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.setAttribute('aria-pressed', String(show));
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  toggle.title = show ? 'Hide password' : 'Show password';
});
