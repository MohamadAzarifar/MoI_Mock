# کشور.دیجیتال — نمونه آفلاین Flutter

اپ فارسی و راست‌به‌چپ خدمات شهروندی بر اساس [SRS](../docs/SRS-Mobile.md) و [BRD](../docs/BRD.md). شش قلمرو و پنج تب، پرونده و اعلان مشترک، همرات مکالمه قطعی، فرم، نقشه شماتیک، نظرسنجی، داوطلبی، نوبت و پرداخت نمایشی را اجرا می‌کند. داده‌ها ساختگی‌اند و تمام عملیات داخل SQLite دستگاه انجام می‌شوند.

## اجرا

محیط مرجع: Flutter **3.44.5**، Dart **3.12.2**، Android SDK 36؛ iOS با macOS و Xcode 26.3. نسخه‌های حل‌شده بسته‌ها در `pubspec.lock` قرار دارند.

```bash
cd mobile
flutter pub get
flutter run
```

برای مرورگر (Chrome):

```bash
flutter run -d chrome
```

نسخه وب ابتدا صفحه معرفی ایستا را نشان می‌دهد و فایل‌های Flutter را دانلود نمی‌کند. با «ورود به نمونه» بارگذاری سفارشی شروع می‌شود و سپس اسپلش داخل برنامه می‌آید. در `flutter run -d chrome` اتصال ابزار اشکال‌زدایی بعد از همین ورود برقرار می‌شود. اگر نشانی از قبل مسیر برنامه داشته باشد (`#/...` یا `?app=1`) یا صفحه به‌صورت PWA نصب‌شده باز شود، معرفی رد می‌شود.

فایل‌های `web/sqlite3.wasm` و `web/drift_worker.js` برای Drift روی وب لازم‌اند. بدون هدرهای COOP/COEP هم کار می‌کند (IndexedDB)؛ برای OPFS می‌توانید `--web-header=Cross-Origin-Opener-Policy=same-origin --web-header=Cross-Origin-Embedder-Policy=require-corp` بگذارید.

در اولین اجرا سه اسلاید معرفی و سپس دو شخصیت نمونه نمایش داده می‌شود. ورود رمز، OTP یا اینترنت نمی‌خواهد. منطقه پیش‌فرض تهران، منطقه ۶ است. «پروفایل ← کنترل دمو» به خطا، تأخیر، پیشروی زمان، تغییر قانونی وضعیت و بازنشانی تأییدشده دسترسی می‌دهد.

## تولید کد و داده

```bash
python3 tool/create_seed.py
dart run build_runner build
dart run tool/generate_catalog.dart
flutter gen-l10n
dart format lib test integration_test tool
```

`assets/mock` و فایل‌های تولیدشده Drift و l10n همراه سورس نگه‌داری می‌شوند؛ نیازی به تولید دوباره برای هر اجرا نیست. متن‌های رابط در `lib/l10n/app_fa.arb` و داده‌های محتوایی در JSON قرار دارند. قلم Vazirmatn و مجوز OFL به‌صورت محلی بسته‌بندی شده‌اند.

## کنترل کیفیت

```bash
flutter analyze
flutter test
flutter devices
flutter test integration_test/citizen_journeys_test.dart -d <device-id>
```

آزمون یکپارچه هر ۱۲ سفر J-01..12 را روی همان ویجت‌ها و SQLite بومی اجرا می‌کند. آزمون مستقل پایداری، فایل دیتابیس را می‌بندد و دوباره باز می‌کند.

نتیجه واقعی اجراها و محدودیت‌ها: [گزارش آزمون](../docs/TEST_REPORT.md).

## ساخت

```bash
flutter build apk --release --target-platform android-arm64
flutter build ios --simulator
flutter build web --release
```

خروجی وب در `build/web` است. برای نصب/افزودن به صفحه اصلی، همان پوشه را روی HTTPS یا `localhost` سرو کنید. نام، توضیح و آیکن‌های وب از برند کشور.دیجیتال در `web/` تنظیم شده‌اند. صفحه معرفی وب در `web/index.html` است و راه‌اندازی Flutter با `web/flutter_bootstrap.js` تا کلیک ورود به تأخیر می‌افتد.

