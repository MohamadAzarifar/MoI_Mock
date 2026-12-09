# نمایه صفحه‌های کشور.دیجیتال

مسیرها در `mobile/lib/app/router.dart` تعریف شده‌اند. کلاس‌های صفحه زیر در `mobile/lib/features/<feature>/presentation/` قرار دارند. همه مقصدهای خصوصی با نشست نمونه محافظت می‌شوند؛ شناسه ناموجود یا متعلق به کاربر دیگر، نمای بدون داده نشان می‌دهد.

| شناسه SRS | صفحه / کلاس واقعی | مسیر / ورودی |
|---|---|---|
| S-001 | آغاز — `Bootstrap` در `lib/main.dart` | نقطه ورود؛ بررسی و بارگذاری SQLite |
| S-002 | سه صفحه معرفی — `WelcomeScreen` | `/welcome`؛ انتخاب ذخیره‌شده `onboarded` |
| S-003 | ورود دو شخصیت نمونه — `WelcomeScreen` | `/welcome`؛ سپس انتخاب محدوده |
| S-004 | انتخاب محدوده — `RegionSelectorScreen` | `/area/selector`؛ `next` برای ادامه مسیر ورود |
| S-010 | خانه — `HomeScreen` | `/home` |
| S-011 | جست‌وجو — `SearchScreen` | `/search?query=…` |
| S-012 | اعلان — `NotificationsScreen` | `/notifications` |
| S-020 | کاتالوگ — `ServicesScreen` | `/services?category=…&query=…` |
| S-021 | جزئیات خدمت — `ServiceDetailScreen` | `/services/:id` |
| S-022 | فرم مشترک — `ApplicationScreen` | `/services/:id/apply?draftId=…` و `/services/:id/review?draftId=…` |
| S-023 | رسید — `ReceiptScreen` | `/services/:id/receipt?caseId=…` |
| S-024 | نوبت‌ها / رزرو — `AppointmentsScreen`, `BookAppointmentScreen` | `/appointments` و `/appointments/new?centerId=…&serviceId=…&appointmentId=…`؛ پارامتر آخر برای تغییر نوبت |
| S-025 | پرداخت — `PaymentsScreen`, `PaymentScreen` | `/payments` و `/payments/:id`؛ شناسه پیش‌نویس یا پرونده |
| S-030 | کارتابل — `InboxScreen` | `/inbox?tab=…`؛ فیلتر، جست‌وجو و پیش‌نویس |
| S-031 | پرونده — `CaseDetailScreen` | `/inbox/:id`؛ تاریخچه، تکمیل اطلاعات، بازخورد |
| S-040 | منطقه — `AreaScreen` | `/area`؛ محدوده از تنظیمات مشترک |
| S-041 | نقشه آفلاین — `MapScreen`, `LocalMap` | `/area/map?filter=…`؛ نقاط قابل انتخاب و فهرست معادل |
| S-042 | مرکز — `CenterScreen` | `/area/centers/:id` |
| S-043 | پروژه — `ProjectScreen` | `/area/projects/:id` |
| S-044 | اطلاعیه — `NoticeScreen` | `/area/notices/:id` |
| S-050 | مشارکت — `CivicScreen` | `/civic` |
| S-051 | ثبت مشکل — `ApplicationScreen` | `/civic/reports/new`؛ نوع `localIssue` و پنج گام |
| S-052 | گزارش — `IssueDetailScreen` | `/civic/reports/:id`؛ اتصال به پرونده واحد |
| S-053 | پیشنهاد — `ApplicationScreen` | `/civic/suggestions/new`؛ نوع `suggestion` |
| S-054 | نظرسنجی — `PollScreen` | `/civic/polls/:id` |
| S-055 | داوطلبی — `VolunteerScreen` | `/civic/volunteer/:id` |
| S-060 | بحران — `SafetyScreen` | `/safety` |
| S-061 | هشدار تمرینی — `AlertScreen` | `/safety/alerts/:id` |
| S-062 | اسکان — `ShelterScreen` | `/safety/shelters/:id`؛ فهرست در SafetyScreen و نقشه |
| S-063 | گزارش حادثه تمرینی — `ApplicationScreen` | `/safety/report`؛ نوع `incidentDemo` و تأیید مستقل |
| S-070 | امور عمومی — `PublicScreen` | `/public` |
| S-071 | آموزش انتخابات — `GuideScreen` | `/public/elections` |
| S-072 | تشکل‌ها — `GuideScreen` | `/public/organizations` |
| S-073 | اتباع — `GuideScreen` | `/public/immigration` |
| S-074 | تقسیمات نمونه — `DivisionsScreen` | `/public/divisions` |
| S-080 | پروفایل / تنظیمات — `ProfileScreen`, `SettingsScreen` | `/profile`, `/settings` |
| S-081 | مدیریت دمو — `DemoScreen` | `/demo` |
| فصل ۸ | دستیار — `AssistantScreen` | `/assistant?intent=…&contextId=…&contextRoute=…` |
| فصل ۸ | بازبینی پیشنهاد دستیار — `ApplicationScreen` | `/assistant/drafts/:id`؛ همان فرم و قواعد ثبت |
| تکمیلی | راهنمای موضوعی — `GuideScreen` | `/guides/:id` |
| تکمیلی | راهنما، درباره و مجوزها — `HelpScreen` | `/help` |

## رفتار پوسته

`AppShell` پنج شاخه مستقل `StatefulShellRoute.indexedStack` دارد: خانه، خدمات، کارتابل، منطقه، دستیار. عرض ۶۰۰ به بالا از NavigationRail استفاده می‌کند. صفحات جزئیات روی مسیریاب اصلی قرار می‌گیرند و دکمه بازگشت دارند. بازگشت اندروید از تب فرعی به خانه می‌رود. لینک محلیِ نیازمند نشست، پس از ورود و انتخاب منطقه ادامه می‌یابد. رابط قصد دریافت universal link تأییدشده از دامنه خارجی ندارد.

فرم درخواست، پیشنهاد، گزارش مشکل و حادثه عمداً از یک کلاس مشترک با schema و نوع پرونده متفاوت استفاده می‌کنند. صفحه بازبینی دستیار نیز همان فرم است تا اعتبارسنجی، تأیید و جلوگیری از ثبت تکراری یکسان بماند.
