import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fa')];

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'از همرات بپرس'**
  String get message002;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'کشور.دیجیتال'**
  String get message003;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'بازگشت'**
  String get message004;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'خانه'**
  String get message005;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل اطلاعات لازم است'**
  String get message006;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعاتی برای نمایش وجود ندارد.'**
  String get message007;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده خدمات'**
  String get message008;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوی عنوان یا شناسه'**
  String get message009;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'پاک‌کردن جست‌وجو'**
  String get message010;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات بارگذاری نشد'**
  String get message011;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'تلاش دوباره'**
  String get message012;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'رفع خطا'**
  String get message013;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'کنترل سناریو'**
  String get message014;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'لغو'**
  String get message015;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'تأیید'**
  String get message016;

  /// UI and local simulator: lib/core/design_system/components.dart
  ///
  /// In fa, this message translates to:
  /// **'شناسه کپی شد.'**
  String get message017;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'۰۱۲۳۴۵۶۷۸۹'**
  String get message018;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس'**
  String get message019;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت‌شده'**
  String get message020;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'ارجاع‌شده'**
  String get message021;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال بررسی'**
  String get message022;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'نیازمند اقدام'**
  String get message023;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'رسیدگی پایان‌یافته'**
  String get message024;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'مختومه'**
  String get message025;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'لغوشده'**
  String get message026;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'تأییدشده'**
  String get message027;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان تغییر کرده'**
  String get message028;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل‌شده'**
  String get message029;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'موفق'**
  String get message030;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'ناموفق'**
  String get message031;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'در انتظار'**
  String get message032;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'فعال'**
  String get message033;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت تکمیل'**
  String get message034;

  /// UI and local simulator: lib/core/localization/formatters.dart
  ///
  /// In fa, this message translates to:
  /// **'ذخیره یا خواندن اطلاعات انجام نشد. دوباره تلاش کنید.'**
  String get message035;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'این مسیر پیدا نشد'**
  String get message036;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به خانه'**
  String get message037;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات'**
  String get message038;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'کارتابل'**
  String get message039;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه'**
  String get message040;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'همرات'**
  String get message041;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'پروفایل و تنظیمات'**
  String get message042;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان‌ها'**
  String get message043;

  /// UI and local simulator: lib/app/router.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنما'**
  String get message044;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'زباله'**
  String get message045;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'پسماند'**
  String get message046;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'روشنایی'**
  String get message047;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'معبر'**
  String get message048;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش مشکل'**
  String get message049;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'فضای سبز'**
  String get message050;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت'**
  String get message051;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری'**
  String get message052;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'رهگیری'**
  String get message053;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'فرم'**
  String get message054;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل کن'**
  String get message055;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت کن'**
  String get message056;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'شروع کن'**
  String get message057;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت'**
  String get message058;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مراجعه'**
  String get message059;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'نزدیک'**
  String get message060;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'آدرس'**
  String get message061;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز'**
  String get message062;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'هشدار'**
  String get message063;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'بحران'**
  String get message064;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعیه'**
  String get message065;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمت'**
  String get message066;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مدارک'**
  String get message067;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مجوز'**
  String get message068;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات'**
  String get message069;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'کجا'**
  String get message070;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اجازه می‌دهید فقط منطقه انتخابی از پروفایل پیشنهاد شود؟ نام یا اطلاعات شخصی به فرم اضافه نمی‌شود.'**
  String get message071;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اجازه می‌دهم'**
  String get message072;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات را خودم وارد می‌کنم'**
  String get message073;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات کافی وجود ندارد یا پرونده متعلق به نشست شما نیست.'**
  String get message074;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'آخرین وضعیت پرونده شما از مخزن مشترک خوانده شد. با بازکردن جزئیات، تاریخچه و اقدام بعدی را ببینید.'**
  String get message075;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'برای پیگیری پرونده وارد شوید.'**
  String get message076;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'این گفت‌وگو متعلق به نشست شما نیست.'**
  String get message077;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'تأیید انجام نشد و هیچ پرونده‌ای ساخته نشد. پیش‌نویس برای اصلاح در کارتابل محفوظ است.'**
  String get message078;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اجازه استفاده از منطقه را مشخص کنید.'**
  String get message079;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'ورود دستی'**
  String get message080;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'عنوان درخواست را بنویسید.'**
  String get message081;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه را بدون استفاده از پروفایل انتخاب کنید.'**
  String get message082;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'صدور مجوز پروانه تأسیس سمن ملی و استانی'**
  String get message083;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه معتبر نیست.'**
  String get message084;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش مشکل {p0}'**
  String message085(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مرجع پیشنهادی: {p0}\n{p1}\nپیش‌نویس را بررسی یا اصلاح کنید؛ ثبت فقط در صفحه بازبینی و پس از تأیید شما انجام می‌شود.'**
  String message086(String p0, String p1);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'رد تأیید؛ فعلاً ثبت نشود'**
  String get message087;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'این خدمات در منطقه انتخاب‌شده در دسترس‌اند.'**
  String get message088;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'عنوان را با حداقل ۳ نویسه بنویسید.'**
  String get message089;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'شرح درخواست را بنویسید؛ حداقل ۱۰ نویسه معنادار و حداکثر ۱۰۰۰ نویسه.'**
  String get message090;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس با همان قواعد فرم خدمت ساخته شد. آن را بازبینی و در صورت نیاز ویرایش کنید.'**
  String get message091;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'فعلاً ثبت نشود'**
  String get message092;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'نشانی را کامل‌تر بنویسید.'**
  String get message093;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه این گزارش را انتخاب و تأیید کنید. این مکان، انتخاب دستی شماست.'**
  String get message094;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'یکی از مناطق را انتخاب کنید.'**
  String get message095;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش درباره {p0} محله ثبت می‌کنم.'**
  String message096(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مکان مشکل را به‌صورت دستی بنویسید یا نشانی را انتخاب کنید.'**
  String get message097;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'نشانی فاطمی'**
  String get message098;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'تهران، منطقه ۶، خیابان فاطمی، نزدیک تقاطع کارگر'**
  String get message099;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'هنوز پرونده‌ای برای این شهروند ثبت نشده است.'**
  String get message100;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'کدام پرونده را می‌خواهید پیگیری کنید؟ شناسه را بنویسید یا انتخاب کنید.'**
  String get message101;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'برای کدام خدمت پیش‌نویس بسازیم؟'**
  String get message102;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیشنهاد از کاتالوگ محلی آمده است؛ شرایط، مدارک و مرجع در جزئیات خدمت درج شده‌اند.'**
  String get message103;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'موضوع و منطقه موردنظر را مشخص کنید.'**
  String get message104;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش پسماند'**
  String get message105;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش مشکل پسماند'**
  String get message106;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز و زمان را در فرم نوبت انتخاب کنید. رزرو پس از بازبینی و تأیید شما انجام می‌شود.'**
  String get message107;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'رزرو نوبت'**
  String get message108;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'این مراکز به منطقه انتخابی شما مربوط‌اند.'**
  String get message109;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'منبع: اخبار مدیریت بحران؛ ناشر: گروه محتوا؛ تاریخ: {p0}.'**
  String message110(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اخبار و اطلاعیه‌ها'**
  String get message111;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'منبع راهنما'**
  String get message112;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات کافی وجود ندارد. من فقط خدمات، فرم، پرونده‌های خودتان، نوبت و اطلاعات محلی را پوشش می‌دهم و تصمیم حقوقی، انتخاباتی یا امدادی نمی‌گیرم.'**
  String get message113;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'کشف خدمت'**
  String get message114;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری پرونده'**
  String get message115;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'جمع‌آوری پسماند'**
  String get message116;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'روشنایی معابر'**
  String get message117;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'خرابی معبر'**
  String get message118;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'محلی'**
  String get message119;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب منطقه: {p0}'**
  String message120(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب خدمت: {p0}'**
  String message121(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری پرونده {p0}'**
  String message122(String p0);

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اجازه استفاده از منطقه را می‌دهم.'**
  String get message123;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات را خودم وارد می‌کنم.'**
  String get message124;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'تأیید نمی‌کنم؛ فعلاً ثبت نشود.'**
  String get message125;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'آخرین وضعیت را بخوان.'**
  String get message126;

  /// UI and local simulator: lib/features/assistant/simulator/local_assistant_engine.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب گزینه'**
  String get message127;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'فرم را تکمیل کن'**
  String get message128;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت پرونده من چیست؟'**
  String get message129;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازبینی پیش‌نویس'**
  String get message130;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همرات کشور.دیجیتال'**
  String get message131;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریخچه گفت‌وگوها'**
  String get message132;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گفت‌وگوهای این شهروند'**
  String get message133;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شروع گفت‌وگوی جدید'**
  String get message134;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ‌ها بدون ارسال متن به بیرون برنامه'**
  String get message135;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به صفحه مبدأ'**
  String get message136;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'چه کمکی می‌خواهید؟'**
  String get message137;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل فرم'**
  String get message138;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش مشکل محلی'**
  String get message139;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شما'**
  String get message140;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همرات'**
  String get message141;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} · ذخیره محلی'**
  String message142(String p0);

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال آماده‌سازی پاسخ'**
  String get message143;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کنترل خطا'**
  String get message144;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب عبارت صوتی'**
  String get message145;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بدون ضبط صدا؛ یک عبارت انتخاب کنید.'**
  String get message146;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در خیابان ما چند روز است زباله‌ها جمع‌آوری نشده؛ باید به کجا اطلاع بدهم؟'**
  String get message147;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست من در چه وضعیتی است؟'**
  String get message148;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نزدیک‌ترین مرکز کجاست؟'**
  String get message149;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نوشتن پیام…'**
  String get message150;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پاک‌کردن پیام'**
  String get message151;

  /// UI and local simulator: lib/features/assistant/presentation/assistant_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ارسال پیام'**
  String get message152;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات من'**
  String get message153;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کشف، ثبت و پیگیری'**
  String get message154;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه من'**
  String get message155;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'محله، مراکز و پروژه‌ها'**
  String get message156;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مشارکت شهروندی'**
  String get message157;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'با هم برای محله بهتر'**
  String get message158;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اخبار و اطلاعیه‌ها'**
  String get message159;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ستاد مدیریت بحران'**
  String get message160;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'امور عمومی کشور'**
  String get message161;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای عمومی'**
  String get message162;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همرات'**
  String get message163;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همراه شما در مسیر خدمات'**
  String get message164;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'سلام، {p0}'**
  String message165(String p0);

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} · یک روز خوب برای محله‌مان'**
  String message166(String p0);

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه انتخابی شما'**
  String get message167;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'چه کاری می‌توانم\nبرایتان انجام بدهم؟'**
  String get message168;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'با همرات، مسیر خدمات را ساده‌تر پیدا کنید.'**
  String get message169;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گفت‌وگو با همرات'**
  String get message170;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوی خدمات و اطلاعات'**
  String get message171;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اقدامات سریع'**
  String get message172;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت مشکل محلی'**
  String get message173;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری درخواست'**
  String get message174;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رزرو نوبت'**
  String get message175;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نزدیک‌ترین مرکز'**
  String get message176;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات و بخش‌ها'**
  String get message177;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست‌های اخیر من'**
  String get message178;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده همه'**
  String get message179;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'هنوز درخواستی ثبت نکرده‌اید'**
  String get message180;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در منطقه شما'**
  String get message181;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0}٪ · شاخص'**
  String message182(String p0);

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اخبار و اطلاعیه‌ها'**
  String get message183;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'هشدار · {p0}'**
  String message184(String p0);

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پایان اعتبار'**
  String get message185;

  /// UI and local simulator: lib/features/home/presentation/home_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاع‌رسانی'**
  String get message186;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت‌های من'**
  String get message187;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'هنوز پرداختی ندارید.'**
  String get message188;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمت دارای هزینه'**
  String get message189;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} ریال'**
  String message190(String p0);

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت پیدا نشد'**
  String get message191;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس مجاز در دسترس نیست.'**
  String get message192;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت'**
  String get message193;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'عنوان هزینه'**
  String get message195;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مبلغ'**
  String get message196;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نتیجه ناموفق'**
  String get message197;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت موفق بود.'**
  String get message198;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شماره رسید'**
  String get message199;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریخ'**
  String get message200;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کپی شماره رسید'**
  String get message201;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت ناموفق بود. می‌توانید دوباره تلاش کنید.'**
  String get message202;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال پردازش…'**
  String get message203;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت'**
  String get message204;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تلاش ناموفق'**
  String get message205;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده پرونده'**
  String get message206;

  /// UI and local simulator: lib/features/payments/presentation/payment_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به بازبینی درخواست'**
  String get message207;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'قدم‌های کوچک، محله‌ای بهتر'**
  String get message208;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فرصت‌های مشارکت'**
  String get message209;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فعالیت‌های من'**
  String get message210;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مسئله را بگویید و مسیر رسیدگی را ببینید.'**
  String get message211;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پیشنهاد منطقه‌ای'**
  String get message212;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'یک ایده برای بهتر شدن محله'**
  String get message213;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نظرسنجی‌های غیررسمی ({p0})'**
  String message214(String p0);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه'**
  String get message215;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پایان‌یافته'**
  String get message216;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پایان‌یافته'**
  String get message217;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فعال'**
  String get message218;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فعالیت‌های داوطلبانه ({p0})'**
  String message219(String p0);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} ظرفیت آزاد'**
  String message220(String p0);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} گزارش · {p1} پیشنهاد · {p2} پاسخ'**
  String message221(String p0, String p1, String p2);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش‌ها و پیشنهادهای من'**
  String get message222;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فعالیت ثبت‌شده‌ای ندارید.'**
  String get message223;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت مشکل'**
  String get message224;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ‌های من'**
  String get message225;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ شما ثبت شده است.'**
  String get message226;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'علاقه‌مندی‌های من'**
  String get message227;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نظرسنجی پیدا نشد'**
  String get message228;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'برگزارکننده'**
  String get message230;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'بازه'**
  String get message231;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} تا {p1}'**
  String message232(String p0, String p1);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ شما ثبت شده است'**
  String get message233;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پاسخ'**
  String get message234;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ فقط یک‌بار ذخیره می‌شود.'**
  String get message235;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پاسخ'**
  String get message236;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نظرسنجی پایان یافته است.'**
  String get message237;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پاسخ دوباره مجاز نیست.'**
  String get message238;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نتیجه محلی'**
  String get message239;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} پاسخ · {p1}٪'**
  String message240(String p0, String p1);

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'برنامه پیدا نشد'**
  String get message241;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'برگزارکننده'**
  String get message242;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شرایط'**
  String get message243;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان'**
  String get message244;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت آزاد'**
  String get message245;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'علاقه‌مندی ثبت شد'**
  String get message246;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هیچ ثبت‌نام واقعی انجام نشده است.'**
  String get message247;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت علاقه‌مندی'**
  String get message248;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'لغو علاقه‌مندی'**
  String get message249;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'این اقدام فقط داده محلی و ظرفیت را تغییر می‌دهد.'**
  String get message250;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت علاقه‌مندی'**
  String get message251;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش پیدا نشد'**
  String get message252;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش متعلق به این شهروند پیدا نشد.'**
  String get message253;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شناسه پیگیری'**
  String get message254;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شرح'**
  String get message255;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مکان'**
  String get message256;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرجع پیشنهادی'**
  String get message257;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری در کارتابل'**
  String get message258;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده گزارش‌های مشابه'**
  String get message259;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فقط گزارش‌های متعلق به خودتان نمایش داده می‌شوند؛ هیچ ادغام خودکاری انجام نمی‌شود.'**
  String get message260;

  /// UI and local simulator: lib/features/civic/presentation/civic_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده گزارش مشابه با اجازه من'**
  String get message261;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کارتابل من'**
  String get message262;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه مسیرهای پیگیری، در یک جا'**
  String get message263;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت‌های من'**
  String get message264;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت‌های من'**
  String get message265;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال رسیدگی'**
  String get message266;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس‌ها'**
  String get message267;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه قلمروها'**
  String get message268;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش محلی'**
  String get message269;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیشنهادها'**
  String get message270;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'حادثه'**
  String get message271;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کمک همرات'**
  String get message272;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'جدیدترین تغییرات در ابتدا'**
  String get message273;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویسی برای ادامه ندارید.'**
  String get message274;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس بدون عنوان'**
  String get message275;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده‌ای با این فیلتر پیدا نشد.'**
  String get message276;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده در دسترس نیست'**
  String get message277;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده پیدا نشد یا متعلق به این شهروند نیست.'**
  String get message278;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرجع'**
  String get message279;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه'**
  String get message280;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نشانی'**
  String get message281;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'آخرین به‌روزرسانی'**
  String get message282;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل اطلاعات'**
  String get message283;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیحات تکمیلی *'**
  String get message284;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'حداقل ۱۰ نویسه توضیح بنویسید.'**
  String get message285;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات تکمیلی ثبت شد.'**
  String get message286;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت توضیحات تکمیلی'**
  String get message287;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیح تکمیلی ثبت‌شده'**
  String get message288;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریخچه رسیدگی'**
  String get message289;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیوست‌ها و رسیدها'**
  String get message290;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیوستی برای این پرونده ثبت نشده است.'**
  String get message291;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیوست'**
  String get message292;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تصویر گرافیکی محله'**
  String get message293;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت · {p0}'**
  String message294(String p0);

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده پرداخت'**
  String get message295;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ارزیابی نتیجه'**
  String get message296;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'امتیاز ثبت‌شده: {p0} از ۵ · قابل اصلاح'**
  String message297(String p0);

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیح اختیاری'**
  String get message298;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ارزیابی نتیجه ذخیره شد.'**
  String get message299;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ذخیره ارزیابی'**
  String get message300;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کپی شناسه'**
  String get message301;

  /// UI and local simulator: lib/features/inbox/presentation/inbox_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری با همرات'**
  String get message302;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب منطقه'**
  String get message303;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب شما، محتوای محلی را تغییر می‌دهد.'**
  String get message304;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'این انتخاب، محل سکونت یا موقعیت فعلی شما نیست.'**
  String get message305;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} ← {p1}\nمنطقه شهری با شهرستان متفاوت است.'**
  String message306(String p0, String p1);

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نقشه و فهرست مراکز'**
  String get message307;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مراکز خدمات محله'**
  String get message308;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پروژه‌های محلی'**
  String get message309;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه پروژه‌ها'**
  String get message310;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال اجرا'**
  String get message311;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پروژه‌ای با این فیلتر وجود ندارد.'**
  String get message312;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تغییر منطقه'**
  String get message313;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعیه‌های محلی'**
  String get message314;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نقشه'**
  String get message315;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز {p0}'**
  String message316(String p0);

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نقشه محلی'**
  String get message317;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه مراکز'**
  String get message319;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'دفاتر خدمات'**
  String get message320;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مراکز اداری'**
  String get message321;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرتبط با بحران'**
  String get message322;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اسکان'**
  String get message323;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نقطه انتخاب‌شده در نقشه'**
  String get message324;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده جزئیات'**
  String get message325;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فهرست دسترس‌پذیر همه نقاط'**
  String get message326;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکزی با این فیلتر وجود ندارد.'**
  String get message327;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز پیدا نشد'**
  String get message328;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ساعات فعالیت'**
  String get message329;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرجع'**
  String get message330;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'آخرین به‌روزرسانی'**
  String get message331;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات تماس'**
  String get message332;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'بستن'**
  String get message333;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نمایش اطلاعات تماس'**
  String get message334;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات قابل ارائه'**
  String get message335;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'رزرو نوبت در این مرکز'**
  String get message336;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پروژه پیدا نشد'**
  String get message337;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تصویر نمادین پروژه'**
  String get message338;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مجری'**
  String get message339;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خط زمانی'**
  String get message340;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرسش درباره {p0}'**
  String message341(String p0);

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پرسش یا بازخورد'**
  String get message342;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعیه پیدا نشد'**
  String get message343;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ناشر'**
  String get message344;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریخ انتشار'**
  String get message345;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'محدوده'**
  String get message346;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'سراسری'**
  String get message347;

  /// UI and local simulator: lib/features/area/presentation/area_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منبع'**
  String get message348;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبتی رزرو نکرده‌اید.'**
  String get message349;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تغییر زمان'**
  String get message350;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'لغو نوبت'**
  String get message351;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت این زمان آزاد می‌شود.'**
  String get message352;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'رزرو نوبت مراجعه'**
  String get message353;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تغییر نوبت'**
  String get message354;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز'**
  String get message355;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'روز و ساعت'**
  String get message356;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ابتدا یک مرکز انتخاب کنید.'**
  String get message357;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان گذشته است'**
  String get message358;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} ظرفیت آزاد'**
  String message359(String p0);

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خلاصه نوبت'**
  String get message360;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت را تأیید می‌کنم.'**
  String get message361;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال رزرو…'**
  String get message362;

  /// UI and local simulator: lib/features/appointments/presentation/appointment_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تأیید نوبت'**
  String get message363;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مراکز'**
  String get message364;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پروژه‌ها'**
  String get message365;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنماها'**
  String get message366;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعیه‌ها'**
  String get message367;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده‌های من'**
  String get message368;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوی سراسری'**
  String get message369;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمت، مرکز، راهنما یا شناسه پرونده'**
  String get message370;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'فقط منطقه انتخابی'**
  String get message371;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوهای پیشنهادی و اخیر'**
  String get message372;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'سمن ملی'**
  String get message373;

  /// UI and local simulator: lib/features/search/presentation/search_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نتیجه‌ای پیدا نشد.'**
  String get message374;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای آگاهی شهروندی'**
  String get message375;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هیچ مقرره، تاریخ یا مرجع فرضی در این بخش به‌عنوان اطلاعات رسمی عرضه نمی‌شود.'**
  String get message376;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات انتخابات'**
  String get message377;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تشکل‌ها و احزاب'**
  String get message378;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای امور اتباع'**
  String get message379;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تقسیمات کشوری'**
  String get message380;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنما پیدا نشد'**
  String get message381;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منبع و اعتبار محتوا'**
  String get message384;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0}\nبه‌روزرسانی: {p1}\nاعتبار تا {p2}'**
  String message385(String p0, String p1, String p2);

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مدارک فرضی مثال فرایندی'**
  String get message386;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شرح هدف درخواست، معرفی موضوع و پیوست اختیاری؛ این فهرست الزام قانونی نیست.'**
  String get message387;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرسش درباره تشکل‌ها'**
  String get message388;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پرسش'**
  String get message389;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مراکز اسکان'**
  String get message390;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای استفاده'**
  String get message391;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کشور'**
  String get message392;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'استان'**
  String get message393;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شهرستان'**
  String get message394;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شهر'**
  String get message395;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه شهری'**
  String get message396;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلس تقسیمات'**
  String get message397;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوی استان، شهر یا منطقه'**
  String get message399;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'سطح انتخاب‌شده'**
  String get message400;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'بازگشت به سطح بالاتر'**
  String get message401;

  /// UI and local simulator: lib/features/public_affairs/presentation/public_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب این منطقه برای نمایش محتوا'**
  String get message402;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هشدارهای منطقه'**
  String get message404;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'معتبر'**
  String get message405;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای عمومی'**
  String get message406;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شناخت منشأ و اعتبار هشدار'**
  String get message407;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} نفر · ظرفیت فرضی'**
  String message408(String p0);

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نقشه اسکان'**
  String get message409;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت گزارش حادثه'**
  String get message410;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هشدار'**
  String get message411;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هشدار پیدا نشد.'**
  String get message412;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شدت'**
  String get message413;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان صدور'**
  String get message414;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پایان اعتبار'**
  String get message415;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پایان اعتبار — هیچ اقدام فوری پیشنهاد نمی‌شود.'**
  String get message416;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده راهنمای عمومی'**
  String get message418;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راه‌های ارتباطی رسمی'**
  String get message419;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'برای شرایط واقعی از کانال‌های رسمی استفاده کنید. این نسخه شماره یا دستور عملیاتی ارائه نمی‌دهد.'**
  String get message420;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'متوجه شدم'**
  String get message421;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرکز اسکان پیدا نشد'**
  String get message422;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'محدوده'**
  String get message423;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت کاملاً فرضی'**
  String get message424;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان به‌روزرسانی'**
  String get message425;

  /// UI and local simulator: lib/features/safety/presentation/safety_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده نقشه'**
  String get message426;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'حساب من'**
  String get message427;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شهروند · {p0}'**
  String message428(String p0);

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه سکونت'**
  String get message429;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه فعال'**
  String get message430;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'علایق من'**
  String get message431;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات محلی'**
  String get message432;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'محیط زیست'**
  String get message433;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فرهنگ'**
  String get message434;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'نشان شمار اعلان‌های درون‌برنامه‌ای'**
  String get message435;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان‌ها در مرکز اعلان باقی می‌مانند.'**
  String get message436;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تنظیمات نمایش و دسترس‌پذیری'**
  String get message437;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'سناریوها، زمان و بازنشانی'**
  String get message438;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'درباره برنامه و راهنما'**
  String get message439;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خروج از نشست'**
  String get message440;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده‌ها و تنظیمات این شهروند حفظ می‌شوند.'**
  String get message441;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تنظیمات'**
  String get message442;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زبان نمایش'**
  String get message443;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'فارسی · راست‌به‌چپ'**
  String get message444;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ظاهر برنامه'**
  String get message445;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'سیستم'**
  String get message446;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'روشن'**
  String get message447;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریک'**
  String get message448;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'اندازه متن'**
  String get message449;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0}٪'**
  String message450(String p0);

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'متن: درخواست شما ثبت شد.'**
  String get message451;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کنتراست بیشتر'**
  String get message452;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'کاهش حرکت'**
  String get message453;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'حریم خصوصی داده‌های محلی'**
  String get message454;

  /// UI and local simulator: lib/features/profile/presentation/profile_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'بازنشانی داده‌ها'**
  String get message455;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خانه و منطقه انتخابی را بررسی کنید.'**
  String get message456;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در همرات، مشکل جمع‌آوری پسماند را شرح دهید.'**
  String get message457;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مکان و منطقه را انتخاب کنید؛ پیش‌نویس را بازبینی و تأیید کنید.'**
  String get message458;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همان پرونده را در کارتابل باز کنید.'**
  String get message459;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در کنترل سناریو، وضعیت پرونده منتخب را به در حال بررسی تغییر دهید.'**
  String get message460;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان تغییر وضعیت را باز کنید.'**
  String get message461;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در همرات آخرین وضعیت پرونده را بخوانید.'**
  String get message462;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مشارکت، بحران و راهنماهای عمومی را مرور کنید.'**
  String get message463;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همه تغییرات فقط در همین دستگاه'**
  String get message464;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'سناریوی شاخص: گزارش مشکل با همرات\n{p0}'**
  String message465(String p0);

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای ارائه مرحله‌به‌مرحله'**
  String get message466;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گام {p0} از {p1}'**
  String message467(String p0, String p1);

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رفتن به صفحه این گام'**
  String get message468;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گام قبلی'**
  String get message469;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گام بعدی'**
  String get message470;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شروع سناریو از ابتدا'**
  String get message471;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیشروی پرونده منتخب'**
  String get message472;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده'**
  String get message473;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'این پرونده به وضعیت پایانی رسیده است.'**
  String get message474;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گذار مجاز بعدی'**
  String get message475;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیح تغییر؛ برای بازگشایی اجباری است'**
  String get message476;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت، تاریخچه و اعلان به‌روز شد.'**
  String get message477;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اعمال تغییر وضعیت'**
  String get message478;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خطا و بازیابی'**
  String get message479;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مخزن دارای خطا'**
  String get message480;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بدون خطا'**
  String get message481;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرونده‌ها'**
  String get message482;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت‌ها'**
  String get message483;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت'**
  String get message484;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تأخیر کوتاه'**
  String get message485;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'۷۰۰ میلی‌ثانیه؛ قابل خاموش‌شدن'**
  String get message486;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نتیجه پرداخت ناموفق'**
  String get message487;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ساعت و اعلان'**
  String get message488;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان برنامه یک روز جلو رفت.'**
  String get message489;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیشروی زمان برنامه: یک روز'**
  String get message490;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان ایجاد شد.'**
  String get message491;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تولید اعلان'**
  String get message492;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'آخرین رویدادهای محلی'**
  String get message493;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش رویدادهای مصنوعی به‌صورت JSON کپی شد.'**
  String get message494;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کپی گزارش رویدادها'**
  String get message495;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازنشانی'**
  String get message496;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تمام تغییرات این جلسه حذف و اطلاعات اولیه بازسازی می‌شوند.'**
  String get message497;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازنشانی کامل'**
  String get message498;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تمام پرونده‌ها، رأی‌ها، نوبت‌ها و گفت‌وگوهای ایجادشده پاک و داده پایه بازسازی می‌شود.'**
  String get message499;

  /// UI and local simulator: lib/features/demo_control/presentation/demo_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازنشانی کامل با تأیید'**
  String get message500;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} اعلان خوانده‌نشده'**
  String message501(String p0);

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'فقط خوانده‌نشده‌ها'**
  String get message502;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رویدادهای من'**
  String get message503;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان'**
  String get message504;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'علامت‌گذاری همه به‌عنوان خوانده‌شده'**
  String get message505;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلانی در این فهرست نیست.'**
  String get message506;

  /// UI and local simulator: lib/features/notifications/presentation/notifications_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'حذف اعلان'**
  String get message507;

  /// UI and local simulator: lib/features/services/presentation/receipt_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رسید درخواست'**
  String get message508;

  /// UI and local simulator: lib/features/services/presentation/receipt_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رسید مجاز پیدا نشد.'**
  String get message509;

  /// UI and local simulator: lib/features/services/presentation/receipt_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت شد'**
  String get message510;

  /// UI and local simulator: lib/features/services/presentation/receipt_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'عنوان'**
  String get message511;

  /// UI and local simulator: lib/features/services/presentation/receipt_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تاریخ ثبت'**
  String get message512;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'از نیاز شما تا یک مسیر روشن'**
  String get message513;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'جست‌وجوی خدمات'**
  String get message514;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'همه انواع'**
  String get message515;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'درون‌برنامه‌ای'**
  String get message516;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'یکپارچه'**
  String get message517;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'راهنمای مرجع'**
  String get message518;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مرتب‌سازی'**
  String get message519;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پربازدید'**
  String get message520;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'الفبایی'**
  String get message521;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'جدیدترین'**
  String get message522;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات منطقه انتخابی'**
  String get message523;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0} خدمت'**
  String message524(String p0);

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمتی با این فیلتر پیدا نشد.'**
  String get message525;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'پاک‌کردن فیلترها'**
  String get message526;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'{p0}\n{p1}'**
  String message527(String p0, String p1);

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمت پیدا نشد'**
  String get message528;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مخاطبان'**
  String get message531;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان تقریبی'**
  String get message532;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'هزینه'**
  String get message533;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'رایگان'**
  String get message534;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شرایط و مدارک'**
  String get message535;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'مسیر دریافت خدمت'**
  String get message536;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'۱. بررسی شرایط\n۲. تکمیل اطلاعات\n۳. بازبینی و تأیید\n۴. رسید و پیگیری'**
  String get message537;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'آیا اطلاعات به سامانه واقعی ارسال می‌شود؟'**
  String get message538;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'خیر. تمام مراحل در همین دستگاه و با داده محلی اجرا می‌شوند.'**
  String get message539;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'شروع درخواست'**
  String get message540;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'ورود به خدمت'**
  String get message541;

  /// UI and local simulator: lib/features/services/presentation/service_screens.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل با کمک همرات'**
  String get message542;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'سد معبر'**
  String get message543;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'سایر'**
  String get message544;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس متعلق به شما پیدا نشد.'**
  String get message545;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه *'**
  String get message546;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس در دسترس نیست'**
  String get message547;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس پیدا نشد'**
  String get message548;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیش‌نویس قبلاً ثبت شده است'**
  String get message549;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مشاهده همان پرونده'**
  String get message550;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس لغو شده است'**
  String get message551;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'موضوع'**
  String get message552;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مکان'**
  String get message553;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شرح و تصویر'**
  String get message554;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازبینی و ثبت'**
  String get message555;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شرایط و عنوان'**
  String get message556;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات درخواست'**
  String get message557;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'منطقه و پیوست'**
  String get message558;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بازبینی و تأیید'**
  String get message559;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گزارش حادثه'**
  String get message560;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت پیشنهاد'**
  String get message561;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست خدمت'**
  String get message562;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گام {p0} از {p1} · {p2}'**
  String message563(String p0, String p1, String p2);

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ارسال پیشنهاد به معنی پذیرش یا الزام دستگاه به اجرا نیست.'**
  String get message565;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'موضوع مشکل'**
  String get message566;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شرایط خدمت را خوانده‌ام.'**
  String get message567;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'برای تعیین نقطه لمس کنید.'**
  String get message568;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'انتخاب نقطه؛ نشانی متنی جایگزین در دسترس است'**
  String get message569;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'افزودن تصویر'**
  String get message570;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تصویر گرافیکی محله'**
  String get message571;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'حذف پیوست'**
  String get message572;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مرجع پیشنهادی: {p0}'**
  String message573(String p0);

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیشنهاد بر اساس موضوع و منطقه است. برای اصلاح موضوع به گام قبل برگردید.'**
  String get message574;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیوست‌ها'**
  String get message575;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت و رسید'**
  String get message576;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات را بررسی و تأیید می‌کنم'**
  String get message577;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'می‌دانم این گزارش برای امدادرسانی ارسال نمی‌شود.'**
  String get message578;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ادامه'**
  String get message579;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در حال ثبت…'**
  String get message580;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ثبت نهایی'**
  String get message581;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'گام قبل'**
  String get message582;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ذخیره پیش‌نویس و خروج'**
  String get message583;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'حذف پیش‌نویس'**
  String get message584;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات این پیش‌نویس حذف می‌شود.'**
  String get message585;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'لغو و حذف پیش‌نویس'**
  String get message586;

  /// UI and local simulator: lib/features/services/presentation/application_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تغییرات به‌طور خودکار در همین دستگاه ذخیره می‌شوند.'**
  String get message587;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات یکجا'**
  String get message588;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'پیگیری شفاف'**
  String get message589;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'همراهی همرات'**
  String get message590;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات و اطلاعات منطقه‌تان را در یک تجربه ساده پیدا کنید.'**
  String get message591;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'هر درخواست یک پرونده دارد؛ مراحل رسیدگی را یکجا ببینید.'**
  String get message592;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نیازتان را بگویید، پیش‌نویس را بررسی کنید و با تأیید خودتان پیش بروید.'**
  String get message593;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'درگاه یکپارچه خدمات شهروندی'**
  String get message594;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خوش آمدید'**
  String get message595;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تجربه‌ای یکپارچه برای زندگی شهروندی'**
  String get message596;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'بعدی'**
  String get message597;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شروع تجربه'**
  String get message598;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'قبلی'**
  String get message599;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رد کردن معرفی'**
  String get message600;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات شخصی واقعی وارد نکنید. این ورود به سرویس بیرونی متصل نیست.'**
  String get message601;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شهروند'**
  String get message602;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ورود'**
  String get message603;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کشور.دیجیتال · نسخه ۱.۰'**
  String get message604;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اثبات مفهوم تجربه یکپارچه شهروندی'**
  String get message605;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'رابط، فرم‌ها و ذخیره‌سازی محلی کار می‌کنند. همرات یک موتور قطعی محلی است. این برنامه اتصال بیرونی برای پرداخت، احراز هویت یا امدادرسانی ندارد.'**
  String get message606;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'چطور یک درخواست ثبت کنم؟'**
  String get message607;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمات را باز کنید، شرایط را بخوانید و فرم را تا بازبینی پیش ببرید. ثبت فقط پس از تأیید شما انجام می‌شود.'**
  String get message608;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات من کجا می‌ماند؟'**
  String get message609;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تمام تغییرات فقط در پایگاه داده همین دستگاه نگهداری می‌شوند. خروج از نشست داده را پاک نمی‌کند؛ بازنشانی داده‌ها آن را به داده اولیه برمی‌گرداند.'**
  String get message610;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'چرا نقشه واقعی نیست؟'**
  String get message611;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'نقشه برای نمایش تعامل و انتخاب مرکز است.'**
  String get message612;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'چگونه خطا را برطرف کنم؟'**
  String get message613;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'در کنترل سناریو، مخزن دارای خطا را روی بدون خطا بگذارید و دوباره تلاش کنید.'**
  String get message614;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'برای پیگیری خدمت و مشکل برنامه چه کنم؟'**
  String get message615;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت خدمت در کارتابل و کنار مرجع مسئول آن است. برای مشکل تجربه برنامه، راهنما و کنترل خطا را بررسی کنید.'**
  String get message616;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'اجرای راهنمای سناریوی مدیریتی'**
  String get message617;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'حریم خصوصی'**
  String get message618;

  /// UI and local simulator: lib/features/help/presentation/help_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'مجوزهای متن‌باز'**
  String get message619;

  /// UI and local simulator: lib/main.dart
  ///
  /// In fa, this message translates to:
  /// **'درگاه یکپارچه خدمات شهروندی'**
  String get message620;

  /// UI and local simulator: lib/main.dart
  ///
  /// In fa, this message translates to:
  /// **'خواندن داده محلی انجام نشد. اطلاعات موجود حذف نشده‌اند.'**
  String get message621;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'رزرو نیازمند تأیید است.'**
  String get message622;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'خدمت در این مرکز ارائه نمی‌شود.'**
  String get message623;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت لغوشده را دوباره رزرو کنید.'**
  String get message624;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این بازه را قبلاً رزرو کرده‌اید.'**
  String get message625;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این بازه زمانی ظرفیت آزاد ندارد یا گذشته است.'**
  String get message626;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت رزرو شد'**
  String get message627;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان نوبت تغییر کرد'**
  String get message628;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'لغو نوبت نیازمند تأیید است.'**
  String get message629;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'نوبت لغو شد'**
  String get message630;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت آزاد شد.'**
  String get message631;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت نیازمند تأیید است.'**
  String get message632;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیش‌نویس هزینه قابل پرداخت ندارد.'**
  String get message633;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'رسید پرداخت ثبت شد.'**
  String get message634;

  /// UI and local simulator: lib/data/booking_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت موفق'**
  String get message635;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیش‌نویس قبلاً ثبت یا لغو شده است.'**
  String get message636;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'حذف پیش‌نویس به تأیید نیاز دارد.'**
  String get message637;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت‌شده را نمی‌توان به عنوان پیش‌نویس حذف کرد.'**
  String get message638;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'یک منطقه انتخاب کنید.'**
  String get message639;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش از ثبت، اطلاعات را تأیید کنید.'**
  String get message640;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این پیش‌نویس قابل ثبت نیست.'**
  String get message641;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'فیلدهای ضروری را بررسی و تکمیل کنید.'**
  String get message642;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت شد.'**
  String get message643;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت شد'**
  String get message644;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پرداخت موفق به پرونده پیوست شد.'**
  String get message645;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'درخواست ثبت شد؛ پرونده و وضعیت زنده آن را مشاهده کنید.'**
  String get message646;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'تکمیل توضیحات درخواست'**
  String get message647;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت پرونده در کنترل سناریو تغییر کرد.'**
  String get message648;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'وضعیت پرونده تغییر کرد'**
  String get message649;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این پرونده نیاز به تکمیل اطلاعات ندارد.'**
  String get message650;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیح تکمیلی باید بین ۱۰ تا ۱۰۰۰ نویسه باشد.'**
  String get message651;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیحات تکمیلی شهروند ثبت شد.'**
  String get message652;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیحات تکمیلی دریافت شد'**
  String get message653;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'ارزیابی فقط برای پرونده پایان‌یافته با امتیاز ۱ تا ۵ مجاز است.'**
  String get message654;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس قابل ویرایش نیست.'**
  String get message655;

  /// UI and local simulator: lib/data/case_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'تصویر محله'**
  String get message656;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'نسخه داده محلی با این برنامه سازگار نیست.'**
  String get message657;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات در دسترس نیست'**
  String get message658;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'خواندن اطلاعات با خطا روبه‌رو شد. داده‌های شما محفوظ است.'**
  String get message659;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'برای این اقدام وارد شوید.'**
  String get message660;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'زمان برنامه فقط رو به جلو حرکت می‌کند.'**
  String get message661;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'بازنشانی به تأیید نیاز دارد.'**
  String get message662;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'اعلان تازه'**
  String get message663;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'برای مرور مسیرها به خانه بروید.'**
  String get message664;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات پیدا نشد.'**
  String get message665;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'این اطلاعات متعلق به نشست شما نیست.'**
  String get message666;

  /// UI and local simulator: lib/data/demo_repository.dart
  ///
  /// In fa, this message translates to:
  /// **'مخزن محلی'**
  String get message667;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ نظرسنجی نیازمند تأیید است.'**
  String get message668;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این نظرسنجی فعال نیست.'**
  String get message669;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'یک گزینه انتخاب کنید.'**
  String get message670;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'پاسخ شما قبلاً ثبت شده است.'**
  String get message671;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'این اقدام نیازمند تأیید است.'**
  String get message672;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'ظرفیت این برنامه تکمیل است.'**
  String get message673;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'گفت‌وگوی تازه'**
  String get message674;

  /// UI and local simulator: lib/data/engagement_operations.dart
  ///
  /// In fa, this message translates to:
  /// **'سلام! می‌توانم خدمت پیدا کنم، پیش‌نویس بسازم یا پرونده خودتان را پیگیری کنم.'**
  String get message675;

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'٠١٢٣٤٥٦٧٨٩'**
  String get message676;

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'این تغییر وضعیت مجاز نیست؛ بازگشایی نیازمند توضیح است.'**
  String get message677;

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'این فیلد را تکمیل کنید.'**
  String get message678;

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'توضیح را کامل‌تر بنویسید؛ حداقل {p0} نویسه.'**
  String message679(String p0);

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'متن بیش از حد مجاز است.'**
  String get message680;

  /// UI and local simulator: lib/domain/rules/rules.dart
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات کافی برای پیشنهاد مرجع وجود ندارد؛ نیازمند بررسی انسانی است.'**
  String get message681;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'فیلترها'**
  String get message682;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'اعمال فیلتر'**
  String get message683;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'حذف فیلترها'**
  String get message684;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'نیازمند توجه شما'**
  String get message685;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'ادامه دهید'**
  String get message686;

  /// Personalization hint with region name
  ///
  /// In fa, this message translates to:
  /// **'به‌خاطر منطقه {p0} نمایش داده می‌شود'**
  String message687(String p0);

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'خدمات'**
  String get message688;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'برای فعال‌شدن ثبت نهایی، تأیید اطلاعات را علامت بزنید'**
  String get message689;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'نزدیک شما'**
  String get message690;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'مرتب‌سازی از قدیم به جدید'**
  String get message691;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس ناتمام'**
  String get message692;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'فیلترهای فعال'**
  String get message693;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'فقط منطقه من'**
  String get message694;

  /// UX redesign copy
  ///
  /// In fa, this message translates to:
  /// **'همه انواع تحویل'**
  String get message695;

  /// Local assistant intent keyword for residential service discovery
  ///
  /// In fa, this message translates to:
  /// **'محل سکونت'**
  String get residenceIntent;

  /// UX helper for disabled next on step 0
  ///
  /// In fa, this message translates to:
  /// **'برای ادامه، تأیید شرایط را در فرم علامت بزنید'**
  String get message696;

  /// Welcome hero Iran outline illustration semantic label
  ///
  /// In fa, this message translates to:
  /// **'تصویر نمادین نقشه ایران'**
  String get message697;

  /// Add custom demo region action
  ///
  /// In fa, this message translates to:
  /// **'افزودن منطقه'**
  String get message698;

  /// Edit custom demo region title
  ///
  /// In fa, this message translates to:
  /// **'ویرایش منطقه'**
  String get message699;

  /// Custom demo region title field label
  ///
  /// In fa, this message translates to:
  /// **'عنوان منطقه'**
  String get message700;

  /// Custom demo region parent city field label
  ///
  /// In fa, this message translates to:
  /// **'شهر والد'**
  String get message701;

  /// Delete custom demo region dialog title
  ///
  /// In fa, this message translates to:
  /// **'حذف منطقه'**
  String get message702;

  /// Delete custom demo region confirmation body
  ///
  /// In fa, this message translates to:
  /// **'این منطقه از فهرست حذف می‌شود.'**
  String get message703;

  /// Validation when custom region title is empty
  ///
  /// In fa, this message translates to:
  /// **'عنوان منطقه را وارد کنید.'**
  String get message704;

  /// Validation when custom region parent city is missing
  ///
  /// In fa, this message translates to:
  /// **'یک شهر والد انتخاب کنید.'**
  String get message705;

  /// Validation when deleting the active custom region
  ///
  /// In fa, this message translates to:
  /// **'پیش از حذف، منطقه دیگری را به‌عنوان منطقه فعال انتخاب کنید.'**
  String get message706;

  /// Snackbar after adding a custom demo region
  ///
  /// In fa, this message translates to:
  /// **'منطقه افزوده شد.'**
  String get message707;

  /// Snackbar after updating a custom demo region
  ///
  /// In fa, this message translates to:
  /// **'منطقه به‌روز شد.'**
  String get message708;

  /// Snackbar after deleting a custom demo region
  ///
  /// In fa, this message translates to:
  /// **'منطقه حذف شد.'**
  String get message709;

  /// Save action on custom region editor
  ///
  /// In fa, this message translates to:
  /// **'ذخیره'**
  String get message710;

  /// Edit action on custom region list
  ///
  /// In fa, this message translates to:
  /// **'ویرایش'**
  String get message711;

  /// Delete action on custom region list
  ///
  /// In fa, this message translates to:
  /// **'حذف'**
  String get message712;

  /// Primary facet label for service domain strip
  ///
  /// In fa, this message translates to:
  /// **'دسته‌بندی'**
  String get message713;

  /// Filter sheet section for service delivery mode
  ///
  /// In fa, this message translates to:
  /// **'نوع تحویل'**
  String get message714;

  /// Filter sheet section for inbox case type
  ///
  /// In fa, this message translates to:
  /// **'نوع پرونده'**
  String get message715;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'تلفن همراه'**
  String get message716;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'09xxxxxxxxx'**
  String get message717;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ارسال رمز یکبار مصرف'**
  String get message718;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید'**
  String get message719;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'شماره موبایل را به صورت ۰۹xxxxxxxxx وارد کنید.'**
  String get message720;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید نادرست است.'**
  String get message721;

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'کد تأیید: {p0}'**
  String message722(String p0);

  /// UI and local simulator: lib/features/onboarding/presentation/welcome_screen.dart
  ///
  /// In fa, this message translates to:
  /// **'ورود از طریق دولت هوشمند'**
  String get message723;

  /// Service facet: NGO / civic organizations category
  ///
  /// In fa, this message translates to:
  /// **'سازمان‌های مردم‌نهاد'**
  String get message724;

  /// Service facet: passenger information category
  ///
  /// In fa, this message translates to:
  /// **'اطلاعات مسافرین'**
  String get message725;

  /// Service facet: administrative violations category
  ///
  /// In fa, this message translates to:
  /// **'تخلفات اداری'**
  String get message726;

  /// Service facet: elections category
  ///
  /// In fa, this message translates to:
  /// **'انتخابات'**
  String get message727;

  /// Service facet: city and village councils category
  ///
  /// In fa, this message translates to:
  /// **'شورای اسلامی شهر و روستا'**
  String get message728;

  /// Service facet: religious minority associations category
  ///
  /// In fa, this message translates to:
  /// **'انجمن‌های اقلیت‌های دینی'**
  String get message729;

  /// Service facet: political parties category
  ///
  /// In fa, this message translates to:
  /// **'احزاب و تشکل‌های سیاسی'**
  String get message730;

  /// Service facet: complaints category
  ///
  /// In fa, this message translates to:
  /// **'رسیدگی به شکایات'**
  String get message731;

  /// Service facet: immigration / foreign nationals category
  ///
  /// In fa, this message translates to:
  /// **'امور اتباع و مهاجرین'**
  String get message732;

  /// Service facet: administrative divisions category
  ///
  /// In fa, this message translates to:
  /// **'تقسیمات کشوری'**
  String get message733;

  /// Service facet: selection / hiring category
  ///
  /// In fa, this message translates to:
  /// **'گزینش'**
  String get message734;

  /// Service facet: border programs category
  ///
  /// In fa, this message translates to:
  /// **'برنامه‌های مرزی'**
  String get message735;

  /// Services catalog parent tile for MoI help desk categories
  ///
  /// In fa, this message translates to:
  /// **'میز خدمت وزارت کشور'**
  String get message736;

  /// Home explore domain tile subtitle for MoI help desk
  ///
  /// In fa, this message translates to:
  /// **'خدمات و درخواست‌های وزارت کشور'**
  String get message737;

  /// Mock weather condition: clear / sunny
  ///
  /// In fa, this message translates to:
  /// **'آفتابی'**
  String get message738;

  /// Mock weather condition: partly cloudy
  ///
  /// In fa, this message translates to:
  /// **'نیمه‌ابری'**
  String get message739;

  /// Mock weather condition: cloudy
  ///
  /// In fa, this message translates to:
  /// **'ابری'**
  String get message740;

  /// Mock weather condition: rainy
  ///
  /// In fa, this message translates to:
  /// **'بارانی'**
  String get message741;

  /// Mock weather condition: snowy
  ///
  /// In fa, this message translates to:
  /// **'برفی'**
  String get message742;

  /// NGO register wizard step: intro title
  ///
  /// In fa, this message translates to:
  /// **'شروع ثبت‌نام سمن'**
  String get message743;

  /// NGO register offline demo disclaimer
  ///
  /// In fa, this message translates to:
  /// **'این مسیر نمایشی است و به سامانه واقعی متصل نیست. فرم بر اساس قرارداد نمونهٔ ثبت سمن طراحی شده و مرحله‌به‌مرحله تکمیل می‌شود.'**
  String get message744;

  /// NGO wizard step: identity
  ///
  /// In fa, this message translates to:
  /// **'هویت سمن'**
  String get message745;

  /// NGO wizard step: activity taxonomy
  ///
  /// In fa, this message translates to:
  /// **'موضوع فعالیت'**
  String get message746;

  /// NGO wizard step: goals and execution
  ///
  /// In fa, this message translates to:
  /// **'هدف و اجرا'**
  String get message747;

  /// NGO wizard step: board and scope
  ///
  /// In fa, this message translates to:
  /// **'ساختار و محدوده'**
  String get message748;

  /// NGO wizard step: location and contact
  ///
  /// In fa, this message translates to:
  /// **'محل و تماس'**
  String get message749;

  /// NGO wizard step: statute membership
  ///
  /// In fa, this message translates to:
  /// **'اساسنامه · اعضا'**
  String get message750;

  /// NGO wizard step: statute meetings and finance
  ///
  /// In fa, this message translates to:
  /// **'اساسنامه · جلسات و مال'**
  String get message751;

  /// NGO wizard step: review
  ///
  /// In fa, this message translates to:
  /// **'بازبینی'**
  String get message752;

  /// NGO wizard step: payment
  ///
  /// In fa, this message translates to:
  /// **'پرداخت هزینه'**
  String get message753;

  /// Searchable picker hint for long NGO lookup lists
  ///
  /// In fa, this message translates to:
  /// **'جستجوی گزینه'**
  String get message754;

  /// Empty dropdown placeholder
  ///
  /// In fa, this message translates to:
  /// **'انتخاب کنید'**
  String get message755;

  /// Label for activity province when contract label is null
  ///
  /// In fa, this message translates to:
  /// **'استان'**
  String get message756;

  /// Label for activity city when contract label is null
  ///
  /// In fa, this message translates to:
  /// **'شهر'**
  String get message757;

  /// Label for activity district when contract label is null
  ///
  /// In fa, this message translates to:
  /// **'منطقه / ناحیه'**
  String get message758;

  /// Label for ngoSubject when contract label is null
  ///
  /// In fa, this message translates to:
  /// **'موضوع فعالیت (سایر)'**
  String get message759;

  /// Helper when NGO payment is still required
  ///
  /// In fa, this message translates to:
  /// **'پرداخت را انجام دهید'**
  String get message760;

  /// NGO payment success banner
  ///
  /// In fa, this message translates to:
  /// **'پرداخت با موفقیت ثبت شد'**
  String get message761;

  /// NGO submit CTA matching partner action caption
  ///
  /// In fa, this message translates to:
  /// **'ثبت موقت متقاضی'**
  String get message762;

  /// Receipt label for NGO track number
  ///
  /// In fa, this message translates to:
  /// **'کد رهگیری سمن'**
  String get message763;

  /// NGO validation: distinct proposed names
  ///
  /// In fa, this message translates to:
  /// **'سه نام پیشنهادی باید متفاوت باشند.'**
  String get message764;

  /// NGO validation: invalid number
  ///
  /// In fa, this message translates to:
  /// **'مقدار عددی نامعتبر است.'**
  String get message765;

  /// NGO validation: invalid email
  ///
  /// In fa, this message translates to:
  /// **'ایمیل نامعتبر است.'**
  String get message766;

  /// NGO validation: invalid phone
  ///
  /// In fa, this message translates to:
  /// **'شماره تماس نامعتبر است.'**
  String get message767;

  /// NGO validation: required field
  ///
  /// In fa, this message translates to:
  /// **'این فیلد الزامی است.'**
  String get message768;

  /// NGO validation: max length
  ///
  /// In fa, this message translates to:
  /// **'طول متن بیش از حد مجاز است.'**
  String get message769;

  /// NGO review CTA when fee is unpaid
  ///
  /// In fa, this message translates to:
  /// **'ادامه به پرداخت'**
  String get message770;

  /// NGO intro acceptance checkbox
  ///
  /// In fa, this message translates to:
  /// **'شرایط ثبت‌نام نمایشی را می‌پذیرم.'**
  String get message771;

  /// NGO wizard leave confirmation title
  ///
  /// In fa, this message translates to:
  /// **'خروج از ثبت درخواست؟'**
  String get message772;

  /// NGO wizard leave confirmation body
  ///
  /// In fa, this message translates to:
  /// **'پیشرفت شما به‌صورت پیش‌نویس در همین دستگاه ذخیره می‌شود. خارج می‌شوید؟'**
  String get message773;

  /// NGO wizard stay on form
  ///
  /// In fa, this message translates to:
  /// **'ادامه ویرایش'**
  String get message774;

  /// NGO wizard confirm leave
  ///
  /// In fa, this message translates to:
  /// **'خروج'**
  String get message775;

  /// Shell tab: wallet
  ///
  /// In fa, this message translates to:
  /// **'کیف پول'**
  String get message776;

  /// Wallet confirmation required
  ///
  /// In fa, this message translates to:
  /// **'تأیید برای ادامه لازم است.'**
  String get message777;

  /// Wallet invalid top-up amount
  ///
  /// In fa, this message translates to:
  /// **'مبلغ شارژ معتبر نیست.'**
  String get message778;

  /// Wallet top-up payment title
  ///
  /// In fa, this message translates to:
  /// **'شارژ کیف پول'**
  String get message779;

  /// Wallet top-up notification title
  ///
  /// In fa, this message translates to:
  /// **'شارژ ثبت شد'**
  String get message780;

  /// Wallet refund validation
  ///
  /// In fa, this message translates to:
  /// **'این تراکنش قابل استرداد نیست.'**
  String get message781;

  /// Wallet refund payment title
  ///
  /// In fa, this message translates to:
  /// **'استرداد هزینه خدمت'**
  String get message782;

  /// Wallet refund notification title
  ///
  /// In fa, this message translates to:
  /// **'استرداد ثبت شد'**
  String get message783;

  /// Wallet missing
  ///
  /// In fa, this message translates to:
  /// **'کیف پول پیدا نشد.'**
  String get message784;

  /// Wallet frozen block
  ///
  /// In fa, this message translates to:
  /// **'کیف پول مسدود است. پرداخت و شارژ ممکن نیست.'**
  String get message785;

  /// Wallet daily limit
  ///
  /// In fa, this message translates to:
  /// **'سقف تراکنش روزانه پر شده است.'**
  String get message786;

  /// Wallet status frozen
  ///
  /// In fa, this message translates to:
  /// **'مسدود'**
  String get message787;

  /// Wallet balance label
  ///
  /// In fa, this message translates to:
  /// **'موجودی'**
  String get message788;

  /// Wallet daily spent hint
  ///
  /// In fa, this message translates to:
  /// **'مصرف امروز از سقف روزانه: {p0} از {p1}'**
  String message789(String p0, String p1);

  /// Wallet quick action top-up
  ///
  /// In fa, this message translates to:
  /// **'شارژ'**
  String get message790;

  /// Wallet quick action unpaid
  ///
  /// In fa, this message translates to:
  /// **'بدهی‌ها'**
  String get message791;

  /// Wallet unpaid section title
  ///
  /// In fa, this message translates to:
  /// **'پرداخت‌های در انتظار'**
  String get message792;

  /// Wallet history section title
  ///
  /// In fa, this message translates to:
  /// **'تاریخچه تراکنش‌ها'**
  String get message793;

  /// Wallet history filter all
  ///
  /// In fa, this message translates to:
  /// **'همه'**
  String get message794;

  /// Wallet history filter refund
  ///
  /// In fa, this message translates to:
  /// **'استرداد'**
  String get message795;

  /// Wallet empty history
  ///
  /// In fa, this message translates to:
  /// **'هنوز تراکنشی ثبت نشده است.'**
  String get message796;

  /// Wallet empty unpaid CTA hint
  ///
  /// In fa, this message translates to:
  /// **'برای پرداخت هزینه خدمت، ابتدا موجودی را شارژ کنید.'**
  String get message797;

  /// Wallet top-up amount label
  ///
  /// In fa, this message translates to:
  /// **'مبلغ شارژ'**
  String get message798;

  /// Wallet custom top-up field
  ///
  /// In fa, this message translates to:
  /// **'مبلغ دلخواه (ریال)'**
  String get message799;

  /// Wallet confirm top-up CTA
  ///
  /// In fa, this message translates to:
  /// **'تأیید و شارژ'**
  String get message800;

  /// Wallet txn detail title
  ///
  /// In fa, this message translates to:
  /// **'جزئیات تراکنش'**
  String get message801;

  /// Wallet txn type label
  ///
  /// In fa, this message translates to:
  /// **'نوع تراکنش'**
  String get message802;

  /// Wallet method label
  ///
  /// In fa, this message translates to:
  /// **'روش پرداخت'**
  String get message803;

  /// Wallet method value
  ///
  /// In fa, this message translates to:
  /// **'کیف پول نمایشی'**
  String get message804;

  /// Wallet insufficient funds
  ///
  /// In fa, this message translates to:
  /// **'موجودی کافی نیست. ابتدا شارژ کنید.'**
  String get message805;

  /// Wallet balance after pay preview
  ///
  /// In fa, this message translates to:
  /// **'موجودی پس از پرداخت: {p0}'**
  String message806(String p0);

  /// Wallet FAQ section
  ///
  /// In fa, this message translates to:
  /// **'راهنمای کیف پول'**
  String get message807;

  /// Wallet FAQ top-up question
  ///
  /// In fa, this message translates to:
  /// **'چگونه شارژ کنم؟'**
  String get message808;

  /// Wallet FAQ top-up answer
  ///
  /// In fa, this message translates to:
  /// **'از دکمه شارژ مبلغ را انتخاب یا وارد کنید. شارژ فقط در همین دستگاه شبیه‌سازی می‌شود و به درگاه واقعی وصل نیست.'**
  String get message809;

  /// Wallet FAQ freeze question
  ///
  /// In fa, this message translates to:
  /// **'اگر کیف پول مسدود باشد چه می‌شود؟'**
  String get message810;

  /// Wallet FAQ freeze answer
  ///
  /// In fa, this message translates to:
  /// **'در حالت مسدود، شارژ و پرداخت هزینه انجام نمی‌شود. از کنترل سناریو یا سوئیچ نمایشی می‌توانید مسدودسازی را بردارید.'**
  String get message811;

  /// Wallet freeze demo switch
  ///
  /// In fa, this message translates to:
  /// **'مسدودسازی کیف پول (نمایشی)'**
  String get message812;

  /// Wallet fee type label
  ///
  /// In fa, this message translates to:
  /// **'هزینه خدمت'**
  String get message813;

  /// Wallet unpaid empty
  ///
  /// In fa, this message translates to:
  /// **'بدهی پرداخت‌نشده‌ای ندارید.'**
  String get message814;

  /// Wallet top-up screen title
  ///
  /// In fa, this message translates to:
  /// **'شارژ کیف پول'**
  String get message815;

  /// Wallet txn missing
  ///
  /// In fa, this message translates to:
  /// **'تراکنش پیدا نشد'**
  String get message816;

  /// Wallet copy receipt
  ///
  /// In fa, this message translates to:
  /// **'کپی شناسه رسید'**
  String get message817;

  /// Home news section CTA
  ///
  /// In fa, this message translates to:
  /// **'بیشتر'**
  String get message818;

  /// News list screen title
  ///
  /// In fa, this message translates to:
  /// **'اخبار مدیریت بحران'**
  String get message819;

  /// News list screen subtitle
  ///
  /// In fa, this message translates to:
  /// **'ستاد مدیریت بحران'**
  String get message820;

  /// News detail missing state
  ///
  /// In fa, this message translates to:
  /// **'خبر پیدا نشد.'**
  String get message821;

  /// News detail source label
  ///
  /// In fa, this message translates to:
  /// **'منبع'**
  String get message822;

  /// Wallet finance services section title
  ///
  /// In fa, this message translates to:
  /// **'خدمات مالی'**
  String get message823;

  /// Services tab country services section title
  ///
  /// In fa, this message translates to:
  /// **'خدمات کشور'**
  String get message824;

  /// Services tab public services section title
  ///
  /// In fa, this message translates to:
  /// **'خدمات عمومی'**
  String get message825;

  /// Service detail identifier label
  ///
  /// In fa, this message translates to:
  /// **'شناسه خدمت'**
  String get message826;

  /// Service detail responsible authority label
  ///
  /// In fa, this message translates to:
  /// **'مرجع مسئول'**
  String get message827;

  /// Service detail eligibility and prerequisites heading
  ///
  /// In fa, this message translates to:
  /// **'شرایط اولیه'**
  String get message828;

  /// Service detail required documents heading
  ///
  /// In fa, this message translates to:
  /// **'مدارک'**
  String get message829;

  /// Service detail empty documents message
  ///
  /// In fa, this message translates to:
  /// **'برای این خدمت پیوست جداگانه‌ای لازم نیست.'**
  String get message830;

  /// Demo service label shown with sample fees
  ///
  /// In fa, this message translates to:
  /// **'خدمت تمرینی'**
  String get message831;

  /// Service detail sample fee disclaimer
  ///
  /// In fa, this message translates to:
  /// **'این هزینه نمایشی است و پرداخت واقعی انجام نمی‌شود.'**
  String get message832;

  /// Service detail delivery mode label
  ///
  /// In fa, this message translates to:
  /// **'نوع ارائه'**
  String get message833;

  /// Integrated or federated service demo notice
  ///
  /// In fa, this message translates to:
  /// **'در نسخه واقعی این مرحله به سامانه مرجع وصل می‌شود. اینجا همه مراحل روی همین دستگاه شبیه‌سازی می‌شوند.'**
  String get message834;

  /// Service detail page purpose
  ///
  /// In fa, this message translates to:
  /// **'این صفحه جزئیات خدمت است. مشخصات را ببینید، شرایط را بخوانید و اگر آماده بودید کار را شروع کنید.'**
  String get message835;

  /// Service detail next step for application services
  ///
  /// In fa, this message translates to:
  /// **'با زدن دکمه زیر وارد فرم می‌شوید. بعد از ثبت، وضعیت را در کارتابل پیگیری می‌کنید.'**
  String get message836;

  /// Service detail next step for linked services
  ///
  /// In fa, this message translates to:
  /// **'با زدن دکمه زیر وارد صفحه مربوط می‌شوید و کار را همان‌جا ادامه می‌دهید.'**
  String get message837;

  /// Service detail requirements helper
  ///
  /// In fa, this message translates to:
  /// **'پیش از شروع این موارد را آماده کنید.'**
  String get message838;

  /// Service detail CTA for guide services
  ///
  /// In fa, this message translates to:
  /// **'مشاهده راهنما'**
  String get message839;

  /// Service detail CTA for map services
  ///
  /// In fa, this message translates to:
  /// **'مشاهده نقشه'**
  String get message840;

  /// Service detail CTA that opens the inbox
  ///
  /// In fa, this message translates to:
  /// **'مشاهده کارتابل'**
  String get message841;

  /// Service detail CTA for other linked destinations
  ///
  /// In fa, this message translates to:
  /// **'ادامه در صفحه مرتبط'**
  String get message842;

  /// Application path step 1
  ///
  /// In fa, this message translates to:
  /// **'بررسی شرایط'**
  String get message843;

  /// Application path step 3
  ///
  /// In fa, this message translates to:
  /// **'بازبینی و تأیید'**
  String get message844;

  /// Application path step 4
  ///
  /// In fa, this message translates to:
  /// **'رسید و پیگیری'**
  String get message845;

  /// Appointment path step 1
  ///
  /// In fa, this message translates to:
  /// **'انتخاب مرکز'**
  String get message846;

  /// Appointment path step 2
  ///
  /// In fa, this message translates to:
  /// **'انتخاب زمان'**
  String get message847;

  /// Appointment path step 3
  ///
  /// In fa, this message translates to:
  /// **'تأیید نوبت'**
  String get message848;

  /// Appointment path step 4
  ///
  /// In fa, this message translates to:
  /// **'پیگیری در نوبت‌های من'**
  String get message849;

  /// Guide path step 1
  ///
  /// In fa, this message translates to:
  /// **'مطالعه توضیحات'**
  String get message850;

  /// Guide path step 2
  ///
  /// In fa, this message translates to:
  /// **'در صورت نیاز اقدام مرتبط'**
  String get message851;

  /// Hamrat fill-form intro with service title
  ///
  /// In fa, this message translates to:
  /// **'مسیر واقعی خدمت «{p0}» را بررسی کردم.'**
  String message852(Object p0);

  /// Hamrat lists the real service steps
  ///
  /// In fa, this message translates to:
  /// **'مراحل این خدمت:\n{p0}'**
  String message853(Object p0);

  /// Hamrat asks the user how to fill the current service
  ///
  /// In fa, this message translates to:
  /// **'چطور می‌خواهید ادامه دهیم؟'**
  String get message854;

  /// Hamrat fill approach: apply suggested values
  ///
  /// In fa, this message translates to:
  /// **'مقادیر پیشنهادی را اعمال کن'**
  String get message855;

  /// Hamrat fill approach: ask field by field
  ///
  /// In fa, this message translates to:
  /// **'فیلدها را یکی‌یکی بپرس'**
  String get message856;

  /// Hamrat fill approach: open the real service form
  ///
  /// In fa, this message translates to:
  /// **'فرم خود خدمت را باز کن'**
  String get message857;

  /// Hamrat explains a non-form service path
  ///
  /// In fa, this message translates to:
  /// **'این خدمت فرم درخواست ندارد. مسیر واقعی آن این است:\n{p0}'**
  String message858(Object p0);

  /// Hamrat shows suggested field values
  ///
  /// In fa, this message translates to:
  /// **'مقادیر پیشنهادی بر اساس فرم واقعی این خدمت:\n{p0}'**
  String message859(Object p0);

  /// Accept Hamrat suggested draft values
  ///
  /// In fa, this message translates to:
  /// **'این مقادیر را در پیش‌نویس بگذار'**
  String get message860;

  /// Suggested value chip label
  ///
  /// In fa, this message translates to:
  /// **'مقدار پیشنهادی: {p0}'**
  String message861(Object p0);

  /// Hamrat created a service-specific draft for review
  ///
  /// In fa, this message translates to:
  /// **'پیش‌نویس با فیلدهای واقعی همین خدمت ساخته شد. آن را در فرم اصلی بازبینی کنید؛ ثبت فقط پس از تأیید شما انجام می‌شود.'**
  String get message862;

  /// Hamrat asks which service to fill
  ///
  /// In fa, this message translates to:
  /// **'نام خدمت را بنویسید یا یکی از خدمات را انتخاب کنید.'**
  String get message863;

  /// Hamrat asks for one real form field
  ///
  /// In fa, this message translates to:
  /// **'مقدار «{p0}» را بنویسید یا پیشنهاد را انتخاب کنید.'**
  String message864(Object p0);

  /// Hamrat asks for a lookup field choice
  ///
  /// In fa, this message translates to:
  /// **'یکی از گزینه‌های همین فیلد را انتخاب کنید.'**
  String get message865;

  /// Suggested field line
  ///
  /// In fa, this message translates to:
  /// **'{p0}: {p1}'**
  String message866(Object p0, Object p1);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