بسته آماده در [artifacts/dolat-man-1.0.0-arm64.apk](../artifacts/dolat-man-1.0.0-arm64.apk) است. APK حاصل از ساخت دوباره در `build/app/outputs/flutter-apk/app-release.apk` و اپ شبیه‌ساز در `build/ios/iphonesimulator/Runner.app` ایجاد می‌شود. APK این تحویل برای دستگاه Android ARM64 با Android 7.0 یا جدیدتر (minSdk24) است. برای خروجی چندمعماری `flutter build apk --release` اجرا کنید؛ نخستین ساخت به دریافت وابستگی‌های Gradle و باینری SQLite هر معماری نیاز دارد. امضای Android از پیکربندی debug پروژه اولیه برای نصب دمو استفاده می‌کند؛ انتشار فروشگاهی نیازمند شناسه و signing تولیدی است. خروجی iOS simulator برای نصب روی iPhone واقعی مناسب نیست؛ انتشار دستگاه به signing تیم توسعه نیاز دارد.

ساخت native و آزمون‌های Flutter را هم‌زمان روی یک پوشه اجرا نکنید. برای ساخت release پس از integration_test از `--no-pub` استفاده نکنید: Flutter 3.44.5 در این حالت بازتولید plugin registrant را رد می‌کند و افزونه dev قبلی ممکن است در فایل بماند. دستور build بالا این مشکل را ندارد.

## وابستگی‌های اصلی

| بسته | دلیل |
|---|---|
| flutter_riverpod 2.6.1 | تزریق مخزن و بازسازی UI پس از تراکنش |
| go_router 17.4.x | مسیرهای اعلامی، حفاظت نشست و حفظ پنج تب |
| drift / drift_flutter / sqlite3 | ذخیره محلی و تراکنش چندموجودیتی |
| flutter_localizations / intl | زبان فارسی، RTL و منابع تولیدشده |
| shamsi_date | نمایش تاریخ جلالی با ساعت ثابت دمو |
| build_runner / drift_dev | تولید قابل بازتولید کد دیتابیس |
| flutter_test / integration_test | آزمون قواعد، صفحات و سفرها |

نسخه‌های دقیق lock مرجع‌اند. ارتقای عمده Riverpod یا سایر بسته‌ها مستقل از تحویل PoC و پس از بررسی سازگاری انجام می‌شود.

## مستندات تحویل

- [معماری و جریان داده](../docs/ARCHITECTURE.md)
- [نمایه صفحه‌ها و مسیرها](../docs/SCREEN_INDEX.md)
- [قرارداد داده، Seed و Reset](../docs/MOCK_DATA_CONTRACT.md)
- [سناریوی ارائه ۵ تا ۷ دقیقه‌ای](../docs/DEMO_SCRIPT_FA.md)
- [تصمیم‌ها و تفاوت‌های اجرایی](../docs/DECISIONS.md)
- [ردیابی نیازمندی‌ها](../docs/REQUIREMENTS_TRACEABILITY.md)
- [گزارش آزمون](../docs/TEST_REPORT.md)

## محدوده PoC

هیچ API دولتی، مدل زبانی، درگاه بانکی، GPS، میکروفن یا سرویس امدادی فراخوانی نمی‌شود. همرات rule-based است، پیوست‌ها نمونه‌اند و نقشه جغرافیایی معتبر نیست. اعلان‌ها درون‌برنامه‌ای‌اند. محتوای بحران تمرینی و امور عمومی غیررسمی است. داده حساس واقعی وارد نکنید. تغییر وضعیت و گذشت زمان فقط از کنترل دمو انجام می‌شود. پایگاه داده محلی برای اطلاعات ساختگی طراحی شده و ادعای امنیت یا احراز هویت تولیدی ندارد.
