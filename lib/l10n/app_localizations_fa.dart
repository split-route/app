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
  String get pillEstablishing => 'در حال برقراری اتصال';

  @override
  String get pillFailed => 'اتصال ناموفق';

  @override
  String get pillNeedsSignIn => 'نیاز به ورود';

  @override
  String get addServerFirst => 'ابتدا یک سرور اضافه کنید';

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
  String get exitIp => 'آدرس IP خروجی';

  @override
  String get clickToCopy => 'برای کپی کلیک کنید';

  @override
  String get copied => 'کپی شد';

  @override
  String get lookingUp => 'در حال جستجو…';

  @override
  String get defaultRoute => 'مسیر پیش‌فرض';

  @override
  String get activeServer => 'سرور فعال';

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
  String get testServers => 'آزمون همه سرورها';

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
  String get addedServers => 'سرورهای افزوده';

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
  String get testGroup => 'آزمون سرورهای این گروه';

  @override
  String get updateSubscription => 'به‌روزرسانی اشتراک';

  @override
  String get subscriptionInfo => 'جزئیات اشتراک';

  @override
  String get editServer => 'ویرایش سرور';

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
  String get usedUp => 'تمام شد';

  @override
  String expiresIn(int days) {
    return '$days روز تا پایان';
  }

  @override
  String get needsSignInLabel => 'نیاز به ورود';

  @override
  String get updatedBang => 'به‌روز شد!';

  @override
  String get groupEmpty => 'این گروه سروری ندارد.';

  @override
  String get behindCloudflare => 'پشت کلودفلر';

  @override
  String get removeServerTitle => 'این سرور حذف شود؟';

  @override
  String get removeServerMsg => 'همراه با تنظیماتش حذف می‌شود.';

  @override
  String get tabPaste => 'جای‌گذاری';

  @override
  String get tabSubscription => 'اشتراک';

  @override
  String get tabImportFile => 'وارد کردن فایل';

  @override
  String get tabManual => 'دستی';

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
  String get test => 'آزمون';

  @override
  String get action => 'عملکرد';

  @override
  String get searchRules => 'جستجوی قوانین…';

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
  String get routingSwitchSub => 'قوانین مسیر هر اتصال را تعیین می‌کنند';

  @override
  String get profile => 'پروفایل';

  @override
  String get newProfile => 'پروفایل جدید…';

  @override
  String get deleteProfile => 'حذف پروفایل';

  @override
  String get defaultRouteSub => 'مقصد ترافیکی که با هیچ قانونی مطابقت ندارد';

  @override
  String get actionDirect => 'مستقیم';

  @override
  String get actionBlock => 'مسدود';

  @override
  String get actionTunnel => 'سرور';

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
  String routeTestDecided(String rule, String action) {
    return 'تصمیم با «$rule»: $action';
  }

  @override
  String routeTestNoMatch(String action) {
    return 'هیچ قانونی مطابقت ندارد. مسیر پیش‌فرض: $action';
  }

  @override
  String get ruleReady => 'آماده';

  @override
  String get ruleUrl => 'آدرس';

  @override
  String get ruleFile => 'فایل';

  @override
  String get ruleCustom => 'سفارشی';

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
  String get viaServer => 'سرور';

  @override
  String get viaDirect => 'مستقیم';

  @override
  String get trafficChart => 'ترافیک';

  @override
  String get speedChart => 'سرعت';

  @override
  String get speedChartHint => 'نقطه‌ها: میانگین، خطوط: اوج';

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
  String get langSystem => 'سیستم';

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
  String get sortByPingDesc => 'پس از آزمون، سریع‌ترین سرورها اول می‌آیند';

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
  String get confirmRoutingRow => 'پیش از خاموش کردن مسیریابی';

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
  String get confirmRoutingOffTitle => 'مسیریابی خاموش شود؟';

  @override
  String get confirmRoutingOffMsg =>
      'همه قوانین متوقف می‌شوند و فقط مسیر پیش‌فرض اعمال می‌شود.';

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
  String get blockIpv6Desc => 'از نشت آدرس واقعی از راه IPv6 جلوگیری می‌کند';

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
  String get bootstrap => 'یافتن نام سرورها با';

  @override
  String get bootstrapAuto => 'خودکار';

  @override
  String get bootstrapSystem => 'حل‌کننده سیستم';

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
  String get tunStack => 'پشته شبکه';

  @override
  String get stackSystem => 'سیستم';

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
  String get testSection => 'آزمون';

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
  String get testUrlNote => 'یک آدرس https با پاسخ کوچک.';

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
  String get signInTitle => 'ورود';

  @override
  String get signInUser => 'نام کاربری';

  @override
  String get signInPassword => 'گذرواژه';

  @override
  String get signInKeyPassword => 'گذرواژه کلید';

  @override
  String get signInRemember => 'روی این رایانه به خاطر بسپار';

  @override
  String get signInNote =>
      'برای اتصال استفاده می‌شود. دوباره نشان داده نمی‌شود و فقط به سرویس فرستاده می‌شود.';

  @override
  String get connectThrough => 'اتصال از طریق';

  @override
  String get connectDirect => 'مستقیم';

  @override
  String updateAvailable(String version) {
    return 'نسخه $version در دسترس است';
  }

  @override
  String updateCheckFailed(String reason) {
    return 'بررسی انجام نشد: $reason';
  }

  @override
  String get openReleasePage => 'باز کردن صفحه نسخه';

  @override
  String get pickFileHint =>
      'یک فایل انتخاب کنید: لینک اشتراک، فایل WireGuard یا sing-box یا پروفایل OpenVPN';

  @override
  String get latencyConnectToTest => 'برای آزمون متصل شوید';
}
