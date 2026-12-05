const apiBaseUrl = document.documentElement.dataset.api || "http://127.0.0.1:8083";
const tokenStorageKey = "flutter.dumbdate_token";

function setUpHeader() {
  const header = document.querySelector(".site-header");
  const menuToggle = document.querySelector(".menu-toggle");
  if (header) {
    const updateScrolled = () => header.classList.toggle("is-scrolled", window.scrollY > 8);
    updateScrolled();
    window.addEventListener("scroll", updateScrolled, { passive: true });
  }
  if (!menuToggle) return;
  const setMenuOpen = (isOpen) => {
    document.body.classList.toggle("menu-open", isOpen);
    menuToggle.setAttribute("aria-expanded", String(isOpen));
    menuToggle.setAttribute("aria-label", isOpen ? "Close menu" : "Open menu");
  };
  menuToggle.addEventListener("click", () => setMenuOpen(!document.body.classList.contains("menu-open")));
  document.querySelectorAll(".mobile-menu a").forEach((link) => link.addEventListener("click", () => setMenuOpen(false)));
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") setMenuOpen(false);
  });
  window.addEventListener("resize", () => {
    if (window.innerWidth > 1020) setMenuOpen(false);
  });
}

function setUpNewsletter() {
  document.querySelectorAll(".newsletter").forEach((form) => {
    form.addEventListener("submit", (event) => {
      event.preventDefault();
      const note = form.parentElement.querySelector(".newsletter-note");
      if (note) note.textContent = "Thanks. This is a sample site, so nothing was sent.";
      form.reset();
    });
  });
}

function setUpBillingToggle() {
  const toggle = document.querySelector(".billing-toggle");
  if (!toggle) return;
  const buttons = toggle.querySelectorAll("button");
  const showPeriod = (period) => {
    buttons.forEach((button) => button.setAttribute("aria-pressed", String(button.dataset.period === period)));
    document.querySelectorAll("[data-price]").forEach((element) => {
      const prices = JSON.parse(element.dataset.price);
      element.querySelector("strong").textContent = prices[period].amount;
      const note = element.parentElement.querySelector(".price-note");
      if (note) note.textContent = prices[period].note;
    });
  };
  buttons.forEach((button) => button.addEventListener("click", () => showPeriod(button.dataset.period)));
}

function setUpHelpSearch() {
  const searchInput = document.querySelector("#help-search");
  if (!searchInput) return;
  const sections = document.querySelectorAll(".help-section");
  const noResults = document.querySelector(".no-results");
  const filter = () => {
    const query = searchInput.value.trim().toLowerCase();
    let visibleCount = 0;
    sections.forEach((section) => {
      let sectionMatches = 0;
      section.querySelectorAll("details").forEach((question) => {
        const matches = !query || question.textContent.toLowerCase().includes(query);
        question.hidden = !matches;
        question.open = Boolean(query) && matches;
        if (matches) sectionMatches += 1;
      });
      section.hidden = sectionMatches === 0;
      visibleCount += sectionMatches;
    });
    noResults.classList.toggle("is-visible", visibleCount === 0);
  };
  searchInput.addEventListener("input", filter);
  document.querySelector(".search-box")?.addEventListener("submit", (event) => {
    event.preventDefault();
    filter();
    document.querySelector("#questions")?.scrollIntoView({ behavior: "smooth" });
  });
  document.querySelectorAll("[data-search]").forEach((button) => {
    button.addEventListener("click", () => {
      searchInput.value = button.dataset.search;
      filter();
      document.querySelector("#questions")?.scrollIntoView({ behavior: "smooth" });
    });
  });
  const initialQuery = new URLSearchParams(window.location.search).get("q");
  if (initialQuery) {
    searchInput.value = initialQuery;
    filter();
  }
}

function setUpStoryForm() {
  const form = document.querySelector("#story-form");
  if (!form) return;
  form.addEventListener("submit", (event) => {
    event.preventDefault();
    form.querySelector(".form-success").classList.add("is-visible");
    form.reset();
  });
}

function showError(form, message) {
  const errorBox = form.querySelector(".form-error");
  errorBox.textContent = message;
  errorBox.classList.add("is-visible");
}

function clearError(form) {
  form.querySelector(".form-error").classList.remove("is-visible");
}

