let registration = {|<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Create Account</title>
<style>
* { box-sizing: border-box; }
body { margin: 0; min-height: 100vh; display: grid; place-items: center; padding: 48px 20px;
  font-family: Inter, ui-sans-serif, system-ui, sans-serif; color: #18283c; line-height: 1.5;
  background: radial-gradient(ellipse at 15% 10%, #e3ecff 0, transparent 48%), radial-gradient(ellipse at 90% 90%, #e0ecea 0, transparent 45%), #f3f5f8; }
main { width: 100%; max-width: 540px; padding: 40px; border: 1px solid #dbe3ee; border-radius: 24px;
  background: #fff; box-shadow: 0 20px 70px #233b6510; }
h1 { margin: 0 0 32px; font-size: 32px; font-weight: 650; letter-spacing: -1.2px; text-align: center; }
label { display: block; margin: 0 0 8px; font-weight: 600; font-size: 15px; }
input { display: block; width: 100%; min-height: 52px; border: 1px solid #aebbcf; border-radius: 10px;
  padding: 12px 14px; color: #18283c; background: #fff; font: inherit; }
input:focus { border-color: #2859c5; }
input:focus-visible, button:focus-visible { outline: 3px solid #aac6ff; outline-offset: 3px; }
p, li { color: #52627a; font-size: 13px; }
#username-hint { margin: 8px 0 28px; }
.password-row { position: relative; }
#password { padding-right: 56px; }
#toggle-password { position: absolute; top: 0; right: 0; width: 52px; height: 52px; padding: 14px;
  color: #52627a; background: transparent; border: 0; border-radius: 10px; cursor: pointer; }
#toggle-password:hover { color: #2859c5; background: #edf3ff; }
svg { width: 22px; height: 22px; display: block; }
ul { padding-left: 19px; margin: 14px 0 28px; }
li { margin: 5px 0; padding-left: 2px; }
li::marker { color: #7190bd; }
#register { display: block; width: 100%; height: 52px; border: 0; border-radius: 10px;
  font: inherit; font-weight: 650; color: #fff; background: #2859c5; cursor: pointer; }
#register:hover:not(:disabled) { background: #1c46a4; }
#register:disabled { color: #526b95; background: #e2eaf9; cursor: not-allowed; }
@media (max-width: 480px) { body { padding: 24px 16px; } main { padding: 28px 24px; border-radius: 20px; } h1 { font-size: 28px; } }
</style></head>
<body><main>
<h1>Create Account</h1>
<form method="post" action="/">
  <label for="username">Username</label>
  <input id="username" name="username" type="text" required aria-describedby="username-hint">
  <p id="username-hint">Only ASCII letters (A–Z, a–z) and digits (0–9). No spaces.</p>
  <label for="password">Password</label>
  <div class="password-row">
    <input id="password" name="password" type="password" required aria-describedby="password-requirements">
    <button id="toggle-password" type="button" aria-label="Show password"><svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg></button>
  </div>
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
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
});
</script>
</body></html>|}

let confirmation = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>Registration successful</title></head><body><main><h1>Registration successful</h1><p>Your registration is complete.</p></main></body></html>"
