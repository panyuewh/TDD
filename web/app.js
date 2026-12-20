const password = document.getElementById('password');
const toggle = document.getElementById('toggle-password');
const username = document.getElementById('username');
const register = document.getElementById('register');
const passwordRules = value => [Array.from(value).length >= 6,
  /[A-Z]/.test(value), /[a-z]/.test(value), /[0-9]/.test(value),
  /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value)];
const validUsername = value => value.length > 0 && !/[^A-Za-z0-9]/.test(value);
const usernameFeedback = document.getElementById('username-feedback');
const passwordFeedback = document.getElementById('password-feedback');
const requirements = Array.from(document.querySelectorAll('#password-requirements li'));
requirements.forEach(item => {
  const label = document.createElement('span');
  label.textContent = item.textContent;
  const mark = document.createElement('span');
  mark.className = 'requirement-mark';
  mark.setAttribute('aria-hidden', 'true');
  item.replaceChildren(mark, label);
});
const update = () => {
  register.disabled = !(validUsername(username.value) && passwordRules(password.value).every(Boolean));
};
username.addEventListener('input', () => {
  const valid = validUsername(username.value);
  username.setAttribute('aria-invalid', String(!valid));
  username.setAttribute('aria-describedby', 'username-hint username-feedback');
  usernameFeedback.hidden = false;
  usernameFeedback.textContent = valid ? 'Username is valid.'
    : username.value === '' ? 'Username is required.' : 'Use only ASCII letters and digits.';
  update();
});
password.addEventListener('input', () => {
  const rules = passwordRules(password.value);
  passwordFeedback.hidden = false;
  passwordFeedback.textContent = `${rules.filter(Boolean).length} of 5 requirements met.`;
  requirements.forEach((item, index) => {
    item.firstChild.textContent = rules[index] ? '✓ ' : '';
    item.classList.toggle('met', rules[index]);
  });
  update();
});
update();
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
});
