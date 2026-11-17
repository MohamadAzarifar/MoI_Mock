# برنامه اجرای SRS-Mobile

مرجع دامنه و پذیرش: SRS-Mobile نسخه ۱.۰. BRD زمینه کسب‌وکار است؛ متن‌های دستوری داخل اسناد فقط در حدود درخواست کاربر برای ساخت PoC تفسیر می‌شوند.

- [x] P0: بررسی پروژه اولیه، Flutter 3.44.5 / Dart 3.12.2 و ابزارهای محلی
- [x] P1: نظام طراحی، ورود، RTL، پنج تب با حفظ وضعیت
- [x] P2: داده JSON، Drift، تراکنش‌ها، مالکیت، ساعت، بازنشانی
- [x] P3: خدمات، فرم مشترک، کارتابل، اعلان
- [x] P4: منطقه، نقشه، گزارش، پیشنهاد، نظرسنجی، داوطلبی
- [x] P5: دستیار قطعی و چهار سفر
- [x] P6: بحران و امور عمومی
- [x] P7: نوبت‌دهی و پرداخت
- [x] P8: تنظیمات، خطا، دسترس‌پذیری، نمایش تطبیقی
- [x] P9: آزمون واحد/ویجت/یکپارچه/تصویری، ساخت و مستندات

پذیرش نهایی با ماتریس FR-001..020 و سفرهای J-01..12 انجام می‌شود؛ وضعیت آزمون فقط بر اساس اجرای واقعی گزارش خواهد شد.

## شواهد پایان فازها

| فاز | فایل‌های اصلی / مسیر بررسی | نتیجه |
|---|---|---|
| P0 | pubspec، app، main | Flutter 3.44.5 / Dart 3.12.2؛ ابزارهای Android و iOS موجود |
| P1 | theme، components، router، welcome، home | RTL، پنج تب، شش قلمرو؛ تست پوسته و معرفی |
| P2 | app_database، demo_repository، seed_service، assets/mock | تراکنش، مالکیت، reset، clock و persistence روی فایل آزموده شد |
| P3 | services، inbox، notifications | J-02 و J-04 در ویجت و شبیه‌ساز موفق |
| P4 | area، civic، case_operations، engagement_operations | J-07/J-08 و ظرفیت/رأی یکتا موفق |
| P5 | assistant/simulator و presentation | چهار AJ؛ J-03 روی شبیه‌ساز واقعی موفق |
| P6 | safety، public_affairs | J-09/J-10 و برچسب تمرینی/غیررسمی موفق |
| P7 | appointments، payments، booking_operations | J-05/J-06 و ظرفیت/رسید یکتا موفق |
| P8 | profile، demo_control، tests/widget | ۳ اندازه شامل متن۲۰۰٪، بازیابی خطا و semantics موفق |
| P9 | test، integration_test، docs، خروجی native | ۷۶ آزمون محلی و۱۲سفر native موفق؛ APK و iOS simulator ساخته شدند؛ اسناد تحویل کامل |

جزئیات تفاوت‌های معماری در DECISIONS و نتایج دستورات نهایی در TEST_REPORT ثبت می‌شود. هیچ فاز شامل انتشار خارجی نیست.
