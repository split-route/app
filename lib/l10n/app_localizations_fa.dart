// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppL10nFa extends AppL10n {
  AppL10nFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'اسپلیت روت';

  @override
  String get appTagline => 'مسیریابی هوشمند';

  @override
  String get home => 'خانه';

  @override
  String get servers => 'سرورها';

  @override
  String get routing => 'مسیریابی';

  @override
  String get statistics => 'آمار';

  @override
  String get general => 'عمومی';

  @override
  String get advanced => 'پیشرفته';

  @override
  String get about => 'درباره';

  @override
  String get settingsGroup => 'تنظیمات';

  @override
  String get nothingFound => 'چیزی پیدا نشد';

  @override
  String get search => 'جستجو';

  @override
  String get cancel => 'انصراف';

  @override
  String get save => 'ذخیره';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'حذف';

  @override
  String get done => 'تمام';

  @override
  String get add => 'افزودن';

  @override
  String get edit => 'ویرایش';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get copy => 'کپی';

  @override
  String get details => 'جزئیات';

  @override
  String get close => 'بستن';

  @override
  String get rename => 'تغییر نام';

  @override
  String get name => 'نام';

  @override
  String sidebarConnected(String name) {
    return 'متصل · $name';
  }

  @override
  String get sidebarNotConnected => 'متصل نیست';

  @override
  String andMore(int count) {
    return 'و $count مورد دیگر';
  }

  @override
  String get pageSoon => 'همراه با لایه منطق می‌آید';

  @override
  String get homeNotConnected => 'متصل نیست';

  @override
  String get homeWarpDown => 'WARP پاسخ نمی‌دهد.';

  @override
  String get homeWarpSettings => 'تنظیمات WARP';

  @override
  String get homeNoAnswer => 'سرور پاسخ نمی‌دهد. دوباره تلاش می‌شود.';

  @override
  String get homeNoInternet =>
      'اینترنت قطع است. با وصل شدن اینترنت، دوباره متصل می‌شود.';

  @override
  String get homeServiceDown => 'سرویس پس‌زمینه در حال اجرا نیست.';

  @override
  String get homeServiceOld => 'سرویس پس‌زمینه به به‌روزرسانی نیاز دارد.';

  @override
  String get homeFailed => 'اتصال به سرور ممکن نشد.';

  @override
  String get homeConnecting => 'در حال اتصال…';

  @override
  String get homeConnected => 'متصل';

  @override
  String get pillProtected => 'محافظت‌شده';

  @override
  String get pillUnprotected => 'محافظت‌نشده';

  @override
  String get pillEstablishing => 'برقراری اتصال';

  @override
  String get pillFailed => 'اتصال ناموفق';

  @override
  String get pillSignInRejected => 'ورود رد شد';

  @override
  String get noServerTitle => 'سروری نیست';

  @override
  String get noServerMsg =>
      'هنوز سروری انتخاب یا اضافه نشده است. برای اتصال یک سرور اضافه کنید.';

  @override
  String get goToServers => 'رفتن به سرورها';

  @override
  String get secured => 'ایمن';

  @override
  String get connect => 'اتصال';

  @override
  String get disconnect => 'قطع اتصال';

  @override
  String get homeServer => 'سرور';

  @override
  String get noneSelected => 'انتخاب نشده';

  @override
  String get exitIpVariesBySite => 'بسته به سایت متفاوت است';

  @override
  String get exitIpVariesByConnection => 'بسته به اتصال متفاوت است';

  @override
  String get exitIp => 'آدرس IP خروجی';

  @override
  String get clickToCopy => 'برای کپی کلیک کنید';

  @override
  String get exitIps => 'آدرس‌های IP خروجی';

  @override
  String get exitIpUnknown => 'هنوز مشخص نیست';

  @override
  String get exitIpsBySite =>
      'اتصال‌ها بر اساس سایت تقسیم می‌شوند: هر سایت روی یک سرور می‌ماند.';

  @override
  String get exitIpsByConnection =>
      'هر اتصال جدید به سرور بعدی می‌رود، پس یک سایت ممکن است از چند سرور استفاده کند.';

  @override
  String exitIpCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آدرس',
    );
    return '$_temp0';
  }

  @override
  String get copied => 'کپی شد';

  @override
  String get lookingUp => 'در حال جستجو…';

  @override
  String get routingProfileSub => 'پروفایل مسیریابی را انتخاب کنید';

  @override
  String get activeServer => 'پراکسی';

  @override
  String get serverInUse => 'در حال استفاده';

  @override
  String get autoSelect => 'انتخاب خودکار';

  @override
  String get autoSelectHint => 'سریع‌ترین سرور را فعال نگه می‌دارد';

  @override
  String get chipOn => 'روشن';

  @override
  String get chipOff => 'خاموش';

  @override
  String get chipIdle => 'بیکار';

  @override
  String get download => 'دانلود';

  @override
  String get upload => 'آپلود';

  @override
  String get session => 'نشست';

  @override
  String get peak => 'اوج';

  @override
  String get latency => 'تأخیر';

  @override
  String get runLatencyTest => 'اجرای آزمون تأخیر';

  @override
  String get latencyPing => 'پینگ';

  @override
  String get latencyJitter => 'نوسان';

  @override
  String get latencyLoss => 'افت';

  @override
  String get latencyIdle => 'برای سنجش تأخیر سرور متصل شوید.';

  @override
  String get latencyRunning => 'در حال سنجش…';

  @override
  String get latencyExcellent => 'عالی';

  @override
  String get latencyGood => 'خوب';

  @override
  String get latencyFair => 'متوسط';

  @override
  String get latencyPoor => 'ضعیف';

  @override
  String get searchServers => 'جستجوی سرورها…';

  @override
  String get addServers => 'افزودن سرور';

  @override
  String get testServers => 'آزمون تأخیر';

  @override
  String get testThisServer => 'آزمون تأخیر';

  @override
  String get addFirstServer => 'اولین سرور را اضافه کنید';

  @override
  String get addFirstServerMsg =>
      'یک لینک بچسبانید یا فایلی وارد کنید، سپس وصل شوید.';

  @override
  String get noServersMatch => 'هیچ سروری مطابقت ندارد.';

  @override
  String get connection => 'اتصال';

  @override
  String get disconnected => 'قطع';

  @override
  String get selectServerThenConnect => 'یک سرور انتخاب کنید و متصل شوید.';

  @override
  String get autoSelectDesc => 'از سریع‌ترین سرور استفاده می‌کند';

  @override
  String get scopeAll => 'همه سرورها';

  @override
  String get scopeGroup => 'گروه فعال';

  @override
  String get addedServers => 'سرورهای من';

  @override
  String serverCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور',
    );
    return '$_temp0';
  }

  @override
  String get testGroup => 'آزمون تأخیر';

  @override
  String get updateSubscription => 'به‌روزرسانی اشتراک';

  @override
  String get webPage => 'صفحه وب';

  @override
  String get supportLink => 'پشتیبانی';

  @override
  String get subscriptionInfo => 'جزئیات اشتراک';

  @override
  String get editServer => 'ویرایش سرور';

  @override
  String get testFailed => 'ناموفق';

  @override
  String get timeout => 'زمان تمام شد';

  @override
  String get filterAll => 'همه سرورها';

  @override
  String get filterAnswered => 'پاسخ داده‌اند';

  @override
  String filterUnder(int ms) {
    return 'کمتر از $ms میلی‌ثانیه';
  }

  @override
  String usageLeft(String left) {
    return '$left مانده';
  }

  @override
  String dataLeft(String amount) {
    return '$amount مانده';
  }

  @override
  String get unlimited => 'نامحدود';

  @override
  String get usageTitle => 'مصرف';

  @override
  String dataUsed(String amount) {
    return '$amount مصرف شده';
  }

  @override
  String get usedUp => 'تمام شد';

  @override
  String expiresIn(int days) {
    return '$days روز تا پایان';
  }

  @override
  String daysLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز مانده',
    );
    return '$_temp0';
  }

  @override
  String get expiredLabel => 'منقضی شد';

  @override
  String hoursLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعت مانده',
    );
    return '$_temp0';
  }

  @override
  String minutesLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقیقه مانده',
    );
    return '$_temp0';
  }

  @override
  String get updatedBang => 'به‌روز شد';

  @override
  String get groupEmpty => 'این گروه سروری ندارد.';

  @override
  String get behindCloudflare => 'پشت کلودفلر';

  @override
  String get removeServerMsg => 'همراه با تنظیماتش حذف می‌شود.';

  @override
  String get deleteServerTitle => 'این سرور حذف شود؟';

  @override
  String get deleteAll => 'حذف همه';

  @override
  String get deleteSubscription => 'حذف اشتراک';

  @override
  String get deleteAllTitle => 'همه سرورهای اضافه‌شده حذف شوند؟';

  @override
  String get deleteAllMsg =>
      'سرورهایی که خودتان افزوده‌اید حذف می‌شوند. اشتراک‌ها می‌مانند.';

  @override
  String get deleteSubscriptionTitle => 'این اشتراک حذف شود؟';

  @override
  String get deleteSubscriptionMsg => 'همراه با همه سرورهایش حذف می‌شود.';

  @override
  String get tabPaste => 'جای‌گذاری';

  @override
  String get tabSubscription => 'اشتراک';

  @override
  String get tabManual => 'دستی';

  @override
  String get addHow => 'چگونه می‌خواهید اضافه کنید؟';

  @override
  String get addFromClipboard => 'وارد کردن از کلیپ‌بورد';

  @override
  String get addScanQr => 'اسکن کد QR';

  @override
  String get addQrCamera => 'با دوربین';

  @override
  String get addImportFile => 'وارد کردن فایل';

  @override
  String get addSubscription => 'افزودن اشتراک';

  @override
  String get addManually => 'افزودن دستی';

  @override
  String get qrHint => 'دوربین را روی کد QR حاوی لینک سرور یا اشتراک بگیرید.';

  @override
  String get qrFailed => 'دوربین راه‌اندازی نشد.';

  @override
  String get clipboardEmpty => 'کلیپ‌بورد خالی است.';

  @override
  String get addQrImage => 'کد QR از روی تصویر';

  @override
  String get qrNotFound => 'کد QR در تصویر پیدا نشد.';

  @override
  String get qrImageUnreadable => 'تصویر باز نشد.';

  @override
  String get addQrScreen => 'کد QR روی صفحه';

  @override
  String get qrScreenDeniedTitle => 'اجازهٔ ضبط صفحه';

  @override
  String get qrScreenDeniedMsg =>
      'در تنظیمات سیستم، ضبط صفحه را برای Split Route روشن کنید و برنامه را دوباره باز کنید. فقط بخشی که انتخاب می‌کنید خوانده می‌شود.';

  @override
  String get qrScreenFailed => 'صفحه خوانده نشد.';

  @override
  String get openSystemSettings => 'باز کردن تنظیمات سیستم';

  @override
  String get qrFetching => 'کد QR خوانده شد. در حال دریافت اشتراک…';

  @override
  String get qrAdding => 'کد QR خوانده شد. در حال افزودن سرورها…';

  @override
  String get qrImported => 'از کد QR اضافه شد.';

  @override
  String get pasteFetching => 'در حال دریافت اشتراک…';

  @override
  String get pasteAdding => 'در حال افزودن سرورها…';

  @override
  String get pasteImported => 'از کلیپ‌بورد وارد شد.';

  @override
  String openFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فایل وارد شود؟',
      one: 'این فایل وارد شود؟',
    );
    return '$_temp0';
  }

  @override
  String get openFilesMsg =>
      'فقط فایل‌هایی را وارد کنید که به منبعشان اعتماد دارید.';

  @override
  String get protocolDeprecated => 'منسوخ';

  @override
  String get ikev1Why =>
      'IKEv1 منسوخ است: IKEv2 جایگزین آن شده و رمزنگاری‌های قدیمی‌اش شکستنی است. فقط برای سروری استفاده کنید که گزینهٔ جدیدتری ندارد.';

  @override
  String get hysteriaWhy =>
      'Hysteria منسوخ است: Hysteria2 جایگزین آن شده است. فقط برای سروری استفاده کنید که گزینهٔ جدیدتری ندارد.';

  @override
  String get fileImportTitle => 'وارد کردن سرورها';

  @override
  String get fileImportSigned =>
      'این فایل امضا دارد، ولی برنامه بررسی نمی‌کند چه کسی آن را امضا کرده است. فقط اگر به منبعش اعتماد دارید واردش کنید.';

  @override
  String get fileImportSkipped => 'کنار گذاشته شد';

  @override
  String get filePassword => 'رمز گواهی';

  @override
  String get filePasswordNote =>
      'گواهی داخل این فایل با رمز باز می‌شود. رمز را از کسی بگیرید که فایل را به شما داده است.';

  @override
  String get fileOpen => 'باز کردن';

  @override
  String filesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور اضافه شد',
      one: '۱ سرور اضافه شد',
      zero: 'سروری اضافه نشد',
    );
    return '$_temp0';
  }

  @override
  String filesNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فایل وارد نشد',
      one: '۱ فایل وارد نشد',
    );
    return '$_temp0';
  }

  @override
  String get nothingToImport =>
      'چیزی شبیه سرور، پیکربندی یا لینک اشتراک پیدا نشد.';

  @override
  String get pasteHint =>
      'لینک‌های اشتراک یا پیکربندی sing-box یا WireGuard را جای‌گذاری کنید';

  @override
  String get subscriptionName => 'نام (اختیاری)';

  @override
  String get subscriptionUrl => 'آدرس اشتراک';

  @override
  String get advancedOptions => 'پیشرفته';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get maxServers => 'حداکثر سرور';

  @override
  String get includeFilter => 'نگه داشتن نام‌های مطابق';

  @override
  String get excludeFilter => 'حذف نام‌های مطابق';

  @override
  String get dropFile => 'فایل را اینجا رها کنید یا انتخاب کنید';

  @override
  String get chooseFile => 'انتخاب فایل…';

  @override
  String get serverType => 'نوع';

  @override
  String get serverAddress => 'آدرس';

  @override
  String get serverPort => 'پورت';

  @override
  String get serverSecret => 'UUID یا رمز عبور';

  @override
  String get scanQr => 'اسکن تصویر QR';

  @override
  String get test => 'آزمون تأخیر';

  @override
  String get testShort => 'آزمون';

  @override
  String get action => 'عملکرد';

  @override
  String get actionHint =>
      'ترافیک منطبق کجا برود: از طریق سرور، مستقیم، یا هیچ‌جا.';

  @override
  String get searchRules => 'جستجوی قوانین…';

  @override
  String get ruleAddReady => 'فهرست‌های آماده';

  @override
  String get ruleAddReadyHelp => 'کشورها، CDNها و سرویس‌ها؛ همیشه به‌روز.';

  @override
  String get ruleAddUrl => 'وارد کردن از آدرس';

  @override
  String get ruleAddUrlHelp => 'دانلود یک فهرست از آدرس اینترنتی.';

  @override
  String get ruleAddFile => 'وارد کردن از فایل';

  @override
  String get ruleAddFileHelp =>
      'استفاده از فهرست متنی یا rule-set سینگ‌باکس از دستگاه شما.';

  @override
  String get ruleAddCustom => 'افزودن سایت یا آدرس';

  @override
  String get ruleAddCustomHelp =>
      'آن‌ها را بنویسید یا بچسبانید، بعد بگویید چه اتفاقی بیفتد.';

  @override
  String get addRule => 'افزودن قانون';

  @override
  String get routingEmptyTitle => 'مسیر ترافیک را تعیین کنید';

  @override
  String get routingEmptyMsg =>
      'قانونی اضافه کنید تا برخی سایت‌ها یا برنامه‌ها از طریق سرور، مستقیم یا هیچ‌جا بروند.';

  @override
  String get noRulesMatch => 'هیچ قانونی مطابقت ندارد.';

  @override
  String get profile => 'پروفایل';

  @override
  String get newProfile => 'پروفایل جدید…';

  @override
  String get deleteProfile => 'حذف پروفایل';

  @override
  String get actionDirect => 'مستقیم';

  @override
  String get actionBlock => 'مسدود';

  @override
  String get actionTunnel => 'پراکسی';

  @override
  String get updateNow => 'به‌روزرسانی';

  @override
  String get editRule => 'ویرایش قانون…';

  @override
  String get deleteRule => 'حذف قانون';

  @override
  String get deleteRuleTitle => 'این قانون حذف شود؟';

  @override
  String get deleteRuleMsg => 'ورودی‌های آن حذف می‌شود.';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورودی',
    );
    return '$_temp0';
  }

  @override
  String get downloadFailed => 'دانلود ناموفق بود';

  @override
  String get testRoute => 'آزمون مسیر';

  @override
  String get routeTestHint => 'دامنه یا آدرس IP';

  @override
  String routeTestAddress(String ip) {
    return 'آدرس پیدا شده: $ip';
  }

  @override
  String get routeTestOff => 'VPN خاموش است، پس قوانین IP بررسی نشدند.';

  @override
  String get routeTestNoAddress =>
      'این نام نشانی IP ندارد. املای آن را بررسی کنید.';

  @override
  String get routeTestLookupFailed =>
      'DNS پاسخ نداد، پس قوانین IP بررسی نشدند.';

  @override
  String routeTestDecided(String rule) {
    return 'قانون «$rule»';
  }

  @override
  String routeTestBypass(String server) {
    return 'پروفایل «$server» این آدرس را از بیرون VPN می‌فرستد';
  }

  @override
  String get routeTestNoMatch =>
      'هیچ قانونی مطابقت نداشت؛ مسیر پیش‌فرض اعمال می‌شود';

  @override
  String get ruleUrlField => 'آدرس فهرست';

  @override
  String get ruleDomains => 'دامنه‌ها';

  @override
  String get ruleSuffixes => 'پسوند دامنه';

  @override
  String get ruleKeywords => 'کلیدواژه‌ها';

  @override
  String get ruleIps => 'آدرس‌های IP';

  @override
  String get rulePorts => 'پورت‌ها';

  @override
  String get ruleApps => 'برنامه‌ها';

  @override
  String get ruleOneLine => 'هر مورد در یک خط';

  @override
  String get readyLocal => 'شبکه‌های محلی و خصوصی';

  @override
  String get readyAds => 'تبلیغات و ردیاب‌ها';

  @override
  String get readyStreaming => 'استریم';

  @override
  String get readyCountry => 'سایت‌های داخلی';

  @override
  String get rangeToday => 'امروز';

  @override
  String get rangeWeek => 'هفته';

  @override
  String get rangeMonth => 'ماه';

  @override
  String get range3Months => '۳ ماه';

  @override
  String get totalDownload => 'کل دانلود';

  @override
  String get totalUpload => 'کل آپلود';

  @override
  String get peakSpeed => 'اوج سرعت';

  @override
  String get viaServer => 'پراکسی';

  @override
  String get viaDirect => 'مستقیم';

  @override
  String get trafficChart => 'ترافیک';

  @override
  String get speedChart => 'سرعت';

  @override
  String get speedChartHint => 'خط: میانگین، نقطه‌ها: اوج';

  @override
  String get nothingRecorded => 'هنوز چیزی در این بازه ثبت نشده است.';

  @override
  String get deleteStats => 'حذف همه آمار';

  @override
  String get deleteStatsMsg =>
      'ترافیک ثبت‌شده حذف می‌شود. شمارش از همین لحظه ادامه می‌یابد.';

  @override
  String get statsOptions => 'گزینه‌های آمار';

  @override
  String get statsRecord => 'ثبت آمار';

  @override
  String get statsRecordDesc =>
      'دادهٔ مصرفی شما را می‌شمارد. پس از ۳ ماه پاک می‌شود.';

  @override
  String get statsTurnOn => 'روشن کردن';

  @override
  String get statsOff => 'ثبت آمار متوقف است';

  @override
  String serversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور اضافه نشد',
    );
    return '$_temp0';
  }

  @override
  String get usageCardTitle => 'چه چیزی حجم را مصرف کرده';

  @override
  String get usageApps => 'برنامه‌ها';

  @override
  String get usageSites => 'سایت‌ها';

  @override
  String get usageServers => 'سرورها';

  @override
  String get usageEmpty =>
      'هنوز چیزی در این بازه ثبت نشده است. ترافیک جدید تا چند ثانیه دیگر دیده می‌شود.';

  @override
  String get usageNoName => 'بدون نام (فقط آدرس)';

  @override
  String get usageAddresses => 'آدرس‌ها';

  @override
  String get usageOtherSites => 'سایت‌های دیگر';

  @override
  String get usageUnknownApp => 'برنامه نامشخص';

  @override
  String get usageSpeedTests => 'تست‌های سرعت';

  @override
  String get usageDeletedServer => 'سرور حذف‌شده';

  @override
  String usageShowAll(String count) {
    return 'نمایش همه ($count)';
  }

  @override
  String usageLimited(int count) {
    return 'فقط $count مورد پرمصرف‌تر نمایش داده می‌شود.';
  }

  @override
  String get usageRange => 'بازه زمانی';

  @override
  String get usageNoMatchMsg => 'چیزی با جستجوی شما جور نیست.';

  @override
  String get usageRecord => 'ثبت برنامه‌ها، سایت‌ها و سرورها';

  @override
  String get usageRecordDesc =>
      'نشان می‌دهد چه چیزی داده مصرف کرده است. پس از ۳ ماه پاک می‌شود.';

  @override
  String get usageOldService =>
      'سرویس برای این کار قدیمی است. آن را از تنظیمات پیشرفته به‌روزرسانی کنید.';

  @override
  String tipAvg(String speed) {
    return 'میانگین $speed';
  }

  @override
  String tipPeak(String speed) {
    return 'اوج: $speed';
  }

  @override
  String get appearance => 'ظاهر';

  @override
  String get theme => 'پوسته';

  @override
  String get themeSystem => 'سیستم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تیره';

  @override
  String get speedUnit => 'واحد سرعت';

  @override
  String get unitBits => 'بیت (Mbps)';

  @override
  String get unitBytes => 'بایت (MB/s)';

  @override
  String get language => 'زبان';

  @override
  String get killSwitch => 'کلید قطع اضطراری';

  @override
  String get killSwitchLan => 'اجازه به شبکه محلی';

  @override
  String get alwaysOn => 'همیشه روشن';

  @override
  String get alwaysOnDesc =>
      'هنگام باز شدن برنامه و بیدار شدن رایانه متصل می‌شود';

  @override
  String get disconnectOnSleep => 'قطع اتصال هنگام خواب';

  @override
  String get disconnectOnSleepDesc => 'با کلید قطع اضطراری روشن در دسترس نیست';

  @override
  String get startup => 'شروع به کار';

  @override
  String get launchAtLogin => 'باز شدن هنگام ورود';

  @override
  String get autoSelectSection => 'انتخاب خودکار';

  @override
  String get tolerance => 'تغییر در صورت سریع‌تر بودن به اندازه';

  @override
  String get checkEvery => 'بررسی هر';

  @override
  String get never => 'هرگز';

  @override
  String minutesN(int n) {
    return '$n دقیقه';
  }

  @override
  String hoursN(int n) {
    return '$n ساعت';
  }

  @override
  String msN(int n) {
    return '$n میلی‌ثانیه';
  }

  @override
  String secondsN(int n) {
    return '$n ثانیه';
  }

  @override
  String get autoSelectNote =>
      'از آدرس و زمان آزمون بخش پیشرفته استفاده می‌کند. سرورهای OpenVPN هرگز انتخاب یا رها نمی‌شوند.';

  @override
  String get sortByPing => 'مرتب‌سازی بر اساس پینگ';

  @override
  String get subUpdates => 'به‌روزرسانی اشتراک‌ها';

  @override
  String get updateAuto => 'به‌روزرسانی خودکار';

  @override
  String get updateEvery => 'به‌روزرسانی هر';

  @override
  String get updateOnOpen => 'به‌روزرسانی هنگام باز شدن';

  @override
  String get ruleUpdates => 'به‌روزرسانی قوانین مسیریابی';

  @override
  String get confirmDisconnectTitle => 'اتصال قطع شود؟';

  @override
  String get confirmDisconnectMsg => 'ترافیک به اتصال عادی بازمی‌گردد.';

  @override
  String get confirmKillSwitchTitle => 'کلید قطع اضطراری خاموش شود؟';

  @override
  String get confirmKillSwitchMsg =>
      'اگر اتصال قطع شود، ترافیک بدون محافظت خارج می‌شود.';

  @override
  String get confirmProfileTitle => 'پروفایل مسیریابی تغییر کند؟';

  @override
  String get confirmProfileMsg => 'قوانین پروفایل دیگر بلافاصله اعمال می‌شود.';

  @override
  String get turnOff => 'خاموش کردن';

  @override
  String get change => 'تغییر';

  @override
  String get traffic => 'ترافیک';

  @override
  String get blockIpv6 => 'مسدود کردن IPv6';

  @override
  String get blockStun => 'مسدود کردن STUN';

  @override
  String get blockStunDesc =>
      'از نمایش آدرس شما توسط مرورگر از راه WebRTC جلوگیری می‌کند';

  @override
  String get blockDnsBypass => 'مسدود کردن دور زدن DNS';

  @override
  String get blockDnsBypassDesc =>
      'نمی‌گذارد برنامه‌ها DNS رمزنگاری‌شدهٔ خودشان را به کار ببرند که سایت‌ها را از قوانین شما پنهان می‌کند.';

  @override
  String get blockDnsBypassAndroid =>
      'تا وقتی روشن است، DNS خصوصی اندروید را خاموش کنید.';

  @override
  String get blockQuic => 'مسدود کردن QUIC';

  @override
  String get blockQuicDesc =>
      'مرورگر به TCP برمی‌گردد که قوانین نام سایت را می‌بینند';

  @override
  String get serverAccess => 'دسترسی به سرور';

  @override
  String get tlsFingerprint => 'اثر انگشت TLS';

  @override
  String get fpDefault => 'پیش‌فرض هر سرور';

  @override
  String get network => 'شبکه';

  @override
  String get dnsType => 'پروتکل DNS';

  @override
  String get dnsServer => 'سرور DNS';

  @override
  String get dnsDefault => '1.1.1.1 (پیش‌فرض)';

  @override
  String get mtu => 'MTU';

  @override
  String get mtuDefault => 'پیش‌فرض';

  @override
  String get valueIpNote =>
      'یک آدرس IP مانند 1.1.1.1 یا 2606:4700:4700::1111، نه نام دامنه.';

  @override
  String get valueMtuNote => 'عددی از ۱۲۸۰ تا ۹۰۰۰.';

  @override
  String get testSection => 'آزمون تأخیر';

  @override
  String get testMethod => 'روش';

  @override
  String get methodConnect => 'درخواست از طریق سرور';

  @override
  String get methodTcp => 'TCP به سرور';

  @override
  String get methodIcmp => 'پینگ';

  @override
  String get testTimeout => 'مهلت';

  @override
  String get testUrl => 'آدرس آزمون';

  @override
  String get testUrlNote => 'یک آدرس http یا https با پاسخ کوچک.';

  @override
  String get systemService => 'سرویس سیستم';

  @override
  String get serviceRunning => 'در حال اجرا';

  @override
  String get restart => 'راه‌اندازی مجدد';

  @override
  String get uninstall => 'حذف نصب…';

  @override
  String get uninstallTitle => 'سرویس حذف شود؟';

  @override
  String get uninstallMsg =>
      'سرورها قطع می‌شوند و مسیریابی تا نصب دوباره سرویس متوقف می‌ماند.';

  @override
  String version(String v) {
    return 'نسخه $v';
  }

  @override
  String get checkUpdates => 'بررسی به‌روزرسانی';

  @override
  String get upToDate => 'شما به‌روز هستید';

  @override
  String get autoCheck => 'بررسی خودکار به‌روزرسانی';

  @override
  String get autoDownload => 'دانلود خودکار به‌روزرسانی';

  @override
  String get geoCredit => 'داده کشورها از DB-IP.com (CC BY 4.0)';

  @override
  String get aboutTagline =>
      'هرچه می‌خواهید را از سروری که می‌خواهید عبور دهید.';

  @override
  String get serviceStopped => 'در حال اجرا نیست';

  @override
  String get serviceInstall => 'نصب';

  @override
  String get serviceOld => 'نیاز به به‌روزرسانی';

  @override
  String serviceInstallFailed(String reason) {
    return 'سرویس نصب نشد: $reason';
  }

  @override
  String get serviceMissing => 'برنامه سرویس در این نسخه نیست.';

  @override
  String serviceRunningVersion(String version) {
    return 'نسخه $version';
  }

  @override
  String get serverOptions => 'گزینه‌ها (JSON)';

  @override
  String get serverOptionsNote => 'تنظیمات سرور، همان‌طور که موتور می‌خواند.';

  @override
  String get serverOverride => 'نشانی سرور';

  @override
  String get serverOverrideNote =>
      'خطوط remote پروفایل را جایگزین می‌کند. host یا host:port یا [v6]:port.';

  @override
  String get ovpnImportTitle => 'وارد کردن پروفایل OpenVPN';

  @override
  String ovpnImportServer(String address) {
    return 'سرور: $address';
  }

  @override
  String get ovpnChooseAnother => 'انتخاب فایل دیگر…';

  @override
  String get optional => 'اختیاری';

  @override
  String get ovpnImportSignInNote =>
      'به‌صورت امن در این دستگاه ذخیره می‌شود. خالی بگذارید تا هر بار پرسیده شود.';

  @override
  String get signInTitle => 'ورود';

  @override
  String get signInUser => 'نام کاربری';

  @override
  String get signInPassword => 'گذرواژه';

  @override
  String get passwordKeepHint => 'برای حفظ رمز فعلی خالی بگذارید';

  @override
  String get passwordTooLong =>
      'نام کاربری و رمز OpenVPN حداکثر ۱۲۸ بایت می‌تواند باشد.';

  @override
  String get signInKeyPassword => 'گذرواژه کلید';

  @override
  String get signInRemember => 'روی این رایانه به خاطر بسپار';

  @override
  String get signInNote => 'فقط برای اتصال. دوباره نمایش داده نمی‌شود.';

  @override
  String get signInRejected =>
      'احراز هویت ناموفق بود. نام کاربری و گذرواژهٔ درست را وارد کنید.';

  @override
  String get signInRejectedTap => 'برای ورود دوباره بزنید.';

  @override
  String get connectThrough => 'اتصال از طریق';

  @override
  String get connectDirect => 'مستقیم';

  @override
  String get updateTitleAvailable => 'نسخه جدید در دسترس است';

  @override
  String get updateTitleDownloading => 'در حال دانلود...';

  @override
  String get updateTitleReady => 'نسخه جدید دانلود شد';

  @override
  String updateAvailable(String version) {
    return 'نسخه $version';
  }

  @override
  String updateCheckFailed(String reason) {
    return 'بررسی انجام نشد: $reason';
  }

  @override
  String get openReleasePage => 'باز کردن صفحه نسخه';

  @override
  String get downloadUpdate => 'دانلود';

  @override
  String get installUpdate => 'نصب';

  @override
  String updateDownloading(String version) {
    return 'در حال دانلود نسخه $version…';
  }

  @override
  String get whatsNew => 'تازه‌ها';

  @override
  String updateReady(String version) {
    return 'نسخه $version آماده نصب است';
  }

  @override
  String get latencyConnectToTest => 'برای آزمون متصل شوید';

  @override
  String get warnings => 'هشدارها';

  @override
  String get killSwitchRowTitle => 'مسدود کردن ترافیک بیرون از VPN';

  @override
  String get killSwitchRowDesc => 'هرگز به اتصال عادی برنمی‌گردد.';

  @override
  String get killSwitchLanDesc => 'چاپگرها و مسیریاب در دسترس می‌مانند.';

  @override
  String get systemVpnTitle => 'تنظیمات VPN سیستم';

  @override
  String get systemVpnDescOff =>
      'برای مسدودسازی همیشگی، «مسدود کردن اتصال‌های بدون VPN» را روشن کنید.';

  @override
  String get systemVpnDescOn =>
      '«VPN همیشه روشن» و «مسدود کردن اتصال‌های بدون VPN» روشن هستند.';

  @override
  String get systemVpnDescAlwaysOnly =>
      '«VPN همیشه روشن» روشن است. «مسدود کردن اتصال‌های بدون VPN» را هم روشن کنید.';

  @override
  String get openSettings => 'باز کردن';

  @override
  String get tlsFragment => 'تکه‌تکه کردن دست‌دهی TLS';

  @override
  String get tlsFragmentDesc =>
      'برای عبور از فیلترها، بسته‌های اول TLS را تکه می‌کند. برای vless، vmess و trojan.';

  @override
  String get tlsRecordFragment => 'تکه‌تکه کردن رکوردهای TLS';

  @override
  String get tlsRecordFragmentDesc =>
      'دست‌دهی را به چند رکورد TLS تقسیم می‌کند. جایگزین گزینهٔ بالا می‌شود.';

  @override
  String get modeTitle => 'حالت اتصال';

  @override
  String get modeTun => 'حالت TUN';

  @override
  String get modeProxy => 'حالت پروکسی';

  @override
  String get modeTunNote => 'کل دستگاه';

  @override
  String get modeProxyNote => 'برنامه‌های وصل به پروکسی';

  @override
  String get modeShared => 'اشتراکی';

  @override
  String get modeTunDesc => 'ترافیک کل دستگاه را می‌برد.';

  @override
  String get modeProxyDesc =>
      'فقط برنامه‌هایی که به پروکسی وصل کنید از اتصال استفاده می‌کنند.';

  @override
  String get modeKillTitle => 'به حالت پروکسی بروید؟';

  @override
  String get modeKillMsg =>
      'کلید قطع اضطراری در حالت پروکسی کار نمی‌کند و برنامه‌های دیگر بدون VPN آنلاین می‌شوند.';

  @override
  String get modeKillConfirm => 'تغییر';

  @override
  String get proxyPortTaken => 'پروکسی دیگر از این درگاه استفاده می‌کند.';

  @override
  String proxyPortOf(String kind) {
    return 'درگاه $kind';
  }

  @override
  String get proxySection => 'پروکسی';

  @override
  String get proxyMode => 'پروکسی محلی به جای VPN';

  @override
  String get proxyModeDesc => 'یک پروکسی SOCKS و HTTP به جای VPN.';

  @override
  String proxyAddressLan(int port) {
    return 'همه نشانی‌ها، درگاه $port';
  }

  @override
  String get proxyPortError => 'درگاهی از ۱۰۲۴ تا ۶۵۵۳۵ وارد کنید.';

  @override
  String get proxyLan => 'اشتراک در شبکه محلی';

  @override
  String get proxyLanDesc =>
      'دستگاه‌های دیگر این شبکه می‌توانند از راه این پروکسی از اتصال شما استفاده کنند.';

  @override
  String get proxyAuth => 'نیاز به ورود';

  @override
  String get proxyAuthDesc =>
      'بدون آن، هر برنامه‌ای روی این دستگاه می‌تواند از پروکسی استفاده کند.';

  @override
  String get proxyUser => 'نام کاربری';

  @override
  String get proxyUserError => '۱ تا ۶۴ نویسه، بدون فاصله.';

  @override
  String get proxyPassword => 'گذرواژه';

  @override
  String get proxyRegenerate => 'گذرواژه جدید';

  @override
  String get batteryWarnTitle => 'بهینه‌سازی باتری ممکن است VPN را متوقف کند';

  @override
  String get batteryWarnDesc =>
      'اندروید ممکن است برنامه را ببندد. «همه برنامه‌ها»، Split Route و سپس «بهینه‌سازی نشود» را انتخاب کنید.';

  @override
  String get commandUnknown => 'این کار شناخته نشد.';

  @override
  String get commandNoServer => 'سروری با این نام نیست.';

  @override
  String get commandNoProfile => 'پروفایل مسیریابی با این نام نیست.';

  @override
  String get commandSlow => 'هنوز در حال اتصال است.';

  @override
  String get linkDisconnectTitle => 'اتصال قطع شود؟';

  @override
  String linkPauseTitle(int n) {
    return '$n دقیقه مکث شود؟';
  }

  @override
  String linkServerTitle(String name) {
    return 'به «$name» بروید؟';
  }

  @override
  String linkProfileTitle(String name) {
    return 'پروفایل «$name» استفاده شود؟';
  }

  @override
  String get linkSwitch => 'تغییر';

  @override
  String get linkCommandMsg =>
      'یک لینک این را خواسته است. اگر خودتان بازش نکرده‌اید، لغو کنید.';

  @override
  String get appLinks => 'لینک‌ها';

  @override
  String get appLinksRow => 'کنترل با لینک';

  @override
  String get appLinksDesc =>
      'برنامه‌های دیگر با باز کردن آن‌ها می‌توانند وصل یا قطع کنند و کارهای دیگر انجام دهند.';

  @override
  String get appLinksShow => 'نمایش';

  @override
  String get appLinksNoteMac =>
      'همین کارها در برنامهٔ Shortcuts، زیر Split Route هم هستند.';

  @override
  String get appLinksAsk =>
      'لینک‌هایی که قطع یا مکث می‌کنند یا سرور یا پروفایل را عوض می‌کنند، اول از شما می‌پرسند.';

  @override
  String get linkChooseServer => 'انتخاب سرور';

  @override
  String get linkChooseProfile => 'انتخاب پروفایل مسیریابی';

  @override
  String get linkUpdateSubs => 'به‌روزرسانی اشتراک‌ها';

  @override
  String get linkAddServers => 'افزودن سرور یا اشتراک';

  @override
  String get linkAddSubscriptionTitle => 'این اشتراک اضافه شود؟';

  @override
  String linkAddSubscriptionMsg(String host) {
    return 'از $host. فقط اگر به لینک اعتماد دارید اضافه کنید.';
  }

  @override
  String linkNameLine(String name) {
    return 'نام: $name';
  }

  @override
  String get linkAddServersTitle => 'سرورهای این پیوند اضافه شوند؟';

  @override
  String get linkAddServersMsg => 'فقط اگر به لینک اعتماد دارید اضافه کنید.';

  @override
  String get checkEveryDesc =>
      'سرورها را مقایسه می‌کند و بهترین را به کار می‌برد. هنگام روشن کردن هم اجرا می‌شود.';

  @override
  String get healthTitle => 'بررسی سرور فعال';

  @override
  String get healthDesc =>
      'یک درخواست از طریق آن. سه بار پاسخ ندادن پشت سر هم به بهترین سرور تغییر می‌دهد.';

  @override
  String get toleranceDesc => 'جلوی نوبتی عوض شدن سرورهای مشابه را می‌گیرد.';

  @override
  String get afterTestTitle => 'تغییر سرور پس از آزمون تأخیر دستی';

  @override
  String get afterTestDesc => 'پس از آزمون تأخیر، به سریع‌ترین سرور می‌رود.';

  @override
  String lastAttempt(String time) {
    return 'آخرین تلاش برای به‌روزرسانی: $time';
  }

  @override
  String nextAttempt(String time) {
    return 'بعدی: $time';
  }

  @override
  String get off => 'خاموش';

  @override
  String get more => 'بیشتر';

  @override
  String get on => 'روشن';

  @override
  String get editSubscription => 'ویرایش اشتراک';

  @override
  String get soon => 'به‌زودی';

  @override
  String get fingerprintDesc => 'سرورهای TLS را شبیه یک مرورگر نشان می‌دهد.';

  @override
  String get resolverCustom => 'سفارشی…';

  @override
  String resolverCustomValue(String value) {
    return 'سفارشی ($value)';
  }

  @override
  String get fpAutomatic => 'خودکار';

  @override
  String get dnsDesc =>
      'نام‌ها را در تونل پیدا می‌کند. به ترتیب امتحان می‌شوند.';

  @override
  String get dnsValueNote =>
      'یک نشانی IP یا آدرسی مانند https://dns.example.com/dns-query (‏udp، tcp، tls، https یا quic).';

  @override
  String get dnsValueError =>
      'نشانی‌ای مانند 1.1.1.1 یا https://dns.example.com/dns-query وارد کنید.';

  @override
  String get mtuCustom => 'سفارشی…';

  @override
  String get mtuValueNote => 'عددی از ۱۲۸۰ تا ۹۰۰۰.';

  @override
  String get mtuValueError => 'عددی از ۱۲۸۰ تا ۹۰۰۰ وارد کنید.';

  @override
  String get methodTcpDesc =>
      'زمان اتصال به درگاه سرور. برای سرورهای UDP (WireGuard، Hysteria2، TUIC) نیست.';

  @override
  String get methodIcmpDesc =>
      'زمان پینگ سرور. هنگام روشن بودن قطع‌کننده اضطراری در دسترس نیست.';

  @override
  String get methodConnectDesc => 'یک درخواست از طریق سرور.';

  @override
  String get testUrlPreset => 'نشانی آزمون';

  @override
  String get testUrlCustom => 'سفارشی';

  @override
  String get testUrlEdit => 'ویرایش نشانی آزمون';

  @override
  String get testUrlError =>
      'یک نشانی http یا https وارد کنید، مانند http://example.com/generate_204.';

  @override
  String get serviceUpdateTitle => 'به‌روزرسانی سرویس';

  @override
  String get serviceUpdateDesc => 'نسخهٔ تازه‌ای همراه برنامه آمده است.';

  @override
  String get serviceRestartTitle => 'راه‌اندازی مجدد سرویس';

  @override
  String get serviceRestartDesc => 'اتصال خودش برمی‌گردد.';

  @override
  String get serviceUninstallTitle => 'حذف نصب سرویس';

  @override
  String get serviceUninstallDesc => 'سرویس را متوقف می‌کند. تنظیمات می‌مانند.';

  @override
  String get serviceUnavailableNote =>
      'سرویس اجرا نمی‌شود. آن را در پیشرفته نصب کنید.';

  @override
  String hoursChoice(int n) {
    return '$n ساعت';
  }

  @override
  String get hour1 => '۱ ساعت';

  @override
  String daysChoice(int n) {
    return '$n روز';
  }

  @override
  String get readyUnreachable => 'به سرور دسترسی نیست تا قواعد آماده را ببینم.';

  @override
  String get readyAllAdded => 'همه قواعد آماده افزوده شده‌اند.';

  @override
  String get ruleActionsNote =>
      'مستقیم VPN را دور می‌زند. مسدود ترافیک را قطع می‌کند. سرور فعال از سرور متصل استفاده می‌کند. بدون عمل قانون را خاموش می‌کند.';

  @override
  String get noFileChosen => 'فایلی انتخاب نشده';

  @override
  String get importBtn => 'وارد کردن';

  @override
  String get ruleFileNote =>
      'فهرستی از نام‌ها و نشانی‌ها یا یک rule-set از sing-box. حداکثر ۱۶ مگابایت.';

  @override
  String get ruleFileTooBig =>
      'این فایل بزرگ‌تر از ۱۶ مگابایت است. آن را آنلاین بگذارید و «از نشانی» را به کار ببرید.';

  @override
  String get ruleFileNotText =>
      'این نه یک فایل متنی (UTF-8) است نه rule-set مربوط به sing-box (‎.srs).';

  @override
  String get ruleNameTaken => 'قاعده دیگری همین نام را دارد.';

  @override
  String get ruleNameEmpty => 'یک نام وارد کنید.';

  @override
  String get ruleNameLong => 'حداکثر ۶۴ نویسه.';

  @override
  String get ruleLogicOr =>
      'اتصال وقتی با هر یک از فیلدهای زیر جور باشد مطابقت دارد.';

  @override
  String get ruleLogicAnd =>
      'اتصال فقط وقتی با همه فیلدهای زیر جور باشد مطابقت دارد.';

  @override
  String get ruleInvert => 'معکوس';

  @override
  String get ruleInvertDesc =>
      'هر چیزی جز آنچه این قاعده توصیف می‌کند را مطابق می‌داند.';

  @override
  String get ruleGroupDomain => 'دامنه';

  @override
  String get ruleGroupAddress => 'نشانی و درگاه';

  @override
  String get ruleGroupProgram => 'برنامه';

  @override
  String get ruleGroupTraffic => 'ترافیک';

  @override
  String get ruleProgramNote =>
      'پیدا کردن برنامه‌ها برای هر اتصال هزینهٔ کمی دارد.';

  @override
  String get ruleOneValuePerLine =>
      'هر خط یک مقدار. سرویس هنگام ذخیره همه مقدارها را بررسی می‌کند.';

  @override
  String get ruleTrafficNote => 'بر اساس نوع ترافیک است، نه مقصد آن.';

  @override
  String get fDomain => 'Domain';

  @override
  String get fDomainHint => 'دقیقاً همین نام.';

  @override
  String get fDomainSuffix => 'Domain Suffix';

  @override
  String get fDomainSuffixHint => 'این نام و هر چه زیر آن است.';

  @override
  String get fDomainKeyword => 'Domain Keyword';

  @override
  String get fDomainKeywordHint => 'نام‌هایی که این کلمه را دارند.';

  @override
  String get fDomainRegex => 'Domain Regex';

  @override
  String get fDomainRegexHint => 'نام‌هایی که با الگو جور باشند.';

  @override
  String get fIpCidr => 'IP CIDR';

  @override
  String get fIpCidrHint => 'یک نشانی یا یک بازه.';

  @override
  String get fPort => 'Port';

  @override
  String get fPortHint => 'یک درگاه مقصد.';

  @override
  String get fPortRange => 'Port Range';

  @override
  String get fPortRangeHint =>
      'بازه‌ای از درگاه‌های مقصد. هر یک از دو سر را می‌شود خالی گذاشت.';

  @override
  String get fProcessName => 'Process Name';

  @override
  String get fProcessNameHint => 'نام برنامه.';

  @override
  String get fProcessPath => 'Process Path';

  @override
  String get fProcessPathHint => 'مسیر کامل برنامه.';

  @override
  String get fProcessPathRegex => 'Process Path Regex';

  @override
  String get fProcessPathRegexHint => 'الگویی برای مسیر.';

  @override
  String get fApplications => 'Applications';

  @override
  String get fApplicationsHint => 'مسیر کامل برنامه‌ها، هر خط یکی.';

  @override
  String get fNetwork => 'شبکه';

  @override
  String get fNetworkHint => 'نوع انتقال: tcp، udp یا icmp';

  @override
  String get fProtocol => 'پروتکل';

  @override
  String get fProtocolHint =>
      'اتصال چه زبانی می‌گوید، از بایت‌های اولش خوانده می‌شود.';

  @override
  String get fClient => 'کلاینت';

  @override
  String get fClientHint =>
      'برنامه پشت آن، تا جایی که موتور می‌تواند تشخیص دهد.';

  @override
  String get fIpVersion => 'نسخه IP';

  @override
  String get fIpVersionHint => 'نسخه نشانی‌ای که به آن وصل می‌شود.';

  @override
  String get any => 'هر کدام';

  @override
  String get ruleEditTitle => 'ویرایش قاعده';

  @override
  String get ruleRuleSetNote =>
      'این قاعده یک rule-set مربوط به sing-box است که دقیقاً همان‌طور که وارد شده نگه داشته شده است. برای تغییر ورودی‌های آن فایل یا نشانی تازه‌ای وارد کنید. نام، توضیح و اقدام را می‌شود تغییر داد.';

  @override
  String get trayOpen => 'باز کردن Splitroute';

  @override
  String get trayQuit => 'خروج از Splitroute';

  @override
  String get trayServer => 'سرور';

  @override
  String get rulesAction => 'عمل';

  @override
  String get renameProfile => 'تغییر نام پروفایل…';

  @override
  String get copyProfile => 'کپی پروفایل';

  @override
  String get deleteProfileTitle => 'این پروفایل حذف شود؟';

  @override
  String get deleteProfileMsg => 'قوانین آن هم حذف می‌شوند.';

  @override
  String get trayProfile => 'پروفایل مسیریابی';

  @override
  String trayConnectedTo(String server) {
    return 'متصل · $server';
  }

  @override
  String get trayNotConnected => 'متصل نیست';

  @override
  String get trayConnecting => 'در حال اتصال…';

  @override
  String get traySpeedView => 'نمایش سرعت در نوار منو';

  @override
  String get quitTitle => 'از Splitroute خارج می‌شوید؟';

  @override
  String get quitMsg =>
      'پس از خروج روشن می‌ماند. برای خاموش کردن دوباره Splitroute را باز کنید.';

  @override
  String get quitTurnOff => 'خاموش کن و خارج شو';

  @override
  String get quitKeepOn => 'خروج';

  @override
  String quitFailed(String reason) {
    return 'خاموش نشد، پس Splitroute باز می‌ماند: $reason';
  }

  @override
  String get networkCheckTitle => 'بررسی هنگام تغییر شبکه';

  @override
  String get networkCheckDesc =>
      'وای‌فای یا کابل دیگر می‌تواند بهترین سرور را عوض کند.';

  @override
  String get showDisconnectMessage => 'نمایش پیام قطع اتصال';

  @override
  String get switchedTitle => 'سرور عوض شد';

  @override
  String switchedBody(String server, String why) {
    return '$why، پس Splitroute اکنون از $server استفاده می‌کند.';
  }

  @override
  String get killSwitchArmed => 'فعال';

  @override
  String get killSwitchNotArmed => 'با اتصال فعال می‌شود';

  @override
  String killSwitchError(String reason) {
    return 'قطع‌کننده اضطراری تغییر نکرد: $reason';
  }

  @override
  String get scopeNewList => 'فهرست جدید…';

  @override
  String get smartListNew => 'فهرست جدید';

  @override
  String get smartListEdit => 'ویرایش فهرست';

  @override
  String get smartListName => 'نام فهرست';

  @override
  String get smartListNameHint => 'سریع‌ها';

  @override
  String smartListChosen(int n) {
    return '$n انتخاب شد. سرورهای OpenVPN در فهرست نیستند.';
  }

  @override
  String get smartListEditTip => 'ویرایش این فهرست';

  @override
  String get smartListDeleteTip => 'حذف این فهرست';

  @override
  String get noProxyServers => 'سرور پروکسی‌ای نیست.';

  @override
  String get editAsJson => 'ویرایش JSON';

  @override
  String get editAsForm => 'ویرایش با فرم';

  @override
  String get subUdpRelay => 'رله UDP';

  @override
  String get subAllowInsecure => 'پذیرفتن گواهی ناامن';

  @override
  String get subTcpFastOpen => 'TCP Fast Open';

  @override
  String get forcedDefault => 'پیش‌فرض';

  @override
  String get forcedOn => 'روشن';

  @override
  String get forcedOff => 'خاموش';

  @override
  String get subForcedNote =>
      'در هر به‌روزرسانی روی همه سرورها اعمال می‌شود. مجاز کردن گواهی ناامن یعنی دیگران می‌توانند ترافیک شما را بخوانند.';

  @override
  String get addApplications => 'افزودن برنامه‌ها…';

  @override
  String get latencyNotTested => 'هنوز آزمون نشده';

  @override
  String get jsonNotValid => 'JSON معتبر نیست.';

  @override
  String get preferServerDns => 'ترجیح DNS سرور';

  @override
  String get preferServerDnsDesc =>
      'سرورهای OpenVPN از DNS خودشان استفاده می‌کنند.';

  @override
  String get fakeIpRange => 'محدودهٔ Fake IP';

  @override
  String fakeIpRangeDefault(String range) {
    return '$range (پیش‌فرض)';
  }

  @override
  String get fakeIpRangeNote =>
      'یک محدودهٔ IPv4 استفاده‌نشده، از /8 تا /16، مانند 198.18.0.0/15.';

  @override
  String get fakeIpRangeError =>
      'یک محدودهٔ IPv4 غیرخصوصی از /8 تا /16 وارد کنید، مانند 198.18.0.0/15.';

  @override
  String get fakeIp => 'Fake IP';

  @override
  String get fakeIpDesc =>
      'اتصال‌ها سریع‌تر شروع می‌شوند. قوانین دارای IP همچنان نام‌ها را پیدا می‌کنند.';

  @override
  String get latencyJustNow => 'همین الان';

  @override
  String get autoName => 'خودکار';

  @override
  String get autoInfoTip => 'خودکار چطور کار می‌کند';

  @override
  String get autoInfoTitle => 'خودکار چطور کار می‌کند';

  @override
  String get autoInfoBody =>
      'خودکار سرورهای این گروه را آزمایش می‌کند و از بهترین استفاده می‌کند.\n\nحتی با برنامهٔ بسته به آزمایش ادامه می‌دهد و فقط وقتی سرور دیگری به‌وضوح بهتر باشد یا سرور شما پاسخ ندهد جابه‌جا می‌شود.\n\nسرورهای آماده با نشان درخشش مشخص شده‌اند. برای خروج از خودکار، هر سروری را انتخاب کنید.';

  @override
  String get autoActiveTip => 'در مجموعهٔ فعال خودکار';

  @override
  String get autoTesting => 'در حال سنجش سرورها…';

  @override
  String autoUsing(String name) {
    return 'استفاده از $name';
  }

  @override
  String autoNoneAnswered(String name) {
    return 'هیچ سروری پاسخ نداد؛ روی $name می‌ماند';
  }

  @override
  String get autoIdle => 'بهترین سرور این گروه را انتخاب می‌کند';

  @override
  String get autoModeFastest => 'سریع‌ترین';

  @override
  String get autoModeFastestDesc =>
      'کمترین تأخیر. وقتی سرور دیگری به‌وضوح سریع‌تر باشد جابه‌جا می‌شود.';

  @override
  String get autoModeStable => 'پایدار';

  @override
  String get autoModeStableDesc =>
      'تا وقتی سرور پاسخ می‌دهد روی آن می‌ماند. کمترین جابه‌جایی.';

  @override
  String get autoModeGaming => 'بازی';

  @override
  String get autoModeGamingDesc =>
      'تأخیر کم و پایدار. هر دقیقه می‌سنجد و نوسان را حساب می‌کند.';

  @override
  String get autoModeFirstAlive => 'سرور پشتیبان';

  @override
  String get autoModeFirstAliveDesc => 'اولین سرور فهرست شما که پاسخ دهد.';

  @override
  String get autoModeNew => 'حالت جدید…';

  @override
  String get autoModeEdit => 'ویرایش این حالت';

  @override
  String get autoModeDuplicate => 'کپی این حالت';

  @override
  String get autoModeDelete => 'حذف این حالت';

  @override
  String autoModeCopy(String name) {
    return 'کپی $name';
  }

  @override
  String get autoModeNewTitle => 'حالت جدید خودکار';

  @override
  String get autoModeEditTitle => 'ویرایش حالت خودکار';

  @override
  String get autoModeName => 'نام';

  @override
  String get autoModeNameHint => 'مثلاً شب';

  @override
  String get autoModeStrategy => 'روش انتخاب';

  @override
  String get autoModeActive => 'سرورهای آماده';

  @override
  String get autoModeActiveDesc =>
      'چند سرور بهتر پس از هر سنجش کامل؛ فقط همین‌ها مرتب بررسی می‌شوند.';

  @override
  String get autoModeTolMs => 'فقط اگر سریع‌تر باشد به اندازهٔ';

  @override
  String get autoModeTolPct => 'و به این سهم از تأخیر';

  @override
  String get autoModeMinStay => 'حداقل ماندن';

  @override
  String get autoModeInterval => 'سنجش کامل هر';

  @override
  String valueDefault(String value) {
    return '$value (پیش‌فرض)';
  }

  @override
  String get autoModeJitter => 'وزن نوسان';

  @override
  String get autoModeMaxSwitches => 'بیشترین جابه‌جایی در نیم‌ساعت';

  @override
  String get autoModeServers => 'سرورها';

  @override
  String get autoModeWhole => 'کل گروه';

  @override
  String get autoModeCountry => 'بر اساس کشور';

  @override
  String autoModeCountryCount(String country, int count) {
    return '$country ($count)';
  }

  @override
  String get autoModeCountryNeedsTwo =>
      'کشوری را انتخاب کنید که دست‌کم دو سرور دارد.';

  @override
  String autoModeCountryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'کشور $count سرور هنوز مشخص نیست. برای مشخص شدن، آن‌ها را تست کنید.',
    );
    return '$_temp0';
  }

  @override
  String get autoModeSubset => 'فقط سرورهایی که انتخاب می‌کنم';

  @override
  String get autoModeRisk =>
      'آزمایش‌های پیاپی داده و باتری مصرف می‌کنند و ممکن است ارائه‌دهنده شما را محدود کند.';

  @override
  String autoModeSecondsN(int n) {
    return '$n ثانیه';
  }

  @override
  String get autoModeNeedsTwo => 'دست‌کم دو سرور یا کل گروه را انتخاب کنید.';

  @override
  String get autoModeRoundRobin => 'نوبتی';

  @override
  String get autoModeRoundRobinDesc =>
      'اتصال‌ها را یکی‌یکی بین بهترین سرورها پخش می‌کند.';

  @override
  String get autoModeSticky => 'تعادل خودکار';

  @override
  String get autoModeStickyDesc =>
      'سایت‌ها را بین بهترین سرورها پخش می‌کند. هر سایت سرور خودش را نگه می‌دارد.';

  @override
  String get autoModeStickyShort => 'سایت‌ها را بین بهترین سرورها پخش می‌کند';

  @override
  String get autoModeRoundRobinShort => 'هر اتصال سرور بعدی';

  @override
  String get autoModeFastestShort => 'کمترین تأخیر';

  @override
  String get autoModeFirstAliveShort => 'اولین سرور پاسخگو';

  @override
  String get autoModeGamingShort => 'تأخیر کم و پایدار';

  @override
  String get autoModeStickyTtl => 'نگه داشتن سایت روی سرورش به مدت';

  @override
  String autoSpreading(int n) {
    return 'پخش روی $n سرور';
  }

  @override
  String get autoModePerConnectionNote =>
      'هم‌زمان از چند سرور استفاده می‌کند، پس سایت‌ها نشانی‌های متغیر می‌بینند و ممکن است دوباره ورود بخواهند.';

  @override
  String get toolSpeedTest => 'تست سرعت';

  @override
  String get toolsNote =>
      'قوانین مسیریابی اینجا هم اعمال می‌شوند: سایتی که مستقیم می‌رود نشانی واقعی شما را نشان می‌دهد.';

  @override
  String get directDns => 'DNS مستقیم';

  @override
  String get directDnsDesc =>
      'نام‌هایی را که مستقیم می‌روند پیدا می‌کند. به ترتیب امتحان می‌شوند.';

  @override
  String get dnsSystem => 'سیستم';

  @override
  String get dnsSystemDesc => 'سرورهای DNS تنظیم‌شده در شبکهٔ شما';

  @override
  String dnsListSummary(String first, int count) {
    return '$first +$count';
  }

  @override
  String get dnsListOrder =>
      'به همین ترتیب پرسیده می‌شوند. برای انتقال به آخر دوباره تیک بزنید.';

  @override
  String get dnsListAdd => 'افزودن سرور…';

  @override
  String get dnsListNeedOne => 'دست‌کم یک سرور انتخاب کنید.';

  @override
  String dnsListFull(int max) {
    return 'حداکثر $max سرور.';
  }

  @override
  String get dnsServers => 'سرورهای DNS';

  @override
  String get addNewServer => 'افزودن سرور جدید';

  @override
  String get upgradeTitle => 'در حال به‌روزرسانی اسپلیت روت…';

  @override
  String get upgradeBody =>
      'چند لحظه بیشتر طول نمی‌کشد. برنامه را باز نگه دارید.';

  @override
  String get upgradeFailedTitle => 'به‌روزرسانی کامل نشد';

  @override
  String get upgradeFailedBody =>
      'چیزی از دست نرفته است. دوباره تلاش کنید یا جزئیات را برای ما بفرستید.';

  @override
  String get serviceUpdate => 'به‌روزرسانی';

  @override
  String get serviceInstalling => 'در حال نصب سرویس';

  @override
  String get serviceUpdating => 'در حال به‌روزرسانی سرویس';

  @override
  String get servicePassword => 'اگر رمز خواسته شد، واردش کنید.';

  @override
  String get serviceStarting => 'چیزی نمانده.';

  @override
  String get serviceReconnecting => 'اتصال شما دارد برمی‌گردد.';

  @override
  String get serviceReady => 'آماده است';

  @override
  String get serviceReadyBody => 'همه چیز روبه‌راه است.';

  @override
  String get serviceStepInstall => 'نصب';

  @override
  String get serviceStepStart => 'راه‌اندازی';

  @override
  String get serviceStepConnect => 'اتصال';

  @override
  String get serviceInstallFailedTitle => 'سرویس نصب نشد';

  @override
  String get serviceInstallFailedBody => 'کمی بعد دوباره تلاش کنید.';

  @override
  String get upgradeRetry => 'تلاش دوباره';

  @override
  String get upgradeCopyDetails => 'کپی جزئیات';

  @override
  String get builtinLan => 'دور زدن شبکه محلی';

  @override
  String get builtinApple => 'سرویس‌های اپل';

  @override
  String get builtinAds => 'تبلیغات و ردیاب‌ها';

  @override
  String get builtinCountry => 'سایت‌های یک کشور';

  @override
  String get builtinIpv6Desc =>
      'IPv6 را مسدود می‌کند تا چیزی از آن طریق VPN را دور نزند.';

  @override
  String get builtinLanDesc => 'نشانی‌های شبکهٔ محلی شما.';

  @override
  String get builtinAppleDesc =>
      'iCloud، App Store، اعلان‌ها، به‌روزرسانی‌ها و Maps.';

  @override
  String get builtinAdsDesc => 'تبلیغات و ردیاب‌ها در برنامه‌ها و وب‌سایت‌ها.';

  @override
  String get builtinCountryDesc => 'وب‌سایت‌ها و نشانی‌های یک کشور.';

  @override
  String get country => 'کشور';

  @override
  String get editRules => 'ویرایش قانون‌ها';

  @override
  String get hideDisabledRules => 'پنهان کردن قانون‌های غیرفعال';

  @override
  String get showDisabledRules => 'نمایش قانون‌های غیرفعال';

  @override
  String get dragToReorder =>
      'برای جابه‌جایی بکشید: قانون‌ها از بالا اعمال می‌شوند و اولین قانونی که منطبق شود تصمیم می‌گیرد';

  @override
  String get finalRoute => 'مسیر نهایی';

  @override
  String get finalRouteSub => 'هر چیزی که با هیچ قانونی منطبق نشود';

  @override
  String get ruleSetUrls => 'آدرس‌های Rule-set';

  @override
  String get ruleSetUrlsHint =>
      'هر خط نشانی یک rule-set از sing-box. تطابق با هرکدام کافی است.';

  @override
  String get onboardingTitle => 'به Split Route خوش آمدید';

  @override
  String get onboardingSubtitle =>
      'بعداً می‌توانید این‌ها را در تنظیمات تغییر دهید.';

  @override
  String get region => 'منطقه';

  @override
  String get regionNote => 'سایت‌های این کشور بدون پروکسی باز می‌شوند.';

  @override
  String get getStarted => 'شروع';

  @override
  String get builtinRanges => 'محدوده‌های آدرس';

  @override
  String get trayTimeView => 'نمایش زمان اتصال در نوار منو';

  @override
  String get serviceRow => 'سرویس پس‌زمینه';

  @override
  String get serviceRowNote =>
      'ترافیک شما را مسیریابی می‌کند. رمز عبور یک بار پرسیده می‌شود.';

  @override
  String get serviceInstallTitle => 'نصب سرویس';

  @override
  String get serviceNotInstalled => 'نصب نشده';

  @override
  String get serviceInstalled => 'نصب شد';

  @override
  String get serviceNoAnswer =>
      'سرویس نصب شد اما هنوز پاسخ نمی‌دهد. کمی بعد دوباره امتحان کنید.';

  @override
  String get builtinApps => 'عبور برنامه‌ها';

  @override
  String get builtinAppsDesc =>
      'برنامه‌هایی که انتخاب می‌کنید مستقیم و بدون پروکسی متصل می‌شوند.';

  @override
  String get builtinAppsDescAndroid =>
      'برنامه‌هایی که انتخاب می‌کنید از VPN خارج می‌شوند و مستقیم متصل می‌شوند.';

  @override
  String get searchApps => 'جستجوی برنامه‌ها';

  @override
  String get noAppsMatch => 'برنامه‌ای پیدا نشد';

  @override
  String get appsUnreadable => 'فهرست برنامه‌های نصب‌شده خوانده نشد.';

  @override
  String appsChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برنامه انتخاب شده',
      zero: 'برنامه‌ای انتخاب نشده',
    );
    return '$_temp0';
  }

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برنامه',
    );
    return '$_temp0';
  }

  @override
  String get appsNone => 'برنامه‌ای انتخاب نشده';

  @override
  String get ruleNameHint => 'مثال: سایت‌های کاری';

  @override
  String get serverNameHint => 'مثال: فرانکفورت';

  @override
  String get signInUserHint => 'نام کاربری شما';

  @override
  String get signInPasswordHint => 'رمز عبور شما';

  @override
  String get signInKeyPasswordHint => 'رمز کلید خصوصی';

  @override
  String get duplicate => 'تکثیر';

  @override
  String get share => 'اشتراک‌گذاری';

  @override
  String get noConfigLink => 'بعضی از تنظیمات این سرور در لینک جا نمی‌شود.';

  @override
  String get exportSingBoxJson => 'خروجی JSON برای sing-box';

  @override
  String get exportOpenVpnProfile => 'خروجی پروفایل OpenVPN';

  @override
  String get exportWireGuardConf => 'خروجی پیکربندی WireGuard';

  @override
  String get shareServerNote =>
      'هر کسی این‌ها را داشته باشد می‌تواند با حساب شما به این سرور وصل شود.';

  @override
  String get shareSubscriptionNote =>
      'هر کسی این آدرس را داشته باشد می‌تواند از اشتراک شما استفاده کند.';

  @override
  String get savedFile => 'ذخیره شد';

  @override
  String get qrScanHint => 'با برنامه در دستگاه دیگری اسکنش کنید.';

  @override
  String get export => 'خروجی';

  @override
  String get shareAndExport => 'اشتراک‌گذاری و خروجی';

  @override
  String get saveImage => 'ذخیره تصویر';

  @override
  String get connections => 'اتصال‌های زنده';

  @override
  String connOpenTab(int count) {
    return 'فعال ($count)';
  }

  @override
  String connClosedTab(int count) {
    return 'بسته ($count)';
  }

  @override
  String get connPause => 'توقف به‌روزرسانی';

  @override
  String get connResume => 'ادامه به‌روزرسانی';

  @override
  String get connCloseAll => 'پایان دادن به اتصال‌های فهرست';

  @override
  String connCloseAllMsg(int count) {
    return '$count اتصال پایان می‌یابد. برنامه‌ها معمولاً بلافاصله و با قوانین فعلی دوباره وصل می‌شوند.';
  }

  @override
  String get connClose => 'پایان دادن';

  @override
  String get connCloseTitle => 'به اتصال پایان داده شود؟';

  @override
  String get connCloseFailed => 'به اتصال پایان داده نشد.';

  @override
  String get connCopy => 'کپی آدرس';

  @override
  String get connSearch => 'جستجوی سایت، برنامه، قانون، سرور…';

  @override
  String get connSort => 'مرتب‌سازی';

  @override
  String get connSortNewest => 'جدیدترین';

  @override
  String get connSortLongest => 'طولانی‌ترین';

  @override
  String get connSortSpeed => 'سریع‌ترین';

  @override
  String get connSortData => 'بیشترین ترافیک';

  @override
  String get connNoneOpen => 'هیچ اتصالی نیست';

  @override
  String get connNoneOpenMsg =>
      'یک سایت یا برنامه را باز کنید تا اتصال‌هایش اینجا دیده شود.';

  @override
  String get connNoneClosed => 'اتصال بسته‌شده‌ای نیست';

  @override
  String get connNoneClosedMsg => 'اتصال‌هایی که تمام می‌شوند اینجا می‌آیند.';

  @override
  String get connNoMatch => 'چیزی پیدا نشد';

  @override
  String get connNoMatchMsg => 'هیچ اتصالی با جستجوی شما مطابقت ندارد.';

  @override
  String get connOff => 'VPN خاموش است';

  @override
  String get connOffMsg => 'وصل شوید تا ببینید چه چیزهایی از آن می‌گذرد.';

  @override
  String get connOldServiceTitle => 'سرویس باید به‌روز شود';

  @override
  String get connOldService =>
      'سرویس برای نمایش اتصال‌ها قدیمی است. آن را در تنظیمات پیشرفته به‌روزرسانی کنید.';

  @override
  String get connRuleDefault => 'مسیر پیش‌فرض';

  @override
  String get connRuleBypass => 'استثنای خود سرور';

  @override
  String get connAddress => 'آدرس';

  @override
  String get connPort => 'پورت';

  @override
  String get connKind => 'نوع';

  @override
  String get connPing => 'پینگ';

  @override
  String get connPingApp => 'برای پینگ نامشخص است';

  @override
  String get connApp => 'برنامه';

  @override
  String get connSource => 'از';

  @override
  String get connRule => 'قانون';

  @override
  String get connRoute => 'مسیر';

  @override
  String get connStarted => 'شروع';

  @override
  String get connDuration => 'مدت';

  @override
  String get connIsOpen => 'فعال';

  @override
  String get connIsClosed => 'بسته‌شده';

  @override
  String get ruleCreate => 'ساخت قانون';

  @override
  String get ruleAddToHelp => 'انتخاب کنید چطور وصل شود.';

  @override
  String get ruleYours => 'افزودن به یکی از قانون‌های شما';

  @override
  String get ruleStartFirst => 'اولین قانونتان را با آن بسازید';

  @override
  String get ruleStartNew => 'ساخت قانون تازه';

  @override
  String get ruleStartNewHelp => 'مستقیم، مسدود، پراکسی یا یک سرور مشخص';

  @override
  String get ruleDoesDirect => 'بدون VPN وصل می‌شود';

  @override
  String get ruleDoesBlock => 'اصلاً وصل نمی‌شود';

  @override
  String get ruleDoesTunnel => 'از راه VPN وصل می‌شود';

  @override
  String get ruleMatchSite => 'این آدرس و همهٔ زیردامنه‌هایش';

  @override
  String get ruleMatchAddress => 'فقط همین آدرس';

  @override
  String get ruleMatchApp => 'هر چه این برنامه می‌فرستد';

  @override
  String get ruleAddTo => 'افزودن به قانون';

  @override
  String get ruleQuickDirect => 'فهرست مستقیم من';

  @override
  String get ruleQuickBlock => 'فهرست مسدود من';

  @override
  String get ruleIsOff => 'این قانون خاموش است';

  @override
  String get ruleHasIt => 'از قبل در این قانون هست';

  @override
  String ruleAskedAfter(String rule) {
    return 'شاید اثری نکند: «$rule» جلوتر است.';
  }

  @override
  String ruleAddedTo(String rule) {
    return 'به «$rule» اضافه شد';
  }

  @override
  String get connRuleWhat => 'قانون با چه چیزی مطابقت کند؟';

  @override
  String get tunStack => 'پشتهٔ TUN';

  @override
  String get tunStackDesc =>
      'اگر چیزی باز نمی‌شود gVisor را امتحان کنید. پردازندهٔ بیشتری مصرف می‌کند.';

  @override
  String get tunStackSystem => 'سیستم';

  @override
  String get connBlocked => 'مسدودشده';

  @override
  String connBlockedTab(int count) {
    return 'مسدود ($count)';
  }

  @override
  String get connSortAttempts => 'بیشترین تلاش';

  @override
  String get connNoneBlocked => 'چیزی مسدود نشده';

  @override
  String get connNoneBlockedMsg => 'درخواست‌های مسدودشده اینجا می‌آیند.';

  @override
  String get connAttempts => 'تعداد تلاش';

  @override
  String get connFirstTry => 'اولین مسدودسازی';

  @override
  String get connLastTry => 'آخرین مسدودسازی';

  @override
  String get autoModeSpeed => 'بیشترین سرعت';

  @override
  String get autoModeSpeedDesc =>
      'از سریع‌ترینِ ۵ سرور با کمترین تأخیر استفاده می‌کند. هنگام استفاده تا ۴۸ مگابایت در ساعت دانلود می‌کند.';

  @override
  String get autoModeSpeedShort => 'سریع‌ترین دانلود، با مصرف حجم';

  @override
  String get tunExclude => 'شبکه‌های بیرون از VPN';

  @override
  String get tunExcludeDesc => 'نشانی‌هایی که هرگز از VPN استفاده نمی‌کنند.';

  @override
  String get tunExcludeNote =>
      'هر خط یکی. از قوانین و کلید قطع اضطراری عبور می‌کنند.';

  @override
  String get tunExcludeNone => 'هیچ';

  @override
  String tunExcludeCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شبکه',
    );
    return '$_temp0';
  }

  @override
  String tunExcludeInvalid(String entry) {
    return '«$entry» نشانی یا شبکه نیست.';
  }

  @override
  String tunExcludeTooWide(String entry) {
    return '«$entry» بیش از حد گسترده است: دست‌کم /8 برای IPv4 و /16 برای IPv6.';
  }

  @override
  String tunExcludeOwn(String entry) {
    return '«$entry» نشانی‌هایی را که خود VPN استفاده می‌کند در بر می‌گیرد.';
  }

  @override
  String tunExcludeTooMany(int n) {
    return 'حداکثر $n شبکه.';
  }

  @override
  String get tunExcludeOldService =>
      'اعمال نشده: سرویس نصب‌شده قدیمی است. آن را از پایین همین صفحه به‌روز کنید.';

  @override
  String get otherVpn => 'نشانی در VPN دیگر';

  @override
  String get otherVpnDesc =>
      'می‌گذارد VPN دیگری مانند NetBird با کلید قطع اضطراری روشن کار کند.';

  @override
  String get otherVpnNote =>
      'نشانی خودتان در آن VPN، هر خط یکی. ترافیک آن از قوانین و کلید قطع اضطراری عبور می‌کند.';

  @override
  String otherVpnInvalid(String entry) {
    return '«$entry» یک نشانی IPv4 تکی نیست.';
  }

  @override
  String otherVpnNetwork(String entry) {
    return '«$entry» نشانی این مک در شبکهٔ شماست و کلید قطع اضطراری را برای همه چیز بی‌اثر می‌کند.';
  }

  @override
  String otherVpnTooMany(int n) {
    return 'حداکثر $n نشانی.';
  }

  @override
  String get trayRecent => 'اخیر';

  @override
  String get trayTest => 'سنجش سرورها';

  @override
  String get trayImportClipboard => 'افزودن از کلیپ‌بورد';

  @override
  String get trayImportScreen => 'اسکن کد QR روی صفحه';

  @override
  String get hotkeys => 'میان‌برهای صفحه‌کلید';

  @override
  String get hotkeysNote =>
      'تا وقتی Split Route اجرا می‌شود، در همهٔ برنامه‌ها کار می‌کنند.';

  @override
  String get hotkeyToggle => 'اتصال یا قطع اتصال';

  @override
  String get hotkeyNextProfile => 'پروفایل مسیریابی بعدی';

  @override
  String get hotkeySet => 'تنظیم…';

  @override
  String get hotkeyPress => 'کلیدها را فشار دهید.';

  @override
  String get hotkeyNeedsModifier =>
      'یک حرف، رقم یا کلید جهت را همراه ⌘، ⌥ یا ⌃ بزنید، یا یک کلید F.';

  @override
  String hotkeyUsed(String action) {
    return 'پیش‌تر برای «$action» به کار رفته است.';
  }

  @override
  String get hotkeyRefused =>
      'macOS این کلیدها را نپذیرفت: برنامهٔ دیگری از آن‌ها استفاده می‌کند.';

  @override
  String get proxyAuthLanDesc =>
      'رمزنگاری نمی‌شود. فقط در شبکهٔ مورد اعتماد به اشتراک بگذارید.';

  @override
  String get proxyAuthLanOff =>
      'خاموش: هر کس در این شبکه می‌تواند از سرور شما و حجم آن استفاده کند.';

  @override
  String proxyShareFailed(String why) {
    return 'به اشتراک گذاشته نشد: $why';
  }

  @override
  String get routeTestAsk => 'آزمایش';

  @override
  String get leakTest => 'آزمایش نشت';

  @override
  String get speedStart => 'شروع';

  @override
  String get speedAgain => 'آزمایش دوباره';

  @override
  String get speedStop => 'توقف';

  @override
  String get speedDown => 'دانلود';

  @override
  String get speedUp => 'آپلود';

  @override
  String get speedBusyPing => 'پینگ زیر بار';

  @override
  String get speedPing => 'پینگ';

  @override
  String get speedJitter => 'جیتر';

  @override
  String get speedNoVpn => 'بدون VPN';

  @override
  String get speedNever => 'هنوز اندازه‌گیری نشده';

  @override
  String get speedFailedPlain => 'آزمایش پیش از پایان متوقف شد.';

  @override
  String get subscriptionUpdateFailed => 'اشتراک به‌روز نشد.';

  @override
  String get toolOldService =>
      'سرویس برای این آزمایش قدیمی است. آن را در تنظیمات پیشرفته به‌روزرسانی کنید.';

  @override
  String get leakStart => 'بررسی نشت';

  @override
  String get leakAgain => 'بررسی دوباره';

  @override
  String get leakRunning => 'در حال بررسی…';

  @override
  String get leakSafe => 'نشتی پیدا نشد';

  @override
  String get leakFound => 'اتصال خودتان دیده می‌شود';

  @override
  String get leakByRule =>
      'فقط جایی دیده می‌شود که قانون‌های شما اجازه داده‌اند';

  @override
  String get leakUnknown => 'بعضی بررسی‌ها پاسخ روشنی ندادند';

  @override
  String get leakOwn => 'آدرس خودتان';

  @override
  String get leakNotKnown => 'نامشخص';

  @override
  String get leakAddress => 'آدرس IP';

  @override
  String get leakDns => 'DNS';

  @override
  String get leakWebrtc => 'WebRTC';

  @override
  String get testHistory => 'تاریخچه';

  @override
  String get testHistoryClear => 'پاک کردن تاریخچه';

  @override
  String get testHistoryClearMsg => 'همهٔ نتیجه‌های این فهرست حذف می‌شوند.';

  @override
  String get leakAbout => 'دربارهٔ این آزمایش';

  @override
  String get testHistoryDelete => 'این نتیجه حذف شود؟';

  @override
  String get testHistoryDeleteMsg => 'از تاریخچه پاک می‌شود.';

  @override
  String inMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقیقه دیگر',
    );
    return '$_temp0';
  }

  @override
  String inHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعت دیگر',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقیقه پیش',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعت پیش',
    );
    return '$_temp0';
  }

  @override
  String get leakIpv4 => 'IPv4';

  @override
  String get leakIpv6 => 'IPv6';

  @override
  String get leakAddressLeak => 'سایت‌ها آدرس خودتان را می‌بینند.';

  @override
  String get leakDnsLeak =>
      'ارائه‌دهندهٔ اینترنت شما نام سایت‌هایی را که باز می‌کنید می‌بیند.';

  @override
  String get leakWebrtcLeak =>
      'تماس‌های مرورگر می‌توانند نشانی شما را نشان دهند. مسدودسازی STUN را در پیشرفته روشن کنید.';

  @override
  String get leakIpv6Leak =>
      'سایت‌ها آدرس IPv6 خودتان را می‌بینند. «مسدود کردن IPv6» را در پیشرفته روشن کنید.';

  @override
  String get leakCheckUnknown =>
      'پاسخ روشنی نرسید. کمی بعد دوباره امتحان کنید.';

  @override
  String leakRule(String rule) {
    return 'سایت آزمایش به خاطر «$rule» بیرون از VPN می‌رود.';
  }

  @override
  String get leakRuleDefault =>
      'سایت آزمایش بیرون از VPN می‌رود چون مسیر پیش‌فرض شما مستقیم است.';

  @override
  String get leakNeedsVpn => 'برای بررسی، VPN را روشن کنید';

  @override
  String get leakProxyMode =>
      'فقط برنامه‌هایی که از پروکسی استفاده می‌کنند پوشش دارند. آن مرورگر را در پایین آزمایش کنید.';

  @override
  String get leakNote =>
      'از طریق VPN از ipify.org، bash.ws و یک سرور STUN کلودفلر یا گوگل، و بیرون از آن از یک سرویس نشانی می‌پرسد. مرورگری با DNS خودش ممکن است متفاوت باشد.';

  @override
  String get moreRouteTitle => 'یک سایت از کجا می‌رود؟';

  @override
  String get moreWarpHint => 'شبکهٔ کلودفلر';

  @override
  String get moreWhyHint => 'مشکل را پیدا و رفع می‌کند';

  @override
  String get moreLiveHint => 'آنچه الان باز است';

  @override
  String get moreRouteHint => 'پراکسی، مستقیم یا مسدود';

  @override
  String get moreBrowserHint => 'سایت‌های تست سرعت و نشت';

  @override
  String get moreInBrowser => 'آزمایش در مرورگر';

  @override
  String get speedLoss => 'بستهٔ گم‌شده';

  @override
  String get speedNoLoss =>
      'از این اتصال هیچ پاسخ UDP برنگشت. شاید سرور UDP را عبور نمی‌دهد یا چیزی در مسیر جلوی آن را می‌گیرد.';

  @override
  String get todayUsage => 'مصرف امروز';

  @override
  String get speedProvider => 'ارائه‌دهنده';

  @override
  String get speedServer => 'سرور تست';

  @override
  String get speedData => 'حجم مصرف‌شده';

  @override
  String get leakNever => 'هنوز بررسی نشده';

  @override
  String get leakSeen => 'دیده‌شده از بیرون';

  @override
  String get leakNotSeen => 'دیده نمی‌شود';

  @override
  String get leakOwnProvider => 'ارائه‌دهندهٔ شما';

  @override
  String get speedTesting => 'در حال آزمایش…';

  @override
  String get license => 'مجوز';

  @override
  String get licenseDesc =>
      'Copyright (C) 2026 Split Route. نرم‌افزار آزاد: می‌توانید آن را طبق این مجوز به اشتراک بگذارید و تغییر دهید. هیچ ضمانتی ندارد.';

  @override
  String get licenses => 'مجوزها';

  @override
  String get searchPackages => 'جستجوی بسته‌ها…';

  @override
  String get noPackages => 'بسته‌ای با این نام نیست.';

  @override
  String get sourceCode => 'کد منبع';

  @override
  String get listComma => '، ';

  @override
  String get subAlertTitle => 'اشتراک رو به پایان است';

  @override
  String subAlertData(String amount) {
    return '$amount حجم باقی مانده';
  }

  @override
  String get updateClosed => 'با بسته بودن برنامه هم به‌روز می‌شود';

  @override
  String get serverDownTitle => 'سرور کار نمی‌کند';

  @override
  String serverDownAuto(String server) {
    return '«$server» دیگر پاسخ نمی‌دهد. برای استفاده از یک سرور سالم به خودکار بروید؟';
  }

  @override
  String serverDownMsg(String server) {
    return '«$server» دیگر پاسخ نمی‌دهد. سرور دیگری انتخاب کنید.';
  }

  @override
  String get serverDownSwitch => 'رفتن به خودکار';

  @override
  String get serverDownNotify => 'اعلان هنگام پاسخ ندادن سرور';

  @override
  String get serverDownNotifyDesc =>
      'با اعلان، یا وقتی برنامه باز است با پیامی در خود برنامه.';

  @override
  String serverDownNotice(String server) {
    return '«$server» دیگر پاسخ نمی‌دهد. دلیل و راه برگشتن به اینترنت را ببینید.';
  }

  @override
  String get ruleGroupNetwork => 'شبکه‌ای که به آن وصلید';

  @override
  String get fNetworkType => 'نوع شبکه';

  @override
  String get fNetworkTypeHint => 'این دستگاه با چه چیزی به اینترنت وصل است.';

  @override
  String get netWifi => 'وای‌فای';

  @override
  String get netEthernet => 'کابل شبکه';

  @override
  String get netCellular => 'دادهٔ همراه';

  @override
  String get fRouter => 'مسیریاب';

  @override
  String get fRouterHint =>
      'نمایندهٔ شبکه است: macOS نام Wi-Fi را پنهان می‌کند.';

  @override
  String get fWifiSsid => 'نام وای‌فای';

  @override
  String get fWifiSsidHint =>
      'دقیقاً همان‌طور که گوشی نشان می‌دهد، با رعایت حروف بزرگ و کوچک.';

  @override
  String get fWifiBssid => 'نقطهٔ دسترسی';

  @override
  String get fWifiBssidHint =>
      'شناسهٔ BSSID یک نقطهٔ دسترسی، اگر نام کافی نیست.';

  @override
  String get useCurrentNetwork => 'استفاده از شبکهٔ فعلی';

  @override
  String get ruleNetworkNote =>
      'برای اینکه سایتی فقط روی این شبکه در نظر گرفته شود، منطق را روی AND بگذارید.';

  @override
  String get wifiAccessNote =>
      'اندروید برای گفتن نام Wi-Fi به اجازهٔ همیشگی مکان نیاز دارد. فقط برای این قوانین و شبکه‌های مورد اعتماد استفاده می‌شود.';

  @override
  String get wifiNoAccess =>
      'قوانین وای‌فای تا وقتی اجازهٔ همیشگی مکان داده نشود اعمال نمی‌شوند.';

  @override
  String get networkNotFound => 'شبکهٔ فعلی خوانده نشد.';

  @override
  String get networkOldService =>
      'سرویس برای این تنظیمات قدیمی است. آن را به‌روزرسانی کنید.';

  @override
  String get dnsDhcp => 'DHCP';

  @override
  String get dnsDhcpDesc => 'سرورهای DNS که مسیریاب شما اعلام می‌کند';

  @override
  String get dnsSection => 'DNS';

  @override
  String get tunSection => 'تونل';

  @override
  String get dnsHosts => 'میزبان‌ها';

  @override
  String get dnsHostsDesc => 'نام‌هایی که خودتان به آن‌ها نشانی می‌دهید.';

  @override
  String get dnsHostsNote => 'هر خط یکی: یک نشانی و سپس نام‌هایش.';

  @override
  String dnsHostsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نام',
    );
    return '$_temp0';
  }

  @override
  String dnsHostsError(String entry) {
    return '«$entry» یک نشانی و نام‌های آن نیست.';
  }

  @override
  String get mdns => 'دستگاه‌های محلی (.local)';

  @override
  String get mdnsDesc =>
      'نام‌هایی را که به .local ختم می‌شوند از دستگاه‌های شبکهٔ شما می‌پرسد. اگر دامنهٔ شرکت شما به .local ختم می‌شود، خاموشش کنید.';

  @override
  String get dnsCache => 'حافظهٔ DNS';

  @override
  String get dnsCacheDesc =>
      'پاسخ‌ها را نگه می‌دارد تا نام‌ها کمتر جست‌وجو شوند.';

  @override
  String get dnsCacheSize => 'اندازهٔ حافظه';

  @override
  String dnsCacheNames(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نام',
    );
    return '$_temp0';
  }

  @override
  String get dnsStale => 'استفاده از پاسخ‌های منقضی';

  @override
  String get dnsStaleDesc =>
      'پاسخ سریع‌تر. سایتی که تازه جابه‌جا شده ممکن است یک بار باز نشود.';

  @override
  String get udpTimeout => 'مهلت UDP';

  @override
  String get udpTimeoutDesc =>
      'یک اتصال بی‌صدای UDP تا چه مدت نگه داشته می‌شود.';

  @override
  String get udpMapping => 'نگاشت UDP';

  @override
  String get udpMappingDesc =>
      'چه وقت برنامه اتصال تازه می‌گیرد. «هر نشانی» برای بازی و تماس مناسب است.';

  @override
  String get udpFiltering => 'پالایش UDP';

  @override
  String get udpFilteringDesc => 'چه کسی می‌تواند به برنامه بسته بفرستد.';

  @override
  String get udpAny => 'هر نشانی';

  @override
  String get udpPerAddress => 'همان نشانی';

  @override
  String get udpPerPort => 'همان نشانی و درگاه';

  @override
  String get udpNatMax => 'اتصال‌های UDP';

  @override
  String get udpNatMaxDesc => 'بیشترین تعداد هم‌زمان.';

  @override
  String get autoConnect => 'اتصال خودکار';

  @override
  String get autoConnectRow => 'اتصال در شبکه‌های ناشناس';

  @override
  String get autoConnectDesc =>
      'با وصل شدن به وای‌فای دیگر وی‌پی‌ان را روشن و در شبکهٔ مورد اعتماد خاموش می‌کند.';

  @override
  String get autoConnectDescKill =>
      'در Wi-Fiهای دیگر وصل می‌شود. کلید قطع اضطراری آن را در شبکه‌های مورد اعتماد هم روشن نگه می‌دارد.';

  @override
  String get autoConnectMobile => 'روی دادهٔ همراه هم';

  @override
  String get autoConnectNote =>
      'تا وقتی برنامه اجراست کار می‌کند. شبکه با نشانی مسیریابش شناخته می‌شود که قابل جعل است.';

  @override
  String get autoConnectNoteAndroid =>
      'با برنامهٔ بسته هم کار می‌کند، برای همین تا وقتی روشن است یک اعلان بی‌صدا می‌ماند. به وی‌پی‌ان برنامه‌های دیگر کاری ندارد. Wi-Fi مورد اعتماد به اجازهٔ همیشگی مکان نیاز دارد و قابل جعل است.';

  @override
  String get autoConnectNoAccess =>
      'برای اعتماد به یک وای‌فای، اجازهٔ همیشگی مکان را بدهید.';

  @override
  String get autoConnectFailed => 'Split Route نتوانست خودکار وصل شود';

  @override
  String get autoConnectFailedTap =>
      'در شبکه‌ای ناشناس هستید. برای اتصال برنامه را باز کنید.';

  @override
  String get autoConnectOff => 'اتصال قطع شد';

  @override
  String get autoConnectOffDesc => 'در شبکهٔ مورد اعتماد هستید.';

  @override
  String get trustedNetworks => 'شبکه‌های مورد اعتماد';

  @override
  String get trustedNetworksDesc => 'وی‌پی‌ان در این‌ها خاموش می‌ماند.';

  @override
  String get trustedAdd => 'افزودن این شبکه';

  @override
  String get trustedAlready => 'این شبکه از قبل مورد اعتماد است.';

  @override
  String get trustedName => 'نام این شبکه';

  @override
  String get trustedNameHint => 'خانه';

  @override
  String get trustedNameNote => 'فقط برای اینکه در فهرست آن را بشناسید.';

  @override
  String get trustedNameEmpty => 'یک نام بنویسید.';

  @override
  String get trustedRemoveTitle => 'دیگر به این شبکه اعتماد نشود؟';

  @override
  String trustedRemoveMsg(String name) {
    return 'وقتی به $name وصل شوید وی‌پی‌ان روشن می‌شود.';
  }

  @override
  String trustedPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نقطهٔ دسترسی',
    );
    return '$_temp0';
  }

  @override
  String get warpSetupTitle => 'راه‌اندازی WARP';

  @override
  String get warpSetupTap => 'برای راه‌اندازی بزنید';

  @override
  String get warpSetupFree => 'حساب رایگان';

  @override
  String get warpSetupFreeDesc => 'همین حالا ساخته می‌شود، بدون نام و ایمیل.';

  @override
  String get warpSetupTerms => 'با ادامه، شرایط کلودفلر را می‌پذیرید.';

  @override
  String get warpSetupGo => 'می‌پذیرم و ادامه';

  @override
  String get warpWelcomeTitle => 'اتصال با WARP کلودفلر';

  @override
  String get warpWelcomeDesc =>
      'رایگان و رمزنگاری‌شده، با سرور خودتان یا بدون آن.';

  @override
  String get warpUseAlone => 'به‌تنهایی';

  @override
  String get warpUseAloneDesc => 'به سرور دیگری نیاز نیست.';

  @override
  String get warpUseAfterDesc => 'سایت‌ها کلودفلر را می‌بینند، نه سرور شما را.';

  @override
  String get warpUseBeforeDesc => 'برای شبکه‌هایی که سرورتان را مسدود می‌کنند.';

  @override
  String get warpWelcomeFree => 'ساخت حساب رایگان';

  @override
  String get warpWelcomeLicense => 'استفاده از کلید مجوز';

  @override
  String get warpReady => 'WARP آماده است و به سرورها هم اضافه شد.';

  @override
  String get warpNotListed => 'در سرورهای شما نیست';

  @override
  String get backup => 'پشتیبان';

  @override
  String get backupSave => 'پشتیبان‌گیری';

  @override
  String get backupSaveDesc => 'سرورها، قوانین، تنظیمات و آمار در یک فایل.';

  @override
  String get backupSaveGo => 'پشتیبان‌گیری';

  @override
  String get backupRestore => 'بازگردانی پشتیبان';

  @override
  String get backupRestoreDesc => 'جایگزین همه‌چیز در برنامه می‌شود.';

  @override
  String get backupChoose => 'انتخاب فایل';

  @override
  String get backupRestoreGo => 'بازگردانی';

  @override
  String get backupSaveNote =>
      'فایل گذرواژه‌ها و کلیدهای سرورهایتان را دارد، پس رمزنگاری می‌شود. گذرواژهٔ فراموش‌شده قابل بازیابی نیست. کلید مجوز WARP هم ذخیره می‌شود، ولی حسابش نه.';

  @override
  String get backupRestoreNote =>
      'سرورها، قوانین، تنظیمات و آمار شما جایگزین می‌شوند و اتصال قطع می‌شود.';

  @override
  String get backupAgain => 'تکرار گذرواژه';

  @override
  String get backupShort => 'دست‌کم ۸ نویسه وارد کنید.';

  @override
  String get backupDiffer => 'گذرواژه‌ها یکسان نیستند.';

  @override
  String get backupWrong => 'گذرواژه نادرست است یا فایل آسیب دیده.';

  @override
  String get backupNewer =>
      'این پشتیبان از نسخهٔ جدیدتری است. اول برنامه را به‌روز کنید.';

  @override
  String get backupNotOne => 'این فایل پشتیبان Split Route نیست.';

  @override
  String get backupFailed => 'انجام نشد. دوباره امتحان کنید.';

  @override
  String get whyTitle => 'چرا کار نمی‌کند؟';

  @override
  String get whyAgain => 'بررسی دوباره';

  @override
  String get whyChecking => 'در حال بررسی';

  @override
  String get whyCheckingDesc => 'چند ثانیه طول می‌کشد.';

  @override
  String get whyFound => 'مشکل پیدا شد';

  @override
  String get whyMaybe => 'نیاز به توجه';

  @override
  String get whyFine => 'همه‌چیز کار می‌کند';

  @override
  String get whyFineDesc =>
      'اگر یک سایت باز نمی‌شود، احتمالاً مشکل از همان سایت است.';

  @override
  String get whyReport => 'گزارش';

  @override
  String get whyReportDesc =>
      'نشانی‌ها، نام‌ها و کلیدها حذف شده‌اند. پیش از فرستادن آن را بخوانید.';

  @override
  String get logs => 'گزارش رویدادها';

  @override
  String get logsDesc => 'کارهایی که سرویس و این برنامه انجام داده‌اند.';

  @override
  String get logsSearch => 'جستجو در رویدادها…';

  @override
  String get logsAll => 'همه';

  @override
  String get logsWarnings => 'هشدارها و خطاها';

  @override
  String get logsErrors => 'فقط خطاها';

  @override
  String get logsApp => 'این برنامه';

  @override
  String get logsShow => 'نمایش';

  @override
  String get logsClear => 'پاک کردن صفحه';

  @override
  String get logsClearTitle => 'رویدادها پاک شوند؟';

  @override
  String get logsClearMsg =>
      'رویدادهای فعلی از همه‌ی فیلترها پاک می‌شوند. رویدادهای تازه همچنان می‌آیند.';

  @override
  String get logsClearAppMsg =>
      'پیام‌های برنامه پاک می‌شوند. رویدادهای سرویس می‌مانند.';

  @override
  String get logsClearConfirm => 'پاک کردن';

  @override
  String get logsLatest => 'رفتن به آخرین';

  @override
  String get logsLine => 'یک رویداد';

  @override
  String get logsTimes => 'زمان‌ها از شروع موتور شمرده می‌شوند.';

  @override
  String get logsNone => 'هنوز رویدادی نیست';

  @override
  String get logsNoneMsg => 'متصل شوید تا کارهای سرویس اینجا دیده شود.';

  @override
  String get logsNoneApp => 'پیامی از برنامه نیست';

  @override
  String get logsNoneAppMsg => 'مشکلات خود برنامه اینجا دیده می‌شود.';

  @override
  String get logsDown => 'سرویس پاسخ نمی‌دهد';

  @override
  String get logsDownMsg => 'وقتی سرویس اجرا شود، رویدادهایش خوانده می‌شود.';

  @override
  String get logsNoMatchMsg => 'هیچ رویدادی با جستجو یا فیلتر شما جور نیست.';

  @override
  String get logsAddresses => 'همراه با نشانی‌ها';

  @override
  String get logsAddressesDesc =>
      'سایت‌ها، برنامه‌ها و نام‌هایی که استفاده کرده‌اید هم دیده می‌شود.';

  @override
  String get logsShareDesc => 'پیش از فرستادن آن را بخوانید.';

  @override
  String get whyOk => 'سالم';

  @override
  String get whyLook => 'بررسی کنید';

  @override
  String get whyProblem => 'مشکل';

  @override
  String get whySkipped => 'بررسی نشد';

  @override
  String get whyStepService => 'سرویس پس‌زمینه';

  @override
  String get whyStepInternet => 'اینترنت';

  @override
  String get whyStepServer => 'سرور';

  @override
  String get whyStepSignIn => 'ورود';

  @override
  String get whyStepConnection => 'اتصال';

  @override
  String get whyStepWebsites => 'وب‌سایت‌ها';

  @override
  String get whyStepRules => 'قوانین مسیریابی';

  @override
  String get whySignIn => 'ورود';

  @override
  String get whyOpenServers => 'رفتن به سرورها';

  @override
  String get whyOpenWarp => 'رفتن به WARP';

  @override
  String get whyOpenAdvanced => 'رفتن به پیشرفته';

  @override
  String get whyOpenRouting => 'رفتن به مسیریابی';

  @override
  String get whyServiceDown => 'سرویس پس‌زمینه اجرا نمی‌شود.';

  @override
  String get whyServiceOld => 'سرویس پس‌زمینه باید به‌روز شود.';

  @override
  String get whyServiceError => 'سرویس پس‌زمینه پاسخ نداد. دوباره بررسی کنید.';

  @override
  String get whyBlocked =>
      'کلید قطع اضطراری تا وقتی متصل نشوید اینترنت را می‌بندد.';

  @override
  String get whyNoNetwork => 'این دستگاه به هیچ شبکه‌ای وصل نیست.';

  @override
  String get whyOffline => 'شبکهٔ شما اینترنت ندارد.';

  @override
  String get whyFiltered =>
      'شبکهٔ شما نشانی‌های رایج را می‌بندد، ولی سرورتان کار می‌کند.';

  @override
  String get whyDns => 'شبکهٔ شما نام سایت‌ها را پیدا نمی‌کند.';

  @override
  String get whyUnknown => 'شبکهٔ شما بررسی نشد.';

  @override
  String get whyNoServer => 'هیچ سروری انتخاب نشده است.';

  @override
  String get whyWarpSetup => 'WARP هنوز راه‌اندازی نشده است.';

  @override
  String get whyServerSettings => 'تنظیمات این سرور کار نمی‌کند.';

  @override
  String get whyNeedsAuth => 'این سرور نیاز به ورود دارد.';

  @override
  String get whyAuthRefused => 'سرور ورود شما را نپذیرفت.';

  @override
  String get whyNoAnswer => 'سرور شما پاسخ نمی‌دهد.';

  @override
  String get whyFailed => 'سرور پاسخ می‌دهد ولی اتصال برقرار نشد.';

  @override
  String get whyOff => 'همه‌چیز درست به نظر می‌رسد، ولی متصل نیستید.';

  @override
  String get whyWarpWaiting => 'WARP هنوز در حال اتصال است.';

  @override
  String get whyWebsites => 'متصل هستید ولی چیزی رد نمی‌شود.';

  @override
  String get whyWebsitesDns =>
      'متصل هستید ولی نام سایت‌ها پیدا نمی‌شود. تنظیمات DNS را بررسی کنید.';

  @override
  String get whyProxy =>
      'فقط برنامه‌هایی که از پروکسی استفاده می‌کنند از VPN رد می‌شوند.';

  @override
  String get whyRulesBlock =>
      'پروفایل مسیریابی شما هر چه را قانونی ندارد می‌بندد.';

  @override
  String get whyRulesDirect =>
      'پروفایل مسیریابی شما هر چه را قانونی ندارد بیرون از VPN می‌فرستد.';

  @override
  String get whyUnreachable =>
      'به سرور شما نمی‌رسیم. یا خاموش است یا شبکهٔ شما آن را می‌بندد.';

  @override
  String get whyHandshake =>
      'سرور در دسترس است ولی اتصال به آن قطع می‌شود. شاید شبکهٔ شما آن را می‌بندد.';

  @override
  String get whySubExpired => 'اشتراک این سرور منقضی شده است.';

  @override
  String get whySubData => 'حجم اشتراک این سرور تمام شده است.';

  @override
  String get whyClock =>
      'ساعت این دستگاه درست نیست و بعضی سرورها آن را نمی‌پذیرند. تاریخ و ساعت خودکار را روشن کنید.';

  @override
  String get whyPortal => 'این شبکه می‌خواهد اول در صفحهٔ خودش وارد شوید.';

  @override
  String get whyFixedTitle => 'درست شد';

  @override
  String get whyFixedDesc => 'متصل هستید و وب‌سایت‌ها باز می‌شوند.';

  @override
  String get fixTitle => 'راه‌های رفع مشکل';

  @override
  String get fixSearching => 'در حال امتحان راه‌های دیگر اتصال';

  @override
  String fixTried(int done, int total) {
    return '$done از $total';
  }

  @override
  String get fixNone =>
      'هیچ راه یا سرور دیگری پاسخ نداد. شبکهٔ دیگری مثل اینترنت موبایل را امتحان کنید.';

  @override
  String fixWorks(int ms) {
    return 'اکنون کار می‌کند، $ms میلی‌ثانیه';
  }

  @override
  String get fixReconnect => 'اتصال دوباره';

  @override
  String get fixWhole => 'تکه‌تکه نکردن دست‌دهی TLS';

  @override
  String get fixChrome => 'شبیه شدن به کروم';

  @override
  String fixServer(String server) {
    return 'استفاده از $server';
  }

  @override
  String get fixAuto => 'رفتن به خودکار';

  @override
  String get fixAutoDesc => 'شما را روی سروری که کار می‌کند نگه می‌دارد.';

  @override
  String fixProvider(String name) {
    return 'تمدید $name';
  }

  @override
  String get fixProviderDesc => 'صفحهٔ ارائه‌دهنده را باز می‌کند.';

  @override
  String fixUpdate(String name) {
    return 'به‌روزرسانی $name';
  }

  @override
  String get fixUpdateDesc => 'شاید ارائه‌دهنده نشانی‌های تازه‌ای داشته باشد.';

  @override
  String get fixDns => 'بازگشت به DNS پیش‌فرض';

  @override
  String get fixDnsDesc => 'سرورهای DNS انتخابی شما را برمی‌دارد.';

  @override
  String get fixPortal => 'باز کردن صفحهٔ ورود';

  @override
  String get fixPortalDesc =>
      'اول اتصال قطع می‌شود. پس از ورود دوباره متصل شوید.';

  @override
  String get fixApply => 'استفاده';

  @override
  String get fixOpen => 'باز کردن';

  @override
  String get warpFind => 'پیدا کردن نشانی فعال';

  @override
  String get warpFindDesc => 'برای شبکه‌هایی که WARP را می‌بندند.';

  @override
  String get warpFindGo => 'جستجو';

  @override
  String get warpFindTitle => 'پیدا کردن نشانی WARP';

  @override
  String get warpFindOffTitle => 'برای جستجو قطع شود؟';

  @override
  String get warpFindOffMsg =>
      'جستجو فقط وقتی متصل نیستید کار می‌کند. در پایان دوباره متصل می‌شوید.';

  @override
  String get warpFindOff => 'قطع اتصال و جستجو';

  @override
  String get warpFindStarting => 'در حال شروع';

  @override
  String warpFindProgress(int done, int total) {
    return '$done از $total امتحان شد';
  }

  @override
  String get warpFindFailed => 'جستجو متوقف شد. دوباره امتحان کنید.';

  @override
  String get warpFindNone =>
      'هیچ‌کدام پاسخ نداد. پروتکل دیگر را امتحان کنید یا WARP را بعد از سرور بگذارید.';

  @override
  String warpFindCount(int count) {
    return '$count نشانی کار می‌کند، سریع‌ترین در بالا.';
  }

  @override
  String get warpFindUse => 'استفاده';

  @override
  String get warpFindDone => 'WARP از نشانی جدید استفاده می‌کند.';

  @override
  String get warpRestoredFree =>
      'کلید مجوز WARP پذیرفته نشد. WARP با حساب رایگان کار می‌کند.';

  @override
  String get warpWithout => 'بدون WARP';

  @override
  String get warpNoAccount => 'هنوز حسابی نیست';

  @override
  String get warpNoAccountDesc => 'رایگان، یا با کلید مجوز.';

  @override
  String get warpSetUp => 'راه‌اندازی';

  @override
  String get warpIsServer => 'تا وقتی WARP سرور شماست، استفاده نمی‌شود.';

  @override
  String get warpAfter => 'بعد از سرور';

  @override
  String get warpBefore => 'قبل از سرور';

  @override
  String get warpOffDesc => 'سایت‌ها نشانی سرور شما را می‌بینند.';

  @override
  String get warpAfterDesc =>
      'سایت‌ها نشانی کلودفلر را می‌بینند و سرور شما فقط WARP را.';

  @override
  String get warpBeforeDesc =>
      'شبکهٔ شما فقط WARP را می‌بیند. وقتی سرورتان مسدود است شاید کمک کند.';

  @override
  String get warpConnection => 'اتصال';

  @override
  String get warpAfterNote =>
      'قانون‌هایی که سرور مشخصی دارند از WARP رد نمی‌شوند. کمی تأخیر اضافه می‌شود.';

  @override
  String get warpBeforeNote =>
      'اگر وصل نشد، پروتکل، پورت یا نام سرور دیگری را امتحان کنید.';

  @override
  String get protocol => 'پروتکل';

  @override
  String get warpProtocolAfter =>
      'HTTP/2 با هر سروری کار می‌کند؛ بقیه UDP لازم دارند.';

  @override
  String get warpProtocolBefore =>
      'HTTP/2 از TCP استفاده می‌کند و بقیه از UDP.';

  @override
  String get warpAddress => 'نشانی کلودفلر';

  @override
  String get warpAddressDesc => 'نشانی دیگری، اگر این یکی مسدود است.';

  @override
  String get warpAddressNote => 'برای نشانی معمول خالی بگذارید.';

  @override
  String get warpAddressError => 'یک نشانی IP بدون پورت وارد کنید.';

  @override
  String get warpPort => 'پورت';

  @override
  String get warpName => 'نام سرور';

  @override
  String get warpNameDesc => 'آنچه فیلتر به‌عنوان مقصد می‌بیند.';

  @override
  String get warpNameNote => 'برای نام معمول خالی بگذارید.';

  @override
  String get warpNameError => 'یک نام میزبان مثل www.example.com وارد کنید.';

  @override
  String get warpAccount => 'حساب';

  @override
  String get warpFree => 'حساب رایگان';

  @override
  String get warpRenew => 'حساب جدید';

  @override
  String get warpRenewTitle => 'حساب WARP جدیدی ساخته شود؟';

  @override
  String get warpRenewMsg => 'جای حساب این دستگاه را می‌گیرد.';

  @override
  String get warpRenewDone => 'حساب جدید ساخته شد';

  @override
  String get warpLicense => 'کلید مجوز';

  @override
  String get warpLicenseDesc => 'دریافت WARP+‎ با کلیدی از برنامهٔ کلودفلر';

  @override
  String get warpLicenseAdd => 'افزودن کلید مجوز';

  @override
  String get warpLicenseNote => 'از برنامهٔ 1.1.1.1 کلودفلر که WARP+‎ دارید.';

  @override
  String get warpLicenseError => 'کلید به شکل xxxxxxxx-xxxxxxxx-xxxxxxxx است.';

  @override
  String get warpLicenseRemove => 'حذف مجوز';

  @override
  String get warpLicenseRemoveTitle => 'کلید مجوز حذف شود؟';

  @override
  String get warpLicenseRemoveMsg =>
      'WARP به حساب رایگان برمی‌گردد. کلید در جاهای دیگر کار می‌کند.';

  @override
  String get warpLicenseRemoved => 'کلید مجوز حذف شد';

  @override
  String get warpData => 'دادهٔ WARP+‎';

  @override
  String get warpDataUnlimited => 'نامحدود';

  @override
  String get warpDataUsed => 'مصرف‌شده';

  @override
  String warpCreatedOn(String date) {
    return 'ساخته‌شده در $date';
  }

  @override
  String warpDeviceCount(int count) {
    return '$count دستگاه';
  }

  @override
  String get warpRenewDesc => 'جایگزین حساب این دستگاه می‌شود';

  @override
  String warpLicenseEnding(String end) {
    return 'با پایان $end';
  }

  @override
  String get warpLicenseDone => 'کلید مجوز اضافه شد';

  @override
  String get warpLicenseRefused => 'کلودفلر این کلید مجوز را نپذیرفت.';

  @override
  String get warpAccountGone =>
      'کلودفلر دیگر این حساب را نمی‌شناسد. حساب جدیدی بسازید.';

  @override
  String get warpUnreachable =>
      'کلودفلر در دسترس نبود. اگر VPN خاموش است، روشنش کنید و دوباره امتحان کنید.';

  @override
  String get warpTerms => 'شرایط استفاده';

  @override
  String get warpPrivacy => 'سیاست حریم خصوصی';

  @override
  String get warpOldService =>
      'WARP به سرویس جدیدتری نیاز دارد. از تنظیمات > پیشرفته به‌روزش کنید.';

  @override
  String get warpDevice => 'این دستگاه';

  @override
  String get warpServerNode => 'سرور';

  @override
  String get warpInternet => 'اینترنت';

  @override
  String warpDefault(String value) {
    return 'پیش‌فرض ($value)';
  }

  @override
  String get pause => 'مکث';

  @override
  String pauseFor(String time) {
    return 'مکث به مدت $time';
  }

  @override
  String get resume => 'ادامه اتصال';

  @override
  String get stayOff => 'قطع بماند';

  @override
  String get homePaused => 'مکث شده';

  @override
  String pausedFor(String time) {
    return 'مکث شده - $time';
  }

  @override
  String get stopTitle => 'مکث یا قطع اتصال؟';

  @override
  String get stopMsg => 'در این مدت ترافیک از اتصال عادی شما می‌گذرد.';

  @override
  String get pauseFailedTap => 'مکث تمام شد. برای اتصال برنامه را باز کنید.';

  @override
  String get proxyPasswordRule =>
      '۸ تا ۶۴ حرف انگلیسی، رقم یا نماد، به‌جز : @ /';

  @override
  String get showPassword => 'نمایش گذرواژه';

  @override
  String get hidePassword => 'پنهان کردن گذرواژه';

  @override
  String get trayModeTun => 'حالت اتصال: TUN';

  @override
  String get trayModeProxy => 'حالت اتصال: پروکسی';

  @override
  String trayProfileOf(String name) {
    return 'پروفایل مسیریابی: $name';
  }

  @override
  String get killSwitchWhen => 'زمان مسدودسازی';

  @override
  String get killSwitchDrops => 'اگر اتصال قطع شود';

  @override
  String get killSwitchDropsDesc => 'نه وقتی خودتان قطع کنید.';

  @override
  String get killSwitchAlways => 'هر زمان که VPN خاموش است';

  @override
  String get killSwitchAlwaysDesc => 'حتی وقتی خودتان قطع کنید.';

  @override
  String get killSwitchProxyNote => 'در حالت پروکسی کار نمی‌کند';

  @override
  String get killSwitchTileDrops => 'هنگام قطع ناگهانی';

  @override
  String get killSwitchTileAlways => 'همیشه';

  @override
  String get pillBlocked => 'اینترنت مسدود است';

  @override
  String get stopBlockedMsg =>
      'در این مدت کلید قطع اضطراری اینترنت را مسدود می‌کند.';

  @override
  String get quitBlockedMsg =>
      'اگر خاموشش کنید، کلید قطع اضطراری اینترنت را مسدود نگه می‌دارد.';

  @override
  String get confirmKillSwitchAlwaysMsg =>
      'هر زمان که VPN خاموش باشد یا قطع شود، ترافیک بدون محافظت خارج می‌شود.';

  @override
  String get serviceUpdatePassword =>
      'این نسخهٔ برنامه به آن نیاز دارد. در صورت درخواست، گذرواژه را وارد کنید.';

  @override
  String get serviceBlocking => 'تا برگشت اتصال، ترافیک مسدود است.';

  @override
  String get controlTitle => 'دستیارها و خط فرمان';

  @override
  String get moreControlHint => 'کنترل برنامه با هوش مصنوعی و اسکریپت';

  @override
  String get controlHero => 'VPN را به هوش مصنوعی بسپارید';

  @override
  String get controlHeroText =>
      'با زبان خودتان بگویید چه می‌خواهید. دستیار قانون‌ها را اضافه می‌کند، سرور را انتخاب می‌کند و تنظیمات را تغییر می‌دهد، و پیش از هر کار پرخطر از شما می‌پرسد.';

  @override
  String get controlSwitchHint =>
      'به دستیارهای هوش مصنوعی و خط فرمان اجازه می‌دهد از برنامه استفاده کنند.';

  @override
  String get controlSwitchOn =>
      'دستیارهای هوش مصنوعی و خط فرمان حالا می‌توانند از برنامه استفاده کنند.';

  @override
  String get controlStateOn => 'آمادهٔ دستیارها';

  @override
  String get controlStateFailed => 'راه‌اندازی نشد';

  @override
  String get controlSwitch => 'سرور MCP';

  @override
  String controlFailed(String why) {
    return 'راه‌اندازی نشد: $why';
  }

  @override
  String get controlChatAllowed => 'شما اجازه دادید';

  @override
  String get controlChatDone => 'انجام شد. بانک شما حالا از بیرون VPN می‌رود.';

  @override
  String get controlSetUp => 'راه‌اندازی';

  @override
  String get controlSetUpHint =>
      'یک دقیقه طول می‌کشد و با هر دستیاری که MCP را می‌شناسد کار می‌کند.';

  @override
  String get controlAgent1 => 'Claude Code';

  @override
  String get controlAgent2 => 'Codex';

  @override
  String get controlAgent3 => 'Cursor';

  @override
  String get controlAgentOther => 'دیگر';

  @override
  String controlAgent1Command(String program) {
    return 'claude mcp add --scope user splitroute -- $program mcp';
  }

  @override
  String controlAgent2Command(String program) {
    return 'codex mcp add splitroute -- $program mcp';
  }

  @override
  String get controlAgent3File => '~/.cursor/mcp.json';

  @override
  String get controlStepOn => 'سرور MCP را در بالای صفحه روشن کنید.';

  @override
  String get controlStepRun => 'این را در ترمینال اجرا کنید:';

  @override
  String controlStepFile(String file) {
    return 'این را به ⁦$file⁩ اضافه کنید:';
  }

  @override
  String get controlStepConfig => 'این را به تنظیمات MCP دستیارتان اضافه کنید:';

  @override
  String get controlStepAsk => 'یک گفت‌وگوی تازه شروع کنید و چیزی بخواهید.';

  @override
  String get controlTry => 'این‌ها را امتحان کنید';

  @override
  String get controlTryHint => 'برای کپی، روی یکی کلیک کنید.';

  @override
  String get controlPrompt1 => 'سایت بانکم را از بیرون VPN بفرست.';

  @override
  String get controlPrompt2 => 'سرورهایم را تست کن و سریع‌ترین را انتخاب کن.';

  @override
  String get controlPrompt3 =>
      'تبلیغات و ردیاب‌ها را در همهٔ برنامه‌ها مسدود کن.';

  @override
  String get controlPrompt4 => 'VPN وصل نمی‌شود. علتش را پیدا و درستش کن.';

  @override
  String get controlTerminal => 'یا خودتان بنویسید';

  @override
  String get controlTerminalHint =>
      'همان کارها به شکل دستور، برای ترمینال و اسکریپت‌های شما.';

  @override
  String get controlPath =>
      'این را یک بار اجرا کنید تا دستور در همهٔ ترمینال‌ها باشد:';

  @override
  String get controlCmdConnect => 'اتصال';

  @override
  String get controlCmdSub => 'افزودن اشتراک';

  @override
  String get controlCmdRule => 'فرستادن یک سایت از بیرون VPN';

  @override
  String get controlCmdRoute => 'دیدن مسیر یک سایت';

  @override
  String get controlCmdSet => 'تغییر یک تنظیم';

  @override
  String get controlCmdHelp => 'دیدن همهٔ دستورها';

  @override
  String get controlSafety => 'اختیار با شماست';

  @override
  String get controlSafetyHint => 'کارهای برنامه‌های دیگر محدودیت دارد.';

  @override
  String get controlAskTitle => 'کارهای پرخطر از شما می‌پرسند';

  @override
  String get controlAskText =>
      'قطع اتصال، تغییر سرور، حذف و خاموش کردن محافظت، منتظر پاسخ شما می‌مانند: در خود دستیار یا ترمینال اگر بتواند بپرسد، وگرنه همین‌جا.';

  @override
  String get controlUndoTitle => 'اشتباه‌ها خودشان برمی‌گردند';

  @override
  String get controlUndoText =>
      'آنچه تأیید کنید می‌ماند. اگر دستیار بدون پرسیدن مسیر ترافیک را تغییر دهد و ارتباطش قطع شود، تغییر پس از یک دقیقه برمی‌گردد.';

  @override
  String get controlSecretTitle => 'رازها هرگز نشان داده نمی‌شوند';

  @override
  String get controlSecretText =>
      'گذرواژه‌ها، کلیدها و نشانی اشتراک‌ها خواندنی نیستند و فقط می‌توان آن‌ها را عوض کرد.';

  @override
  String get controlLocalTitle => 'فقط روی همین مک';

  @override
  String get controlLocalText =>
      'چیزی به شبکه باز نمی‌شود. ولی تا وقتی روشن است، هر برنامه‌ای که روی این مک اجرا کنید می‌تواند از آن استفاده کند.';

  @override
  String get controlPrivate => 'فعالیت خصوصی';

  @override
  String get controlPrivateHint =>
      'دستیارها اتصال‌ها، مصرف و گزارش‌ها را بخوانند. این‌ها سایت‌هایی را که می‌بینید نشان می‌دهند و ممکن است برای ارائه‌دهندهٔ دستیار فرستاده شوند.';

  @override
  String askFrom(String client) {
    return '«$client» می‌خواهد این کار را انجام دهد.';
  }

  @override
  String get askFromCli => 'خط فرمان می‌خواهد این کار را انجام دهد.';

  @override
  String get askForGood => 'این کار برگشت‌پذیر نیست.';

  @override
  String get askAllow => 'اجازه می‌دهم';

  @override
  String get askDeny => 'اجازه نمی‌دهم';

  @override
  String askAuto(String name) {
    return 'انتخاب خودکار در «$name» روشن شود؟';
  }

  @override
  String askDefaultRoute(String name) {
    return 'بقیهٔ ترافیک با «$name» برود؟';
  }

  @override
  String askAddRule(String name) {
    return 'قانون «$name» اضافه شود؟';
  }

  @override
  String askChangeRule(String name) {
    return 'قانون «$name» تغییر کند؟';
  }

  @override
  String askRemove(String name) {
    return '«$name» حذف شود؟';
  }

  @override
  String askAddSubscription(String name) {
    return 'اشتراکی از $name اضافه شود؟';
  }

  @override
  String askChange(String name) {
    return '«$name» تغییر کند؟';
  }

  @override
  String askRemoveServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور حذف شود؟',
    );
    return '$_temp0';
  }

  @override
  String askSignInSave(String name) {
    return 'اطلاعات ورود «$name» ذخیره شود؟';
  }

  @override
  String get askSettings => 'این تنظیمات تغییر کنند؟';

  @override
  String get askWarp => 'Cloudflare WARP تغییر کند؟';

  @override
  String get askServiceInstall => 'سرویس نصب شود؟';

  @override
  String get askServiceRestart => 'سرویس دوباره راه‌اندازی شود؟';

  @override
  String get askServiceUninstall => 'سرویس حذف شود؟';

  @override
  String askAppUpdate(String name) {
    return 'نسخهٔ $name نصب شود؟';
  }

  @override
  String get askResetStatistics => 'همهٔ آمار پاک شود؟';

  @override
  String askCloseConnections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اتصال بسته شود؟',
    );
    return '$_temp0';
  }

  @override
  String get ruleNext => 'بعدی';

  @override
  String get ruleQuickProxy => 'فهرست پراکسی من';

  @override
  String get ruleNewDirect => 'فهرست مستقیم تازه';

  @override
  String get ruleNewBlock => 'فهرست مسدود تازه';

  @override
  String get ruleNewProxy => 'فهرست پراکسی تازه';

  @override
  String get ruleNewNamed => 'قانون تازه…';

  @override
  String get ruleNewNamedHelp => 'نام دلخواه یا یک سرور مشخص';

  @override
  String get ruleNewTitle => 'قانون تازه';

  @override
  String get ruleActiveServer => 'سرور فعال';

  @override
  String get ruleServer => 'سرور';

  @override
  String get ruleThen => 'چه اتفاقی بیفتد';

  @override
  String get ruleSites => 'سایت‌ها و آدرس‌ها';

  @override
  String get ruleSitesHelp =>
      'سایت، لینک یا آدرس IP را بنویسید یا بچسبانید. می‌توانید چند مورد را با هم اضافه کنید.';

  @override
  String get ruleSitesNone => 'دست‌کم یک سایت یا آدرس اضافه کنید.';

  @override
  String ruleSitesRefused(String what) {
    return 'سایت یا آدرس IP نیست: $what. مانند example.com یا 203.0.113.7 بنویسید.';
  }

  @override
  String get ruleMatchRange => 'همهٔ آدرس‌های این بازه';

  @override
  String ruleShowAll(int count) {
    return 'نمایش همهٔ $count مورد';
  }

  @override
  String get ruleCombine => 'ترکیب فیلدها';

  @override
  String get ruleAnyField => 'هر کدام';

  @override
  String get ruleEveryField => 'همه با هم';

  @override
  String get ruleEveryWarning =>
      'در این قانون همهٔ فیلدها باید هم‌زمان منطبق باشند، پس تقریباً هیچ‌وقت اثر نمی‌کند. برای فهرست سایت‌ها «هر کدام» را انتخاب کنید.';

  @override
  String get ruleSetIsSite =>
      'این یک وب‌سایت است، نه فایل rule-set. آن را به‌عنوان دامنه اضافه کنید.';

  @override
  String get ruleSetMove => 'انتقال به دامنه‌ها';

  @override
  String get threatsTitle => 'محافظت در برابر تهدید';

  @override
  String get moreThreatsHint => 'مسدود کردن بدافزار و فیشینگ شناخته‌شده';

  @override
  String get threatsPageDesc =>
      'تا وقتی VPN روشن است، سایت‌های شناخته‌شدهٔ بدافزار، فیشینگ و استخراج رمزارز را مسدود می‌کند. آنتی‌ویروس نیست: فایل‌ها را بررسی یا حذف نمی‌کند.';

  @override
  String get threatsBlock => 'مسدود کردن تهدیدهای شناخته‌شده';

  @override
  String get threatsNoLists =>
      'هنوز مسدود نمی‌کند: فهرست‌های آن دانلود نشده‌اند.';

  @override
  String threatsDownloading(String percent) {
    return 'در حال دانلود فهرست‌ها… $percent';
  }

  @override
  String get threatsRetrying => 'دانلود ناموفق بود. خودکار دوباره تلاش می‌شود.';

  @override
  String get leakWatch => 'بررسی خودکار نشت';

  @override
  String get leakWatchDesc =>
      'پس از اتصال، با تغییر سرور و هر ساعت. اگر چیزی نشت کند به شما گفته می‌شود. هر بررسی از سایت‌هایی می‌پرسد که در «دربارهٔ این آزمایش» آمده‌اند.';

  @override
  String get threatsNotify => 'اعلان دربارهٔ برنامه‌ها';

  @override
  String get threatsNotifyDesc =>
      'وقتی برنامه‌ای غیر از مرورگر بخواهد به یک تهدید وصل شود';

  @override
  String get threatsBlocked => 'مسدودشده در ۳۰ روز گذشته';

  @override
  String get threatsNone => 'در ۳۰ روز گذشته تهدیدی مسدود نشده است.';

  @override
  String get threatsClearMsg => 'همهٔ تهدیدهای این فهرست حذف می‌شوند.';

  @override
  String get threatAlertTitle => 'تهدید مسدود شد';

  @override
  String threatAlert(String app, String site) {
    return 'اتصال $app به $site که تهدیدی شناخته‌شده است مسدود شد.';
  }

  @override
  String threatAlertUnknown(String site) {
    return 'اتصال یک برنامه به $site که تهدیدی شناخته‌شده است مسدود شد.';
  }

  @override
  String threatAlertMany(int n) {
    return 'اتصال $n برنامه به تهدیدهای شناخته‌شده مسدود شد.';
  }

  @override
  String threatToast(String site) {
    return '$site مسدود شد؛ تهدیدی شناخته‌شده است.';
  }

  @override
  String get threatUnknownApp => 'برنامهٔ ناشناس';

  @override
  String threatAttempts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تلاش',
    );
    return '$_temp0';
  }

  @override
  String get threatSignedBy => 'امضاکننده';

  @override
  String get threatUnsigned => 'سازندهٔ تأییدشده ندارد';

  @override
  String get threatChecking => 'در حال بررسی…';

  @override
  String get threatShowFile => 'نمایش در Finder';

  @override
  String get threatAllow => 'اجازه به این سایت…';

  @override
  String get threatAdviceProgram =>
      'اگر این برنامه را نمی‌شناسید، آن را ببندید، حذف کنید و دستگاه را با یک آنتی‌ویروس بررسی کنید.';

  @override
  String get threatAdviceBrowser =>
      'به احتمال زیاد پیوند یا تبلیغی در یک صفحهٔ وب بوده است. صفحه را ببندید و در آن گذرواژه وارد نکنید.';

  @override
  String get riskBadge => 'ناامن';

  @override
  String get riskTitle => 'این سرور امن نیست';

  @override
  String get riskIdentity =>
      'بررسی نمی‌شود که این واقعاً سرور شماست. کسی در میانهٔ راه می‌تواند خود را جای آن بگذارد و ترافیک شما را بخواند یا تغییر دهد.';

  @override
  String get riskPlain =>
      'ترافیک شما تا سرور رمزنگاری نمی‌شود. هر کسی در میانهٔ راه می‌تواند ببیند چه سایت‌هایی باز می‌کنید و هرچه را خود سایت‌ها رمزنگاری نکنند بخواند.';

  @override
  String get riskWeak =>
      'رمزنگاری آن قدیمی و ضعیف است. کسی در میانهٔ راه شاید بتواند ترافیک شما را بخواند یا تغییر دهد.';

  @override
  String get riskAdvice =>
      'اگر سرور دیگری دارید از آن استفاده کنید، یا از ارائه‌دهنده سروری امن بخواهید.';

  @override
  String get riskAskTitle => 'از سرور ناامن استفاده شود؟';

  @override
  String riskAskAuto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور که حالت خودکار می‌تواند به کار ببرد امن نیستند:',
      one: '۱ سرور که حالت خودکار می‌تواند به کار ببرد امن نیست:',
    );
    return '$_temp0';
  }

  @override
  String get riskAskYes => 'استفاده شود';

  @override
  String get riskAskTap => 'برای پاسخ بزنید';

  @override
  String get whyUnsafe => 'سرور امن نیست. به پرسش داخل برنامه پاسخ دهید.';

  @override
  String get subPlainTitle => 'این اشتراک امن نیست';

  @override
  String get subPlainDesc =>
      'نشانی آن با http شروع می‌شود و رمزنگاری نشده است. کسی در میانهٔ راه می‌تواند سرورهای شما را ببیند یا عوض کند. از ارائه‌دهنده نشانی‌ای بخواهید که با https شروع شود.';

  @override
  String get secTitle => 'بررسی امنیت';

  @override
  String get moreSecHint => 'چه چیزی می‌تواند امن‌تر باشد';

  @override
  String secCount(int count) {
    return '$count مورد';
  }

  @override
  String get secGood => 'خوب';

  @override
  String get secAttention => 'نیازمند توجه';

  @override
  String get secTips => 'می‌تواند امن‌تر باشد';

  @override
  String get secFine => 'درست است';

  @override
  String get secNoProblems => 'مشکلی پیدا نشد';

  @override
  String get secTurnOn => 'روشن کردن';

  @override
  String get secShow => 'نمایش';

  @override
  String get secUpdate => 'به‌روزرسانی';

  @override
  String get secServers => 'سرورها';

  @override
  String secServersBad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور امن نیستند.',
      one: '۱ سرور امن نیست.',
    );
    return '$_temp0';
  }

  @override
  String get secSubs => 'نشانی اشتراک‌ها';

  @override
  String secSubsBad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشتراک بدون رمزنگاری دریافت می‌شوند.',
      one: '۱ اشتراک بدون رمزنگاری دریافت می‌شود.',
    );
    return '$_temp0';
  }

  @override
  String get secService => 'نسخهٔ سرویس';

  @override
  String get secServiceBad =>
      'سرویس همان نسخه‌ای نیست که همراه این برنامه آمده است.';

  @override
  String get secApp => 'نسخهٔ برنامه';

  @override
  String get secAppBad => 'نسخهٔ تازه‌تری آماده است.';

  @override
  String get secProxy => 'ورود پراکسی اشتراکی';

  @override
  String get secProxyBad =>
      'هر کسی در شبکهٔ شما می‌تواند بدون گذرواژه از پراکسی شما استفاده کند.';

  @override
  String get secKillBad => 'اگر VPN قطع شود، ترافیک شما بدون آن خارج می‌شود.';

  @override
  String get secThreatsBad =>
      'سایت‌های شناخته‌شدهٔ بدافزار و فیشینگ مسدود نمی‌شوند.';

  @override
  String get secStunBad =>
      'سایت‌ها می‌توانند نشانی واقعی شما را از راه WebRTC ببینند. مسدود کردن آن ممکن است تماس‌های داخل مرورگر را از کار بیندازد.';

  @override
  String get secIpv6Bad =>
      'در شبکه‌ای که IPv6 دارد، ترافیک می‌تواند VPN را دور بزند.';

  @override
  String get ownerTitle => 'تأیید کنید که خودتان هستید';

  @override
  String get ownerDetail =>
      'آنچه هم‌رسانی یا صادر می‌کنید دسترسی به سرورهایتان را می‌دهد.';

  @override
  String get ownerReason => 'سرورهایتان را هم‌رسانی یا صادر کند';

  @override
  String get ownerFailed => 'تأیید نشد که خودتان هستید.';
}
