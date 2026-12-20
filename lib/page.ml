let registration = {|<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Create Account</title></head>
<body><main>
<h1>Create Account</h1>
<form method="post" action="/">
  <label for="username">Username</label>
  <input id="username" name="username" type="text" required aria-describedby="username-hint">
  <p id="username-hint">Only ASCII letters (A–Z, a–z) and digits (0–9). No spaces.</p>
  <label for="password">Password</label>
  <input id="password" name="password" type="password" required aria-describedby="password-requirements">
  <button id="toggle-password" type="button">Show password</button>
  <ul id="password-requirements">
    <li>At least 6 characters</li>
    <li>One uppercase ASCII letter (A–Z)</li>
    <li>One lowercase ASCII letter (a–z)</li>
    <li>One digit (0–9)</li>
    <li>One ASCII punctuation character, such as !, @ or # (whitespace does not count)</li>
  </ul>
  <button id="register" type="submit" disabled>Register</button>
</form>
</main>
<script>
const password = document.getElementById('password');
const toggle = document.getElementById('toggle-password');
const username = document.getElementById('username');
const register = document.getElementById('register');
const validPassword = value => Array.from(value).length >= 6
  && /[A-Z]/.test(value) && /[a-z]/.test(value) && /[0-9]/.test(value)
  && /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value);
const update = () => {
  register.disabled = !(/^[A-Za-z0-9]+$/.test(username.value) && validPassword(password.value));
};
username.addEventListener('input', update);
password.addEventListener('input', update);
update();
toggle.addEventListener('click', () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.textContent = show ? 'Hide password' : 'Show password';
});
</script>
</body></html>|}

let confirmation = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>Registration successful</title></head><body><main><h1>Registration successful</h1><p>Your registration is complete.</p></main></body></html>"
