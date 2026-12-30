// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Split Route';

  @override
  String get appTagline => 'Smart Routing · Secure VPN';

  @override
  String get home => 'Home';

  @override
  String get servers => 'Servers';

  @override
  String get routing => 'Routing';

  @override
  String get statistics => 'Statistics';

  @override
  String get general => 'General';

  @override
  String get advanced => 'Advanced';

  @override
  String get about => 'About';

  @override
  String get settingsGroup => 'Settings';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get search => 'Search';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get done => 'Done';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get copy => 'Copy';

  @override
  String get details => 'Details';

  @override
  String get close => 'Close';

  @override
  String get rename => 'Rename';

  @override
  String get name => 'Name';

  @override
  String sidebarConnected(String name) {
    return 'Connected · $name';
  }

  @override
  String get sidebarNotConnected => 'Not connected';

  @override
  String andMore(int count) {
    return 'and $count more';
  }

  @override
  String get pageSoon => 'Coming with the logic layer';

  @override
  String get homeNotConnected => 'Not connected';

  @override
  String get homeWarpDown => 'WARP isn\'t answering.';

  @override
  String get homeWarpSettings => 'WARP settings';

  @override
  String get homeNoAnswer => 'The server isn\'t responding. Trying again.';

  @override
  String get homeNoInternet =>
      'No internet. It connects again when the internet is back.';

  @override
  String get homeServiceDown => 'The background service isn\'t running.';

  @override
  String get homeServiceOld => 'The background service needs an update.';

  @override
  String get homeFailed => 'Couldn\'t connect to the server.';

  @override
  String get homeConnecting => 'Connecting…';

  @override
  String get homeConnected => 'Connected';

  @override
  String get pillProtected => 'Protected';

  @override
  String get pillUnprotected => 'Unprotected';

  @override
  String get pillEstablishing => 'Establishing';

  @override
  String get pillFailed => 'Connection failed';

  @override
  String get pillSignInRejected => 'Sign-in rejected';

  @override
  String get noServerTitle => 'No server';

  @override
  String get noServerMsg =>
      'No server is selected or added yet. Add one to connect.';

  @override
  String get goToServers => 'Go to Servers';

  @override
  String get secured => 'Secured';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get homeServer => 'Server';

  @override
  String get noneSelected => 'None selected';

  @override
  String get exitIpVariesBySite => 'Varies by site';

  @override
  String get exitIpVariesByConnection => 'Varies by connection';

  @override
  String get exitIp => 'Exit IP address';

  @override
  String get clickToCopy => 'Click to copy';

  @override
  String get exitIps => 'Exit IP addresses';

  @override
  String get exitIpUnknown => 'Not known yet';

  @override
  String get exitIpsBySite =>
      'Connections are split by site: each site stays on one server.';

  @override
  String get exitIpsByConnection =>
      'Each new connection goes to the next server, so one site can use several.';

  @override
  String exitIpCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IPs',
      one: '1 IP',
    );
    return '$_temp0';
  }

  @override
  String get copied => 'Copied';

  @override
  String get lookingUp => 'Looking up…';

  @override
  String get routingProfileSub => 'Select the routing profile';

  @override
  String get activeServer => 'Proxy';

  @override
  String get serverInUse => 'In use';

  @override
  String get autoSelect => 'Auto Select';

  @override
  String get autoSelectHint => 'Keeps the fastest server active';

  @override
  String get chipOn => 'ON';

  @override
  String get chipOff => 'OFF';

  @override
  String get chipIdle => 'IDLE';

  @override
  String get download => 'Download';

  @override
  String get upload => 'Upload';

  @override
  String get session => 'Session';

  @override
  String get peak => 'Peak';

  @override
  String get latency => 'Latency';

  @override
  String get runLatencyTest => 'Run latency test';

  @override
  String get latencyPing => 'Ping';

  @override
  String get latencyJitter => 'Jitter';

  @override
  String get latencyLoss => 'Loss';

  @override
  String get latencyIdle => 'Connect to measure the latency of the server.';

  @override
  String get latencyRunning => 'Measuring…';

  @override
  String get latencyExcellent => 'Excellent';

  @override
  String get latencyGood => 'Good';

  @override
  String get latencyFair => 'Fair';

  @override
  String get latencyPoor => 'Poor';

  @override
  String get searchServers => 'Search servers…';

  @override
  String get addServers => 'Add servers';

  @override
  String get testServers => 'Latency test';

  @override
  String get testThisServer => 'Latency test';

  @override
  String get addFirstServer => 'Add your first server';

  @override
  String get addFirstServerMsg =>
      'Paste a link or import a file, then connect.';

  @override
  String get noServersMatch => 'No servers match.';

  @override
  String get connection => 'Connection';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get selectServerThenConnect => 'Select a server, then connect.';

  @override
  String get autoSelectDesc => 'Uses the fastest server';

  @override
  String get scopeAll => 'All servers';

  @override
  String get scopeGroup => 'Active group';

  @override
  String get addedServers => 'My Servers';

  @override
  String serverCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers',
      one: '1 server',
    );
    return '$_temp0';
  }

  @override
  String get testGroup => 'Latency test';

  @override
  String get updateSubscription => 'Update subscription';

  @override
  String get webPage => 'Web Page';

  @override
  String get supportLink => 'Support';

  @override
  String get subscriptionInfo => 'Subscription details';

  @override
  String get editServer => 'Edit server';

  @override
  String get testFailed => 'Failed';

  @override
  String get timeout => 'Timeout';

  @override
  String get filterAll => 'All servers';

  @override
  String get filterAnswered => 'Answered the latency test';

  @override
  String filterUnder(int ms) {
    return 'Under $ms ms';
  }

  @override
  String usageLeft(String left) {
    return '$left left';
  }

  @override
  String dataLeft(String amount) {
    return '$amount left';
  }

  @override
  String get unlimited => 'Unlimited';

  @override
  String get usageTitle => 'Usage';

  @override
  String dataUsed(String amount) {
    return '$amount used';
  }

  @override
  String get usedUp => 'Used up';

  @override
  String expiresIn(int days) {
    return 'Expires in $days d';
  }

  @override
  String daysLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get expiredLabel => 'Expired';

  @override
  String hoursLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String minutesLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes left',
      one: '1 minute left',
    );
    return '$_temp0';
  }

  @override
  String get updatedBang => 'Updated';

  @override
  String get groupEmpty => 'This group has no servers.';

  @override
  String get behindCloudflare => 'Behind Cloudflare';

  @override
  String get removeServerMsg => 'It is deleted with its saved settings.';

  @override
  String get deleteServerTitle => 'Delete this server?';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get deleteSubscription => 'Delete subscription';

  @override
  String get deleteAllTitle => 'Delete all added servers?';

  @override
  String get deleteAllMsg =>
      'Deletes the servers you added yourself. Subscriptions stay.';

  @override
  String get deleteSubscriptionTitle => 'Delete this subscription?';

  @override
  String get deleteSubscriptionMsg => 'It is deleted with all of its servers.';

  @override
  String get tabPaste => 'Paste';

  @override
  String get tabSubscription => 'Subscription';

  @override
  String get tabManual => 'Manual';

  @override
  String get addHow => 'How do you want to add?';

  @override
  String get addFromClipboard => 'Import from clipboard';

  @override
  String get addScanQr => 'Scan QR code';

  @override
  String get addQrCamera => 'With the camera';

  @override
  String get addImportFile => 'Import file';

  @override
  String get addSubscription => 'Add subscription';

  @override
  String get addManually => 'Add manually';

  @override
  String get qrHint =>
      'Point the camera at a QR code with a server or subscription link.';

  @override
  String get qrFailed => 'The camera could not start.';

  @override
  String get clipboardEmpty => 'The clipboard is empty.';

  @override
  String get addQrImage => 'QR code from an image';

  @override
  String get qrNotFound => 'No QR code was found in the image.';

  @override
  String get qrImageUnreadable => 'The image could not be opened.';

  @override
  String get addQrScreen => 'QR code on the screen';

  @override
  String get qrScreenDeniedTitle => 'Allow screen recording';

  @override
  String get qrScreenDeniedMsg =>
      'Turn on Screen Recording for Split Route in System Settings, then reopen the app. Only the part you select is read.';

  @override
  String get qrScreenFailed => 'The screen could not be read.';

  @override
  String get openSystemSettings => 'Open System Settings';

  @override
  String get qrFetching => 'QR code read. Fetching the subscription…';

  @override
  String get qrAdding => 'QR code read. Adding the servers…';

  @override
  String get qrImported => 'Added from the QR code.';

  @override
  String get pasteFetching => 'Fetching the subscription…';

  @override
  String get pasteAdding => 'Adding the servers…';

  @override
  String get pasteImported => 'Imported from the clipboard.';

  @override
  String openFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count files?',
      one: 'Import this file?',
    );
    return '$_temp0';
  }

  @override
  String get openFilesMsg => 'Only import files from a source you trust.';

  @override
  String get protocolDeprecated => 'Deprecated';

  @override
  String get ikev1Why =>
      'IKEv1 is deprecated: IKEv2 replaced it, and its old ciphers can be broken. Use it only for a server that has nothing newer.';

  @override
  String get hysteriaWhy =>
      'Hysteria is deprecated: Hysteria2 replaced it. Use it only for a server that has nothing newer.';

  @override
  String get fileImportTitle => 'Import servers';

  @override
  String get fileImportSigned =>
      'The file is signed, but the app does not check who signed it. Import it only if you trust where it came from.';

  @override
  String get fileImportSkipped => 'Left out';

  @override
  String get filePassword => 'Certificate password';

  @override
  String get filePasswordNote =>
      'A certificate in this file opens with a password. Whoever gave you the file has it.';

  @override
  String get fileOpen => 'Open';

  @override
  String filesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers added',
      one: '1 server added',
      zero: 'No server added',
    );
    return '$_temp0';
  }

  @override
  String filesNotImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be imported',
      one: '1 file could not be imported',
    );
    return '$_temp0';
  }

  @override
  String get nothingToImport =>
      'Nothing here looks like a server, a configuration or a subscription link.';

  @override
  String get pasteHint =>
      'Paste share links, or a sing-box or WireGuard configuration';

  @override
  String get subscriptionName => 'Name (optional)';

  @override
  String get subscriptionUrl => 'Subscription URL';

  @override
  String get advancedOptions => 'Advanced';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get maxServers => 'Maximum servers';

  @override
  String get includeFilter => 'Keep names matching';

  @override
  String get excludeFilter => 'Drop names matching';

  @override
  String get dropFile => 'Drop a file here, or choose one';

  @override
  String get chooseFile => 'Choose file…';

  @override
  String get serverType => 'Type';

  @override
  String get serverAddress => 'Address';

  @override
  String get serverPort => 'Port';

  @override
  String get serverSecret => 'UUID or password';

  @override
  String get scanQr => 'Scan QR image';

  @override
  String get test => 'Latency test';

  @override
  String get testShort => 'Test';

  @override
  String get action => 'Action';

  @override
  String get actionHint =>
      'Where matching traffic goes: through a server, straight out, or nowhere.';

  @override
  String get searchRules => 'Search rules…';

  @override
  String get ruleAddReady => 'Ready-made lists';

  @override
  String get ruleAddReadyHelp =>
      'Countries, CDNs and services, kept up to date for you.';

  @override
  String get ruleAddUrl => 'Import from URL';

  @override
  String get ruleAddUrlHelp => 'Download a list from a web address.';

  @override
  String get ruleAddFile => 'Import from file';

  @override
  String get ruleAddFileHelp =>
      'Use a text list or a sing-box rule-set from your device.';

  @override
  String get ruleAddCustom => 'Add sites or addresses';

  @override
  String get ruleAddCustomHelp =>
      'Type or paste them, then choose what happens.';

  @override
  String get addRule => 'Add rule';

  @override
  String get routingEmptyTitle => 'Choose where traffic goes';

  @override
  String get routingEmptyMsg =>
      'Add a rule to send some sites or apps through a server, directly, or nowhere.';

  @override
  String get noRulesMatch => 'No rules match.';

  @override
  String get profile => 'Profile';

  @override
  String get newProfile => 'New profile…';

  @override
  String get deleteProfile => 'Delete profile';

  @override
  String get actionDirect => 'Direct';

  @override
  String get actionBlock => 'Block';

  @override
  String get actionTunnel => 'Proxy';

  @override
  String get updateNow => 'Update';

  @override
  String get editRule => 'Edit rule…';

  @override
  String get deleteRule => 'Delete rule';

  @override
  String get deleteRuleTitle => 'Delete this rule?';

  @override
  String get deleteRuleMsg => 'Its entries are deleted.';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get testRoute => 'Test a route';

  @override
  String get routeTestHint => 'Domain or IP address';

  @override
  String routeTestAddress(String ip) {
    return 'Looked up as $ip';
  }

  @override
  String get routeTestOff => 'The VPN is off, so IP rules were not checked.';

  @override
  String get routeTestNoAddress =>
      'This name has no IP address. Check the spelling.';

  @override
  String get routeTestLookupFailed =>
      'DNS did not answer, so IP rules were not checked.';

  @override
  String routeTestDecided(String rule) {
    return 'Rule “$rule”';
  }

  @override
  String routeTestBypass(String server) {
    return 'The profile of “$server” sends this address around the VPN';
  }

  @override
  String get routeTestNoMatch => 'No rule matched, the default route applies';

  @override
  String get ruleUrlField => 'List address';

  @override
  String get ruleDomains => 'Domains';

  @override
  String get ruleSuffixes => 'Domain suffixes';

  @override
  String get ruleKeywords => 'Keywords';

  @override
  String get ruleIps => 'IP addresses';

  @override
  String get rulePorts => 'Ports';

  @override
  String get ruleApps => 'Applications';

  @override
  String get ruleOneLine => 'One per line';

  @override
  String get readyLocal => 'Local & private networks';

  @override
  String get readyAds => 'Ads & trackers';

  @override
  String get readyStreaming => 'Streaming';

  @override
  String get readyCountry => 'Domestic sites';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeWeek => 'Week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get range3Months => '3 Months';

  @override
  String get totalDownload => 'Total download';

  @override
  String get totalUpload => 'Total upload';

  @override
  String get peakSpeed => 'Peak speed';

  @override
  String get viaServer => 'Proxy';

  @override
  String get viaDirect => 'Direct';

  @override
  String get trafficChart => 'Traffic';

  @override
  String get speedChart => 'Speed';

  @override
  String get speedChartHint => 'line: average, dots: peak';

  @override
  String get nothingRecorded => 'Nothing recorded in this range yet.';

  @override
  String get deleteStats => 'Delete all statistics';

  @override
  String get deleteStatsMsg =>
      'The recorded traffic is deleted. Counting goes on from now.';

  @override
  String get statsOptions => 'Statistics options';

  @override
  String get statsRecord => 'Record statistics';

  @override
  String get statsRecordDesc =>
      'Counts the data you use. Deleted after 3 months.';

  @override
  String get statsTurnOn => 'Turn on';

  @override
  String get statsOff => 'Recording stopped';

  @override
  String serversSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers were skipped',
      one: '1 server was skipped',
    );
    return '$_temp0';
  }

  @override
  String get usageCardTitle => 'What used the data';

  @override
  String get usageApps => 'Apps';

  @override
  String get usageSites => 'Sites';

  @override
  String get usageServers => 'Servers';

  @override
  String get usageEmpty =>
      'Nothing recorded in this range yet. New traffic appears in a few seconds.';

  @override
  String get usageNoName => 'No name (address only)';

  @override
  String get usageAddresses => 'Addresses';

  @override
  String get usageOtherSites => 'Other sites';

  @override
  String get usageUnknownApp => 'Unknown app';

  @override
  String get usageSpeedTests => 'Speed tests';

  @override
  String get usageDeletedServer => 'Deleted server';

  @override
  String usageShowAll(String count) {
    return 'Show all ($count)';
  }

  @override
  String usageLimited(int count) {
    return 'Only the $count that used the most are listed.';
  }

  @override
  String get usageRange => 'Time range';

  @override
  String get usageNoMatchMsg => 'Nothing here matches your search.';

  @override
  String get usageRecord => 'Record apps, sites and servers';

  @override
  String get usageRecordDesc =>
      'Shows what used your data. Deleted after 3 months.';

  @override
  String get usageOldService =>
      'The service is too old for this. Update it in Advanced settings.';

  @override
  String tipAvg(String speed) {
    return '$speed avg';
  }

  @override
  String tipPeak(String speed) {
    return 'Peak: $speed';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get speedUnit => 'Speed unit';

  @override
  String get unitBits => 'Bits (Mbps)';

  @override
  String get unitBytes => 'Bytes (MB/s)';

  @override
  String get language => 'Language';

  @override
  String get killSwitch => 'Kill switch';

  @override
  String get killSwitchLan => 'Allow the local network';

  @override
  String get alwaysOn => 'Always on';

  @override
  String get alwaysOnDesc =>
      'Connects when the app opens and when the computer wakes';

  @override
  String get disconnectOnSleep => 'Disconnect on sleep';

  @override
  String get disconnectOnSleepDesc =>
      'Not available while the kill switch is on';

  @override
  String get startup => 'Startup';

  @override
  String get launchAtLogin => 'Open at login';

  @override
  String get autoSelectSection => 'Auto Select';

  @override
  String get tolerance => 'Switch when faster by';

  @override
  String get checkEvery => 'Check every';

  @override
  String get never => 'Never';

  @override
  String minutesN(int n) {
    return '$n min';
  }

  @override
  String hoursN(int n) {
    return '$n h';
  }

  @override
  String msN(int n) {
    return '$n ms';
  }

  @override
  String secondsN(int n) {
    return '$n s';
  }

  @override
  String get autoSelectNote =>
      'Uses the test address and timeout from Advanced. OpenVPN servers are never chosen or left.';

  @override
  String get sortByPing => 'Sort by ping';

  @override
  String get subUpdates => 'Subscription updates';

  @override
  String get updateAuto => 'Update automatically';

  @override
  String get updateEvery => 'Update every';

  @override
  String get updateOnOpen => 'Update when the app opens';

  @override
  String get ruleUpdates => 'Routing rule updates';

  @override
  String get confirmDisconnectTitle => 'Disconnect?';

  @override
  String get confirmDisconnectMsg =>
      'Traffic goes back to your normal connection.';

  @override
  String get confirmKillSwitchTitle => 'Turn the kill switch off?';

  @override
  String get confirmKillSwitchMsg =>
      'If the connection drops, traffic will leave unprotected.';

  @override
  String get confirmProfileTitle => 'Change the routing profile?';

  @override
  String get confirmProfileMsg =>
      'The rules of the other profile apply at once.';

  @override
  String get turnOff => 'Turn off';

  @override
  String get change => 'Change';

  @override
  String get traffic => 'Traffic';

  @override
  String get blockIpv6 => 'Block IPv6';

  @override
  String get blockStun => 'Block STUN';

  @override
  String get blockStunDesc =>
      'Stops browsers from showing your address through WebRTC';

  @override
  String get blockDnsBypass => 'Block DNS bypass';

  @override
  String get blockDnsBypassDesc =>
      'Stops apps from using their own encrypted DNS, which hides sites from your rules.';

  @override
  String get blockDnsBypassAndroid =>
      'Turn Android\'s Private DNS off while this is on.';

  @override
  String get blockQuic => 'Block QUIC';

  @override
  String get blockQuicDesc =>
      'Browsers fall back to TCP, where rules can see the site name';

  @override
  String get serverAccess => 'Server access';

  @override
  String get tlsFingerprint => 'TLS fingerprint';

  @override
  String get fpDefault => 'Each server\'s own';

  @override
  String get network => 'Network';

  @override
  String get dnsType => 'DNS protocol';

  @override
  String get dnsServer => 'DNS server';

  @override
  String get dnsDefault => '1.1.1.1 (default)';

  @override
  String get mtu => 'MTU';

  @override
  String get mtuDefault => 'Default';

  @override
  String get valueIpNote =>
      'An IP address, like 1.1.1.1 or 2606:4700:4700::1111. Not a name.';

  @override
  String get valueMtuNote => 'A number from 1280 to 9000.';

  @override
  String get testSection => 'Latency test';

  @override
  String get testMethod => 'Method';

  @override
  String get methodConnect => 'Request through the server';

  @override
  String get methodTcp => 'TCP to the server';

  @override
  String get methodIcmp => 'Ping';

  @override
  String get testTimeout => 'Timeout';

  @override
  String get testUrl => 'Test address';

  @override
  String get testUrlNote => 'An http or https address with a small reply.';

  @override
  String get systemService => 'System service';

  @override
  String get serviceRunning => 'Running';

  @override
  String get restart => 'Restart';

  @override
  String get uninstall => 'Uninstall…';

  @override
  String get uninstallTitle => 'Uninstall the service?';

  @override
  String get uninstallMsg =>
      'Servers disconnect and routing stops until you install the service again.';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get upToDate => 'You\'re up to date';

  @override
  String get autoCheck => 'Check for updates automatically';

  @override
  String get autoDownload => 'Download updates automatically';

  @override
  String get geoCredit => 'Country data by DB-IP.com (CC BY 4.0)';

  @override
  String get aboutTagline =>
      'Route what you choose through the server you choose.';

  @override
  String get serviceStopped => 'Not running';

  @override
  String get serviceInstall => 'Install';

  @override
  String get serviceOld => 'Needs an update';

  @override
  String serviceInstallFailed(String reason) {
    return 'The service could not be installed: $reason';
  }

  @override
  String get serviceMissing => 'The service program is not part of this build.';

  @override
  String serviceRunningVersion(String version) {
    return 'Version $version';
  }

  @override
  String get serverOptions => 'Options (JSON)';

  @override
  String get serverOptionsNote =>
      'The server\'s settings as the engine reads them.';

  @override
  String get serverOverride => 'Server address';

  @override
  String get serverOverrideNote =>
      'Replaces the profile\'s remote lines. Host, host:port or [v6]:port.';

  @override
  String get ovpnImportTitle => 'Import an OpenVPN profile';

  @override
  String ovpnImportServer(String address) {
    return 'Server: $address';
  }

  @override
  String get ovpnChooseAnother => 'Choose another…';

  @override
  String get optional => 'Optional';

  @override
  String get ovpnImportSignInNote =>
      'Saved securely on this device. Leave empty to be asked each time.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInUser => 'User name';

  @override
  String get signInPassword => 'Password';

  @override
  String get passwordKeepHint => 'Leave empty to keep the current one';

  @override
  String get passwordTooLong =>
      'OpenVPN accepts a user name or password of at most 128 bytes.';

  @override
  String get signInKeyPassword => 'Key password';

  @override
  String get signInRemember => 'Remember on this computer';

  @override
  String get signInNote => 'Used only to connect. Never shown again.';

  @override
  String get signInRejected =>
      'Authentication failed. Enter the correct user name and password.';

  @override
  String get signInRejectedTap => 'Tap to sign in again.';

  @override
  String get connectThrough => 'Connect through';

  @override
  String get connectDirect => 'Directly';

  @override
  String get updateTitleAvailable => 'New version available';

  @override
  String get updateTitleDownloading => 'Downloading...';

  @override
  String get updateTitleReady => 'New version downloaded';

  @override
  String updateAvailable(String version) {
    return 'Version $version';
  }

  @override
  String updateCheckFailed(String reason) {
    return 'Could not check: $reason';
  }

  @override
  String get openReleasePage => 'Open the release page';

  @override
  String get downloadUpdate => 'Download';

  @override
  String get installUpdate => 'Install';

  @override
  String updateDownloading(String version) {
    return 'Downloading version $version…';
  }

  @override
  String get whatsNew => 'What\'s new';

  @override
  String updateReady(String version) {
    return 'Version $version is ready to install';
  }

  @override
  String get latencyConnectToTest => 'Connect to test';

  @override
  String get warnings => 'Warnings';

  @override
  String get killSwitchRowTitle => 'Block traffic outside the VPN';

  @override
  String get killSwitchRowDesc => 'Never falls back to your normal connection.';

  @override
  String get killSwitchLanDesc => 'Keeps printers and your router reachable.';

  @override
  String get systemVpnTitle => 'System VPN settings';

  @override
  String get systemVpnDescOff =>
      'Turn on “Block connections without VPN” to always block.';

  @override
  String get systemVpnDescOn =>
      'Always-on VPN and “Block connections without VPN” are on.';

  @override
  String get systemVpnDescAlwaysOnly =>
      'Always-on VPN is on. Turn on “Block connections without VPN” too.';

  @override
  String get openSettings => 'Open';

  @override
  String get tlsFragment => 'Fragment the TLS handshake';

  @override
  String get tlsFragmentDesc =>
      'Splits the first TLS packets to get past filters. For vless, vmess and trojan.';

  @override
  String get tlsRecordFragment => 'Fragment TLS records';

  @override
  String get tlsRecordFragmentDesc =>
      'Splits the handshake into TLS records. Replaces the option above.';

  @override
  String get modeTitle => 'Connection mode';

  @override
  String get modeTun => 'TUN mode';

  @override
  String get modeProxy => 'Proxy mode';

  @override
  String get modeTunNote => 'Whole device';

  @override
  String get modeProxyNote => 'Apps using the proxy';

  @override
  String get modeShared => 'Shared';

  @override
  String get modeTunDesc => 'Carries the traffic of the whole device.';

  @override
  String get modeProxyDesc =>
      'Only apps you point at the proxy use the connection.';

  @override
  String get modeKillTitle => 'Switch to proxy mode?';

  @override
  String get modeKillMsg =>
      'The kill switch doesn\'t work in proxy mode, so other apps go online without the VPN.';

  @override
  String get modeKillConfirm => 'Switch';

  @override
  String get proxyPortTaken => 'The other proxy uses this port.';

  @override
  String proxyPortOf(String kind) {
    return '$kind port';
  }

  @override
  String get proxySection => 'Proxy';

  @override
  String get proxyMode => 'Local proxy instead of the VPN';

  @override
  String get proxyModeDesc => 'A SOCKS and HTTP proxy instead of the VPN.';

  @override
  String proxyAddressLan(int port) {
    return 'All addresses, port $port';
  }

  @override
  String get proxyPortError => 'Enter a port from 1024 to 65535.';

  @override
  String get proxyLan => 'Share on the local network';

  @override
  String get proxyLanDesc =>
      'Other devices on this network can use your connection through this proxy.';

  @override
  String get proxyAuth => 'Require a login';

  @override
  String get proxyAuthDesc =>
      'Without one, any app on this device can use the proxy.';

  @override
  String get proxyUser => 'User name';

  @override
  String get proxyUserError => 'Use 1 to 64 characters, with no spaces.';

  @override
  String get proxyPassword => 'Password';

  @override
  String get proxyRegenerate => 'New password';

  @override
  String get batteryWarnTitle => 'Battery optimization may stop the VPN';

  @override
  String get batteryWarnDesc =>
      'Android may stop the app. Choose “All apps”, Split Route, “Don’t optimize”.';

  @override
  String get commandUnknown => 'This action isn\'t known.';

  @override
  String get commandNoServer => 'There is no server with that name.';

  @override
  String get commandNoProfile => 'There is no routing profile with that name.';

  @override
  String get commandSlow => 'Still connecting.';

  @override
  String get linkDisconnectTitle => 'Turn the connection off?';

  @override
  String linkPauseTitle(int n) {
    return 'Pause for $n min?';
  }

  @override
  String linkServerTitle(String name) {
    return 'Switch to “$name”?';
  }

  @override
  String linkProfileTitle(String name) {
    return 'Use the profile “$name”?';
  }

  @override
  String get linkSwitch => 'Switch';

  @override
  String get linkCommandMsg =>
      'A link asked for this. Cancel if you didn\'t open it yourself.';

  @override
  String get appLinks => 'Links';

  @override
  String get appLinksRow => 'Control with links';

  @override
  String get appLinksDesc =>
      'Other apps can open them to connect, disconnect and more.';

  @override
  String get appLinksShow => 'Show';

  @override
  String get appLinksNoteMac =>
      'The same actions are in the Shortcuts app, under Split Route.';

  @override
  String get appLinksAsk =>
      'Links that disconnect, pause, or change the server or profile ask you first.';

  @override
  String get linkChooseServer => 'Choose a server';

  @override
  String get linkChooseProfile => 'Choose a routing profile';

  @override
  String get linkUpdateSubs => 'Update subscriptions';

  @override
  String get linkAddServers => 'Add servers or a subscription';

  @override
  String get linkAddSubscriptionTitle => 'Add this subscription?';

  @override
  String linkAddSubscriptionMsg(String host) {
    return 'From $host. Only add it if you trust the link.';
  }

  @override
  String linkNameLine(String name) {
    return 'Name: $name';
  }

  @override
  String get linkAddServersTitle => 'Add servers from this link?';

  @override
  String get linkAddServersMsg => 'Only add them if you trust the link.';

  @override
  String get checkEveryDesc =>
      'Compare the servers and use the best. Also runs when you turn it on.';

  @override
  String get healthTitle => 'Check the active server';

  @override
  String get healthDesc =>
      'One request through it. Three misses in a row switch to the best server.';

  @override
  String get toleranceDesc => 'Keeps similar servers from taking turns.';

  @override
  String get afterTestTitle => 'Switch after a manual latency test';

  @override
  String get afterTestDesc =>
      'After a latency test, move to the fastest server.';

  @override
  String lastAttempt(String time) {
    return 'Last update attempt: $time';
  }

  @override
  String nextAttempt(String time) {
    return 'Next: $time';
  }

  @override
  String get off => 'Off';

  @override
  String get more => 'More';

  @override
  String get on => 'On';

  @override
  String get editSubscription => 'Edit subscription';

  @override
  String get soon => 'Soon';

  @override
  String get fingerprintDesc => 'Make TLS servers look like a browser.';

  @override
  String get resolverCustom => 'Custom…';

  @override
  String resolverCustomValue(String value) {
    return 'Custom ($value)';
  }

  @override
  String get fpAutomatic => 'Automatic';

  @override
  String get dnsDesc => 'Looks up names in the tunnel. Tried in order.';

  @override
  String get dnsValueNote =>
      'An IP address, or a URL like https://dns.example.com/dns-query (udp, tcp, tls, https or quic).';

  @override
  String get dnsValueError =>
      'Enter an address like 1.1.1.1, or a URL like https://dns.example.com/dns-query.';

  @override
  String get mtuCustom => 'Custom…';

  @override
  String get mtuValueNote => 'A number from 1280 to 9000.';

  @override
  String get mtuValueError => 'Enter a number from 1280 to 9000.';

  @override
  String get methodTcpDesc =>
      'Time to connect to the server\'s port. Not for UDP servers (WireGuard, Hysteria2, TUIC).';

  @override
  String get methodIcmpDesc =>
      'Server ping time. Not available while the kill switch is on.';

  @override
  String get methodConnectDesc => 'A request through the server.';

  @override
  String get testUrlPreset => 'Test address';

  @override
  String get testUrlCustom => 'Custom';

  @override
  String get testUrlEdit => 'Edit the test URL';

  @override
  String get testUrlError =>
      'Enter an http or https address, like http://example.com/generate_204.';

  @override
  String get serviceUpdateTitle => 'Update service';

  @override
  String get serviceUpdateDesc => 'A newer version came with the app.';

  @override
  String get serviceRestartTitle => 'Restart service';

  @override
  String get serviceRestartDesc => 'The connection comes back by itself.';

  @override
  String get serviceUninstallTitle => 'Uninstall service';

  @override
  String get serviceUninstallDesc => 'Stops the service. Settings are kept.';

  @override
  String get serviceUnavailableNote =>
      'The service is not running. Install it in Advanced.';

  @override
  String hoursChoice(int n) {
    return '$n hours';
  }

  @override
  String get hour1 => '1 hour';

  @override
  String daysChoice(int n) {
    return '$n days';
  }

  @override
  String get readyUnreachable =>
      'Can\'t reach the server to see which ready-made rules it has.';

  @override
  String get readyAllAdded => 'Every ready-made rule is added.';

  @override
  String get ruleActionsNote =>
      'Direct skips the VPN. Block drops the traffic. Active Server uses the one you\'re connected to. No Action turns the rule off.';

  @override
  String get noFileChosen => 'No file chosen';

  @override
  String get importBtn => 'Import';

  @override
  String get ruleFileNote =>
      'A list of names and addresses, or a sing-box rule-set. Up to 16 MB.';

  @override
  String get ruleFileTooBig =>
      'This file is larger than 16 MB. Put it online and use From URL instead.';

  @override
  String get ruleFileNotText =>
      'This isn\'t a text file (UTF-8) or a sing-box rule-set (.srs).';

  @override
  String get ruleNameTaken => 'Another rule already has this name.';

  @override
  String get ruleNameEmpty => 'Enter a name.';

  @override
  String get ruleNameLong => 'Use at most 64 characters.';

  @override
  String get ruleLogicOr =>
      'A connection matches when it matches any field below.';

  @override
  String get ruleLogicAnd =>
      'A connection matches only when it matches every field below.';

  @override
  String get ruleInvert => 'Invert';

  @override
  String get ruleInvertDesc =>
      'Match everything except what this rule describes.';

  @override
  String get ruleGroupDomain => 'Domain';

  @override
  String get ruleGroupAddress => 'Address and port';

  @override
  String get ruleGroupProgram => 'Program';

  @override
  String get ruleGroupTraffic => 'Traffic';

  @override
  String get ruleProgramNote =>
      'Looking up programs costs a little per connection.';

  @override
  String get ruleOneValuePerLine =>
      'One value per line. The service checks every value when you save.';

  @override
  String get ruleTrafficNote =>
      'Matches by what the traffic is, not where it goes.';

  @override
  String get fDomain => 'Domain';

  @override
  String get fDomainHint => 'Exactly this name.';

  @override
  String get fDomainSuffix => 'Domain Suffix';

  @override
  String get fDomainSuffixHint => 'This name and everything under it.';

  @override
  String get fDomainKeyword => 'Domain Keyword';

  @override
  String get fDomainKeywordHint => 'Names that contain the word.';

  @override
  String get fDomainRegex => 'Domain Regex';

  @override
  String get fDomainRegexHint => 'Names that match the pattern.';

  @override
  String get fIpCidr => 'IP CIDR';

  @override
  String get fIpCidrHint => 'An address or a range.';

  @override
  String get fPort => 'Port';

  @override
  String get fPortHint => 'A destination port.';

  @override
  String get fPortRange => 'Port Range';

  @override
  String get fPortRangeHint =>
      'A range of destination ports. Either end may be left out.';

  @override
  String get fProcessName => 'Process Name';

  @override
  String get fProcessNameHint => 'The program\'s name.';

  @override
  String get fProcessPath => 'Process Path';

  @override
  String get fProcessPathHint => 'The program\'s full path.';

  @override
  String get fProcessPathRegex => 'Process Path Regex';

  @override
  String get fProcessPathRegexHint => 'A pattern for the path.';

  @override
  String get fApplications => 'Applications';

  @override
  String get fApplicationsHint => 'Full paths of programs, one per line.';

  @override
  String get fNetwork => 'Network';

  @override
  String get fNetworkHint => 'The transport: tcp, udp or icmp';

  @override
  String get fProtocol => 'Protocol';

  @override
  String get fProtocolHint =>
      'What the connection speaks, read from its first bytes.';

  @override
  String get fClient => 'Client';

  @override
  String get fClientHint =>
      'The program behind it, as far as the engine can tell.';

  @override
  String get fIpVersion => 'IP version';

  @override
  String get fIpVersionHint => 'The version of the address it connects to.';

  @override
  String get any => 'Any';

  @override
  String get ruleEditTitle => 'Edit rule';

  @override
  String get ruleRuleSetNote =>
      'This rule is a sing-box rule-set, kept exactly as it was imported: sing-box runs every entry in it. To change its entries, import a new file or address. The name, description and action can be changed above.';

  @override
  String get trayOpen => 'Open Splitroute';

  @override
  String get trayQuit => 'Quit Splitroute';

  @override
  String get trayServer => 'Server';

  @override
  String get rulesAction => 'Action';

  @override
  String get renameProfile => 'Rename profile…';

  @override
  String get copyProfile => 'Copy profile';

  @override
  String get deleteProfileTitle => 'Delete this profile?';

  @override
  String get deleteProfileMsg => 'Its rules are deleted with it.';

  @override
  String get trayProfile => 'Routing profile';

  @override
  String trayConnectedTo(String server) {
    return 'Connected · $server';
  }

  @override
  String get trayNotConnected => 'Not connected';

  @override
  String get trayConnecting => 'Connecting…';

  @override
  String get traySpeedView => 'Show Speed in Menu Bar';

  @override
  String get quitTitle => 'Quit Splitroute?';

  @override
  String get quitMsg =>
      'It stays on after you quit. Open Splitroute again to turn it off.';

  @override
  String get quitTurnOff => 'Turn Off and Quit';

  @override
  String get quitKeepOn => 'Quit';

  @override
  String quitFailed(String reason) {
    return 'It could not be turned off, so Splitroute stays open: $reason';
  }

  @override
  String get networkCheckTitle => 'Check when the network changes';

  @override
  String get networkCheckDesc =>
      'Another Wi-Fi or cable can change which server is best.';

  @override
  String get showDisconnectMessage => 'Show disconnect message';

  @override
  String get switchedTitle => 'Server switched';

  @override
  String switchedBody(String server, String why) {
    return '$why, so Splitroute is now using $server.';
  }

  @override
  String get killSwitchArmed => 'Active';

  @override
  String get killSwitchNotArmed => 'Starts when you connect';

  @override
  String killSwitchError(String reason) {
    return 'The kill switch could not change: $reason';
  }

  @override
  String get scopeNewList => 'New list…';

  @override
  String get smartListNew => 'New list';

  @override
  String get smartListEdit => 'Edit list';

  @override
  String get smartListName => 'List name';

  @override
  String get smartListNameHint => 'Fast ones';

  @override
  String smartListChosen(int n) {
    return '$n chosen. OpenVPN servers aren\'t listed.';
  }

  @override
  String get smartListEditTip => 'Edit this list';

  @override
  String get smartListDeleteTip => 'Delete this list';

  @override
  String get noProxyServers => 'No proxy servers.';

  @override
  String get editAsJson => 'Edit as JSON';

  @override
  String get editAsForm => 'Edit as form';

  @override
  String get subUdpRelay => 'UDP relay';

  @override
  String get subAllowInsecure => 'Allow insecure certificate';

  @override
  String get subTcpFastOpen => 'TCP Fast Open';

  @override
  String get forcedDefault => 'Default';

  @override
  String get forcedOn => 'On';

  @override
  String get forcedOff => 'Off';

  @override
  String get subForcedNote =>
      'Applied to every server at each update. Allowing insecure certificates lets others read your traffic.';

  @override
  String get addApplications => 'Add applications…';

  @override
  String get latencyNotTested => 'Not tested yet';

  @override
  String get jsonNotValid => 'The JSON is not valid.';

  @override
  String get preferServerDns => 'Prefer server DNS';

  @override
  String get preferServerDnsDesc =>
      'OpenVPN servers use their own DNS servers.';

  @override
  String get fakeIpRange => 'Fake IP range';

  @override
  String fakeIpRangeDefault(String range) {
    return '$range (default)';
  }

  @override
  String get fakeIpRangeNote =>
      'An unused IPv4 range, /8 to /16, like 198.18.0.0/15.';

  @override
  String get fakeIpRangeError =>
      'Enter a non-private IPv4 range from /8 to /16, like 198.18.0.0/15.';

  @override
  String get fakeIp => 'Fake IP';

  @override
  String get fakeIpDesc =>
      'Connections start faster. Rules with IP addresses still look names up.';

  @override
  String get latencyJustNow => 'Just now';

  @override
  String get autoName => 'Auto';

  @override
  String get autoInfoTip => 'How Auto works';

  @override
  String get autoInfoTitle => 'How Auto works';

  @override
  String get autoInfoBody =>
      'Auto tests the servers of this group and uses the best one.\n\nIt keeps testing, even with the app closed, and moves you only when another server is clearly better or yours stops answering.\n\nA sparkle marks the servers it keeps ready. Choose any server to leave Auto.';

  @override
  String get autoActiveTip => 'In Auto\'s active set';

  @override
  String get autoTesting => 'Testing servers…';

  @override
  String autoUsing(String name) {
    return 'Using $name';
  }

  @override
  String autoNoneAnswered(String name) {
    return 'No server answered; staying on $name';
  }

  @override
  String get autoIdle => 'Picks the best server of this group';

  @override
  String get autoModeFastest => 'Fastest';

  @override
  String get autoModeFastestDesc =>
      'The lowest delay. Moves when another server is clearly faster.';

  @override
  String get autoModeStable => 'Stable';

  @override
  String get autoModeStableDesc =>
      'Stays on its server until it stops answering. The fewest changes.';

  @override
  String get autoModeGaming => 'Gaming';

  @override
  String get autoModeGamingDesc =>
      'Low delay and steady. Tests every minute and counts jitter.';

  @override
  String get autoModeFirstAlive => 'Failover';

  @override
  String get autoModeFirstAliveDesc =>
      'The first server of your list that answers.';

  @override
  String get autoModeNew => 'New mode…';

  @override
  String get autoModeEdit => 'Edit this mode';

  @override
  String get autoModeDuplicate => 'Duplicate this mode';

  @override
  String get autoModeDelete => 'Delete this mode';

  @override
  String autoModeCopy(String name) {
    return '$name copy';
  }

  @override
  String get autoModeNewTitle => 'New Auto mode';

  @override
  String get autoModeEditTitle => 'Edit Auto mode';

  @override
  String get autoModeName => 'Name';

  @override
  String get autoModeNameHint => 'For example Night';

  @override
  String get autoModeStrategy => 'How it chooses';

  @override
  String get autoModeActive => 'Servers kept ready';

  @override
  String get autoModeActiveDesc =>
      'The best few after each full test; only these are checked often.';

  @override
  String get autoModeTolMs => 'Move only if faster by';

  @override
  String get autoModeTolPct => 'and by this share of its delay';

  @override
  String get autoModeMinStay => 'Stay at least';

  @override
  String get autoModeInterval => 'Full test every';

  @override
  String valueDefault(String value) {
    return '$value (Default)';
  }

  @override
  String get autoModeJitter => 'Weight of jitter';

  @override
  String get autoModeMaxSwitches => 'Most moves per half hour';

  @override
  String get autoModeServers => 'Servers';

  @override
  String get autoModeWhole => 'The whole group';

  @override
  String get autoModeCountry => 'By country';

  @override
  String autoModeCountryCount(String country, int count) {
    return '$country ($count)';
  }

  @override
  String get autoModeCountryNeedsTwo =>
      'Choose a country with at least two servers.';

  @override
  String autoModeCountryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers have no known country yet. Test them to find out.',
      one: '1 server has no known country yet. Test it to find out.',
    );
    return '$_temp0';
  }

  @override
  String get autoModeSubset => 'Only the servers I choose';

  @override
  String get autoModeRisk =>
      'Frequent tests use data and battery, and a provider may limit you.';

  @override
  String autoModeSecondsN(int n) {
    return '$n s';
  }

  @override
  String get autoModeNeedsTwo =>
      'Choose at least two servers, or the whole group.';

  @override
  String get autoModeRoundRobin => 'Round Robin';

  @override
  String get autoModeRoundRobinDesc =>
      'Spreads connections over the best servers, one after another.';

  @override
  String get autoModeSticky => 'Auto Balanced';

  @override
  String get autoModeStickyDesc =>
      'Spreads sites over the best servers. Each site keeps its server.';

  @override
  String get autoModeStickyShort => 'Spreads sites over the best servers';

  @override
  String get autoModeRoundRobinShort => 'Next server for each connection';

  @override
  String get autoModeFastestShort => 'The lowest delay';

  @override
  String get autoModeFirstAliveShort => 'First server that answers';

  @override
  String get autoModeGamingShort => 'Low delay, steady';

  @override
  String get autoModeStickyTtl => 'Keep a site on its server for';

  @override
  String autoSpreading(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n servers',
      one: '1 server',
    );
    return 'Spreading over $_temp0';
  }

  @override
  String get autoModePerConnectionNote =>
      'Uses several servers at once, so sites see changing addresses and may ask you to sign in again.';

  @override
  String get toolSpeedTest => 'Speed test';

  @override
  String get toolsNote =>
      'Your routing rules apply here too: a site that goes direct shows your real address.';

  @override
  String get directDns => 'Direct DNS';

  @override
  String get directDnsDesc => 'Looks up names that go direct. Tried in order.';

  @override
  String get dnsSystem => 'System';

  @override
  String get dnsSystemDesc => 'The DNS servers set on your network';

  @override
  String dnsListSummary(String first, int count) {
    return '$first +$count';
  }

  @override
  String get dnsListOrder =>
      'Asked in this order. Tick again to move one last.';

  @override
  String get dnsListAdd => 'Add a resolver…';

  @override
  String get dnsListNeedOne => 'Choose at least one resolver.';

  @override
  String dnsListFull(int max) {
    return 'At most $max resolvers.';
  }

  @override
  String get dnsServers => 'DNS servers';

  @override
  String get addNewServer => 'Add new server';

  @override
  String get upgradeTitle => 'Updating Split Route…';

  @override
  String get upgradeBody => 'Just a moment. Keep the app open.';

  @override
  String get upgradeFailedTitle => 'The update could not finish';

  @override
  String get upgradeFailedBody =>
      'Nothing was lost. Try again, or send us the details.';

  @override
  String get serviceUpdate => 'Update';

  @override
  String get serviceInstalling => 'Installing the service';

  @override
  String get serviceUpdating => 'Updating the service';

  @override
  String get servicePassword => 'Enter your password if asked.';

  @override
  String get serviceStarting => 'Almost there.';

  @override
  String get serviceReconnecting => 'Bringing your connection back.';

  @override
  String get serviceReady => 'Ready';

  @override
  String get serviceReadyBody => 'You\'re all set.';

  @override
  String get serviceStepInstall => 'Install';

  @override
  String get serviceStepStart => 'Start';

  @override
  String get serviceStepConnect => 'Connect';

  @override
  String get serviceInstallFailedTitle => 'The service could not be installed';

  @override
  String get serviceInstallFailedBody => 'Try again in a moment.';

  @override
  String get upgradeRetry => 'Try again';

  @override
  String get upgradeCopyDetails => 'Copy details';

  @override
  String get builtinLan => 'Bypass LAN';

  @override
  String get builtinApple => 'Apple services';

  @override
  String get builtinAds => 'Ads and trackers';

  @override
  String get builtinCountry => 'Sites in a country';

  @override
  String get builtinIpv6Desc =>
      'Blocks IPv6, so nothing leaves around the VPN over it.';

  @override
  String get builtinLanDesc => 'Your local network\'s addresses.';

  @override
  String get builtinAppleDesc =>
      'iCloud, the App Store, notifications, updates and Maps.';

  @override
  String get builtinAdsDesc => 'Ads and trackers in apps and on websites.';

  @override
  String get builtinCountryDesc => 'A country\'s websites and addresses.';

  @override
  String get country => 'Country';

  @override
  String get editRules => 'Edit rules';

  @override
  String get hideDisabledRules => 'Hide disabled rules';

  @override
  String get showDisabledRules => 'Show disabled rules';

  @override
  String get dragToReorder =>
      'Drag to reorder: rules apply from the top, the first that matches decides';

  @override
  String get finalRoute => 'Final route';

  @override
  String get finalRouteSub => 'Everything no rule matches';

  @override
  String get ruleSetUrls => 'Rule-set URLs';

  @override
  String get ruleSetUrlsHint =>
      'One sing-box rule-set address per line. Any of them matches.';

  @override
  String get onboardingTitle => 'Welcome to Split Route';

  @override
  String get onboardingSubtitle => 'You can change these later in Settings.';

  @override
  String get region => 'Region';

  @override
  String get regionNote => 'Sites in this country skip the proxy.';

  @override
  String get getStarted => 'Get started';

  @override
  String get builtinRanges => 'Address ranges';

  @override
  String get trayTimeView => 'Show Connection Time in Menu Bar';

  @override
  String get serviceRow => 'Background service';

  @override
  String get serviceRowNote =>
      'Routes your traffic. Asks for your password once.';

  @override
  String get serviceInstallTitle => 'Install service';

  @override
  String get serviceNotInstalled => 'Not installed';

  @override
  String get serviceInstalled => 'Installed';

  @override
  String get serviceNoAnswer =>
      'The service was installed but doesn\'t answer yet. Try again in a moment.';

  @override
  String get builtinApps => 'Bypass apps';

  @override
  String get builtinAppsDesc =>
      'The apps you pick connect directly, outside the proxy.';

  @override
  String get builtinAppsDescAndroid =>
      'The apps you pick are left out of the VPN and connect directly.';

  @override
  String get searchApps => 'Search apps';

  @override
  String get noAppsMatch => 'No apps match';

  @override
  String get appsUnreadable => 'The installed apps could not be read.';

  @override
  String appsChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps chosen',
      one: '1 app chosen',
      zero: 'No apps chosen',
    );
    return '$_temp0';
  }

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps',
      one: '1 App',
    );
    return '$_temp0';
  }

  @override
  String get appsNone => 'No apps selected';

  @override
  String get ruleNameHint => 'Example: Work sites';

  @override
  String get serverNameHint => 'Example: Frankfurt';

  @override
  String get signInUserHint => 'Your username';

  @override
  String get signInPasswordHint => 'Your password';

  @override
  String get signInKeyPasswordHint => 'The private key\'s password';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get share => 'Share';

  @override
  String get noConfigLink => 'Some of its settings don\'t fit in a link.';

  @override
  String get exportSingBoxJson => 'Export sing-box JSON';

  @override
  String get exportOpenVpnProfile => 'Export OpenVPN profile';

  @override
  String get exportWireGuardConf => 'Export WireGuard configuration';

  @override
  String get shareServerNote =>
      'Anyone who gets these can connect with your account on this server.';

  @override
  String get shareSubscriptionNote =>
      'Anyone with this address can use your subscription.';

  @override
  String get savedFile => 'Saved';

  @override
  String get qrScanHint => 'Scan it with the app on another device.';

  @override
  String get export => 'Export';

  @override
  String get shareAndExport => 'Share & export';

  @override
  String get saveImage => 'Save image';

  @override
  String get connections => 'Live connections';

  @override
  String connOpenTab(int count) {
    return 'Active ($count)';
  }

  @override
  String connClosedTab(int count) {
    return 'Closed ($count)';
  }

  @override
  String get connPause => 'Pause updates';

  @override
  String get connResume => 'Resume updates';

  @override
  String get connCloseAll => 'Terminate listed connections';

  @override
  String connCloseAllMsg(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connections',
      one: '1 connection',
    );
    return '$_temp0 will be terminated. Apps usually reconnect at once, by the current rules.';
  }

  @override
  String get connClose => 'Terminate';

  @override
  String get connCloseTitle => 'Terminate connection?';

  @override
  String get connCloseFailed => 'The connection could not be terminated.';

  @override
  String get connCopy => 'Copy address';

  @override
  String get connSearch => 'Search sites, apps, rules, servers…';

  @override
  String get connSort => 'Sort by';

  @override
  String get connSortNewest => 'Newest';

  @override
  String get connSortLongest => 'Longest';

  @override
  String get connSortSpeed => 'Fastest';

  @override
  String get connSortData => 'Most traffic';

  @override
  String get connNoneOpen => 'Nothing is connected';

  @override
  String get connNoneOpenMsg =>
      'Open a site or an app and its connections show up here.';

  @override
  String get connNoneClosed => 'No closed connections';

  @override
  String get connNoneClosedMsg => 'Connections that end are listed here.';

  @override
  String get connNoMatch => 'No matches';

  @override
  String get connNoMatchMsg => 'No connection matches your search.';

  @override
  String get connOff => 'The VPN is off';

  @override
  String get connOffMsg => 'Connect to see what goes through it.';

  @override
  String get connOldServiceTitle => 'The service needs an update';

  @override
  String get connOldService =>
      'The service is too old to list connections. Update it in Advanced settings.';

  @override
  String get connRuleDefault => 'Default route';

  @override
  String get connRuleBypass => 'Server\'s own bypass';

  @override
  String get connAddress => 'Address';

  @override
  String get connPort => 'Port';

  @override
  String get connKind => 'Type';

  @override
  String get connPing => 'Ping';

  @override
  String get connPingApp => 'Unknown for pings';

  @override
  String get connApp => 'App';

  @override
  String get connSource => 'From';

  @override
  String get connRule => 'Rule';

  @override
  String get connRoute => 'Route';

  @override
  String get connStarted => 'Started';

  @override
  String get connDuration => 'Duration';

  @override
  String get connIsOpen => 'Active';

  @override
  String get connIsClosed => 'Closed';

  @override
  String get ruleCreate => 'Create rule';

  @override
  String get ruleAddToHelp => 'Choose how it should connect.';

  @override
  String get ruleYours => 'Add it to one of your rules';

  @override
  String get ruleStartFirst => 'Start your first rule with it';

  @override
  String get ruleStartNew => 'Create a new rule';

  @override
  String get ruleStartNewHelp => 'Direct, Block, Proxy or one server';

  @override
  String get ruleDoesDirect => 'Connects without the VPN';

  @override
  String get ruleDoesBlock => 'Can\'t connect at all';

  @override
  String get ruleDoesTunnel => 'Connects through the VPN';

  @override
  String get ruleMatchSite => 'This address and all its subdomains';

  @override
  String get ruleMatchAddress => 'Only this address';

  @override
  String get ruleMatchApp => 'Everything this app sends';

  @override
  String get ruleAddTo => 'Add to a rule';

  @override
  String get ruleQuickDirect => 'Custom Direct List';

  @override
  String get ruleQuickBlock => 'Custom Block List';

  @override
  String get ruleIsOff => 'this rule is off';

  @override
  String get ruleHasIt => 'Already in this rule';

  @override
  String ruleAskedAfter(String rule) {
    return 'May have no effect: “$rule” comes first.';
  }

  @override
  String ruleAddedTo(String rule) {
    return 'Added to “$rule”';
  }

  @override
  String get connRuleWhat => 'What should the rule match?';

  @override
  String get tunStack => 'TUN stack';

  @override
  String get tunStackDesc => 'Try gVisor if nothing loads. It uses more CPU.';

  @override
  String get tunStackSystem => 'System';

  @override
  String get connBlocked => 'Blocked';

  @override
  String connBlockedTab(int count) {
    return 'Blocked ($count)';
  }

  @override
  String get connSortAttempts => 'Most attempts';

  @override
  String get connNoneBlocked => 'Nothing was blocked';

  @override
  String get connNoneBlockedMsg => 'Blocked requests show up here.';

  @override
  String get connAttempts => 'Attempts';

  @override
  String get connFirstTry => 'First blocked';

  @override
  String get connLastTry => 'Last blocked';

  @override
  String get autoModeSpeed => 'Highest Speed';

  @override
  String get autoModeSpeedDesc =>
      'Uses the fastest of the 5 lowest-delay servers. Downloads up to 48 MB an hour while in use.';

  @override
  String get autoModeSpeedShort => 'Fastest download, uses data';

  @override
  String get tunExclude => 'Networks outside the VPN';

  @override
  String get tunExcludeDesc => 'Addresses that never use the VPN.';

  @override
  String get tunExcludeNote =>
      'One per line. They skip rules and the kill switch.';

  @override
  String get tunExcludeNone => 'None';

  @override
  String tunExcludeCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n networks',
      one: '1 network',
    );
    return '$_temp0';
  }

  @override
  String tunExcludeInvalid(String entry) {
    return '\"$entry\" is not an address or a network.';
  }

  @override
  String tunExcludeTooWide(String entry) {
    return '\"$entry\" is too wide: at least /8 for IPv4 and /16 for IPv6.';
  }

  @override
  String tunExcludeOwn(String entry) {
    return '\"$entry\" covers addresses the VPN itself uses.';
  }

  @override
  String tunExcludeTooMany(int n) {
    return 'At most $n networks.';
  }

  @override
  String get tunExcludeOldService =>
      'Not in effect: the installed service is too old. Update it below.';

  @override
  String get otherVpn => 'Other VPN\'s address';

  @override
  String get otherVpnDesc =>
      'Lets another VPN, such as NetBird, work while the kill switch is on.';

  @override
  String get otherVpnNote =>
      'Your own address in that VPN, one per line. Its traffic skips rules and the kill switch.';

  @override
  String otherVpnInvalid(String entry) {
    return '\"$entry\" is not a single IPv4 address.';
  }

  @override
  String otherVpnNetwork(String entry) {
    return '\"$entry\" is this Mac\'s address on your network. It would turn the kill switch off for everything.';
  }

  @override
  String otherVpnTooMany(int n) {
    return 'At most $n addresses.';
  }

  @override
  String get trayRecent => 'Recent';

  @override
  String get trayTest => 'Test Servers';

  @override
  String get trayImportClipboard => 'Import from Clipboard';

  @override
  String get trayImportScreen => 'Scan QR Code on Screen';

  @override
  String get hotkeys => 'Keyboard shortcuts';

  @override
  String get hotkeysNote => 'They work in every app while Split Route runs.';

  @override
  String get hotkeyToggle => 'Connect or disconnect';

  @override
  String get hotkeyNextProfile => 'Next routing profile';

  @override
  String get hotkeySet => 'Set…';

  @override
  String get hotkeyPress => 'Press the keys.';

  @override
  String get hotkeyNeedsModifier =>
      'Use a letter, a digit or an arrow with ⌘, ⌥ or ⌃, or a function key.';

  @override
  String hotkeyUsed(String action) {
    return 'Already used for \"$action\".';
  }

  @override
  String get hotkeyRefused =>
      'macOS refused these keys: another app uses them.';

  @override
  String get proxyAuthLanDesc =>
      'Not encrypted. Share only on a network you trust.';

  @override
  String get proxyAuthLanOff =>
      'Off: anyone on this network can use your server and its data.';

  @override
  String proxyShareFailed(String why) {
    return 'Not shared: $why';
  }

  @override
  String get routeTestAsk => 'Test';

  @override
  String get leakTest => 'Leak test';

  @override
  String get speedStart => 'Start';

  @override
  String get speedAgain => 'Test again';

  @override
  String get speedStop => 'Stop';

  @override
  String get speedDown => 'Download';

  @override
  String get speedUp => 'Upload';

  @override
  String get speedBusyPing => 'Busy ping';

  @override
  String get speedPing => 'Ping';

  @override
  String get speedJitter => 'Jitter';

  @override
  String get speedNoVpn => 'Without the VPN';

  @override
  String get speedNever => 'Not measured yet';

  @override
  String get speedFailedPlain => 'The test stopped before it finished.';

  @override
  String get subscriptionUpdateFailed =>
      'The subscription could not be updated.';

  @override
  String get toolOldService =>
      'The service is too old for this test. Update it in Advanced settings.';

  @override
  String get leakStart => 'Check for leaks';

  @override
  String get leakAgain => 'Check again';

  @override
  String get leakRunning => 'Checking…';

  @override
  String get leakSafe => 'No leaks found';

  @override
  String get leakFound => 'Your own connection is visible';

  @override
  String get leakByRule => 'Visible only where your rules allow it';

  @override
  String get leakUnknown => 'Some checks gave no clear answer';

  @override
  String get leakOwn => 'Your own address';

  @override
  String get leakNotKnown => 'Not known';

  @override
  String get leakAddress => 'IP address';

  @override
  String get leakDns => 'DNS';

  @override
  String get leakWebrtc => 'WebRTC';

  @override
  String get testHistory => 'History';

  @override
  String get testHistoryClear => 'Clear history';

  @override
  String get testHistoryClearMsg => 'Every result in this list is deleted.';

  @override
  String get leakAbout => 'About this test';

  @override
  String get testHistoryDelete => 'Delete this result?';

  @override
  String get testHistoryDeleteMsg => 'It is removed from the history.';

  @override
  String inMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n minutes',
      one: 'In $n minute',
    );
    return '$_temp0';
  }

  @override
  String inHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n hours',
      one: 'In $n hour',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '$n minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '$n hour ago',
    );
    return '$_temp0';
  }

  @override
  String get leakIpv4 => 'IPv4';

  @override
  String get leakIpv6 => 'IPv6';

  @override
  String get leakAddressLeak => 'Sites see your own address.';

  @override
  String get leakDnsLeak =>
      'Your internet provider sees the names of the sites you open.';

  @override
  String get leakWebrtcLeak =>
      'Browser calls can show your address. Turn on Block STUN in Advanced.';

  @override
  String get leakIpv6Leak =>
      'Sites see your own IPv6 address. Turn on Block IPv6 in Advanced.';

  @override
  String get leakCheckUnknown => 'No clear answer. Try again in a moment.';

  @override
  String leakRule(String rule) {
    return 'The test\'s site goes outside the VPN because of “$rule”.';
  }

  @override
  String get leakRuleDefault =>
      'The test\'s site goes outside the VPN because your default route is direct.';

  @override
  String get leakNeedsVpn => 'Turn on the VPN to check';

  @override
  String get leakProxyMode =>
      'Only programs using the proxy are covered. Test that browser below.';

  @override
  String get leakNote =>
      'Asks ipify.org, bash.ws and a Cloudflare or Google STUN server through the VPN, and one address service outside it. A browser with its own DNS may differ.';

  @override
  String get moreRouteTitle => 'Where does a site go?';

  @override
  String get moreWarpHint => 'Cloudflare\'s network';

  @override
  String get moreWhyHint => 'Finds the problem and fixes it';

  @override
  String get moreLiveHint => 'What\'s open now';

  @override
  String get moreRouteHint => 'Proxy, direct or blocked';

  @override
  String get moreBrowserHint => 'Speed and leak test sites';

  @override
  String get moreInBrowser => 'Test in your browser';

  @override
  String get speedLoss => 'Packet loss';

  @override
  String get speedNoLoss =>
      'No UDP answer came back through this connection. The server may not carry UDP, or something on the way blocks it.';

  @override
  String get todayUsage => 'Today\'s usage';

  @override
  String get speedProvider => 'Provider';

  @override
  String get speedServer => 'Test server';

  @override
  String get speedData => 'Data used';

  @override
  String get leakNever => 'Not checked yet';

  @override
  String get leakSeen => 'Seen from outside';

  @override
  String get leakNotSeen => 'Not visible';

  @override
  String get leakOwnProvider => 'Your provider';

  @override
  String get speedTesting => 'Testing…';

  @override
  String get license => 'License';

  @override
  String get licenseDesc =>
      'Copyright (C) 2026 Split Route. Free software: you may share and change it under this license. It comes with no warranty.';

  @override
  String get licenses => 'Licenses';

  @override
  String get searchPackages => 'Search packages…';

  @override
  String get noPackages => 'No package has this name.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get listComma => ', ';

  @override
  String get subAlertTitle => 'Subscription running out';

  @override
  String subAlertData(String amount) {
    return '$amount of data left';
  }

  @override
  String get updateClosed => 'Updates run with the app closed too';

  @override
  String get serverDownTitle => 'Server isn\'t working';

  @override
  String serverDownAuto(String server) {
    return '“$server” stopped answering. Switch to Auto to use one that works?';
  }

  @override
  String serverDownMsg(String server) {
    return '“$server” stopped answering. Choose another server.';
  }

  @override
  String get serverDownSwitch => 'Switch to Auto';

  @override
  String get serverDownNotify => 'Notify when the server stops answering';

  @override
  String get serverDownNotifyDesc =>
      'A notification, or a message in the app while it is open.';

  @override
  String serverDownNotice(String server) {
    return '“$server” stopped answering. See why, and what gets you back online.';
  }

  @override
  String get ruleGroupNetwork => 'Network you are on';

  @override
  String get fNetworkType => 'Kind of network';

  @override
  String get fNetworkTypeHint => 'How this device reaches the internet.';

  @override
  String get netWifi => 'Wi-Fi';

  @override
  String get netEthernet => 'Ethernet';

  @override
  String get netCellular => 'Mobile data';

  @override
  String get fRouter => 'Router';

  @override
  String get fRouterHint => 'Stands for the network: macOS hides Wi-Fi names.';

  @override
  String get fWifiSsid => 'Wi-Fi name';

  @override
  String get fWifiSsidHint => 'Exactly as your phone shows it, capitals too.';

  @override
  String get fWifiBssid => 'Access point';

  @override
  String get fWifiBssidHint =>
      'The BSSID of one access point, if the name is not enough.';

  @override
  String get useCurrentNetwork => 'Use the current network';

  @override
  String get ruleNetworkNote =>
      'To match a site only on this network, set the logic to AND.';

  @override
  String get wifiAccessNote =>
      'Android needs location allowed all the time to tell the Wi-Fi\'s name. Used only for these rules and trusted networks.';

  @override
  String get wifiNoAccess =>
      'Wi-Fi rules won\'t apply until location is allowed all the time.';

  @override
  String get networkNotFound => 'Could not read the current network.';

  @override
  String get networkOldService =>
      'The service is too old for these settings. Update it.';

  @override
  String get dnsDhcp => 'DHCP';

  @override
  String get dnsDhcpDesc => 'The DNS servers your router hands out';

  @override
  String get dnsSection => 'DNS';

  @override
  String get tunSection => 'Tunnel';

  @override
  String get dnsHosts => 'Hosts';

  @override
  String get dnsHostsDesc => 'Names you give an address yourself.';

  @override
  String get dnsHostsNote => 'One per line: an address, then its names.';

  @override
  String dnsHostsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n names',
      one: '1 name',
    );
    return '$_temp0';
  }

  @override
  String dnsHostsError(String entry) {
    return '\"$entry\" is not an address and its names.';
  }

  @override
  String get mdns => 'Local devices (.local)';

  @override
  String get mdnsDesc =>
      'Asks devices on your network for names ending in .local. Turn it off if your company\'s domain ends in .local.';

  @override
  String get dnsCache => 'DNS cache';

  @override
  String get dnsCacheDesc => 'Keeps answers so names are looked up less often.';

  @override
  String get dnsCacheSize => 'Cache size';

  @override
  String dnsCacheNames(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n names',
    );
    return '$_temp0';
  }

  @override
  String get dnsStale => 'Use expired answers';

  @override
  String get dnsStaleDesc =>
      'Faster answers. A site that just moved may fail once.';

  @override
  String get udpTimeout => 'UDP timeout';

  @override
  String get udpTimeoutDesc => 'How long a quiet UDP connection is kept.';

  @override
  String get udpMapping => 'UDP mapping';

  @override
  String get udpMappingDesc =>
      'When an app gets a new connection. Any address suits games and calls.';

  @override
  String get udpFiltering => 'UDP filtering';

  @override
  String get udpFilteringDesc => 'Who may send packets back to an app.';

  @override
  String get udpAny => 'Any address';

  @override
  String get udpPerAddress => 'Same address';

  @override
  String get udpPerPort => 'Same address and port';

  @override
  String get udpNatMax => 'UDP connections';

  @override
  String get udpNatMaxDesc => 'The most kept at once.';

  @override
  String get autoConnect => 'Automatic connection';

  @override
  String get autoConnectRow => 'Connect on networks you don\'t trust';

  @override
  String get autoConnectDesc =>
      'Turns the VPN on when you join other Wi-Fi, and off on a trusted network.';

  @override
  String get autoConnectDescKill =>
      'Connects on other Wi-Fi. The kill switch keeps it on in trusted networks too.';

  @override
  String get autoConnectMobile => 'Also on mobile data';

  @override
  String get autoConnectNote =>
      'Works while the app is running. A network is known by its router\'s address, which can be faked.';

  @override
  String get autoConnectNoteAndroid =>
      'Works with the app closed, so a quiet notification stays while it is on. Another app\'s VPN is left alone. Trusted Wi-Fi needs location allowed all the time, and can be faked.';

  @override
  String get autoConnectNoAccess =>
      'Allow location all the time to trust a Wi-Fi.';

  @override
  String get autoConnectFailed => 'Split Route couldn\'t connect by itself';

  @override
  String get autoConnectFailedTap =>
      'You are on a network you don\'t trust. Open the app to connect.';

  @override
  String get autoConnectOff => 'Disconnected';

  @override
  String get autoConnectOffDesc => 'You are on a trusted network.';

  @override
  String get trustedNetworks => 'Trusted networks';

  @override
  String get trustedNetworksDesc => 'The VPN stays off on these.';

  @override
  String get trustedAdd => 'Add this network';

  @override
  String get trustedAlready => 'This network is trusted already.';

  @override
  String get trustedName => 'Name this network';

  @override
  String get trustedNameHint => 'Home';

  @override
  String get trustedNameNote => 'Only for you to recognize it in the list.';

  @override
  String get trustedNameEmpty => 'Enter a name.';

  @override
  String get trustedRemoveTitle => 'Stop trusting this network?';

  @override
  String trustedRemoveMsg(String name) {
    return 'The VPN will turn on when you join $name.';
  }

  @override
  String trustedPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n access points',
    );
    return '$_temp0';
  }

  @override
  String get warpSetupTitle => 'Set up WARP';

  @override
  String get warpSetupTap => 'Tap to set it up';

  @override
  String get warpSetupFree => 'Free account';

  @override
  String get warpSetupFreeDesc => 'Made now, with no name or email.';

  @override
  String get warpSetupTerms =>
      'By continuing you agree to Cloudflare\'s terms.';

  @override
  String get warpSetupGo => 'Agree and continue';

  @override
  String get warpWelcomeTitle => 'Connect with Cloudflare WARP';

  @override
  String get warpWelcomeDesc =>
      'Free and encrypted, with or without your own server.';

  @override
  String get warpUseAlone => 'On its own';

  @override
  String get warpUseAloneDesc => 'No other server needed.';

  @override
  String get warpUseAfterDesc => 'Sites see Cloudflare, not your server.';

  @override
  String get warpUseBeforeDesc => 'For networks that block your server.';

  @override
  String get warpWelcomeFree => 'Create free account';

  @override
  String get warpWelcomeLicense => 'Use a license key';

  @override
  String get warpReady => 'WARP is ready. It\'s in your servers too.';

  @override
  String get warpNotListed => 'Not in your servers';

  @override
  String get backup => 'Backup';

  @override
  String get backupSave => 'Back up';

  @override
  String get backupSaveDesc =>
      'Servers, rules, settings and statistics in one file.';

  @override
  String get backupSaveGo => 'Back up';

  @override
  String get backupRestore => 'Restore a backup';

  @override
  String get backupRestoreDesc => 'Replaces everything in the app.';

  @override
  String get backupChoose => 'Choose file';

  @override
  String get backupRestoreGo => 'Restore';

  @override
  String get backupSaveNote =>
      'The file holds your server passwords and keys, so it is encrypted. A lost password can\'t be recovered. WARP\'s license key is included, its account isn\'t.';

  @override
  String get backupRestoreNote =>
      'This replaces your servers, rules, settings and statistics, and disconnects you.';

  @override
  String get backupAgain => 'Repeat password';

  @override
  String get backupShort => 'Use at least 8 characters.';

  @override
  String get backupDiffer => 'The passwords don\'t match.';

  @override
  String get backupWrong => 'Wrong password, or a damaged file.';

  @override
  String get backupNewer =>
      'This backup is from a newer version. Update the app first.';

  @override
  String get backupNotOne => 'This isn\'t a Split Route backup.';

  @override
  String get backupFailed => 'That didn\'t work. Try again.';

  @override
  String get whyTitle => 'Why isn\'t it working?';

  @override
  String get whyAgain => 'Check again';

  @override
  String get whyChecking => 'Checking';

  @override
  String get whyCheckingDesc => 'This takes a few seconds.';

  @override
  String get whyFound => 'Found the problem';

  @override
  String get whyMaybe => 'Worth a look';

  @override
  String get whyFine => 'Everything works';

  @override
  String get whyFineDesc =>
      'If one site still fails, the problem is likely the site.';

  @override
  String get whyReport => 'Report';

  @override
  String get whyReportDesc =>
      'Addresses, names and keys are taken out. Read it before you send it.';

  @override
  String get logs => 'Logs';

  @override
  String get logsDesc => 'What the service and this app have been doing.';

  @override
  String get logsSearch => 'Search logs…';

  @override
  String get logsAll => 'Everything';

  @override
  String get logsWarnings => 'Warnings and errors';

  @override
  String get logsErrors => 'Errors only';

  @override
  String get logsApp => 'This app';

  @override
  String get logsShow => 'Show';

  @override
  String get logsClear => 'Clear the view';

  @override
  String get logsClearTitle => 'Clear the logs?';

  @override
  String get logsClearMsg =>
      'The lines shown now go away, from every filter. New ones keep coming.';

  @override
  String get logsClearAppMsg =>
      'The app\'s messages are deleted. The service\'s lines stay.';

  @override
  String get logsClearConfirm => 'Clear';

  @override
  String get logsLatest => 'Jump to latest';

  @override
  String get logsLine => 'Log line';

  @override
  String get logsTimes => 'Times count from when the engine started.';

  @override
  String get logsNone => 'Nothing logged yet';

  @override
  String get logsNoneMsg => 'Connect, and what the service does shows up here.';

  @override
  String get logsNoneApp => 'No messages from the app';

  @override
  String get logsNoneAppMsg => 'Problems in the app itself show up here.';

  @override
  String get logsDown => 'The service isn\'t answering';

  @override
  String get logsDownMsg => 'Its log can be read when it runs.';

  @override
  String get logsNoMatchMsg => 'No line matches your search or filter.';

  @override
  String get logsAddresses => 'Include addresses';

  @override
  String get logsAddressesDesc =>
      'Also shows the sites, apps and names you used.';

  @override
  String get logsShareDesc => 'Read it before you send it.';

  @override
  String get whyOk => 'OK';

  @override
  String get whyLook => 'Check this';

  @override
  String get whyProblem => 'Problem';

  @override
  String get whySkipped => 'Not checked';

  @override
  String get whyStepService => 'Background service';

  @override
  String get whyStepInternet => 'Internet';

  @override
  String get whyStepServer => 'Server';

  @override
  String get whyStepSignIn => 'Sign-in';

  @override
  String get whyStepConnection => 'Connection';

  @override
  String get whyStepWebsites => 'Websites';

  @override
  String get whyStepRules => 'Routing rules';

  @override
  String get whySignIn => 'Sign in';

  @override
  String get whyOpenServers => 'Open Servers';

  @override
  String get whyOpenWarp => 'Open WARP';

  @override
  String get whyOpenAdvanced => 'Open Advanced';

  @override
  String get whyOpenRouting => 'Open Routing';

  @override
  String get whyServiceDown => 'The background service isn\'t running.';

  @override
  String get whyServiceOld => 'The background service needs an update.';

  @override
  String get whyServiceError =>
      'The background service didn\'t answer. Check again.';

  @override
  String get whyBlocked =>
      'The kill switch blocks the internet until you connect.';

  @override
  String get whyNoNetwork => 'This device isn\'t on any network.';

  @override
  String get whyOffline => 'Your network has no internet.';

  @override
  String get whyFiltered =>
      'Your network blocks common addresses, but your server works.';

  @override
  String get whyDns => 'Your network can\'t look up site names.';

  @override
  String get whyUnknown => 'Your network couldn\'t be checked.';

  @override
  String get whyNoServer => 'No server is chosen.';

  @override
  String get whyWarpSetup => 'WARP isn\'t set up yet.';

  @override
  String get whyServerSettings => 'This server\'s settings don\'t work.';

  @override
  String get whyNeedsAuth => 'This server needs you to sign in.';

  @override
  String get whyAuthRefused => 'The server refused your sign-in.';

  @override
  String get whyNoAnswer => 'Your server isn\'t answering.';

  @override
  String get whyFailed => 'The server answers, but the connection failed.';

  @override
  String get whyOff => 'Everything looks fine, but you\'re disconnected.';

  @override
  String get whyWarpWaiting => 'WARP is still connecting.';

  @override
  String get whyWebsites => 'You\'re connected, but nothing gets through.';

  @override
  String get whyWebsitesDns =>
      'You\'re connected, but site names can\'t be looked up. Check your DNS settings.';

  @override
  String get whyProxy => 'Only apps set to use the proxy go through the VPN.';

  @override
  String get whyRulesBlock =>
      'Your routing profile blocks everything no rule matches.';

  @override
  String get whyRulesDirect =>
      'Your routing profile sends everything no rule matches outside the VPN.';

  @override
  String get whyUnreachable =>
      'Your server can\'t be reached. It\'s down, or your network blocks it.';

  @override
  String get whyHandshake =>
      'Your server is there, but the connection to it is cut. Your network may be blocking it.';

  @override
  String get whySubExpired =>
      'The subscription this server is from has expired.';

  @override
  String get whySubData =>
      'The subscription this server is from has no data left.';

  @override
  String get whyClock =>
      'This device\'s clock is wrong, which some servers refuse. Turn on automatic date and time.';

  @override
  String get whyPortal =>
      'This network wants you to sign in on its page first.';

  @override
  String get whyFixedTitle => 'Fixed';

  @override
  String get whyFixedDesc => 'You\'re connected, and websites open.';

  @override
  String get fixTitle => 'Ways to fix it';

  @override
  String get fixSearching => 'Trying other ways to connect';

  @override
  String fixTried(int done, int total) {
    return '$done of $total';
  }

  @override
  String get fixNone =>
      'None of the other ways or servers answered. Try another network, such as mobile data.';

  @override
  String fixWorks(int ms) {
    return 'Works now, $ms ms';
  }

  @override
  String get fixReconnect => 'Connect again';

  @override
  String get fixWhole => 'Stop splitting the TLS handshake';

  @override
  String get fixChrome => 'Look like Chrome';

  @override
  String fixServer(String server) {
    return 'Use $server';
  }

  @override
  String get fixAuto => 'Switch to Auto';

  @override
  String get fixAutoDesc => 'Keeps you on a server that works.';

  @override
  String fixProvider(String name) {
    return 'Renew $name';
  }

  @override
  String get fixProviderDesc => 'Opens your provider\'s page.';

  @override
  String fixUpdate(String name) {
    return 'Update $name';
  }

  @override
  String get fixUpdateDesc => 'Your provider may have new addresses.';

  @override
  String get fixDns => 'Go back to the default DNS';

  @override
  String get fixDnsDesc => 'Removes the DNS servers you chose.';

  @override
  String get fixPortal => 'Open the sign-in page';

  @override
  String get fixPortalDesc =>
      'Disconnects first. Connect again after you sign in.';

  @override
  String get fixApply => 'Use';

  @override
  String get fixOpen => 'Open';

  @override
  String get warpFind => 'Find a working address';

  @override
  String get warpFindDesc => 'For networks that block WARP.';

  @override
  String get warpFindGo => 'Find';

  @override
  String get warpFindTitle => 'Find a WARP address';

  @override
  String get warpFindOffTitle => 'Disconnect to search?';

  @override
  String get warpFindOffMsg =>
      'The search works only while you\'re disconnected. You\'ll be reconnected when it\'s done.';

  @override
  String get warpFindOff => 'Disconnect and search';

  @override
  String get warpFindStarting => 'Starting';

  @override
  String warpFindProgress(int done, int total) {
    return 'Tried $done of $total';
  }

  @override
  String get warpFindFailed => 'The search stopped. Try again.';

  @override
  String get warpFindNone =>
      'None answered. Try the other protocol, or use WARP after a server.';

  @override
  String warpFindCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count work',
      one: '1 works',
    );
    return '$_temp0, fastest first.';
  }

  @override
  String get warpFindUse => 'Use';

  @override
  String get warpFindDone => 'WARP uses the new address.';

  @override
  String get warpRestoredFree =>
      'Your WARP license key wasn\'t accepted. WARP uses a free account.';

  @override
  String get warpWithout => 'Without WARP';

  @override
  String get warpNoAccount => 'No account yet';

  @override
  String get warpNoAccountDesc => 'Free, or with a license key.';

  @override
  String get warpSetUp => 'Set up';

  @override
  String get warpIsServer => 'Not used while WARP is your server.';

  @override
  String get warpAfter => 'After server';

  @override
  String get warpBefore => 'Before server';

  @override
  String get warpOffDesc => 'Sites see your server\'s address.';

  @override
  String get warpAfterDesc =>
      'Sites see Cloudflare\'s address, and your server sees only WARP.';

  @override
  String get warpBeforeDesc =>
      'Your network sees only WARP. It can help when your server is blocked.';

  @override
  String get warpConnection => 'Connection';

  @override
  String get warpAfterNote =>
      'Rules that name a server skip WARP. Expect some extra delay.';

  @override
  String get warpBeforeNote =>
      'If it doesn\'t connect, try another protocol, port or server name.';

  @override
  String get protocol => 'Protocol';

  @override
  String get warpProtocolAfter =>
      'HTTP/2 works through every server; the others need UDP.';

  @override
  String get warpProtocolBefore => 'HTTP/2 uses TCP, the others UDP.';

  @override
  String get warpAddress => 'Cloudflare address';

  @override
  String get warpAddressDesc => 'Another one, if this is blocked.';

  @override
  String get warpAddressNote => 'Leave empty for the usual address.';

  @override
  String get warpAddressError => 'Enter an IP address, without a port.';

  @override
  String get warpPort => 'Port';

  @override
  String get warpName => 'Server name';

  @override
  String get warpNameDesc => 'What a filter sees you connect to.';

  @override
  String get warpNameNote => 'Leave empty for the usual name.';

  @override
  String get warpNameError => 'Enter a host name, such as www.example.com.';

  @override
  String get warpAccount => 'Account';

  @override
  String get warpFree => 'Free account';

  @override
  String get warpRenew => 'New account';

  @override
  String get warpRenewTitle => 'Make a new WARP account?';

  @override
  String get warpRenewMsg => 'It replaces the one on this device.';

  @override
  String get warpRenewDone => 'New account made';

  @override
  String get warpLicense => 'License key';

  @override
  String get warpLicenseDesc => 'Get WARP+ with a key from Cloudflare\'s app';

  @override
  String get warpLicenseAdd => 'Add license key';

  @override
  String get warpLicenseNote =>
      'From Cloudflare\'s 1.1.1.1 app, where you have WARP+.';

  @override
  String get warpLicenseError => 'A key looks like xxxxxxxx-xxxxxxxx-xxxxxxxx.';

  @override
  String get warpLicenseRemove => 'Remove license';

  @override
  String get warpLicenseRemoveTitle => 'Remove the license key?';

  @override
  String get warpLicenseRemoveMsg =>
      'WARP goes back to a free account. The key still works elsewhere.';

  @override
  String get warpLicenseRemoved => 'License key removed';

  @override
  String get warpData => 'WARP+ data';

  @override
  String get warpDataUnlimited => 'Unlimited';

  @override
  String get warpDataUsed => 'Used';

  @override
  String warpCreatedOn(String date) {
    return 'Created $date';
  }

  @override
  String warpDeviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
    );
    return '$_temp0';
  }

  @override
  String get warpRenewDesc => 'Replaces the one on this device';

  @override
  String warpLicenseEnding(String end) {
    return 'Ends in $end';
  }

  @override
  String get warpLicenseDone => 'License key added';

  @override
  String get warpLicenseRefused => 'Cloudflare refused this license key.';

  @override
  String get warpAccountGone =>
      'Cloudflare no longer knows this account. Make a new one.';

  @override
  String get warpUnreachable =>
      'Couldn\'t reach Cloudflare. If the VPN is off, turn it on and try again.';

  @override
  String get warpTerms => 'Terms of Service';

  @override
  String get warpPrivacy => 'Privacy Policy';

  @override
  String get warpOldService =>
      'WARP needs a newer service. Update it in Settings > Advanced.';

  @override
  String get warpDevice => 'This device';

  @override
  String get warpServerNode => 'Server';

  @override
  String get warpInternet => 'Internet';

  @override
  String warpDefault(String value) {
    return 'Default ($value)';
  }

  @override
  String get pause => 'Pause';

  @override
  String pauseFor(String time) {
    return 'Pause for $time';
  }

  @override
  String get resume => 'Resume now';

  @override
  String get stayOff => 'Stay disconnected';

  @override
  String get homePaused => 'Paused';

  @override
  String pausedFor(String time) {
    return 'Paused - $time';
  }

  @override
  String get stopTitle => 'Pause or disconnect?';

  @override
  String get stopMsg => 'Traffic uses your normal connection meanwhile.';

  @override
  String get pauseFailedTap => 'The pause is over. Open the app to connect.';

  @override
  String get proxyPasswordRule =>
      'Use 8 to 64 English letters, digits or symbols, except : @ /';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get trayModeTun => 'Connection mode: TUN';

  @override
  String get trayModeProxy => 'Connection mode: Proxy';

  @override
  String trayProfileOf(String name) {
    return 'Routing profile: $name';
  }

  @override
  String get killSwitchWhen => 'When to block';

  @override
  String get killSwitchDrops => 'If the connection drops';

  @override
  String get killSwitchDropsDesc => 'Not when you disconnect.';

  @override
  String get killSwitchAlways => 'Any time the VPN is off';

  @override
  String get killSwitchAlwaysDesc => 'Even when you disconnect.';

  @override
  String get killSwitchProxyNote => 'Not in proxy mode';

  @override
  String get killSwitchTileDrops => 'If it drops';

  @override
  String get killSwitchTileAlways => 'Always';

  @override
  String get pillBlocked => 'Internet blocked';

  @override
  String get stopBlockedMsg => 'The kill switch blocks the internet meanwhile.';

  @override
  String get quitBlockedMsg =>
      'If you turn it off, the kill switch keeps the internet blocked.';

  @override
  String get confirmKillSwitchAlwaysMsg =>
      'Traffic will leave unprotected whenever the VPN is off or drops.';

  @override
  String get serviceUpdatePassword =>
      'This version of the app needs it. Enter your password if asked.';

  @override
  String get serviceBlocking =>
      'Traffic is blocked until your connection is back.';

  @override
  String get controlTitle => 'Agents and command line';

  @override
  String get moreControlHint => 'Let AI agents and scripts run the app';

  @override
  String get controlHero => 'Let your AI run your VPN';

  @override
  String get controlHeroText =>
      'Say what you want in your own words. Your agent adds the rules, picks the servers and changes the settings, and asks you before anything risky.';

  @override
  String get controlSwitchHint =>
      'Lets AI agents and the command line use the app.';

  @override
  String get controlSwitchOn =>
      'AI agents and the command line can use the app now.';

  @override
  String get controlStateOn => 'Ready for agents';

  @override
  String get controlStateFailed => 'Could not start';

  @override
  String get controlSwitch => 'MCP server';

  @override
  String controlFailed(String why) {
    return 'It could not start: $why';
  }

  @override
  String get controlChatAllowed => 'You allowed it';

  @override
  String get controlChatDone => 'Done. Your bank now goes past the VPN.';

  @override
  String get controlSetUp => 'Set it up';

  @override
  String get controlSetUpHint =>
      'It takes a minute, and works with any agent that speaks MCP.';

  @override
  String get controlAgent1 => 'Claude Code';

  @override
  String get controlAgent2 => 'Codex';

  @override
  String get controlAgent3 => 'Cursor';

  @override
  String get controlAgentOther => 'Other';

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
  String get controlStepOn => 'Turn on the MCP server at the top.';

  @override
  String get controlStepRun => 'Run this in a terminal:';

  @override
  String controlStepFile(String file) {
    return 'Add this to $file:';
  }

  @override
  String get controlStepConfig => 'Add this to your agent\'s MCP settings:';

  @override
  String get controlStepAsk => 'Start a new session and ask for something.';

  @override
  String get controlTry => 'Try asking';

  @override
  String get controlTryHint => 'Click one to copy it.';

  @override
  String get controlPrompt1 => 'Send my bank\'s website past the VPN.';

  @override
  String get controlPrompt2 => 'Test my servers and use the fastest one.';

  @override
  String get controlPrompt3 => 'Block ads and trackers in every app.';

  @override
  String get controlPrompt4 =>
      'The VPN doesn\'t connect. Find out why and fix it.';

  @override
  String get controlTerminal => 'Or type it yourself';

  @override
  String get controlTerminalHint =>
      'The same actions as commands, for a terminal and your scripts.';

  @override
  String get controlPath =>
      'Run this once to have the command in every terminal:';

  @override
  String get controlCmdConnect => 'Connect';

  @override
  String get controlCmdSub => 'Add a subscription';

  @override
  String get controlCmdRule => 'Send a site past the VPN';

  @override
  String get controlCmdRoute => 'See where a site goes';

  @override
  String get controlCmdSet => 'Change a setting';

  @override
  String get controlCmdHelp => 'See every command';

  @override
  String get controlSafety => 'You stay in control';

  @override
  String get controlSafetyHint => 'What other programs can do has limits.';

  @override
  String get controlAskTitle => 'Risky changes ask you';

  @override
  String get controlAskText =>
      'Disconnecting, switching servers, deleting, and turning protection off wait for your answer, in your agent or terminal if it can ask, or here.';

  @override
  String get controlUndoTitle => 'Mistakes undo themselves';

  @override
  String get controlUndoText =>
      'What you approve stays. If an agent changes routing without asking and then loses its connection, the change is undone after a minute.';

  @override
  String get controlSecretTitle => 'Secrets are never shown';

  @override
  String get controlSecretText =>
      'Passwords, keys and subscription addresses can\'t be read, only replaced.';

  @override
  String get controlLocalTitle => 'Only on this Mac';

  @override
  String get controlLocalText =>
      'Nothing opens to the network. But any program you run on this Mac can use it while it is on.';

  @override
  String get controlPrivate => 'Private activity';

  @override
  String get controlPrivateHint =>
      'Let agents read connections, usage and logs. These show the sites you visit, and may be sent to the agent\'s provider.';

  @override
  String askFrom(String client) {
    return '“$client” wants to do this.';
  }

  @override
  String get askFromCli => 'The command line wants to do this.';

  @override
  String get askForGood => 'It can\'t be undone.';

  @override
  String get askAllow => 'Allow';

  @override
  String get askDeny => 'Don\'t allow';

  @override
  String askAuto(String name) {
    return 'Let Auto choose in “$name”?';
  }

  @override
  String askDefaultRoute(String name) {
    return 'Send everything else by “$name”?';
  }

  @override
  String askAddRule(String name) {
    return 'Add the rule “$name”?';
  }

  @override
  String askChangeRule(String name) {
    return 'Change the rule “$name”?';
  }

  @override
  String askRemove(String name) {
    return 'Remove “$name”?';
  }

  @override
  String askAddSubscription(String name) {
    return 'Add a subscription from $name?';
  }

  @override
  String askChange(String name) {
    return 'Change “$name”?';
  }

  @override
  String askRemoveServers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count servers?',
      one: 'Remove 1 server?',
    );
    return '$_temp0';
  }

  @override
  String askSignInSave(String name) {
    return 'Save a sign-in for “$name”?';
  }

  @override
  String get askSettings => 'Change these settings?';

  @override
  String get askWarp => 'Change Cloudflare WARP?';

  @override
  String get askServiceInstall => 'Install the service?';

  @override
  String get askServiceRestart => 'Restart the service?';

  @override
  String get askServiceUninstall => 'Uninstall the service?';

  @override
  String askAppUpdate(String name) {
    return 'Install version $name?';
  }

  @override
  String get askResetStatistics => 'Delete all statistics?';

  @override
  String askCloseConnections(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Close $count connections?',
      one: 'Close 1 connection?',
    );
    return '$_temp0';
  }

  @override
  String get ruleNext => 'Next';

  @override
  String get ruleQuickProxy => 'Custom Proxy List';

  @override
  String get ruleNewDirect => 'New Direct List';

  @override
  String get ruleNewBlock => 'New Block List';

  @override
  String get ruleNewProxy => 'New Proxy List';

  @override
  String get ruleNewNamed => 'New rule…';

  @override
  String get ruleNewNamedHelp => 'Choose its name, or one server to use';

  @override
  String get ruleNewTitle => 'New rule';

  @override
  String get ruleActiveServer => 'Active server';

  @override
  String get ruleServer => 'Server';

  @override
  String get ruleThen => 'What happens';

  @override
  String get ruleSites => 'Sites and addresses';

  @override
  String get ruleSitesHelp =>
      'Type or paste sites, links or IP addresses. You can add several at once.';

  @override
  String get ruleSitesNone => 'Add at least one site or address.';

  @override
  String ruleSitesRefused(String what) {
    return 'Not a site or an IP address: $what. Write it like example.com or 203.0.113.7.';
  }

  @override
  String get ruleMatchRange => 'Every address in this range';

  @override
  String ruleShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get ruleCombine => 'How fields combine';

  @override
  String get ruleAnyField => 'Any field';

  @override
  String get ruleEveryField => 'Every field';

  @override
  String get ruleEveryWarning =>
      'This rule needs every field to match at the same time, so it will hardly ever match. For a list of sites, use “Any field”.';

  @override
  String get ruleSetIsSite =>
      'This is a website, not a rule-set file. Add it as a domain instead.';

  @override
  String get ruleSetMove => 'Move to domains';

  @override
  String get threatsTitle => 'Threat protection';

  @override
  String get moreThreatsHint => 'Blocks known malware and phishing';

  @override
  String get threatsPageDesc =>
      'Blocks known malware, phishing and crypto miner sites while the VPN is on. It is not an antivirus: it does not scan or remove files.';

  @override
  String get threatsBlock => 'Block known threats';

  @override
  String get threatsNoLists =>
      'Not blocking yet: its lists are still to be downloaded.';

  @override
  String threatsDownloading(String percent) {
    return 'Downloading its lists… $percent';
  }

  @override
  String get threatsRetrying =>
      'Download failed. It is tried again automatically.';

  @override
  String get leakWatch => 'Check for leaks automatically';

  @override
  String get leakWatchDesc =>
      'After connecting, when the server changes and every hour. You are told if something leaks. Each check asks the sites named in “About this test”.';

  @override
  String get threatsNotify => 'Notify me about programs';

  @override
  String get threatsNotifyDesc =>
      'When a program other than a browser tries to reach a threat';

  @override
  String get threatsBlocked => 'Blocked in the last 30 days';

  @override
  String get threatsNone => 'No threats blocked in the last 30 days.';

  @override
  String get threatsClearMsg => 'Every blocked threat in this list is deleted.';

  @override
  String get threatAlertTitle => 'Threat blocked';

  @override
  String threatAlert(String app, String site) {
    return 'Blocked $app from reaching $site, a known threat.';
  }

  @override
  String threatAlertUnknown(String site) {
    return 'Blocked a program from reaching $site, a known threat.';
  }

  @override
  String threatAlertMany(int n) {
    return 'Blocked $n programs from reaching known threats.';
  }

  @override
  String threatToast(String site) {
    return 'Blocked $site, a known threat.';
  }

  @override
  String get threatUnknownApp => 'Unknown program';

  @override
  String threatAttempts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String get threatSignedBy => 'Signed by';

  @override
  String get threatUnsigned => 'No verified developer';

  @override
  String get threatChecking => 'Checking…';

  @override
  String get threatShowFile => 'Show in Finder';

  @override
  String get threatAllow => 'Allow this site…';

  @override
  String get threatAdviceProgram =>
      'If you don\'t recognize this program, quit it, delete it and scan this device with an antivirus app.';

  @override
  String get threatAdviceBrowser =>
      'This was most likely a link or an ad on a web page. Close the page and don\'t enter passwords there.';

  @override
  String get riskBadge => 'Not safe';

  @override
  String get riskTitle => 'This server is not safe';

  @override
  String get riskIdentity =>
      'It isn\'t checked that this is really your server. Someone on the way can stand in for it, and read or change your traffic.';

  @override
  String get riskPlain =>
      'Your traffic to it is not encrypted. Anyone on the way can see which sites you open, and read what the sites don\'t encrypt themselves.';

  @override
  String get riskWeak =>
      'Its encryption is old and weak. Someone on the way may read or change your traffic.';

  @override
  String get riskAdvice =>
      'Use another server if you have one, or ask your provider for a safe one.';

  @override
  String get riskAskTitle => 'Use a server that is not safe?';

  @override
  String riskAskAuto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers that Auto can use are not safe:',
      one: '1 server that Auto can use is not safe:',
    );
    return '$_temp0';
  }

  @override
  String get riskAskYes => 'Use anyway';

  @override
  String get riskAskTap => 'Tap to answer';

  @override
  String get whyUnsafe =>
      'The server is not safe. Answer the question in the app.';

  @override
  String get subPlainTitle => 'This subscription is not safe';

  @override
  String get subPlainDesc =>
      'Its address starts with http, so it is not encrypted. Someone on the way can see your servers or replace them. Ask your provider for an address that starts with https.';

  @override
  String get secTitle => 'Security check';

  @override
  String get moreSecHint => 'What could be safer';

  @override
  String secCount(int count) {
    return '$count to check';
  }

  @override
  String get secGood => 'Good';

  @override
  String get secAttention => 'Needs attention';

  @override
  String get secTips => 'Could be safer';

  @override
  String get secFine => 'In order';

  @override
  String get secNoProblems => 'No problems found';

  @override
  String get secTurnOn => 'Turn on';

  @override
  String get secShow => 'Show';

  @override
  String get secUpdate => 'Update';

  @override
  String get secServers => 'Servers';

  @override
  String secServersBad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servers are not safe.',
      one: '1 server is not safe.',
    );
    return '$_temp0';
  }

  @override
  String get secSubs => 'Subscription addresses';

  @override
  String secSubsBad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions are received without encryption.',
      one: '1 subscription is received without encryption.',
    );
    return '$_temp0';
  }

  @override
  String get secService => 'Service version';

  @override
  String get secServiceBad =>
      'The service is not the version this app came with.';

  @override
  String get secApp => 'App version';

  @override
  String get secAppBad => 'A newer version is available.';

  @override
  String get secProxy => 'Login of the shared proxy';

  @override
  String get secProxyBad =>
      'Anyone on your network can use your proxy without a password.';

  @override
  String get secKillBad =>
      'If the VPN drops, your traffic goes out without it.';

  @override
  String get secThreatsBad =>
      'Sites known for malware and phishing are not blocked.';

  @override
  String get secStunBad =>
      'Websites can see your real address through WebRTC. Blocking it can stop calls in the browser.';

  @override
  String get secIpv6Bad =>
      'On a network with IPv6, traffic can go around the VPN.';

  @override
  String get ownerTitle => 'Confirm that it\'s you';

  @override
  String get ownerDetail =>
      'What you share or export gives access to your servers.';

  @override
  String get ownerReason => 'share or export your servers';

  @override
  String get ownerFailed => 'It could not be confirmed that it\'s you.';
}
