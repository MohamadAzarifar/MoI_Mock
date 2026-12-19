# گزارش آزمون «کشور.دیجیتال»

تاریخ اجرا: ۱۷ نوامبر ۲۰۲۶. مرجع: SRS-Mobile نسخه۱.۰. این گزارش نتایج واقعی همین محیط را بیان می‌کند؛ CI خارجی اجرا نشده است.

## محیط

- macOS 15.6 روی Intel، Flutter 3.44.5، Dart 3.12.2.
- Xcode 26.3؛ شبیه‌ساز iPhone 17 Pro، iOS 26.3.
- Android SDK 36 و NDK 28.2؛ ساخت ARM64 با Gradle پروژه.
- داده Seed نسخه۱ و clock ثابت؛ هر آزمون پایگاه داده مستقل دارد.

## نتیجه کنترل کیفیت

| دستور / مجموعه | نتیجه واقعی |
|---|---|
| `dart format lib test integration_test tool` | اجرا و قالب‌بندی انجام شد |
| `dart run build_runner build --delete-conflicting-outputs` | موفق؛ این نسخه گزینه آخر را منسوخ و نادیده اعلام کرد؛ دستور بدون آن در README است |
| `flutter gen-l10n` و generator کاتالوگ ARB | موفق؛ منابع فارسی تولید شدند |
| `flutter pub outdated` | موفق؛ نسخه‌ها بازبینی و lock آزموده‌شده حفظ شد |
| `flutter analyze --no-pub` | **No issues found** |
| `flutter test --no-pub` | **واحد و ویجت؛ مجموعه Golden حذف شد** |
| `flutter test --no-pub integration_test/citizen_journeys_test.dart -d <iPhone17Pro>` | **۱۲ سفر موفق**، شامل J-03؛ ساخت Xcode ۴۱٫۸ ثانیه، اجرای سفرها حدود۸۸ثانیه |
| `flutter build apk --release --target-platform android-arm64` | **موفق**؛ ۲۹٫۶ ثانیه؛ APK حدود۲۱٫۵MB |
| `flutter build ios --simulator` | **موفق**؛ ۸۱٫۱ثانیه؛ Runner.app از نقطه ورود عادی main ساخته شد |

خروجی‌های خام: [آزمون‌ها](validation/flutter-tests.txt)، [تحلیل](validation/analyze.txt)، [یکپارچه iOS](validation/ios-integration.txt)، [تولید کد](validation/codegen.txt)، [بررسی وابستگی‌ها](validation/dependencies.txt).

## دامنه شواهد

- **۲۴ آزمون واحد:** نرمال‌سازی فارسی، تمام گذارهای پرونده، ثبت هم‌زمان/idempotent، تأیید و اخطار حادثه، رد/لغو، ارجاع مبهم و قطعی، رأی یکتا، ظرفیت نوبت/داوطلبی، پرداخت شکست/موفق، مالکیت، تکمیل نقص، انقضا، rollback، reset، immutable، ترتیب تاریخچه و SQLite روی فایل با بستن/بازکردن. شش مورد این مجموعه مربوط به موتور همرات و AJ-01..04 است.
- **۲۳ آزمون ویجت:** ۱۲ سفر کامل، پوسته پنج‌تب، ۳۶ مسیر با پیمایش تمام محتوا در سه پیکربندی، حفظ فیلتر، موجودیت غیرمجاز، خطا/retry، فرم/تأیید، معرفی، semantics و بازنشانی همرات.
- **۱۲ integration:** J-01..12 در شبیه‌ساز واقعی با SQLite بومی؛ تعامل از کنترل‌های UI و همان کد محصول صورت می‌گیرد. برای استقلال آزمون، دیتابیس هر سفر در حافظه است؛ آزمون persistence جداگانه با فایل واقعی اجرا می‌شود.
- **مسیر حیاتی J-03:** گفتگوی پسماند → مکان/منطقه → پیش‌نویس → کنترل غیرفعال قبل تأیید → ثبت → رسید → همان پرونده → تغییر قانونی در کنترل دمو → اعلان → وضعیت تازه همرات.

