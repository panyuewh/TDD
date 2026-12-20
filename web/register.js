const password = document.getElementById("password");
const visibility = document.getElementById("password-visibility");
const username = document.getElementById("username");
const register = document.querySelector('button[type="submit"]');

function updateRegistration() {
  const validUsername = /^[A-Za-z0-9]+$/.test(username.value);
  const value = password.value;
  const validPassword = Array.from(value).length >= 6
    && /[A-Z]/.test(value)
    && /[a-z]/.test(value)
    && /[0-9]/.test(value)
    && /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value);
  register.disabled = !(validUsername && validPassword);
}

username.addEventListener("input", updateRegistration);
password.addEventListener("input", updateRegistration);

visibility.addEventListener("click", () => {
  const reveal = password.type === "password";
  password.type = reveal ? "text" : "password";
  visibility.setAttribute("aria-label", reveal ? "Hide password" : "Show password");
  document.getElementById("eye-slash").style.display = reveal ? "inline" : "none";
});
