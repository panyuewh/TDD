const password = document.getElementById("password");
const visibility = document.getElementById("password-visibility");

visibility.addEventListener("click", () => {
  const reveal = password.type === "password";
  password.type = reveal ? "text" : "password";
  visibility.setAttribute("aria-label", reveal ? "Hide password" : "Show password");
  document.getElementById("eye-slash").style.display = reveal ? "inline" : "none";
});
