"use strict";

const password = document.querySelector("#password");
const username = document.querySelector("#username");
const register = document.querySelector(".register");
const toggle = document.querySelector("#password-toggle");
toggle.addEventListener("click", () => {
  const show = password.type === "password";
  password.type = show ? "text" : "password";
  toggle.setAttribute("aria-label", show ? "Hide password" : "Show password");
  toggle.setAttribute("aria-pressed", String(show));
});

function passwordRules(value) {
  return {
    length: Array.from(value).length >= 6,
    upper: /[A-Z]/.test(value),
    lower: /[a-z]/.test(value),
    digit: /[0-9]/.test(value),
    punctuation: /[!-\/:-@\[-`{-~]/.test(value)
  };
}

function updateEligibility() {
  register.disabled = !(/^[A-Za-z0-9]+$/.test(username.value) &&
    Object.values(passwordRules(password.value)).every(Boolean));
}
username.addEventListener("input", () => {
  const valid = /^[A-Za-z0-9]+$/.test(username.value);
  username.setAttribute("aria-invalid", String(!valid));
  username.setAttribute("aria-describedby", "username-hint username-feedback");
  document.querySelector("#username-feedback").textContent = valid ? "Username looks good." :
    username.value ? "Only ASCII letters and numbers are allowed, without spaces." : "Username is required.";
  updateEligibility();
});
password.addEventListener("input", () => {
  const rules = passwordRules(password.value);
  const valid = Object.values(rules).every(Boolean);
  password.setAttribute("aria-invalid", String(!valid));
  password.setAttribute("aria-describedby", "password-hint password-rules password-feedback");
  for (const [rule, met] of Object.entries(rules)) {
    const item = document.querySelector(`[data-rule="${rule}"]`);
    item.dataset.state = met ? "met" : "missing";
    item.querySelector(".rule-status").textContent = met ? "Met" : "Needed";
  }
  document.querySelector("#password-feedback").textContent = valid ? "Password meets all requirements." :
    password.value ? "Complete the remaining password requirements." : "Password is required.";
  updateEligibility();
});
updateEligibility();