async function postToApi(path, body) {
  let response;
  try {
    response = await fetch(apiBaseUrl + path, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
  } catch (networkError) {
    throw new Error("We can't reach DumbDate right now. Check your connection and try again.");
  }
  let payload = {};
  try {
    payload = await response.json();
  } catch (parseError) {
    payload = {};
  }
  if (!response.ok) {
    if (response.status === 404) throw new Error("Sign-up isn't open yet. Try again in a few minutes.");
    throw new Error(payload.error || payload.message || "Something went wrong. Try again.");
  }
  if (!payload.token) throw new Error("Something went wrong. Try again.");
  return payload;
}

function finishSignIn(token) {
  localStorage.setItem(tokenStorageKey, JSON.stringify(token));
  window.location.href = "/app/";
}

function setBusy(button, isBusy, busyLabel) {
  if (!button) return;
  if (isBusy) {
    button.dataset.label = button.textContent;
    button.textContent = busyLabel;
  } else if (button.dataset.label) {
    button.textContent = button.dataset.label;
  }
  button.disabled = isBusy;
}

function setUpLoginForm() {
  const form = document.querySelector("#login-form");
  if (!form) return;
  const submitButton = form.querySelector("button[type=submit]");
  const logIn = async (email, password, busyButton, busyLabel) => {
    clearError(form);
    setBusy(busyButton, true, busyLabel);
    try {
      const result = await postToApi("/api/auth/login", { email, password });
      finishSignIn(result.token);
    } catch (error) {
      showError(form, error.message);
      setBusy(busyButton, false);
    }
  };
  form.addEventListener("submit", (event) => {
    event.preventDefault();
    const email = form.email.value.trim();
    const password = form.password.value;
    if (!email || !password) {
      showError(form, "Enter your email and password.");
      return;
    }
    logIn(email, password, submitButton, "Logging in");
  });
  document.querySelectorAll(".demo-button").forEach((button) => {
    button.addEventListener("click", () => {
      form.email.value = button.dataset.email;
      form.password.value = button.dataset.password;
      const label = button.querySelector("em");
      setBusy(label, true, "Opening");
      document.querySelectorAll(".demo-button").forEach((other) => (other.disabled = true));
      logIn(button.dataset.email, button.dataset.password, null).finally(() => {
        setBusy(label, false);
        document.querySelectorAll(".demo-button").forEach((other) => (other.disabled = false));
      });
    });
  });
  const togglePassword = form.querySelector(".toggle-password");
  togglePassword?.addEventListener("click", () => {
    const isHidden = form.password.type === "password";
    form.password.type = isHidden ? "text" : "password";
    togglePassword.textContent = isHidden ? "Hide" : "Show";
  });
}

function ageFrom(birthDate) {
  const today = new Date();
  const birth = new Date(birthDate + "T00:00:00");
  let age = today.getFullYear() - birth.getFullYear();
  const birthdayPassed =
    today.getMonth() > birth.getMonth() || (today.getMonth() === birth.getMonth() && today.getDate() >= birth.getDate());
  if (!birthdayPassed) age -= 1;
  return age;
}

function setUpSignupForm() {
  const form = document.querySelector("#signup-form");
  if (!form) return;
  const submitButton = form.querySelector("button[type=submit]");
  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    clearError(form);
    const firstName = form.firstName.value.trim();
    const email = form.email.value.trim();
    const password = form.password.value;
    const birthDate = form.birthDate.value;
    const gender = form.querySelector("input[name=gender]:checked")?.value;
    if (!firstName || !email || !password || !birthDate || !gender) {
      showError(form, "Fill in every field to make your account.");
      return;
    }
    if (password.length < 8) {
      showError(form, "Use at least 8 characters for your password.");
      return;
    }
    if (ageFrom(birthDate) < 18) {
      showError(form, "You need to be 18 or older to join DumbDate.");
      return;
    }
    setBusy(submitButton, true, "Making your account");
    try {
      const result = await postToApi("/api/auth/signup", { firstName, email, password, birthDate, gender });
      finishSignIn(result.token);
    } catch (error) {
      showError(form, error.message);
      setBusy(submitButton, false);
    }
  });
}

setUpHeader();
setUpNewsletter();
setUpBillingToggle();
setUpHelpSearch();
setUpStoryForm();
setUpLoginForm();
setUpSignupForm();
