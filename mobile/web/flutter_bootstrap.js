{{flutter_js}}
{{flutter_build_config}}

(function () {
  var host = window.MoiWeb;

  function status(label, progress) {
    if (host && typeof host.setStatus === "function") {
      host.setStatus(label, progress);
    }
  }

  function fail(message) {
    if (host && typeof host.showError === "function") {
      host.showError(message);
    }
  }

  status("دریافت برنامه…", 22);

  try {
    _flutter.loader.load({
      onEntrypointLoaded: async function (engineInitializer) {
        try {
          status("راه‌اندازی موتور…", 58);
          var appRunner = await engineInitializer.initializeEngine();
          status("آماده‌سازی رابط…", 84);
          await appRunner.runApp();
          status("ورود به نمونه…", 96);
        } catch (error) {
          fail("راه‌اندازی برنامه انجام نشد.");
          throw error;
        }
      },
    });
  } catch (error) {
    fail("بارگذاری برنامه انجام نشد.");
  }
})();
