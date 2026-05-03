const categories = ["Health", "Work", "Learning", "Money", "Personal"];
const storageKey = "tiny-wins:v1";

const form = document.querySelector("#win-form");
const textInput = document.querySelector("#win-text");
const categoryGrid = document.querySelector("#category-grid");
const historyList = document.querySelector("#history-list");
const emptyState = document.querySelector("#empty-state");
const streakCount = document.querySelector("#streak-count");
const weekCount = document.querySelector("#week-count");
const totalCount = document.querySelector("#total-count");
const todayLabel = document.querySelector("#today-label");
const clearButton = document.querySelector("#clear-button");

const formatter = new Intl.DateTimeFormat(undefined, {
  weekday: "long",
  month: "short",
  day: "numeric",
});

function dateKey(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}
const todayKey = () => dateKey(new Date());

function loadWins() {
  try {
    return JSON.parse(localStorage.getItem(storageKey)) ?? [];
  } catch {
    return [];
  }
}

function saveWins(wins) {
  localStorage.setItem(storageKey, JSON.stringify(wins));
}

function daysAgo(days) {
  const date = new Date();
  date.setHours(0, 0, 0, 0);
  date.setDate(date.getDate() - days);
  return dateKey(date);
}

function calculateStreak(wins) {
  const dates = new Set(wins.map((win) => win.date));
  let streak = 0;

  while (dates.has(daysAgo(streak))) {
    streak += 1;
  }

  return streak;
}

function renderCategories() {
  categoryGrid.innerHTML = categories
    .map((category, index) => `
      <label class="category-option">
        <input type="radio" name="category" value="${category}" ${index === 0 ? "checked" : ""}>
        <span>${category}</span>
      </label>
    `)
    .join("");
}

function render() {
  const wins = loadWins().sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  const recentWins = wins.slice(0, 14);
  const firstWeekDate = daysAgo(6);

  todayLabel.textContent = formatter.format(new Date());
  streakCount.textContent = calculateStreak(wins);
  weekCount.textContent = wins.filter((win) => win.date >= firstWeekDate).length;
  totalCount.textContent = wins.length;
  clearButton.disabled = wins.length === 0;

  historyList.innerHTML = recentWins
    .map((win) => `
      <li class="win-item">
        <div class="win-meta">
          <time datetime="${win.date}">${formatter.format(new Date(`${win.date}T12:00:00`))}</time>
          <span class="tag ${win.category}">${win.category}</span>
        </div>
        <p class="win-text">${escapeHtml(win.text)}</p>
      </li>
    `)
    .join("");

  emptyState.classList.toggle("is-hidden", wins.length > 0);
}

function escapeHtml(value) {
  return value.replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#039;",
  })[character]);
}

form.addEventListener("submit", (event) => {
  event.preventDefault();

  const formData = new FormData(form);
  const text = formData.get("win").trim();
  const category = formData.get("category");

  if (!text) {
    textInput.focus();
    return;
  }

  const wins = loadWins();
  wins.push({
    id: crypto.randomUUID(),
    text,
    category,
    date: todayKey(),
    createdAt: new Date().toISOString(),
  });

  saveWins(wins);
  form.reset();
  categoryGrid.querySelector("input").checked = true;
  textInput.focus();
  render();
});

clearButton.addEventListener("click", () => {
  if (confirm("Clear all saved wins on this device?")) {
    saveWins([]);
    render();
  }
});

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("service-worker.js");
  });
}

renderCategories();
render();
