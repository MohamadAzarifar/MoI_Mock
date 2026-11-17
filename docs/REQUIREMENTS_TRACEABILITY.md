# ردیابی پذیرش SRS-Mobile

این جدول به سورس و آزمون اجرایی ارجاع می‌دهد. نتیجه و محیط واقعی اجرا در [TEST_REPORT](TEST_REPORT.md) ثبت می‌شود؛ مقصود از «پوشش» وجود رفتار و سناریوی بررسی آن است. مسیر کامل کلاس‌ها در [SCREEN_INDEX](SCREEN_INDEX.md) آمده است.

| نیازمندی | پیاده‌سازی | شواهد پذیرش |
|---|---|---|
| FR-001 نشست | WelcomeScreen، login/logout و حفاظت router | J-01؛ آزمون معرفی سه‌صفحه‌ای و owner isolation |
| FR-002 منطقه | RegionSelectorScreen و selectedRegionId مستقل از residence | J-01، J-07؛ آزمون reset/region |
| FR-003 کاتالوگ/جست‌وجو | ServicesScreen، SearchScreen، normalizePersian | J-02؛ آزمون حروف عربی، اعراب، اعداد و نیم‌فاصله |
| FR-004 فرم/ثبت | ApplicationScreen، schema، CaseOperations | J-02؛ validation، confirmation، atomic concurrent idempotency |
| FR-005 پرونده | InboxScreen، CaseDetailScreen، timeline | J-02، J-04؛ تاریخچه مرتب حتی با زمان یکسان |
| FR-006 نوبت | BookAppointmentScreen و BookingOperations | J-05؛ ظرفیت صفر، تغییر و لغو تکراری |
| FR-007 پرداخت | PaymentScreen و simulatePayment | J-06؛ شکست بدون رسید موفق و retry بدون تکرار |
| FR-008 نقشه/مرکز | LocalMap/MapScreen/CenterScreen | J-07؛ نمایش نقاط و فهرست معادل |
| FR-009 محتوای محلی | ProjectScreen، NoticeScreen | J-07؛ تغییر منطقه و جزئیات پروژه |
| FR-010 مشکل/ارجاع | فرم localIssue، RoutingRules، IssueDetailScreen | J-03؛ پسماند منطقه۶ و دسته مبهم |
| FR-011 نظرسنجی | PollScreen، vote/pollResults | J-08؛ یکتایی رأی و نظرسنجی منقضی |
| FR-012 پیشنهاد/داوطلبی | فرم suggestion، VolunteerScreen | J-08؛ ثبت پیشنهاد، ظرفیت و لغو داوطلبی |
| FR-013 بحران | SafetyScreen، AlertScreen، ShelterScreen، incidentDemo | J-09؛ انقضا با DemoClock و تأیید مستقل حادثه |
| FR-014 امور عمومی | PublicScreen، GuideScreen، DivisionsScreen | J-10؛ برچسب غیررسمی و سطح urbanDistrict |
| FR-015 دستیار | LocalAssistantEngine، AssistantScreen، فرم بازبینی مشترک | AJ-01..04؛ J-03؛ رد تأیید، latest status، consent refusal |
| FR-016 اعلان | NotificationsScreen و تولید تراکنشی notification | J-03، J-04؛ خوانده‌شدن و مقصد پرونده |
| FR-017 تنظیمات | ProfileScreen، SettingsScreen | J-01؛ theme/scaling/contrast و علایق در SQLite |
| FR-018 کنترل دمو | DemoScreen، SeedService، DemoClock | J-11، J-12؛ گذار قانونی، خطا، reset و بازگشت دستیار |
| FR-019 پایداری | AppDatabase، صف نوشتن و commit پیش از انتشار | آزمون فایل SQLite با close/open و بررسی پرونده/تاریخچه |
| FR-020 حدود دمو | DemoLabel، بحران/امورعمومی/رسید، عدم استفاده از client شبکه | J-09/J-10؛ بازبینی سورس و مجوزهای native |

