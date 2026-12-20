const password = document.getElementById("password");
const visibility = document.getElementById("password-visibility");
const username = document.getElementById("username");
const register = document.querySelector('button[type="submit"]');
const usernameHint = document.getElementById("username-hint");
const usernameError = document.getElementById("username-error");
const passwordRules = Array.from(document.querySelectorAll("#password-guidance li"));
const passwordRuleText = passwordRules.map(rule => rule.textContent);

function updateRegistration() {
  const validUsername = /^[A-Za-z0-9]+$/.test(username.value);
  const value = password.value;
  const requirements = [
    Array.from(value).length >= 6,
    /[A-Z]/.test(value),
    /[a-z]/.test(value),
    /[0-9]/.test(value),
    /[\x21-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]/.test(value)
  ];
  const validPassword = requirements.every(Boolean);
  register.disabled = !(validUsername && validPassword);
  const invalidUsername = username.value !== "" && !validUsername;
  usernameHint.hidden = invalidUsername;
  usernameError.hidden = !invalidUsername;
  if (username.value === "") username.removeAttribute("aria-invalid");
  else username.setAttribute("aria-invalid", String(!validUsername));
  passwordRules.forEach((rule, index) => {
    if (value === "") {
      rule.removeAttribute("aria-label");
      rule.removeAttribute("data-state");
      rule.querySelector(".rule-marker")?.remove();
    } else {
      const met = requirements[index];
      rule.setAttribute("aria-label", `${met ? "Met" : "Not met"}: ${passwordRuleText[index]}`);
      rule.dataset.state = met ? "met" : "unmet";
      let marker = rule.querySelector(".rule-marker");
      if (!marker) {
        marker = document.createElement("span");
        marker.className = "rule-marker";
        marker.setAttribute("aria-hidden", "true");
        rule.prepend(marker);
      }
      marker.textContent = met ? "✓" : "○";
    }
  });
}

username.addEventListener("input", updateRegistration);
password.addEventListener("input", updateRegistration);

visibility.addEventListener("click", () => {
  const reveal = password.type === "password";
  password.type = reveal ? "text" : "password";
  visibility.setAttribute("aria-label", reveal ? "Hide password" : "Show password");
  document.getElementById("eye-slash").style.display = reveal ? "inline" : "none";
});