## ایرادهای کشف و برطرف‌شده

- بازیابی خطا و retry دیگر Future را از callback مربوط به setState برنمی‌گرداند.
- کلید مستقل FAQ از تداخل مقدار bool بخش بازشونده با double پیمایش جلوگیری می‌کند؛ کشف در پیمایش با متن۲۰۰٪.
- برچسب معنایی جست‌وجوی خانه و خوانایی رنگ/تم تاریک اصلاح شد.
- فرم نخستین فیلد نامعتبر را متمرکز می‌کند؛ شمارنده متن فارسی است.
- همرات پس از reset گفتگوی معتبر جدید می‌سازد و عبارت رسمی کشف خدمت را با پیگیری پرونده اشتباه نمی‌گیرد.
- اجرای اول integration با تغییر مصنوعی pixelRatio و inset صفحه‌کلید native شکست خورد. harness اصلاح شد تا ابعاد واقعی دستگاه را نگه دارد و صفحه‌کلید را پیش از پیمایش ببندد؛ اجرای دوم تمام۱۲سفر را گذراند. هیچ assertion محصول برای عبور از آزمون حذف نشده است.
- تلاش اولیه Android universal در دریافت باینری SQLite ARM32 با قطع شبکه مواجه شد. استفاده از `--no-pub` پس از integration_test، registrant شامل افزونه تست را برای release بازتولید نمی‌کرد. سورس Flutter نصب‌شده در `flutter_command.dart` این رفتار را تأیید کرد: `regeneratePlatformSpecificToolingIfApplicable` با `shouldRunPub=false` بازمی‌گردد. ساخت release بدون `--no-pub` فایل را با حذف وابستگی dev بازتولید می‌کند.

## محدودیت‌های اعتبارسنجی

دستگاه فیزیکی Android/iPhone و آزمون دستی کامل TalkBack/VoiceOver در این محیط انجام نشده‌اند. پوشش دسترس‌پذیری شامل semantics، برچسب لمس، حداقل لمس و متن۲۰۰٪ است. این موارد معادل ادعای آمادگی انتشار عمومی نیستند؛ داده و عملکرد اپ در محدوده PoC آفلاین است.

## بسته Android

مسیر تحویل: `artifacts/dolat-man-1.0.0-arm64.apk`، نسخه1.0.0+1. این بسته برای ARM64 ساخته شده و signing نمایشی پروژه را دارد.

SHA-256:
```text
8367ab2f8048164bbcae13b653001a78325159c874ad5ece0dc81817e3ce9d7f
```

[لاگ ساخت](validation/android-build.txt) و [مشخصات خود APK](validation/android-package.txt) نگه‌داری شده‌اند.

بسته Android با `apksigner verify --verbose` تأیید شد (v2 signature). بررسی manifest خود APK نام «کشور.دیجیتال»، minSdk24 و targetSdk36 را نشان داد؛ هیچ مجوز اینترنت، مکان، دوربین یا میکروفن در بسته release وجود ندارد. کتابخانه‌های اصلی Flutter و SQLite ARM64 هستند؛ `libdartjni` وابسته نسخه‌های جانبی ARM32/x86_64 نیز بسته‌بندی می‌کند، ولی آن‌ها این APK را به اپ قابل اجرای آن معماری‌ها تبدیل نمی‌کنند.

خروجی iOS عادی: `mobile/build/ios/iphonesimulator/Runner.app`. [لاگ ساخت iOS](validation/ios-build.txt).

اپ iOS عادی پس از ساخت با `simctl install` نصب و با `simctl launch com.example.moi` اجرا شد. صفحه معرفی فارسی روی شبیه‌ساز مشاهده و [تصویر اجرای واقعی](validation/ios-launch.png) ذخیره شد. تصویر اولیه پیش از کامل‌شدن راه‌اندازی موتور سفید بود؛ تصویر تحویلی پس از نمایش واقعی صفحه گرفته شده است.
