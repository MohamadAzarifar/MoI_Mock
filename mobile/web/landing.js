(function () {
  var ENTERED_KEY = "moi.web.entered";
  var bootstrapRequested = false;
  var intro = document.getElementById("intro");
  var loading = document.getElementById("app-loading");
  var progressBar = document.getElementById("load-progress");
  var statusEl = document.getElementById("load-status");
  var errorBox = document.getElementById("load-error");
  var retryButton = document.getElementById("load-retry");
  var enterButtons = document.querySelectorAll("[data-enter-app]");

  function setStatus(label, progress) {
    if (statusEl && label) statusEl.textContent = label;
    if (progressBar && typeof progress === "number") {
      progressBar.style.width = Math.max(8, Math.min(100, progress)) + "%";
    }
  }

  function showLoader() {
    document.body.classList.add("is-entering");
    if (intro) intro.hidden = true;
    if (loading) {
      loading.hidden = false;
      loading.classList.add("is-visible");
    }
    if (errorBox) errorBox.classList.remove("is-visible");
    enterButtons.forEach(function (button) {
      button.disabled = true;
    });
  }

  function showError(message) {
    setStatus(message || "بارگذاری انجام نشد.", 100);
    if (errorBox) errorBox.classList.add("is-visible");
    enterButtons.forEach(function (button) {
      button.disabled = false;
    });
  }

  function finishLoading() {
    setStatus("آماده است.", 100);
    window.setTimeout(function () {
      if (loading) loading.remove();
      if (intro) intro.remove();
      document.querySelector(".skip-link")?.remove();
      document.body.classList.remove("is-entering");
    }, 180);
  }

  function loadBootstrap() {
    if (bootstrapRequested) return;
    bootstrapRequested = true;
    setStatus("دریافت برنامه…", 16);

    var script = document.createElement("script");
    script.src = "flutter_bootstrap.js";
    script.async = true;
    script.onerror = function () {
      bootstrapRequested = false;
      showError("دریافت فایل‌های برنامه انجام نشد.");
    };
    document.body.appendChild(script);
  }

  function enterApp() {
    try {
      sessionStorage.setItem(ENTERED_KEY, "1");
    } catch (_) {}
    showLoader();
    setStatus("آماده‌سازی بارگذاری…", 10);
    loadBootstrap();
  }

  function shouldAutoStart() {
    var params = new URLSearchParams(window.location.search);
    if (params.has("app")) return true;
    if (window.location.hash.startsWith("#/")) return true;
    if (window.matchMedia("(display-mode: standalone)").matches) return true;
    try {
      if (sessionStorage.getItem(ENTERED_KEY) === "1") return true;
    } catch (_) {}
    return false;
  }

  window.MoiWeb = {
    setStatus: setStatus,
    showError: showError,
    finishLoading: finishLoading,
  };

  enterButtons.forEach(function (button) {
    button.addEventListener("click", enterApp);
  });

  if (retryButton) {
    retryButton.addEventListener("click", function () {
      window.location.reload();
    });
  }

  window.addEventListener("flutter-first-frame", finishLoading);

  if (shouldAutoStart()) {
    enterApp();
  }
})();
