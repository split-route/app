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
  String get dontAskAgain => 'Don\'t ask again';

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
      'Paste a share link or a subscription address, or import an OpenVPN profile. Then connect.';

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
      'The servers you added yourself are deleted with their saved settings. Servers that come from subscriptions are not affected.';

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
  String get ruleAddCustom => 'Add manually';

  @override
  String get ruleAddCustomHelp =>
      'Build a rule from domains, addresses, ports or apps.';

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
  String get routeTestOff =>
      'The VPN is off, so the name was not looked up and rules with IP addresses were not checked.';

  @override
  String get routeTestNoAddress =>
      'This name has no IP address in DNS, so there is nothing to connect to. Check the spelling, or try a subdomain.';

  @override
  String get routeTestLookupFailed =>
      'DNS did not answer for this name, so rules with IP addresses were not checked.';

  @override
  String routeTestDecided(String rule, String action) {
    return 'Decided by “$rule”: $action';
  }

  @override
  String routeTestBypass(String server) {
    return 'Direct: the profile of “$server” sends this address around the VPN';
  }

  @override
  String routeTestNoMatch(String action) {
    return 'No rule matches. The default route applies: $action';
  }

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
  String get killSwitchDesc => 'Blocks all traffic when the connection drops';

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
  String get confirmations => 'Confirmations';

  @override
  String get confirmDisconnectRow => 'Before disconnecting';

  @override
  String get confirmKillSwitchRow => 'Before turning the kill switch off';

  @override
  String get confirmProfileRow => 'Before changing the routing profile';

  @override
  String get quitAction => 'When quitting while connected';

  @override
  String get quitAsk => 'Ask';

  @override
  String get quitKeep => 'Keep connected';

  @override
  String get quitDisconnect => 'Disconnect';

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
      'The server\'s settings as the engine reads them. The service refuses anything that reads a file.';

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
      'Fill these in and they are saved in this device\'s secure store. Leave them empty and you are asked each time the server connects.';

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
  String get signInNote =>
      'Used to connect. Never shown again, and never sent anywhere but the service.';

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
  String updateReady(String version) {
    return 'Version $version is ready to install';
  }

  @override
  String get latencyConnectToTest => 'Connect to test';

  @override
  String get warnings => 'Warnings';

  @override
  String get killSwitchRowTitle => 'Block traffic if the connection drops';

  @override
  String get killSwitchRowDesc =>
      'Blocks the network if the server drops, instead of using your normal connection.';

  @override
  String get killSwitchLanDesc => 'Keep printers and your router reachable.';

  @override
  String get killSwitchNote =>
      'Stays on after a restart until you connect. Programs running as root can bypass it.';

  @override
  String get killSwitchStopTitle => 'Disconnect and lift the kill switch?';

  @override
  String get killSwitchStopMsg =>
      'The kill switch is on. Disconnecting also lifts its block until you connect again, so your traffic will use your normal connection.';

  @override
  String get killSwitchNoteAndroid =>
      'Blocks traffic while the app reconnects. If Android ends the app, only the system’s Always-on VPN with “Block connections without VPN” keeps blocking.';

  @override
  String get systemVpnTitle => 'System VPN settings';

  @override
  String get systemVpnDescOff =>
      'Turn on Always-on VPN and “Block connections without VPN”, so the block holds even if Android ends the app.';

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
      'Splits the first TLS packets so a filter reading the server name misses it. For vless, vmess and trojan.';

  @override
  String get tlsRecordFragment => 'Fragment TLS records';

  @override
  String get tlsRecordFragmentDesc =>
      'Splits the handshake into several TLS records. Try it with the option above, or on its own.';

  @override
  String get proxySection => 'Proxy mode';

  @override
  String get proxyMode => 'Local proxy instead of the VPN';

  @override
  String get proxyModeDesc =>
      'Runs a SOCKS and HTTP proxy on this device instead of the VPN. Point an app at it to use the server.';

  @override
  String get proxyAddress => 'Address';

  @override
  String proxyAddressLan(int port) {
    return 'All addresses, port $port';
  }

  @override
  String get proxyPort => 'Port';

  @override
  String get proxyPortError => 'Enter a port from 1024 to 65535.';

  @override
  String get proxyLan => 'Share on the local network';

  @override
  String get proxyLanDesc =>
      'Other devices on this network can use the proxy. They need the login.';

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
      'Android may end the app in the background. Choose “All apps”, find Split Route, select “Don’t optimize”.';

  @override
  String get linkAddSubscriptionTitle => 'Add this subscription?';

  @override
  String linkAddSubscriptionMsg(String host) {
    return 'A link asks to add a subscription from $host. Only add it if you trust where the link came from.';
  }

  @override
  String linkNameLine(String name) {
    return 'Name: $name';
  }

  @override
  String get linkAddServersTitle => 'Add servers from this link?';

  @override
  String get linkAddServersMsg =>
      'A link asks to add servers. Only add them if you trust where the link came from.';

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
  String get lastAttempt => 'Last update attempt';

  @override
  String get nextAttempt => 'Next update attempt';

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
  String get dnsDesc =>
      'What the tunnel asks to look up names. Several are tried in order: the next when one fails or is slow.';

  @override
  String get dnsValueNote =>
      'An IP address, or a URL like https://dns.example.com/dns-query (udp, tcp, tls, https or quic). TLS, HTTPS and QUIC need a certificate for it.';

  @override
  String get dnsValueError =>
      'Enter an address like 1.1.1.1, or a URL like https://dns.example.com/dns-query.';

  @override
  String mtuChoice(String value) {
    return 'MTU: $value';
  }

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
  String serviceUpdateDesc(String app, String service) {
    return 'Service $service, app $app.';
  }

  @override
  String get serviceRestartTitle => 'Restart service';

  @override
  String get serviceRestartDesc =>
      'The connection comes back by itself. To turn the service off, use Uninstall.';

  @override
  String get serviceUninstallTitle => 'Uninstall service';

  @override
  String get serviceUninstallDesc => 'Stops the service. Settings are kept.';

  @override
  String get serviceUnavailableNote =>
      'The Splitroute service is not running, so connecting and routing are off. Install it below.';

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
      'No Action keeps a rule without applying it. Direct skips every server. Block drops the traffic. Active Server sends it through the server you\'re connected with. Changes apply right away.';

  @override
  String get noFileChosen => 'No file chosen';

  @override
  String get importBtn => 'Import';

  @override
  String get ruleFileNote =>
      'A text file of names and addresses, or a sing-box rule-set (.srs or its JSON). Up to 16 MB.';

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
  String get ruleLogic => 'Logic';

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
      'The engine looks up which program each connection comes from, which costs a little per connection. It only does so while a rule names programs.';

  @override
  String get ruleOneValuePerLine =>
      'One value per line. The service checks every value when you save.';

  @override
  String get ruleTrafficNote =>
      'These look at the traffic, not where it goes, so the engine reads the start of each connection to decide. A rule with only these has no list file.';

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
  String get fApplicationsHint =>
      'Everything these programs send, whatever the address. Full paths, one per line.';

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
  String get killSwitchArmed =>
      'Armed: traffic outside the connection is blocked.';

  @override
  String get killSwitchNotArmed => 'Not armed.';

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
  String get tabConnection => 'Connection';

  @override
  String get tabTransport => 'Transport';

  @override
  String get tabSecurity => 'Security';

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
      'Forced on every server at each update, where its protocol has the setting. Default leaves what the provider sent. Allowing insecure certificates lets anyone on the path read the traffic.';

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
      'OpenVPN profiles use the DNS servers their server pushes. Off: always use the DNS servers above.';

  @override
  String get fakeIpRange => 'Fake IP range';

  @override
  String fakeIpRangeDefault(String range) {
    return '$range (default)';
  }

  @override
  String get fakeIpRangeNote =>
      'An IPv4 range like 198.18.0.0/15 (prefix /8 to /16) that none of your networks uses.';

  @override
  String get fakeIpRangeError =>
      'Not a range the service accepts (an IPv4 CIDR from /8 to /16, with no host bits, outside private ranges).';

  @override
  String get fakeIp => 'Fake IP';

  @override
  String get fakeIpDesc =>
      'Answers tunnel names with fake addresses at once, so connections start faster. While a rule has IP addresses, as the country rule does, names that no rule lists are still looked up first.';

  @override
  String get latencyJustNow => 'Just now';

  @override
  String latencyMinutesAgo(int n) {
    return '$n min. ago';
  }

  @override
  String latencyHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String get autoName => 'Auto';

  @override
  String get autoInfoTip => 'How Auto works';

  @override
  String get autoInfoTitle => 'How Auto works';

  @override
  String get autoInfoBody =>
      'Auto chooses the server for you. It tests the servers of this group, keeps the best few as its active set, and sends your traffic through the best one.\n\nIt tests again on a schedule, even while the app is closed, and moves you only when another server is clearly better or the current one stops answering. Small differences don\'t move you, so connections aren\'t dropped for nothing.\n\nThe servers marked with a sparkle are in its active set. Choose any server from the list to leave Auto.';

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
      'The first server of your list that answers; the next one takes over when it stops.';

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
  String get autoModeSubset => 'Only the servers I choose';

  @override
  String get autoModeRisk =>
      'Frequent tests use more data and battery, and can get a provider to limit you.';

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
      'Spreads sites over the best servers. A site keeps the server it was given, even when another one fails or the set changes, and goes back to its first choice after it has been idle for a while.';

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
      'This mode spreads connections over several servers at once. A site may see a different address than before, and a login can be asked to confirm again when its server changes.';

  @override
  String get toolSpeedTest => 'Speed test';

  @override
  String get toolSpeedTestDesc =>
      'Measure download and upload speed with Speedtest.';

  @override
  String get toolDnsLeak => 'DNS leak test';

  @override
  String get toolDnsLeakDesc =>
      'See which DNS servers your browser asks, to check that they are not your provider\'s.';

  @override
  String get toolWebrtcLeak => 'WebRTC leak test';

  @override
  String get toolWebrtcLeakDesc =>
      'See whether your browser reveals your real address through WebRTC.';

  @override
  String get toolIpCheck => 'IP address';

  @override
  String get toolIpCheckDesc =>
      'See the address and location websites see for you.';

  @override
  String get toolRouteTestDesc =>
      'See which rule a site or address matches, and whether it goes through the VPN.';

  @override
  String get toolIpv6Leak => 'IPv6 leak test';

  @override
  String get toolIpv6LeakDesc =>
      'See whether websites can reach you over IPv6, and with which address.';

  @override
  String get toolsNote =>
      'Tools with an arrow open a website in your browser. Your routing rules apply to these sites too, so one that goes direct shows your real address. In proxy mode the browser only goes through the VPN if it uses the proxy.';

  @override
  String get directDns => 'Direct DNS';

  @override
  String get directDnsDesc =>
      'Looks up names that go direct. System asks your network\'s DNS servers. Several are tried in order.';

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
      'Asked in the order of the numbers; the next when one fails or is slow. Tick again to move one last.';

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
  String get upgradeBody =>
      'This may take a moment, depending on how much data you have. Please keep the app open until it finishes.';

  @override
  String get upgradeFailedTitle => 'The update could not finish';

  @override
  String get upgradeFailedBody =>
      'Nothing was lost. Try again; if it keeps failing, copy the details and send them to us.';

  @override
  String get upgradeRetry => 'Try again';

  @override
  String get upgradeCopyDetails => 'Copy details';

  @override
  String get builtinLan => 'Bypass LAN';

  @override
  String get builtinApple => 'Apple services';

  @override
  String get builtinAds => 'Ads and malware';

  @override
  String get builtinCountry => 'Sites in a country';

  @override
  String get builtinIpv6Desc =>
      'Refuses IPv6 everywhere, before any rule, so no site is reached around the VPN over IPv6. The local network\'s own IPv6 stays local.';

  @override
  String get builtinLanDesc =>
      'Your local network: private, link-local, loopback and multicast addresses, IPv4 and IPv6.';

  @override
  String get builtinAppleDesc =>
      'Apple\'s own services: iCloud, the App Store, push notifications, software updates and Maps.';

  @override
  String get builtinAdsDesc =>
      'Ad networks, trackers, malware and phishing sites, from ready-made lists that update by themselves.';

  @override
  String get builtinCountryDesc =>
      'The country\'s websites and its address ranges, from ready-made lists that update by themselves.';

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
      'One address per line, each a sing-box rule-set (.srs or JSON). Together they are one field: a connection any of them matches.';

  @override
  String get onboardingTitle => 'Welcome to Split Route';

  @override
  String get onboardingSubtitle =>
      'Choose your language, look and region. You can change them later in Settings.';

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
  String get toolConnectionsDesc =>
      'See which sites and apps are connected now, by which rule, and through which server.';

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
      'The Split Route service on this device is older than the app and can\'t list connections. Update it, then come back.';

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
  String get connCreateRule => 'Create rule';

  @override
  String get connRuleWhat => 'What should the rule match?';

  @override
  String get connRuleSite => 'This site';

  @override
  String connRuleSiteHelp(String site) {
    return '$site and everything under it, from any app.';
  }

  @override
  String get connRuleAddress => 'This address';

  @override
  String get connRuleApp => 'This app';

  @override
  String connRuleAppHelp(String app) {
    return 'Everything $app sends, whatever the site.';
  }

  @override
  String ruleGoesBefore(String rule) {
    return 'It goes right above “$rule”, which decides this now. The first rule that matches wins.';
  }

  @override
  String get tunStack => 'TUN stack';

  @override
  String get tunStackDesc =>
      'What handles the VPN\'s traffic. Try gVisor if the VPN connects but nothing loads. It uses more CPU.';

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
}
