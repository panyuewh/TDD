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
username.addEventListener("input", updateEligibility);
password.addEventListener("input", updateEligibility);
updateEligibility();