## نیازمندی‌های غیرعملکردی

| کد | شاهد |
|---|---|
| NFR-01,08 | JSON، فونت و تصویر بسته‌بندی‌شده؛ بدون سرویس شبکه، GPS، میکروفن، پرداخت یا احراز هویت خارجی |
| NFR-02 | تست persistence با SQLite واقعی روی فایل و snapshot پس از commit |
| NFR-03,04 | تأخیر دمو قابل خاموش‌شدن، busy/disabled/loading، خطای فارسی و retry؛ زمان‌بندی سخت real-time ادعا نمی‌شود |
| NFR-05 | StatefulShellRoute.indexedStack، PageStorageKey مستقل برای پیمایش و FAQ؛ آزمون فیلتر بین تب‌ها |
| NFR-06 | fa_IR، Directionality RTL، Vazirmatn محلی، جلالی و اعداد فارسی؛ آزمون جهت و حباب پیام |
| NFR-07 | labeledTapTarget و Android tap-target guideline برای کنترل‌های حیاتی، liveRegion پیام، تمرکز نخستین فیلد نامعتبر؛ متن۲۰۰٪ |
| NFR-09 | forced failure و rollback، بازیابی بدون حذف داده در واحد و J-12 |
| NFR-10 | format، analyze و مجموعه آزمون‌ها؛ نتیجه واقعی در گزارش آزمون |
| NFR-11 | J-03 در مجموعه widget و integration_test مشترک |
| NFR-12 | بازنشانی تأییدشده Seed و clock، آزمون شناسه‌های مرجع و حذف محتوای جلسه |
| NFR-13 | دستیار فقط مصرف‌کننده repository است؛ منطق وضعیت در case_operations و rules مشترک |
| NFR-14 | ARB + facade تولیدشده، Theme مشترک، JSON fixtures؛ تفاوت مدل immutable و MVVM سبک در DECISIONS |
| NFR-15 | پیمایش کامل ۳۶ مسیر در ۳۲۰×۷۴۰، ۳۹۰×۸۴۴ با متن۲۰۰٪ و ۱۰۲۴×۷۶۸ |
| NFR-16 | برچسب تمرینی بحران، غیررسمی امور عمومی، نمایشی رسید/پرداخت/دستیار؛ Golden و J-09/J-10 |

## قرارداد صفحات و آزمون‌های فصل ۱۶

۲۹ مرجع تصویری: ۱۴ صفحه فصل۱۶ در دو عرض ۳۹۰ و۳۲۰، به‌علاوه خانه تاریک تبلت. آزمون‌های repository و assistant تمام ۱۶ سناریوی واحد الزامی را پوشش می‌دهند. سفرهای J-01..12 هم در تست ویجت و هم در integration_test ثبت شده‌اند؛ داده fixture، clock و شناسه‌ها قطعی‌اند.

تمام شناسه‌های صفحه فصل۷ و مسیرهای فصل۵ مقصد دارند. فرم، بازبینی، رسید، پرداخت و راهنما از routeهای پارامتری استفاده می‌کنند؛ معرفی، ورود و Splash بدون ایجاد صفحات تکراری با وضعیت داخلی جدا می‌شوند.

## تفاوت‌ها و مرز پذیرش

تفاوت‌های معماری (اسناد immutable به جای Freezed مستقل، جدول اسناد تراکنشی به جای جدول جدا برای هر نوع، View/State سبک و facade تک‌زبانه ARB) در DECISIONS ثبت شده‌اند. این نسخه ادعای API، امنیت تولیدی، جغرافیا/مقررات معتبر، AI آنلاین یا انتشار فروشگاهی ندارد. آزمون screen reader خودکار جای آزمون دستی کامل TalkBack/VoiceOver را نمی‌گیرد؛ گزارش آزمون این محدودیت را جدا ثبت می‌کند.
