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
  String get dontAskAgain => 'دیگر نپرس';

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
      'یک لینک اشتراک یا آدرس اشتراک را جای‌گذاری کنید، یا پروفایل OpenVPN را وارد کنید. سپس متصل شوید.';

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
      'سرورهایی که خودتان اضافه کرده‌اید همراه با تنظیماتشان حذف می‌شوند. سرورهای اشتراک‌ها تغییری نمی‌کنند.';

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
  String get ruleAddCustom => 'افزودن دستی';

  @override
  String get ruleAddCustomHelp => 'ساخت قانون با دامنه، آدرس، پورت یا برنامه.';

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
  String get routeTestOff =>
      'VPN خاموش است، پس آدرس این نام جست‌وجو نشد و قوانین دارای آدرس IP بررسی نشدند.';

  @override
  String get routeTestNoAddress =>
      'این نام در DNS هیچ آدرس IP ندارد، پس چیزی برای اتصال نیست. املای آن را بررسی کنید یا یک زیردامنه را امتحان کنید.';

  @override
  String get routeTestLookupFailed =>
      'DNS برای این نام پاسخی نداد، پس قوانین دارای آدرس IP بررسی نشدند.';

  @override
  String routeTestDecided(String rule, String action) {
    return 'تصمیم با «$rule»: $action';
  }

  @override
  String routeTestBypass(String server) {
    return 'مستقیم: پروفایل «$server» این آدرس را از بیرون VPN می‌فرستد';
  }

  @override
  String routeTestNoMatch(String action) {
    return 'هیچ قانونی مطابقت ندارد. مسیر پیش‌فرض: $action';
  }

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
  String get killSwitchDesc => 'با قطع اتصال، همه ترافیک را مسدود می‌کند';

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
  String get confirmations => 'تأییدها';

  @override
  String get confirmDisconnectRow => 'پیش از قطع اتصال';

  @override
  String get confirmKillSwitchRow => 'پیش از خاموش کردن کلید قطع اضطراری';

  @override
  String get confirmProfileRow => 'پیش از تغییر پروفایل مسیریابی';

  @override
  String get quitAction => 'هنگام خروج در حالت اتصال';

  @override
  String get quitAsk => 'بپرس';

  @override
  String get quitKeep => 'متصل بماند';

  @override
  String get quitDisconnect => 'قطع شود';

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
  String get serverOptionsNote =>
      'تنظیمات سرور به همان شکلی که موتور می‌خواند. سرویس هر چیزی را که فایل بخواند رد می‌کند.';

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
      'اگر این‌ها را پر کنید، در فضای امن این دستگاه ذخیره می‌شوند. اگر خالی بگذارید، هر بار هنگام اتصال پرسیده می‌شوند.';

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
  String get signInNote =>
      'برای اتصال استفاده می‌شود. دوباره نشان داده نمی‌شود و فقط به سرویس فرستاده می‌شود.';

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
  String updateReady(String version) {
    return 'نسخه $version آماده نصب است';
  }

  @override
  String get latencyConnectToTest => 'برای آزمون متصل شوید';

  @override
  String get warnings => 'هشدارها';

  @override
  String get killSwitchRowTitle => 'مسدود کردن ترافیک در صورت قطع اتصال';

  @override
  String get killSwitchRowDesc =>
      'اگر سرور قطع شود، به جای استفاده از اتصال عادی شما شبکه را مسدود می‌کند.';

  @override
  String get killSwitchLanDesc => 'چاپگرها و مسیریاب شما در دسترس می‌مانند.';

  @override
  String get killSwitchNote =>
      'پس از راه‌اندازی مجدد تا زمان اتصال فعال می‌ماند. برنامه‌هایی که با دسترسی root اجرا می‌شوند می‌توانند آن را دور بزنند.';

  @override
  String get killSwitchStopTitle =>
      'اتصال قطع شود و کلید قطع اضطراری برداشته شود؟';

  @override
  String get killSwitchStopMsg =>
      'کلید قطع اضطراری روشن است. با قطع اتصال، مسدودسازی آن هم تا اتصال بعدی برداشته می‌شود و ترافیک شما از اتصال عادی عبور می‌کند.';

  @override
  String get killSwitchNoteAndroid =>
      'تا وصل‌شدن دوبارهٔ برنامه شبکه را مسدود نگه می‌دارد. اگر اندروید برنامه را ببندد، فقط «VPN همیشه روشن» با «مسدود کردن اتصال‌های بدون VPN» مسدودسازی را حفظ می‌کند.';

  @override
  String get systemVpnTitle => 'تنظیمات VPN سیستم';

  @override
  String get systemVpnDescOff =>
      '«VPN همیشه روشن» و «مسدود کردن اتصال‌های بدون VPN» را روشن کنید تا اگر اندروید برنامه را بست هم مسدودسازی بماند.';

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
      'بسته‌های اول TLS را تقسیم می‌کند تا فیلترِ خواننده نام سرور آن را نبیند. برای vless، vmess و trojan.';

  @override
  String get tlsRecordFragment => 'تکه‌تکه کردن رکوردهای TLS';

  @override
  String get tlsRecordFragmentDesc =>
      'دست‌دهی را به چند رکورد TLS تقسیم می‌کند. همراه گزینهٔ بالا یا به تنهایی امتحان کنید.';

  @override
  String get proxySection => 'حالت پروکسی';

  @override
  String get proxyMode => 'پروکسی محلی به جای VPN';

  @override
  String get proxyModeDesc =>
      'به جای VPN، یک پروکسی SOCKS و HTTP روی این دستگاه اجرا می‌کند. برنامه‌ای را به آن وصل کنید تا از سرور استفاده کند.';

  @override
  String get proxyAddress => 'نشانی';

  @override
  String proxyAddressLan(int port) {
    return 'همه نشانی‌ها، درگاه $port';
  }

  @override
  String get proxyPort => 'درگاه';

  @override
  String get proxyPortError => 'درگاهی از ۱۰۲۴ تا ۶۵۵۳۵ وارد کنید.';

  @override
  String get proxyLan => 'اشتراک در شبکه محلی';

  @override
  String get proxyLanDesc =>
      'دستگاه‌های دیگر این شبکه می‌توانند از پروکسی استفاده کنند. به اطلاعات ورود نیاز دارند.';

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
      'اندروید ممکن است برنامه را در پس‌زمینه ببندد. «همه برنامه‌ها»، Split Route و سپس «بهینه نشود» را بزنید.';

  @override
  String get linkAddSubscriptionTitle => 'این اشتراک اضافه شود؟';

  @override
  String linkAddSubscriptionMsg(String host) {
    return 'یک پیوند می‌خواهد اشتراکی از $host اضافه کند. فقط اگر به مبدأ پیوند اعتماد دارید اضافه کنید.';
  }

  @override
  String linkNameLine(String name) {
    return 'نام: $name';
  }

  @override
  String get linkAddServersTitle => 'سرورهای این پیوند اضافه شوند؟';

  @override
  String get linkAddServersMsg =>
      'یک پیوند می‌خواهد سرورهایی اضافه کند. فقط اگر به مبدأ پیوند اعتماد دارید اضافه کنید.';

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
  String get lastAttempt => 'آخرین تلاش برای به‌روزرسانی';

  @override
  String get nextAttempt => 'تلاش بعدی برای به‌روزرسانی';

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
      'تونل برای یافتن نام‌ها از این سرورها می‌پرسد. به ترتیب امتحان می‌شوند: اگر یکی خطا بدهد یا کند باشد، بعدی.';

  @override
  String get dnsValueNote =>
      'یک نشانی IP، یا نشانی‌ای مانند https://dns.example.com/dns-query (udp، tcp، tls، https یا quic). TLS، HTTPS و QUIC گواهی برای آن لازم دارند.';

  @override
  String get dnsValueError =>
      'نشانی‌ای مانند 1.1.1.1 یا https://dns.example.com/dns-query وارد کنید.';

  @override
  String mtuChoice(String value) {
    return 'MTU: $value';
  }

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
  String serviceUpdateDesc(String app, String service) {
    return 'سرویس $service، برنامه $app.';
  }

  @override
  String get serviceRestartTitle => 'راه‌اندازی مجدد سرویس';

  @override
  String get serviceRestartDesc =>
      'اتصال خودش برمی‌گردد. برای خاموش کردن سرویس، حذف نصب را به کار ببرید.';

  @override
  String get serviceUninstallTitle => 'حذف نصب سرویس';

  @override
  String get serviceUninstallDesc => 'سرویس را متوقف می‌کند. تنظیمات می‌مانند.';

  @override
  String get serviceUnavailableNote =>
      'سرویس Splitroute اجرا نمی‌شود، پس اتصال و مسیریابی غیرفعال است. آن را در پایین نصب کنید.';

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
      '«بدون اقدام» قاعده را نگه می‌دارد ولی اعمال نمی‌کند. «مستقیم» از همه سرورها می‌گذرد. «مسدود» ترافیک را رها می‌کند. «سرور فعال» آن را از سروری که به آن وصلید می‌فرستد. تغییرها بلافاصله اعمال می‌شوند.';

  @override
  String get noFileChosen => 'فایلی انتخاب نشده';

  @override
  String get importBtn => 'وارد کردن';

  @override
  String get ruleFileNote =>
      'یک فایل متنی از نام‌ها و نشانی‌ها، یا یک rule-set مربوط به sing-box (‎.srs یا JSON آن). تا ۱۶ مگابایت.';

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
  String get ruleLogic => 'منطق';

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
      'موتور می‌یابد هر اتصال از کدام برنامه می‌آید، که برای هر اتصال کمی هزینه دارد. فقط وقتی قاعده‌ای برنامه‌ها را نام ببرد این کار را می‌کند.';

  @override
  String get ruleOneValuePerLine =>
      'هر خط یک مقدار. سرویس هنگام ذخیره همه مقدارها را بررسی می‌کند.';

  @override
  String get ruleTrafficNote =>
      'اینها به خود ترافیک نگاه می‌کنند نه مقصد آن، پس موتور برای تصمیم شروع هر اتصال را می‌خواند. قاعده‌ای که فقط اینها را داشته باشد فایل فهرست ندارد.';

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
  String get fApplicationsHint =>
      'هر چه این برنامه‌ها بفرستند، با هر نشانی. مسیر کامل، هر خط یکی.';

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
  String get killSwitchArmed => 'فعال: ترافیک بیرون از اتصال مسدود است.';

  @override
  String get killSwitchNotArmed => 'فعال نیست.';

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
  String get tabConnection => 'اتصال';

  @override
  String get tabTransport => 'انتقال';

  @override
  String get tabSecurity => 'امنیت';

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
      'در هر به‌روزرسانی روی همه سرورها اعمال می‌شود، جایی که پروتکل آن این تنظیم را دارد. «پیش‌فرض» آنچه ارائه‌دهنده فرستاده را می‌گذارد. پذیرفتن گواهی ناامن به هر کسی در مسیر اجازه می‌دهد ترافیک را بخواند.';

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
      'پروفایل‌های OpenVPN از DNSهایی که سرورشان می‌فرستد استفاده می‌کنند. خاموش: همیشه DNSهای بالا.';

  @override
  String get fakeIpRange => 'محدودهٔ Fake IP';

  @override
  String fakeIpRangeDefault(String range) {
    return '$range (پیش‌فرض)';
  }

  @override
  String get fakeIpRangeNote =>
      'یک محدودهٔ IPv4 مانند 198.18.0.0/15 (پیشوند /8 تا /16) که هیچ‌کدام از شبکه‌های شما از آن استفاده نمی‌کند.';

  @override
  String get fakeIpRangeError =>
      'محدوده‌ای نیست که سرویس بپذیرد (یک CIDR نسخهٔ ۴ از /8 تا /16، بدون بیت میزبان، خارج از محدوده‌های خصوصی).';

  @override
  String get fakeIp => 'Fake IP';

  @override
  String get fakeIpDesc =>
      'برای نام‌های تونل بی‌درنگ نشانی جعلی برمی‌گرداند تا اتصال‌ها زودتر شروع شوند. تا وقتی قانونی آدرس IP دارد، مانند قانون کشور، نام‌هایی که در هیچ قانونی نیستند باز هم اول جست‌وجو می‌شوند.';

  @override
  String get latencyJustNow => 'همین الان';

  @override
  String latencyMinutesAgo(int n) {
    return '$n دقیقه پیش';
  }

  @override
  String latencyHoursAgo(int n) {
    return '$n ساعت پیش';
  }

  @override
  String get autoName => 'خودکار';

  @override
  String get autoInfoTip => 'خودکار چطور کار می‌کند';

  @override
  String get autoInfoTitle => 'خودکار چطور کار می‌کند';

  @override
  String get autoInfoBody =>
      'خودکار سرور را برای شما انتخاب می‌کند. سرورهای این گروه را می‌سنجد، چند سرور بهتر را در مجموعهٔ فعال نگه می‌دارد و ترافیک را از بهترین آن‌ها می‌گذراند.\n\nبه‌صورت زمان‌بندی‌شده دوباره می‌سنجد، حتی وقتی برنامه بسته است، و فقط وقتی شما را جابه‌جا می‌کند که سرور دیگری به‌وضوح بهتر باشد یا سرور فعلی پاسخ ندهد. تفاوت‌های کوچک جابه‌جایی ایجاد نمی‌کنند.\n\nسرورهای دارای نشان درخشان در مجموعهٔ فعال هستند. برای خروج از خودکار هر سروری را از فهرست انتخاب کنید.';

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
  String get autoModeFirstAliveDesc =>
      'اولین سرور فهرست شما که جواب می‌دهد؛ وقتی از کار بیفتد، بعدی جایش را می‌گیرد.';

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
  String get autoModeSubset => 'فقط سرورهایی که انتخاب می‌کنم';

  @override
  String get autoModeRisk =>
      'سنجش‌های پرتکرار داده و باتری بیشتری مصرف می‌کنند و ممکن است ارائه‌دهنده شما را محدود کند.';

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
      'سایت‌ها را بین بهترین سرورها پخش می‌کند. هر سایت سروری را که گرفته نگه می‌دارد، حتی وقتی سرور دیگری از کار بیفتد یا مجموعه تغییر کند، و بعد از مدتی بی‌استفاده ماندن به انتخاب اول برمی‌گردد.';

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
      'این حالت اتصال‌ها را هم‌زمان بین چند سرور پخش می‌کند. ممکن است سایت‌ها آدرسی متفاوت از قبل ببینند و با عوض‌شدن سرور، ورود به حساب دوباره تأیید بخواهد.';

  @override
  String get toolSpeedTest => 'تست سرعت';

  @override
  String get toolSpeedTestDesc => 'سرعت دانلود و آپلود را با Speedtest بسنجید.';

  @override
  String get toolDnsLeak => 'تست نشت DNS';

  @override
  String get toolDnsLeakDesc =>
      'ببینید مرورگر شما از کدام سرورهای DNS می‌پرسد و مطمئن شوید مال اپراتور شما نیست.';

  @override
  String get toolWebrtcLeak => 'تست نشت WebRTC';

  @override
  String get toolWebrtcLeakDesc =>
      'ببینید مرورگر شما آدرس واقعی‌تان را از راه WebRTC نشان می‌دهد یا نه.';

  @override
  String get toolIpCheck => 'آدرس IP';

  @override
  String get toolIpCheckDesc =>
      'آدرس و موقعیتی را که وب‌سایت‌ها از شما می‌بینند ببینید.';

  @override
  String get toolRouteTestDesc =>
      'ببینید یک سایت یا آدرس با کدام قانون مطابقت دارد و از VPN می‌گذرد یا نه.';

  @override
  String get toolIpv6Leak => 'تست نشت IPv6';

  @override
  String get toolIpv6LeakDesc =>
      'ببینید وب‌سایت‌ها از راه IPv6 به شما دسترسی دارند یا نه، و با کدام آدرس.';

  @override
  String get toolsNote =>
      'ابزارهایی که پیکان دارند یک وب‌سایت را در مرورگر شما باز می‌کنند. قوانین مسیریابی شما برای این سایت‌ها هم اعمال می‌شود، پس سایتی که مستقیم باز شود آدرس واقعی شما را نشان می‌دهد. در حالت پروکسی مرورگر فقط وقتی از VPN می‌گذرد که از پروکسی استفاده کند.';

  @override
  String get directDns => 'DNS مستقیم';

  @override
  String get directDnsDesc =>
      'نام‌هایی را که مستقیم می‌روند جست‌وجو می‌کند. «سیستم» از DNSهای شبکهٔ شما می‌پرسد. چند سرور به ترتیب امتحان می‌شوند.';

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
      'به ترتیب شماره پرسیده می‌شوند؛ اگر یکی خطا بدهد یا کند باشد، بعدی. برای انتقال به آخر دوباره انتخابش کنید.';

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
      'بسته به حجم داده‌های شما ممکن است کمی طول بکشد. لطفاً تا پایان کار، برنامه را باز نگه دارید.';

  @override
  String get upgradeFailedTitle => 'به‌روزرسانی کامل نشد';

  @override
  String get upgradeFailedBody =>
      'چیزی از دست نرفته است. دوباره تلاش کنید؛ اگر باز هم نشد، جزئیات را کپی کنید و برای ما بفرستید.';

  @override
  String get upgradeRetry => 'تلاش دوباره';

  @override
  String get upgradeCopyDetails => 'کپی جزئیات';

  @override
  String get builtinLan => 'دور زدن شبکه محلی';

  @override
  String get builtinApple => 'سرویس‌های اپل';

  @override
  String get builtinAds => 'تبلیغات و بدافزار';

  @override
  String get builtinCountry => 'سایت‌های یک کشور';

  @override
  String get builtinIpv6Desc =>
      'IPv6 را پیش از هر قانونی همه‌جا مسدود می‌کند تا هیچ سایتی از بیرون VPN با IPv6 باز نشود. IPv6 خود شبکه محلی محلی می‌ماند.';

  @override
  String get builtinLanDesc =>
      'شبکه محلی شما: آدرس‌های خصوصی، لینک‌محلی، loopback و multicast، هم IPv4 و هم IPv6.';

  @override
  String get builtinAppleDesc =>
      'سرویس‌های خود اپل: iCloud، اپ‌استور، اعلان‌ها، به‌روزرسانی‌های نرم‌افزار و نقشه.';

  @override
  String get builtinAdsDesc =>
      'شبکه‌های تبلیغاتی، ردیاب‌ها، بدافزار و سایت‌های فیشینگ، از فهرست‌های آماده‌ای که خودشان به‌روز می‌شوند.';

  @override
  String get builtinCountryDesc =>
      'وب‌سایت‌ها و محدوده‌های آدرس کشور، از فهرست‌های آماده‌ای که خودشان به‌روز می‌شوند.';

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
      'در هر خط یک آدرس، هر کدام یک rule-set سینگ‌باکس (.srs یا JSON). همه با هم یک فیلد هستند: اتصالی که با هر کدام منطبق شود.';

  @override
  String get onboardingTitle => 'به Split Route خوش آمدید';

  @override
  String get onboardingSubtitle =>
      'زبان، ظاهر و منطقه خود را انتخاب کنید. بعداً می‌توانید آن‌ها را در تنظیمات تغییر دهید.';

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
  String get toolConnectionsDesc =>
      'ببینید الان کدام سایت‌ها و برنامه‌ها وصل‌اند، با کدام قانون و از کدام سرور.';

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
      'سرویس Split Route روی این دستگاه از برنامه قدیمی‌تر است و نمی‌تواند اتصال‌ها را نشان دهد. آن را به‌روز کنید و دوباره بیایید.';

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
  String get connCreateRule => 'ساخت قانون';

  @override
  String get connRuleWhat => 'قانون با چه چیزی مطابقت کند؟';

  @override
  String get connRuleSite => 'این سایت';

  @override
  String connRuleSiteHelp(String site) {
    return '$site و هر چه زیر آن است، از هر برنامه‌ای.';
  }

  @override
  String get connRuleAddress => 'این آدرس';

  @override
  String get connRuleApp => 'این برنامه';

  @override
  String connRuleAppHelp(String app) {
    return 'هر چه $app می‌فرستد، به هر سایتی.';
  }

  @override
  String ruleGoesBefore(String rule) {
    return 'درست بالای «$rule» قرار می‌گیرد که الان این را تعیین می‌کند. اولین قانونی که مطابقت کند اعمال می‌شود.';
  }

  @override
  String get tunStack => 'پشتهٔ TUN';

  @override
  String get tunStackDesc =>
      'ترافیک VPN را پردازش می‌کند. اگر VPN وصل می‌شود ولی چیزی باز نمی‌شود، gVisor را امتحان کنید. پردازندهٔ بیشتری مصرف می‌کند.';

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
}
