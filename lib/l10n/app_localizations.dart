import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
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
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Split Route'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Routing · Secure VPN'**
  String get appTagline;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @servers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get servers;

  /// No description provided for @routing.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get routing;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @settingsGroup.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsGroup;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @sidebarConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected · {name}'**
  String sidebarConnected(String name);

  /// No description provided for @sidebarNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get sidebarNotConnected;

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String andMore(int count);

  /// No description provided for @pageSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming with the logic layer'**
  String get pageSoon;

  /// No description provided for @homeNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get homeNotConnected;

  /// No description provided for @homeWarpDown.
  ///
  /// In en, this message translates to:
  /// **'WARP isn\'t answering.'**
  String get homeWarpDown;

  /// No description provided for @homeWarpSettings.
  ///
  /// In en, this message translates to:
  /// **'WARP settings'**
  String get homeWarpSettings;

  /// No description provided for @homeNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The server isn\'t responding. Trying again.'**
  String get homeNoAnswer;

  /// No description provided for @homeNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet. It connects again when the internet is back.'**
  String get homeNoInternet;

  /// No description provided for @homeServiceDown.
  ///
  /// In en, this message translates to:
  /// **'The background service isn\'t running.'**
  String get homeServiceDown;

  /// No description provided for @homeServiceOld.
  ///
  /// In en, this message translates to:
  /// **'The background service needs an update.'**
  String get homeServiceOld;

  /// No description provided for @homeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the server.'**
  String get homeFailed;

  /// No description provided for @homeConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get homeConnecting;

  /// No description provided for @homeConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get homeConnected;

  /// No description provided for @pillProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get pillProtected;

  /// No description provided for @pillUnprotected.
  ///
  /// In en, this message translates to:
  /// **'Unprotected'**
  String get pillUnprotected;

  /// No description provided for @pillEstablishing.
  ///
  /// In en, this message translates to:
  /// **'Establishing'**
  String get pillEstablishing;

  /// No description provided for @pillFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get pillFailed;

  /// No description provided for @pillSignInRejected.
  ///
  /// In en, this message translates to:
  /// **'Sign-in rejected'**
  String get pillSignInRejected;

  /// No description provided for @noServerTitle.
  ///
  /// In en, this message translates to:
  /// **'No server'**
  String get noServerTitle;

  /// No description provided for @noServerMsg.
  ///
  /// In en, this message translates to:
  /// **'No server is selected or added yet. Add one to connect.'**
  String get noServerMsg;

  /// No description provided for @goToServers.
  ///
  /// In en, this message translates to:
  /// **'Go to Servers'**
  String get goToServers;

  /// No description provided for @secured.
  ///
  /// In en, this message translates to:
  /// **'Secured'**
  String get secured;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @homeServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get homeServer;

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'None selected'**
  String get noneSelected;

  /// No description provided for @exitIpVariesBySite.
  ///
  /// In en, this message translates to:
  /// **'Varies by site'**
  String get exitIpVariesBySite;

  /// No description provided for @exitIpVariesByConnection.
  ///
  /// In en, this message translates to:
  /// **'Varies by connection'**
  String get exitIpVariesByConnection;

  /// No description provided for @exitIp.
  ///
  /// In en, this message translates to:
  /// **'Exit IP address'**
  String get exitIp;

  /// No description provided for @clickToCopy.
  ///
  /// In en, this message translates to:
  /// **'Click to copy'**
  String get clickToCopy;

  /// No description provided for @exitIps.
  ///
  /// In en, this message translates to:
  /// **'Exit IP addresses'**
  String get exitIps;

  /// No description provided for @exitIpUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known yet'**
  String get exitIpUnknown;

  /// No description provided for @exitIpsBySite.
  ///
  /// In en, this message translates to:
  /// **'Connections are split by site: each site stays on one server.'**
  String get exitIpsBySite;

  /// No description provided for @exitIpsByConnection.
  ///
  /// In en, this message translates to:
  /// **'Each new connection goes to the next server, so one site can use several.'**
  String get exitIpsByConnection;

  /// No description provided for @exitIpCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 IP} other{{count} IPs}}'**
  String exitIpCount(int count);

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @lookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking up…'**
  String get lookingUp;

  /// No description provided for @routingProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Select the routing profile'**
  String get routingProfileSub;

  /// No description provided for @activeServer.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get activeServer;

  /// No description provided for @serverInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get serverInUse;

  /// No description provided for @autoSelect.
  ///
  /// In en, this message translates to:
  /// **'Auto Select'**
  String get autoSelect;

  /// No description provided for @autoSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps the fastest server active'**
  String get autoSelectHint;

  /// No description provided for @chipOn.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get chipOn;

  /// No description provided for @chipOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get chipOff;

  /// No description provided for @chipIdle.
  ///
  /// In en, this message translates to:
  /// **'IDLE'**
  String get chipIdle;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @peak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get peak;

  /// No description provided for @latency.
  ///
  /// In en, this message translates to:
  /// **'Latency'**
  String get latency;

  /// No description provided for @runLatencyTest.
  ///
  /// In en, this message translates to:
  /// **'Run latency test'**
  String get runLatencyTest;

  /// No description provided for @latencyPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get latencyPing;

  /// No description provided for @latencyJitter.
  ///
  /// In en, this message translates to:
  /// **'Jitter'**
  String get latencyJitter;

  /// No description provided for @latencyLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get latencyLoss;

  /// No description provided for @latencyIdle.
  ///
  /// In en, this message translates to:
  /// **'Connect to measure the latency of the server.'**
  String get latencyIdle;

  /// No description provided for @latencyRunning.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get latencyRunning;

  /// No description provided for @latencyExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get latencyExcellent;

  /// No description provided for @latencyGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get latencyGood;

  /// No description provided for @latencyFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get latencyFair;

  /// No description provided for @latencyPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get latencyPoor;

  /// No description provided for @searchServers.
  ///
  /// In en, this message translates to:
  /// **'Search servers…'**
  String get searchServers;

  /// No description provided for @addServers.
  ///
  /// In en, this message translates to:
  /// **'Add servers'**
  String get addServers;

  /// No description provided for @testServers.
  ///
  /// In en, this message translates to:
  /// **'Latency test'**
  String get testServers;

  /// No description provided for @testThisServer.
  ///
  /// In en, this message translates to:
  /// **'Latency test'**
  String get testThisServer;

  /// No description provided for @addFirstServer.
  ///
  /// In en, this message translates to:
  /// **'Add your first server'**
  String get addFirstServer;

  /// No description provided for @addFirstServerMsg.
  ///
  /// In en, this message translates to:
  /// **'Paste a link or import a file, then connect.'**
  String get addFirstServerMsg;

  /// No description provided for @noServersMatch.
  ///
  /// In en, this message translates to:
  /// **'No servers match.'**
  String get noServersMatch;

  /// No description provided for @connection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connection;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @selectServerThenConnect.
  ///
  /// In en, this message translates to:
  /// **'Select a server, then connect.'**
  String get selectServerThenConnect;

  /// No description provided for @autoSelectDesc.
  ///
  /// In en, this message translates to:
  /// **'Uses the fastest server'**
  String get autoSelectDesc;

  /// No description provided for @scopeAll.
  ///
  /// In en, this message translates to:
  /// **'All servers'**
  String get scopeAll;

  /// No description provided for @scopeGroup.
  ///
  /// In en, this message translates to:
  /// **'Active group'**
  String get scopeGroup;

  /// No description provided for @addedServers.
  ///
  /// In en, this message translates to:
  /// **'My Servers'**
  String get addedServers;

  /// No description provided for @serverCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server} other{{count} servers}}'**
  String serverCount(int count);

  /// No description provided for @testGroup.
  ///
  /// In en, this message translates to:
  /// **'Latency test'**
  String get testGroup;

  /// No description provided for @updateSubscription.
  ///
  /// In en, this message translates to:
  /// **'Update subscription'**
  String get updateSubscription;

  /// No description provided for @webPage.
  ///
  /// In en, this message translates to:
  /// **'Web Page'**
  String get webPage;

  /// No description provided for @supportLink.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportLink;

  /// No description provided for @subscriptionInfo.
  ///
  /// In en, this message translates to:
  /// **'Subscription details'**
  String get subscriptionInfo;

  /// No description provided for @editServer.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get editServer;

  /// No description provided for @testFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get testFailed;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All servers'**
  String get filterAll;

  /// No description provided for @filterAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered the latency test'**
  String get filterAnswered;

  /// No description provided for @filterUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {ms} ms'**
  String filterUnder(int ms);

  /// No description provided for @usageLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} left'**
  String usageLeft(String left);

  /// No description provided for @dataLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String dataLeft(String amount);

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @usageTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usageTitle;

  /// No description provided for @dataUsed.
  ///
  /// In en, this message translates to:
  /// **'{amount} used'**
  String dataUsed(String amount);

  /// No description provided for @usedUp.
  ///
  /// In en, this message translates to:
  /// **'Used up'**
  String get usedUp;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} d'**
  String expiresIn(int days);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(num count);

  /// No description provided for @expiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredLabel;

  /// No description provided for @hoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour left} other{{count} hours left}}'**
  String hoursLeft(num count);

  /// No description provided for @minutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute left} other{{count} minutes left}}'**
  String minutesLeft(num count);

  /// No description provided for @updatedBang.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updatedBang;

  /// No description provided for @groupEmpty.
  ///
  /// In en, this message translates to:
  /// **'This group has no servers.'**
  String get groupEmpty;

  /// No description provided for @behindCloudflare.
  ///
  /// In en, this message translates to:
  /// **'Behind Cloudflare'**
  String get behindCloudflare;

  /// No description provided for @removeServerMsg.
  ///
  /// In en, this message translates to:
  /// **'It is deleted with its saved settings.'**
  String get removeServerMsg;

  /// No description provided for @deleteServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this server?'**
  String get deleteServerTitle;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @deleteSubscription.
  ///
  /// In en, this message translates to:
  /// **'Delete subscription'**
  String get deleteSubscription;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all added servers?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllMsg.
  ///
  /// In en, this message translates to:
  /// **'Deletes the servers you added yourself. Subscriptions stay.'**
  String get deleteAllMsg;

  /// No description provided for @deleteSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this subscription?'**
  String get deleteSubscriptionTitle;

  /// No description provided for @deleteSubscriptionMsg.
  ///
  /// In en, this message translates to:
  /// **'It is deleted with all of its servers.'**
  String get deleteSubscriptionMsg;

  /// No description provided for @tabPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get tabPaste;

  /// No description provided for @tabSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get tabSubscription;

  /// No description provided for @tabManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get tabManual;

  /// No description provided for @addHow.
  ///
  /// In en, this message translates to:
  /// **'How do you want to add?'**
  String get addHow;

  /// No description provided for @addFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Import from clipboard'**
  String get addFromClipboard;

  /// No description provided for @addScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get addScanQr;

  /// No description provided for @addQrCamera.
  ///
  /// In en, this message translates to:
  /// **'With the camera'**
  String get addQrCamera;

  /// No description provided for @addImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get addImportFile;

  /// No description provided for @addSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get addSubscription;

  /// No description provided for @addManually.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get addManually;

  /// No description provided for @qrHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a QR code with a server or subscription link.'**
  String get qrHint;

  /// No description provided for @qrFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start.'**
  String get qrFailed;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'The clipboard is empty.'**
  String get clipboardEmpty;

  /// No description provided for @addQrImage.
  ///
  /// In en, this message translates to:
  /// **'QR code from an image'**
  String get addQrImage;

  /// No description provided for @qrNotFound.
  ///
  /// In en, this message translates to:
  /// **'No QR code was found in the image.'**
  String get qrNotFound;

  /// No description provided for @qrImageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The image could not be opened.'**
  String get qrImageUnreadable;

  /// No description provided for @addQrScreen.
  ///
  /// In en, this message translates to:
  /// **'QR code on the screen'**
  String get addQrScreen;

  /// No description provided for @qrScreenDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow screen recording'**
  String get qrScreenDeniedTitle;

  /// No description provided for @qrScreenDeniedMsg.
  ///
  /// In en, this message translates to:
  /// **'Turn on Screen Recording for Split Route in System Settings, then reopen the app. Only the part you select is read.'**
  String get qrScreenDeniedMsg;

  /// No description provided for @qrScreenFailed.
  ///
  /// In en, this message translates to:
  /// **'The screen could not be read.'**
  String get qrScreenFailed;

  /// No description provided for @openSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open System Settings'**
  String get openSystemSettings;

  /// No description provided for @qrFetching.
  ///
  /// In en, this message translates to:
  /// **'QR code read. Fetching the subscription…'**
  String get qrFetching;

  /// No description provided for @qrAdding.
  ///
  /// In en, this message translates to:
  /// **'QR code read. Adding the servers…'**
  String get qrAdding;

  /// No description provided for @qrImported.
  ///
  /// In en, this message translates to:
  /// **'Added from the QR code.'**
  String get qrImported;

  /// No description provided for @pasteFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching the subscription…'**
  String get pasteFetching;

  /// No description provided for @pasteAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding the servers…'**
  String get pasteAdding;

  /// No description provided for @pasteImported.
  ///
  /// In en, this message translates to:
  /// **'Imported from the clipboard.'**
  String get pasteImported;

  /// No description provided for @openFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import this file?} other{Import {count} files?}}'**
  String openFilesTitle(int count);

  /// No description provided for @openFilesMsg.
  ///
  /// In en, this message translates to:
  /// **'Only import files from a source you trust.'**
  String get openFilesMsg;

  /// No description provided for @protocolDeprecated.
  ///
  /// In en, this message translates to:
  /// **'Deprecated'**
  String get protocolDeprecated;

  /// No description provided for @ikev1Why.
  ///
  /// In en, this message translates to:
  /// **'IKEv1 is deprecated: IKEv2 replaced it, and its old ciphers can be broken. Use it only for a server that has nothing newer.'**
  String get ikev1Why;

  /// No description provided for @hysteriaWhy.
  ///
  /// In en, this message translates to:
  /// **'Hysteria is deprecated: Hysteria2 replaced it. Use it only for a server that has nothing newer.'**
  String get hysteriaWhy;

  /// No description provided for @fileImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import servers'**
  String get fileImportTitle;

  /// No description provided for @fileImportSigned.
  ///
  /// In en, this message translates to:
  /// **'The file is signed, but the app does not check who signed it. Import it only if you trust where it came from.'**
  String get fileImportSigned;

  /// No description provided for @fileImportSkipped.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get fileImportSkipped;

  /// No description provided for @filePassword.
  ///
  /// In en, this message translates to:
  /// **'Certificate password'**
  String get filePassword;

  /// No description provided for @filePasswordNote.
  ///
  /// In en, this message translates to:
  /// **'A certificate in this file opens with a password. Whoever gave you the file has it.'**
  String get filePasswordNote;

  /// No description provided for @fileOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get fileOpen;

  /// No description provided for @filesImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No server added} =1{1 server added} other{{count} servers added}}'**
  String filesImported(int count);

  /// No description provided for @filesNotImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file could not be imported} other{{count} files could not be imported}}'**
  String filesNotImported(int count);

  /// No description provided for @nothingToImport.
  ///
  /// In en, this message translates to:
  /// **'Nothing here looks like a server, a configuration or a subscription link.'**
  String get nothingToImport;

  /// No description provided for @pasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste share links, or a sing-box or WireGuard configuration'**
  String get pasteHint;

  /// No description provided for @subscriptionName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get subscriptionName;

  /// No description provided for @subscriptionUrl.
  ///
  /// In en, this message translates to:
  /// **'Subscription URL'**
  String get subscriptionUrl;

  /// No description provided for @advancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedOptions;

  /// No description provided for @userAgent.
  ///
  /// In en, this message translates to:
  /// **'User-Agent'**
  String get userAgent;

  /// No description provided for @maxServers.
  ///
  /// In en, this message translates to:
  /// **'Maximum servers'**
  String get maxServers;

  /// No description provided for @includeFilter.
  ///
  /// In en, this message translates to:
  /// **'Keep names matching'**
  String get includeFilter;

  /// No description provided for @excludeFilter.
  ///
  /// In en, this message translates to:
  /// **'Drop names matching'**
  String get excludeFilter;

  /// No description provided for @dropFile.
  ///
  /// In en, this message translates to:
  /// **'Drop a file here, or choose one'**
  String get dropFile;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get chooseFile;

  /// No description provided for @serverType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get serverType;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get serverAddress;

  /// No description provided for @serverPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get serverPort;

  /// No description provided for @serverSecret.
  ///
  /// In en, this message translates to:
  /// **'UUID or password'**
  String get serverSecret;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR image'**
  String get scanQr;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Latency test'**
  String get test;

  /// No description provided for @testShort.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get testShort;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @actionHint.
  ///
  /// In en, this message translates to:
  /// **'Where matching traffic goes: through a server, straight out, or nowhere.'**
  String get actionHint;

  /// No description provided for @searchRules.
  ///
  /// In en, this message translates to:
  /// **'Search rules…'**
  String get searchRules;

  /// No description provided for @ruleAddReady.
  ///
  /// In en, this message translates to:
  /// **'Ready-made lists'**
  String get ruleAddReady;

  /// No description provided for @ruleAddReadyHelp.
  ///
  /// In en, this message translates to:
  /// **'Countries, CDNs and services, kept up to date for you.'**
  String get ruleAddReadyHelp;

  /// No description provided for @ruleAddUrl.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get ruleAddUrl;

  /// No description provided for @ruleAddUrlHelp.
  ///
  /// In en, this message translates to:
  /// **'Download a list from a web address.'**
  String get ruleAddUrlHelp;

  /// No description provided for @ruleAddFile.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get ruleAddFile;

  /// No description provided for @ruleAddFileHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a text list or a sing-box rule-set from your device.'**
  String get ruleAddFileHelp;

  /// No description provided for @ruleAddCustom.
  ///
  /// In en, this message translates to:
  /// **'Add sites or addresses'**
  String get ruleAddCustom;

  /// No description provided for @ruleAddCustomHelp.
  ///
  /// In en, this message translates to:
  /// **'Type or paste them, then choose what happens.'**
  String get ruleAddCustomHelp;

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @routingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose where traffic goes'**
  String get routingEmptyTitle;

  /// No description provided for @routingEmptyMsg.
  ///
  /// In en, this message translates to:
  /// **'Add a rule to send some sites or apps through a server, directly, or nowhere.'**
  String get routingEmptyMsg;

  /// No description provided for @noRulesMatch.
  ///
  /// In en, this message translates to:
  /// **'No rules match.'**
  String get noRulesMatch;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @newProfile.
  ///
  /// In en, this message translates to:
  /// **'New profile…'**
  String get newProfile;

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfile;

  /// No description provided for @actionDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get actionDirect;

  /// No description provided for @actionBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get actionBlock;

  /// No description provided for @actionTunnel.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get actionTunnel;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @editRule.
  ///
  /// In en, this message translates to:
  /// **'Edit rule…'**
  String get editRule;

  /// No description provided for @deleteRule.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get deleteRule;

  /// No description provided for @deleteRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this rule?'**
  String get deleteRuleTitle;

  /// No description provided for @deleteRuleMsg.
  ///
  /// In en, this message translates to:
  /// **'Its entries are deleted.'**
  String get deleteRuleMsg;

  /// No description provided for @entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String entriesCount(int count);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @testRoute.
  ///
  /// In en, this message translates to:
  /// **'Test a route'**
  String get testRoute;

  /// No description provided for @routeTestHint.
  ///
  /// In en, this message translates to:
  /// **'Domain or IP address'**
  String get routeTestHint;

  /// No description provided for @routeTestAddress.
  ///
  /// In en, this message translates to:
  /// **'Looked up as {ip}'**
  String routeTestAddress(String ip);

  /// No description provided for @routeTestOff.
  ///
  /// In en, this message translates to:
  /// **'The VPN is off, so IP rules were not checked.'**
  String get routeTestOff;

  /// No description provided for @routeTestNoAddress.
  ///
  /// In en, this message translates to:
  /// **'This name has no IP address. Check the spelling.'**
  String get routeTestNoAddress;

  /// No description provided for @routeTestLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'DNS did not answer, so IP rules were not checked.'**
  String get routeTestLookupFailed;

  /// No description provided for @routeTestDecided.
  ///
  /// In en, this message translates to:
  /// **'Rule “{rule}”'**
  String routeTestDecided(String rule);

  /// No description provided for @routeTestBypass.
  ///
  /// In en, this message translates to:
  /// **'The profile of “{server}” sends this address around the VPN'**
  String routeTestBypass(String server);

  /// No description provided for @routeTestNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No rule matched, the default route applies'**
  String get routeTestNoMatch;

  /// No description provided for @ruleUrlField.
  ///
  /// In en, this message translates to:
  /// **'List address'**
  String get ruleUrlField;

  /// No description provided for @ruleDomains.
  ///
  /// In en, this message translates to:
  /// **'Domains'**
  String get ruleDomains;

  /// No description provided for @ruleSuffixes.
  ///
  /// In en, this message translates to:
  /// **'Domain suffixes'**
  String get ruleSuffixes;

  /// No description provided for @ruleKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords'**
  String get ruleKeywords;

  /// No description provided for @ruleIps.
  ///
  /// In en, this message translates to:
  /// **'IP addresses'**
  String get ruleIps;

  /// No description provided for @rulePorts.
  ///
  /// In en, this message translates to:
  /// **'Ports'**
  String get rulePorts;

  /// No description provided for @ruleApps.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get ruleApps;

  /// No description provided for @ruleOneLine.
  ///
  /// In en, this message translates to:
  /// **'One per line'**
  String get ruleOneLine;

  /// No description provided for @readyLocal.
  ///
  /// In en, this message translates to:
  /// **'Local & private networks'**
  String get readyLocal;

  /// No description provided for @readyAds.
  ///
  /// In en, this message translates to:
  /// **'Ads & trackers'**
  String get readyAds;

  /// No description provided for @readyStreaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get readyStreaming;

  /// No description provided for @readyCountry.
  ///
  /// In en, this message translates to:
  /// **'Domestic sites'**
  String get readyCountry;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rangeMonth;

  /// No description provided for @range3Months.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get range3Months;

  /// No description provided for @totalDownload.
  ///
  /// In en, this message translates to:
  /// **'Total download'**
  String get totalDownload;

  /// No description provided for @totalUpload.
  ///
  /// In en, this message translates to:
  /// **'Total upload'**
  String get totalUpload;

  /// No description provided for @peakSpeed.
  ///
  /// In en, this message translates to:
  /// **'Peak speed'**
  String get peakSpeed;

  /// No description provided for @viaServer.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get viaServer;

  /// No description provided for @viaDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get viaDirect;

  /// No description provided for @trafficChart.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get trafficChart;

  /// No description provided for @speedChart.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speedChart;

  /// No description provided for @speedChartHint.
  ///
  /// In en, this message translates to:
  /// **'line: average, dots: peak'**
  String get speedChartHint;

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this range yet.'**
  String get nothingRecorded;

  /// No description provided for @deleteStats.
  ///
  /// In en, this message translates to:
  /// **'Delete all statistics'**
  String get deleteStats;

  /// No description provided for @deleteStatsMsg.
  ///
  /// In en, this message translates to:
  /// **'The recorded traffic is deleted. Counting goes on from now.'**
  String get deleteStatsMsg;

  /// No description provided for @statsOptions.
  ///
  /// In en, this message translates to:
  /// **'Statistics options'**
  String get statsOptions;

  /// No description provided for @statsRecord.
  ///
  /// In en, this message translates to:
  /// **'Record statistics'**
  String get statsRecord;

  /// No description provided for @statsRecordDesc.
  ///
  /// In en, this message translates to:
  /// **'Counts the data you use. Deleted after 3 months.'**
  String get statsRecordDesc;

  /// No description provided for @statsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get statsTurnOn;

  /// No description provided for @statsOff.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped'**
  String get statsOff;

  /// No description provided for @serversSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server was skipped} other{{count} servers were skipped}}'**
  String serversSkipped(int count);

  /// No description provided for @usageCardTitle.
  ///
  /// In en, this message translates to:
  /// **'What used the data'**
  String get usageCardTitle;

  /// No description provided for @usageApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get usageApps;

  /// No description provided for @usageSites.
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get usageSites;

  /// No description provided for @usageServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get usageServers;

  /// No description provided for @usageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this range yet. New traffic appears in a few seconds.'**
  String get usageEmpty;

  /// No description provided for @usageNoName.
  ///
  /// In en, this message translates to:
  /// **'No name (address only)'**
  String get usageNoName;

  /// No description provided for @usageAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get usageAddresses;

  /// No description provided for @usageOtherSites.
  ///
  /// In en, this message translates to:
  /// **'Other sites'**
  String get usageOtherSites;

  /// No description provided for @usageUnknownApp.
  ///
  /// In en, this message translates to:
  /// **'Unknown app'**
  String get usageUnknownApp;

  /// No description provided for @usageSpeedTests.
  ///
  /// In en, this message translates to:
  /// **'Speed tests'**
  String get usageSpeedTests;

  /// No description provided for @usageDeletedServer.
  ///
  /// In en, this message translates to:
  /// **'Deleted server'**
  String get usageDeletedServer;

  /// No description provided for @usageShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String usageShowAll(String count);

  /// No description provided for @usageLimited.
  ///
  /// In en, this message translates to:
  /// **'Only the {count} that used the most are listed.'**
  String usageLimited(int count);

  /// No description provided for @usageRange.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get usageRange;

  /// No description provided for @usageNoMatchMsg.
  ///
  /// In en, this message translates to:
  /// **'Nothing here matches your search.'**
  String get usageNoMatchMsg;

  /// No description provided for @usageRecord.
  ///
  /// In en, this message translates to:
  /// **'Record apps, sites and servers'**
  String get usageRecord;

  /// No description provided for @usageRecordDesc.
  ///
  /// In en, this message translates to:
  /// **'Shows what used your data. Deleted after 3 months.'**
  String get usageRecordDesc;

  /// No description provided for @usageOldService.
  ///
  /// In en, this message translates to:
  /// **'The service is too old for this. Update it in Advanced settings.'**
  String get usageOldService;

  /// No description provided for @tipAvg.
  ///
  /// In en, this message translates to:
  /// **'{speed} avg'**
  String tipAvg(String speed);

  /// No description provided for @tipPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak: {speed}'**
  String tipPeak(String speed);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @speedUnit.
  ///
  /// In en, this message translates to:
  /// **'Speed unit'**
  String get speedUnit;

  /// No description provided for @unitBits.
  ///
  /// In en, this message translates to:
  /// **'Bits (Mbps)'**
  String get unitBits;

  /// No description provided for @unitBytes.
  ///
  /// In en, this message translates to:
  /// **'Bytes (MB/s)'**
  String get unitBytes;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @killSwitch.
  ///
  /// In en, this message translates to:
  /// **'Kill switch'**
  String get killSwitch;

  /// No description provided for @killSwitchLan.
  ///
  /// In en, this message translates to:
  /// **'Allow the local network'**
  String get killSwitchLan;

  /// No description provided for @alwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get alwaysOn;

  /// No description provided for @alwaysOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Connects when the app opens and when the computer wakes'**
  String get alwaysOnDesc;

  /// No description provided for @disconnectOnSleep.
  ///
  /// In en, this message translates to:
  /// **'Disconnect on sleep'**
  String get disconnectOnSleep;

  /// No description provided for @disconnectOnSleepDesc.
  ///
  /// In en, this message translates to:
  /// **'Not available while the kill switch is on'**
  String get disconnectOnSleepDesc;

  /// No description provided for @startup.
  ///
  /// In en, this message translates to:
  /// **'Startup'**
  String get startup;

  /// No description provided for @launchAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Open at login'**
  String get launchAtLogin;

  /// No description provided for @autoSelectSection.
  ///
  /// In en, this message translates to:
  /// **'Auto Select'**
  String get autoSelectSection;

  /// No description provided for @tolerance.
  ///
  /// In en, this message translates to:
  /// **'Switch when faster by'**
  String get tolerance;

  /// No description provided for @checkEvery.
  ///
  /// In en, this message translates to:
  /// **'Check every'**
  String get checkEvery;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @minutesN.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesN(int n);

  /// No description provided for @hoursN.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String hoursN(int n);

  /// No description provided for @msN.
  ///
  /// In en, this message translates to:
  /// **'{n} ms'**
  String msN(int n);

  /// No description provided for @secondsN.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String secondsN(int n);

  /// No description provided for @autoSelectNote.
  ///
  /// In en, this message translates to:
  /// **'Uses the test address and timeout from Advanced. OpenVPN servers are never chosen or left.'**
  String get autoSelectNote;

  /// No description provided for @sortByPing.
  ///
  /// In en, this message translates to:
  /// **'Sort by ping'**
  String get sortByPing;

  /// No description provided for @subUpdates.
  ///
  /// In en, this message translates to:
  /// **'Subscription updates'**
  String get subUpdates;

  /// No description provided for @updateAuto.
  ///
  /// In en, this message translates to:
  /// **'Update automatically'**
  String get updateAuto;

  /// No description provided for @updateEvery.
  ///
  /// In en, this message translates to:
  /// **'Update every'**
  String get updateEvery;

  /// No description provided for @updateOnOpen.
  ///
  /// In en, this message translates to:
  /// **'Update when the app opens'**
  String get updateOnOpen;

  /// No description provided for @ruleUpdates.
  ///
  /// In en, this message translates to:
  /// **'Routing rule updates'**
  String get ruleUpdates;

  /// No description provided for @confirmDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect?'**
  String get confirmDisconnectTitle;

  /// No description provided for @confirmDisconnectMsg.
  ///
  /// In en, this message translates to:
  /// **'Traffic goes back to your normal connection.'**
  String get confirmDisconnectMsg;

  /// No description provided for @confirmKillSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn the kill switch off?'**
  String get confirmKillSwitchTitle;

  /// No description provided for @confirmKillSwitchMsg.
  ///
  /// In en, this message translates to:
  /// **'If the connection drops, traffic will leave unprotected.'**
  String get confirmKillSwitchMsg;

  /// No description provided for @confirmProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the routing profile?'**
  String get confirmProfileTitle;

  /// No description provided for @confirmProfileMsg.
  ///
  /// In en, this message translates to:
  /// **'The rules of the other profile apply at once.'**
  String get confirmProfileMsg;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @traffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get traffic;

  /// No description provided for @blockIpv6.
  ///
  /// In en, this message translates to:
  /// **'Block IPv6'**
  String get blockIpv6;

  /// No description provided for @blockStun.
  ///
  /// In en, this message translates to:
  /// **'Block STUN'**
  String get blockStun;

  /// No description provided for @blockStunDesc.
  ///
  /// In en, this message translates to:
  /// **'Stops browsers from showing your address through WebRTC'**
  String get blockStunDesc;

  /// No description provided for @blockDnsBypass.
  ///
  /// In en, this message translates to:
  /// **'Block DNS bypass'**
  String get blockDnsBypass;

  /// No description provided for @blockDnsBypassDesc.
  ///
  /// In en, this message translates to:
  /// **'Stops apps from using their own encrypted DNS, which hides sites from your rules.'**
  String get blockDnsBypassDesc;

  /// No description provided for @blockDnsBypassAndroid.
  ///
  /// In en, this message translates to:
  /// **'Turn Android\'s Private DNS off while this is on.'**
  String get blockDnsBypassAndroid;

  /// No description provided for @blockQuic.
  ///
  /// In en, this message translates to:
  /// **'Block QUIC'**
  String get blockQuic;

  /// No description provided for @blockQuicDesc.
  ///
  /// In en, this message translates to:
  /// **'Browsers fall back to TCP, where rules can see the site name'**
  String get blockQuicDesc;

  /// No description provided for @serverAccess.
  ///
  /// In en, this message translates to:
  /// **'Server access'**
  String get serverAccess;

  /// No description provided for @tlsFingerprint.
  ///
  /// In en, this message translates to:
  /// **'TLS fingerprint'**
  String get tlsFingerprint;

  /// No description provided for @fpDefault.
  ///
  /// In en, this message translates to:
  /// **'Each server\'s own'**
  String get fpDefault;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @dnsType.
  ///
  /// In en, this message translates to:
  /// **'DNS protocol'**
  String get dnsType;

  /// No description provided for @dnsServer.
  ///
  /// In en, this message translates to:
  /// **'DNS server'**
  String get dnsServer;

  /// No description provided for @dnsDefault.
  ///
  /// In en, this message translates to:
  /// **'1.1.1.1 (default)'**
  String get dnsDefault;

  /// No description provided for @mtu.
  ///
  /// In en, this message translates to:
  /// **'MTU'**
  String get mtu;

  /// No description provided for @mtuDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get mtuDefault;

  /// No description provided for @valueIpNote.
  ///
  /// In en, this message translates to:
  /// **'An IP address, like 1.1.1.1 or 2606:4700:4700::1111. Not a name.'**
  String get valueIpNote;

  /// No description provided for @valueMtuNote.
  ///
  /// In en, this message translates to:
  /// **'A number from 1280 to 9000.'**
  String get valueMtuNote;

  /// No description provided for @testSection.
  ///
  /// In en, this message translates to:
  /// **'Latency test'**
  String get testSection;

  /// No description provided for @testMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get testMethod;

  /// No description provided for @methodConnect.
  ///
  /// In en, this message translates to:
  /// **'Request through the server'**
  String get methodConnect;

  /// No description provided for @methodTcp.
  ///
  /// In en, this message translates to:
  /// **'TCP to the server'**
  String get methodTcp;

  /// No description provided for @methodIcmp.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get methodIcmp;

  /// No description provided for @testTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get testTimeout;

  /// No description provided for @testUrl.
  ///
  /// In en, this message translates to:
  /// **'Test address'**
  String get testUrl;

  /// No description provided for @testUrlNote.
  ///
  /// In en, this message translates to:
  /// **'An http or https address with a small reply.'**
  String get testUrlNote;

  /// No description provided for @systemService.
  ///
  /// In en, this message translates to:
  /// **'System service'**
  String get systemService;

  /// No description provided for @serviceRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get serviceRunning;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall…'**
  String get uninstall;

  /// No description provided for @uninstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall the service?'**
  String get uninstallTitle;

  /// No description provided for @uninstallMsg.
  ///
  /// In en, this message translates to:
  /// **'Servers disconnect and routing stops until you install the service again.'**
  String get uninstallMsg;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdates;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date'**
  String get upToDate;

  /// No description provided for @autoCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates automatically'**
  String get autoCheck;

  /// No description provided for @autoDownload.
  ///
  /// In en, this message translates to:
  /// **'Download updates automatically'**
  String get autoDownload;

  /// No description provided for @geoCredit.
  ///
  /// In en, this message translates to:
  /// **'Country data by DB-IP.com (CC BY 4.0)'**
  String get geoCredit;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Route what you choose through the server you choose.'**
  String get aboutTagline;

  /// No description provided for @serviceStopped.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get serviceStopped;

  /// No description provided for @serviceInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get serviceInstall;

  /// No description provided for @serviceOld.
  ///
  /// In en, this message translates to:
  /// **'Needs an update'**
  String get serviceOld;

  /// No description provided for @serviceInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'The service could not be installed: {reason}'**
  String serviceInstallFailed(String reason);

  /// No description provided for @serviceMissing.
  ///
  /// In en, this message translates to:
  /// **'The service program is not part of this build.'**
  String get serviceMissing;

  /// No description provided for @serviceRunningVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String serviceRunningVersion(String version);

  /// No description provided for @serverOptions.
  ///
  /// In en, this message translates to:
  /// **'Options (JSON)'**
  String get serverOptions;

  /// No description provided for @serverOptionsNote.
  ///
  /// In en, this message translates to:
  /// **'The server\'s settings as the engine reads them.'**
  String get serverOptionsNote;

  /// No description provided for @serverOverride.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverOverride;

  /// No description provided for @serverOverrideNote.
  ///
  /// In en, this message translates to:
  /// **'Replaces the profile\'s remote lines. Host, host:port or [v6]:port.'**
  String get serverOverrideNote;

  /// No description provided for @ovpnImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import an OpenVPN profile'**
  String get ovpnImportTitle;

  /// No description provided for @ovpnImportServer.
  ///
  /// In en, this message translates to:
  /// **'Server: {address}'**
  String ovpnImportServer(String address);

  /// No description provided for @ovpnChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another…'**
  String get ovpnChooseAnother;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @ovpnImportSignInNote.
  ///
  /// In en, this message translates to:
  /// **'Saved securely on this device. Leave empty to be asked each time.'**
  String get ovpnImportSignInNote;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInUser.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get signInUser;

  /// No description provided for @signInPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signInPassword;

  /// No description provided for @passwordKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current one'**
  String get passwordKeepHint;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'OpenVPN accepts a user name or password of at most 128 bytes.'**
  String get passwordTooLong;

  /// No description provided for @signInKeyPassword.
  ///
  /// In en, this message translates to:
  /// **'Key password'**
  String get signInKeyPassword;

  /// No description provided for @signInRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember on this computer'**
  String get signInRemember;

  /// No description provided for @signInNote.
  ///
  /// In en, this message translates to:
  /// **'Used only to connect. Never shown again.'**
  String get signInNote;

  /// No description provided for @signInRejected.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Enter the correct user name and password.'**
  String get signInRejected;

  /// No description provided for @signInRejectedTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign in again.'**
  String get signInRejectedTap;

  /// No description provided for @connectThrough.
  ///
  /// In en, this message translates to:
  /// **'Connect through'**
  String get connectThrough;

  /// No description provided for @connectDirect.
  ///
  /// In en, this message translates to:
  /// **'Directly'**
  String get connectDirect;

  /// No description provided for @updateTitleAvailable.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateTitleAvailable;

  /// No description provided for @updateTitleDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get updateTitleDownloading;

  /// No description provided for @updateTitleReady.
  ///
  /// In en, this message translates to:
  /// **'New version downloaded'**
  String get updateTitleReady;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String updateAvailable(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check: {reason}'**
  String updateCheckFailed(String reason);

  /// No description provided for @openReleasePage.
  ///
  /// In en, this message translates to:
  /// **'Open the release page'**
  String get openReleasePage;

  /// No description provided for @downloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadUpdate;

  /// No description provided for @installUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installUpdate;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading version {version}…'**
  String updateDownloading(String version);

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready to install'**
  String updateReady(String version);

  /// No description provided for @latencyConnectToTest.
  ///
  /// In en, this message translates to:
  /// **'Connect to test'**
  String get latencyConnectToTest;

  /// No description provided for @warnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warnings;

  /// No description provided for @killSwitchRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Block traffic outside the VPN'**
  String get killSwitchRowTitle;

  /// No description provided for @killSwitchRowDesc.
  ///
  /// In en, this message translates to:
  /// **'Never falls back to your normal connection.'**
  String get killSwitchRowDesc;

  /// No description provided for @killSwitchLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps printers and your router reachable.'**
  String get killSwitchLanDesc;

  /// No description provided for @systemVpnTitle.
  ///
  /// In en, this message translates to:
  /// **'System VPN settings'**
  String get systemVpnTitle;

  /// No description provided for @systemVpnDescOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on “Block connections without VPN” to always block.'**
  String get systemVpnDescOff;

  /// No description provided for @systemVpnDescOn.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN and “Block connections without VPN” are on.'**
  String get systemVpnDescOn;

  /// No description provided for @systemVpnDescAlwaysOnly.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN is on. Turn on “Block connections without VPN” too.'**
  String get systemVpnDescAlwaysOnly;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openSettings;

  /// No description provided for @tlsFragment.
  ///
  /// In en, this message translates to:
  /// **'Fragment the TLS handshake'**
  String get tlsFragment;

  /// No description provided for @tlsFragmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Splits the first TLS packets to get past filters. For vless, vmess and trojan.'**
  String get tlsFragmentDesc;

  /// No description provided for @tlsRecordFragment.
  ///
  /// In en, this message translates to:
  /// **'Fragment TLS records'**
  String get tlsRecordFragment;

  /// No description provided for @tlsRecordFragmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Splits the handshake into TLS records. Replaces the option above.'**
  String get tlsRecordFragmentDesc;

  /// No description provided for @modeTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection mode'**
  String get modeTitle;

  /// No description provided for @modeTun.
  ///
  /// In en, this message translates to:
  /// **'TUN mode'**
  String get modeTun;

  /// No description provided for @modeProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy mode'**
  String get modeProxy;

  /// No description provided for @modeTunNote.
  ///
  /// In en, this message translates to:
  /// **'Whole device'**
  String get modeTunNote;

  /// No description provided for @modeProxyNote.
  ///
  /// In en, this message translates to:
  /// **'Apps using the proxy'**
  String get modeProxyNote;

  /// No description provided for @modeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get modeShared;

  /// No description provided for @modeTunDesc.
  ///
  /// In en, this message translates to:
  /// **'Carries the traffic of the whole device.'**
  String get modeTunDesc;

  /// No description provided for @modeProxyDesc.
  ///
  /// In en, this message translates to:
  /// **'Only apps you point at the proxy use the connection.'**
  String get modeProxyDesc;

  /// No description provided for @modeKillTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to proxy mode?'**
  String get modeKillTitle;

  /// No description provided for @modeKillMsg.
  ///
  /// In en, this message translates to:
  /// **'The kill switch doesn\'t work in proxy mode, so other apps go online without the VPN.'**
  String get modeKillMsg;

  /// No description provided for @modeKillConfirm.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get modeKillConfirm;

  /// No description provided for @proxyPortTaken.
  ///
  /// In en, this message translates to:
  /// **'The other proxy uses this port.'**
  String get proxyPortTaken;

  /// No description provided for @proxyPortOf.
  ///
  /// In en, this message translates to:
  /// **'{kind} port'**
  String proxyPortOf(String kind);

  /// No description provided for @proxySection.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get proxySection;

  /// No description provided for @proxyMode.
  ///
  /// In en, this message translates to:
  /// **'Local proxy instead of the VPN'**
  String get proxyMode;

  /// No description provided for @proxyModeDesc.
  ///
  /// In en, this message translates to:
  /// **'A SOCKS and HTTP proxy instead of the VPN.'**
  String get proxyModeDesc;

  /// No description provided for @proxyAddressLan.
  ///
  /// In en, this message translates to:
  /// **'All addresses, port {port}'**
  String proxyAddressLan(int port);

  /// No description provided for @proxyPortError.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1024 to 65535.'**
  String get proxyPortError;

  /// No description provided for @proxyLan.
  ///
  /// In en, this message translates to:
  /// **'Share on the local network'**
  String get proxyLan;

  /// No description provided for @proxyLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Other devices on this network can use your connection through this proxy.'**
  String get proxyLanDesc;

  /// No description provided for @proxyAuth.
  ///
  /// In en, this message translates to:
  /// **'Require a login'**
  String get proxyAuth;

  /// No description provided for @proxyAuthDesc.
  ///
  /// In en, this message translates to:
  /// **'Without one, any app on this device can use the proxy.'**
  String get proxyAuthDesc;

  /// No description provided for @proxyUser.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get proxyUser;

  /// No description provided for @proxyUserError.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 64 characters, with no spaces.'**
  String get proxyUserError;

  /// No description provided for @proxyPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get proxyPassword;

  /// No description provided for @proxyRegenerate.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get proxyRegenerate;

  /// No description provided for @batteryWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization may stop the VPN'**
  String get batteryWarnTitle;

  /// No description provided for @batteryWarnDesc.
  ///
  /// In en, this message translates to:
  /// **'Android may stop the app. Choose “All apps”, Split Route, “Don’t optimize”.'**
  String get batteryWarnDesc;

  /// No description provided for @commandUnknown.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t known.'**
  String get commandUnknown;

  /// No description provided for @commandNoServer.
  ///
  /// In en, this message translates to:
  /// **'There is no server with that name.'**
  String get commandNoServer;

  /// No description provided for @commandNoProfile.
  ///
  /// In en, this message translates to:
  /// **'There is no routing profile with that name.'**
  String get commandNoProfile;

  /// No description provided for @commandSlow.
  ///
  /// In en, this message translates to:
  /// **'Still connecting.'**
  String get commandSlow;

  /// No description provided for @linkDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn the connection off?'**
  String get linkDisconnectTitle;

  /// No description provided for @linkPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause for {n} min?'**
  String linkPauseTitle(int n);

  /// No description provided for @linkServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to “{name}”?'**
  String linkServerTitle(String name);

  /// No description provided for @linkProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the profile “{name}”?'**
  String linkProfileTitle(String name);

  /// No description provided for @linkSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get linkSwitch;

  /// No description provided for @linkCommandMsg.
  ///
  /// In en, this message translates to:
  /// **'A link asked for this. Cancel if you didn\'t open it yourself.'**
  String get linkCommandMsg;

  /// No description provided for @appLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get appLinks;

  /// No description provided for @appLinksRow.
  ///
  /// In en, this message translates to:
  /// **'Control with links'**
  String get appLinksRow;

  /// No description provided for @appLinksDesc.
  ///
  /// In en, this message translates to:
  /// **'Other apps can open them to connect, disconnect and more.'**
  String get appLinksDesc;

  /// No description provided for @appLinksShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get appLinksShow;

  /// No description provided for @appLinksNoteMac.
  ///
  /// In en, this message translates to:
  /// **'The same actions are in the Shortcuts app, under Split Route.'**
  String get appLinksNoteMac;

  /// No description provided for @appLinksAsk.
  ///
  /// In en, this message translates to:
  /// **'Links that disconnect, pause, or change the server or profile ask you first.'**
  String get appLinksAsk;

  /// No description provided for @linkChooseServer.
  ///
  /// In en, this message translates to:
  /// **'Choose a server'**
  String get linkChooseServer;

  /// No description provided for @linkChooseProfile.
  ///
  /// In en, this message translates to:
  /// **'Choose a routing profile'**
  String get linkChooseProfile;

  /// No description provided for @linkUpdateSubs.
  ///
  /// In en, this message translates to:
  /// **'Update subscriptions'**
  String get linkUpdateSubs;

  /// No description provided for @linkAddServers.
  ///
  /// In en, this message translates to:
  /// **'Add servers or a subscription'**
  String get linkAddServers;

  /// No description provided for @linkAddSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this subscription?'**
  String get linkAddSubscriptionTitle;

  /// No description provided for @linkAddSubscriptionMsg.
  ///
  /// In en, this message translates to:
  /// **'From {host}. Only add it if you trust the link.'**
  String linkAddSubscriptionMsg(String host);

  /// No description provided for @linkNameLine.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String linkNameLine(String name);

  /// No description provided for @linkAddServersTitle.
  ///
  /// In en, this message translates to:
  /// **'Add servers from this link?'**
  String get linkAddServersTitle;

  /// No description provided for @linkAddServersMsg.
  ///
  /// In en, this message translates to:
  /// **'Only add them if you trust the link.'**
  String get linkAddServersMsg;

  /// No description provided for @checkEveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Compare the servers and use the best. Also runs when you turn it on.'**
  String get checkEveryDesc;

  /// No description provided for @healthTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the active server'**
  String get healthTitle;

  /// No description provided for @healthDesc.
  ///
  /// In en, this message translates to:
  /// **'One request through it. Three misses in a row switch to the best server.'**
  String get healthDesc;

  /// No description provided for @toleranceDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps similar servers from taking turns.'**
  String get toleranceDesc;

  /// No description provided for @afterTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch after a manual latency test'**
  String get afterTestTitle;

  /// No description provided for @afterTestDesc.
  ///
  /// In en, this message translates to:
  /// **'After a latency test, move to the fastest server.'**
  String get afterTestDesc;

  /// No description provided for @lastAttempt.
  ///
  /// In en, this message translates to:
  /// **'Last update attempt: {time}'**
  String lastAttempt(String time);

  /// No description provided for @nextAttempt.
  ///
  /// In en, this message translates to:
  /// **'Next: {time}'**
  String nextAttempt(String time);

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @editSubscription.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get editSubscription;

  /// No description provided for @soon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soon;

  /// No description provided for @fingerprintDesc.
  ///
  /// In en, this message translates to:
  /// **'Make TLS servers look like a browser.'**
  String get fingerprintDesc;

  /// No description provided for @resolverCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get resolverCustom;

  /// No description provided for @resolverCustomValue.
  ///
  /// In en, this message translates to:
  /// **'Custom ({value})'**
  String resolverCustomValue(String value);

  /// No description provided for @fpAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get fpAutomatic;

  /// No description provided for @dnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Looks up names in the tunnel. Tried in order.'**
  String get dnsDesc;

  /// No description provided for @dnsValueNote.
  ///
  /// In en, this message translates to:
  /// **'An IP address, or a URL like https://dns.example.com/dns-query (udp, tcp, tls, https or quic).'**
  String get dnsValueNote;

  /// No description provided for @dnsValueError.
  ///
  /// In en, this message translates to:
  /// **'Enter an address like 1.1.1.1, or a URL like https://dns.example.com/dns-query.'**
  String get dnsValueError;

  /// No description provided for @mtuCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get mtuCustom;

  /// No description provided for @mtuValueNote.
  ///
  /// In en, this message translates to:
  /// **'A number from 1280 to 9000.'**
  String get mtuValueNote;

  /// No description provided for @mtuValueError.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1280 to 9000.'**
  String get mtuValueError;

  /// No description provided for @methodTcpDesc.
  ///
  /// In en, this message translates to:
  /// **'Time to connect to the server\'s port. Not for UDP servers (WireGuard, Hysteria2, TUIC).'**
  String get methodTcpDesc;

  /// No description provided for @methodIcmpDesc.
  ///
  /// In en, this message translates to:
  /// **'Server ping time. Not available while the kill switch is on.'**
  String get methodIcmpDesc;

  /// No description provided for @methodConnectDesc.
  ///
  /// In en, this message translates to:
  /// **'A request through the server.'**
  String get methodConnectDesc;

  /// No description provided for @testUrlPreset.
  ///
  /// In en, this message translates to:
  /// **'Test address'**
  String get testUrlPreset;

  /// No description provided for @testUrlCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get testUrlCustom;

  /// No description provided for @testUrlEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the test URL'**
  String get testUrlEdit;

  /// No description provided for @testUrlError.
  ///
  /// In en, this message translates to:
  /// **'Enter an http or https address, like http://example.com/generate_204.'**
  String get testUrlError;

  /// No description provided for @serviceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update service'**
  String get serviceUpdateTitle;

  /// No description provided for @serviceUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'A newer version came with the app.'**
  String get serviceUpdateDesc;

  /// No description provided for @serviceRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart service'**
  String get serviceRestartTitle;

  /// No description provided for @serviceRestartDesc.
  ///
  /// In en, this message translates to:
  /// **'The connection comes back by itself.'**
  String get serviceRestartDesc;

  /// No description provided for @serviceUninstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall service'**
  String get serviceUninstallTitle;

  /// No description provided for @serviceUninstallDesc.
  ///
  /// In en, this message translates to:
  /// **'Stops the service. Settings are kept.'**
  String get serviceUninstallDesc;

  /// No description provided for @serviceUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'The service is not running. Install it in Advanced.'**
  String get serviceUnavailableNote;

  /// No description provided for @hoursChoice.
  ///
  /// In en, this message translates to:
  /// **'{n} hours'**
  String hoursChoice(int n);

  /// No description provided for @hour1.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get hour1;

  /// No description provided for @daysChoice.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysChoice(int n);

  /// No description provided for @readyUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server to see which ready-made rules it has.'**
  String get readyUnreachable;

  /// No description provided for @readyAllAdded.
  ///
  /// In en, this message translates to:
  /// **'Every ready-made rule is added.'**
  String get readyAllAdded;

  /// No description provided for @ruleActionsNote.
  ///
  /// In en, this message translates to:
  /// **'Direct skips the VPN. Block drops the traffic. Active Server uses the one you\'re connected to. No Action turns the rule off.'**
  String get ruleActionsNote;

  /// No description provided for @noFileChosen.
  ///
  /// In en, this message translates to:
  /// **'No file chosen'**
  String get noFileChosen;

  /// No description provided for @importBtn.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importBtn;

  /// No description provided for @ruleFileNote.
  ///
  /// In en, this message translates to:
  /// **'A list of names and addresses, or a sing-box rule-set. Up to 16 MB.'**
  String get ruleFileNote;

  /// No description provided for @ruleFileTooBig.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 16 MB. Put it online and use From URL instead.'**
  String get ruleFileTooBig;

  /// No description provided for @ruleFileNotText.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a text file (UTF-8) or a sing-box rule-set (.srs).'**
  String get ruleFileNotText;

  /// No description provided for @ruleNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another rule already has this name.'**
  String get ruleNameTaken;

  /// No description provided for @ruleNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get ruleNameEmpty;

  /// No description provided for @ruleNameLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most 64 characters.'**
  String get ruleNameLong;

  /// No description provided for @ruleLogicOr.
  ///
  /// In en, this message translates to:
  /// **'A connection matches when it matches any field below.'**
  String get ruleLogicOr;

  /// No description provided for @ruleLogicAnd.
  ///
  /// In en, this message translates to:
  /// **'A connection matches only when it matches every field below.'**
  String get ruleLogicAnd;

  /// No description provided for @ruleInvert.
  ///
  /// In en, this message translates to:
  /// **'Invert'**
  String get ruleInvert;

  /// No description provided for @ruleInvertDesc.
  ///
  /// In en, this message translates to:
  /// **'Match everything except what this rule describes.'**
  String get ruleInvertDesc;

  /// No description provided for @ruleGroupDomain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get ruleGroupDomain;

  /// No description provided for @ruleGroupAddress.
  ///
  /// In en, this message translates to:
  /// **'Address and port'**
  String get ruleGroupAddress;

  /// No description provided for @ruleGroupProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get ruleGroupProgram;

  /// No description provided for @ruleGroupTraffic.
  ///
  /// In en, this message translates to:
  /// **'Traffic'**
  String get ruleGroupTraffic;

  /// No description provided for @ruleProgramNote.
  ///
  /// In en, this message translates to:
  /// **'Looking up programs costs a little per connection.'**
  String get ruleProgramNote;

  /// No description provided for @ruleOneValuePerLine.
  ///
  /// In en, this message translates to:
  /// **'One value per line. The service checks every value when you save.'**
  String get ruleOneValuePerLine;

  /// No description provided for @ruleTrafficNote.
  ///
  /// In en, this message translates to:
  /// **'Matches by what the traffic is, not where it goes.'**
  String get ruleTrafficNote;

  /// No description provided for @fDomain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get fDomain;

  /// No description provided for @fDomainHint.
  ///
  /// In en, this message translates to:
  /// **'Exactly this name.'**
  String get fDomainHint;

  /// No description provided for @fDomainSuffix.
  ///
  /// In en, this message translates to:
  /// **'Domain Suffix'**
  String get fDomainSuffix;

  /// No description provided for @fDomainSuffixHint.
  ///
  /// In en, this message translates to:
  /// **'This name and everything under it.'**
  String get fDomainSuffixHint;

  /// No description provided for @fDomainKeyword.
  ///
  /// In en, this message translates to:
  /// **'Domain Keyword'**
  String get fDomainKeyword;

  /// No description provided for @fDomainKeywordHint.
  ///
  /// In en, this message translates to:
  /// **'Names that contain the word.'**
  String get fDomainKeywordHint;

  /// No description provided for @fDomainRegex.
  ///
  /// In en, this message translates to:
  /// **'Domain Regex'**
  String get fDomainRegex;

  /// No description provided for @fDomainRegexHint.
  ///
  /// In en, this message translates to:
  /// **'Names that match the pattern.'**
  String get fDomainRegexHint;

  /// No description provided for @fIpCidr.
  ///
  /// In en, this message translates to:
  /// **'IP CIDR'**
  String get fIpCidr;

  /// No description provided for @fIpCidrHint.
  ///
  /// In en, this message translates to:
  /// **'An address or a range.'**
  String get fIpCidrHint;

  /// No description provided for @fPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get fPort;

  /// No description provided for @fPortHint.
  ///
  /// In en, this message translates to:
  /// **'A destination port.'**
  String get fPortHint;

  /// No description provided for @fPortRange.
  ///
  /// In en, this message translates to:
  /// **'Port Range'**
  String get fPortRange;

  /// No description provided for @fPortRangeHint.
  ///
  /// In en, this message translates to:
  /// **'A range of destination ports. Either end may be left out.'**
  String get fPortRangeHint;

  /// No description provided for @fProcessName.
  ///
  /// In en, this message translates to:
  /// **'Process Name'**
  String get fProcessName;

  /// No description provided for @fProcessNameHint.
  ///
  /// In en, this message translates to:
  /// **'The program\'s name.'**
  String get fProcessNameHint;

  /// No description provided for @fProcessPath.
  ///
  /// In en, this message translates to:
  /// **'Process Path'**
  String get fProcessPath;

  /// No description provided for @fProcessPathHint.
  ///
  /// In en, this message translates to:
  /// **'The program\'s full path.'**
  String get fProcessPathHint;

  /// No description provided for @fProcessPathRegex.
  ///
  /// In en, this message translates to:
  /// **'Process Path Regex'**
  String get fProcessPathRegex;

  /// No description provided for @fProcessPathRegexHint.
  ///
  /// In en, this message translates to:
  /// **'A pattern for the path.'**
  String get fProcessPathRegexHint;

  /// No description provided for @fApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get fApplications;

  /// No description provided for @fApplicationsHint.
  ///
  /// In en, this message translates to:
  /// **'Full paths of programs, one per line.'**
  String get fApplicationsHint;

  /// No description provided for @fNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get fNetwork;

  /// No description provided for @fNetworkHint.
  ///
  /// In en, this message translates to:
  /// **'The transport: tcp, udp or icmp'**
  String get fNetworkHint;

  /// No description provided for @fProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get fProtocol;

  /// No description provided for @fProtocolHint.
  ///
  /// In en, this message translates to:
  /// **'What the connection speaks, read from its first bytes.'**
  String get fProtocolHint;

  /// No description provided for @fClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get fClient;

  /// No description provided for @fClientHint.
  ///
  /// In en, this message translates to:
  /// **'The program behind it, as far as the engine can tell.'**
  String get fClientHint;

  /// No description provided for @fIpVersion.
  ///
  /// In en, this message translates to:
  /// **'IP version'**
  String get fIpVersion;

  /// No description provided for @fIpVersionHint.
  ///
  /// In en, this message translates to:
  /// **'The version of the address it connects to.'**
  String get fIpVersionHint;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @ruleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get ruleEditTitle;

  /// No description provided for @ruleRuleSetNote.
  ///
  /// In en, this message translates to:
  /// **'This rule is a sing-box rule-set, kept exactly as it was imported: sing-box runs every entry in it. To change its entries, import a new file or address. The name, description and action can be changed above.'**
  String get ruleRuleSetNote;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Splitroute'**
  String get trayOpen;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit Splitroute'**
  String get trayQuit;

  /// No description provided for @trayServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get trayServer;

  /// No description provided for @rulesAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get rulesAction;

  /// No description provided for @renameProfile.
  ///
  /// In en, this message translates to:
  /// **'Rename profile…'**
  String get renameProfile;

  /// No description provided for @copyProfile.
  ///
  /// In en, this message translates to:
  /// **'Copy profile'**
  String get copyProfile;

  /// No description provided for @deleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this profile?'**
  String get deleteProfileTitle;

  /// No description provided for @deleteProfileMsg.
  ///
  /// In en, this message translates to:
  /// **'Its rules are deleted with it.'**
  String get deleteProfileMsg;

  /// No description provided for @trayProfile.
  ///
  /// In en, this message translates to:
  /// **'Routing profile'**
  String get trayProfile;

  /// No description provided for @trayConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected · {server}'**
  String trayConnectedTo(String server);

  /// No description provided for @trayNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get trayNotConnected;

  /// No description provided for @trayConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get trayConnecting;

  /// No description provided for @traySpeedView.
  ///
  /// In en, this message translates to:
  /// **'Show Speed in Menu Bar'**
  String get traySpeedView;

  /// No description provided for @quitTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit Splitroute?'**
  String get quitTitle;

  /// No description provided for @quitMsg.
  ///
  /// In en, this message translates to:
  /// **'It stays on after you quit. Open Splitroute again to turn it off.'**
  String get quitMsg;

  /// No description provided for @quitTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Off and Quit'**
  String get quitTurnOff;

  /// No description provided for @quitKeepOn.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quitKeepOn;

  /// No description provided for @quitFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not be turned off, so Splitroute stays open: {reason}'**
  String quitFailed(String reason);

  /// No description provided for @networkCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check when the network changes'**
  String get networkCheckTitle;

  /// No description provided for @networkCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Another Wi-Fi or cable can change which server is best.'**
  String get networkCheckDesc;

  /// No description provided for @showDisconnectMessage.
  ///
  /// In en, this message translates to:
  /// **'Show disconnect message'**
  String get showDisconnectMessage;

  /// No description provided for @switchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Server switched'**
  String get switchedTitle;

  /// No description provided for @switchedBody.
  ///
  /// In en, this message translates to:
  /// **'{why}, so Splitroute is now using {server}.'**
  String switchedBody(String server, String why);

  /// No description provided for @killSwitchArmed.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get killSwitchArmed;

  /// No description provided for @killSwitchNotArmed.
  ///
  /// In en, this message translates to:
  /// **'Starts when you connect'**
  String get killSwitchNotArmed;

  /// No description provided for @killSwitchError.
  ///
  /// In en, this message translates to:
  /// **'The kill switch could not change: {reason}'**
  String killSwitchError(String reason);

  /// No description provided for @scopeNewList.
  ///
  /// In en, this message translates to:
  /// **'New list…'**
  String get scopeNewList;

  /// No description provided for @smartListNew.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get smartListNew;

  /// No description provided for @smartListEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get smartListEdit;

  /// No description provided for @smartListName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get smartListName;

  /// No description provided for @smartListNameHint.
  ///
  /// In en, this message translates to:
  /// **'Fast ones'**
  String get smartListNameHint;

  /// No description provided for @smartListChosen.
  ///
  /// In en, this message translates to:
  /// **'{n} chosen. OpenVPN servers aren\'t listed.'**
  String smartListChosen(int n);

  /// No description provided for @smartListEditTip.
  ///
  /// In en, this message translates to:
  /// **'Edit this list'**
  String get smartListEditTip;

  /// No description provided for @smartListDeleteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete this list'**
  String get smartListDeleteTip;

  /// No description provided for @noProxyServers.
  ///
  /// In en, this message translates to:
  /// **'No proxy servers.'**
  String get noProxyServers;

  /// No description provided for @editAsJson.
  ///
  /// In en, this message translates to:
  /// **'Edit as JSON'**
  String get editAsJson;

  /// No description provided for @editAsForm.
  ///
  /// In en, this message translates to:
  /// **'Edit as form'**
  String get editAsForm;

  /// No description provided for @subUdpRelay.
  ///
  /// In en, this message translates to:
  /// **'UDP relay'**
  String get subUdpRelay;

  /// No description provided for @subAllowInsecure.
  ///
  /// In en, this message translates to:
  /// **'Allow insecure certificate'**
  String get subAllowInsecure;

  /// No description provided for @subTcpFastOpen.
  ///
  /// In en, this message translates to:
  /// **'TCP Fast Open'**
  String get subTcpFastOpen;

  /// No description provided for @forcedDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get forcedDefault;

  /// No description provided for @forcedOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get forcedOn;

  /// No description provided for @forcedOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get forcedOff;

  /// No description provided for @subForcedNote.
  ///
  /// In en, this message translates to:
  /// **'Applied to every server at each update. Allowing insecure certificates lets others read your traffic.'**
  String get subForcedNote;

  /// No description provided for @addApplications.
  ///
  /// In en, this message translates to:
  /// **'Add applications…'**
  String get addApplications;

  /// No description provided for @latencyNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested yet'**
  String get latencyNotTested;

  /// No description provided for @jsonNotValid.
  ///
  /// In en, this message translates to:
  /// **'The JSON is not valid.'**
  String get jsonNotValid;

  /// No description provided for @preferServerDns.
  ///
  /// In en, this message translates to:
  /// **'Prefer server DNS'**
  String get preferServerDns;

  /// No description provided for @preferServerDnsDesc.
  ///
  /// In en, this message translates to:
  /// **'OpenVPN servers use their own DNS servers.'**
  String get preferServerDnsDesc;

  /// No description provided for @fakeIpRange.
  ///
  /// In en, this message translates to:
  /// **'Fake IP range'**
  String get fakeIpRange;

  /// No description provided for @fakeIpRangeDefault.
  ///
  /// In en, this message translates to:
  /// **'{range} (default)'**
  String fakeIpRangeDefault(String range);

  /// No description provided for @fakeIpRangeNote.
  ///
  /// In en, this message translates to:
  /// **'An unused IPv4 range, /8 to /16, like 198.18.0.0/15.'**
  String get fakeIpRangeNote;

  /// No description provided for @fakeIpRangeError.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-private IPv4 range from /8 to /16, like 198.18.0.0/15.'**
  String get fakeIpRangeError;

  /// No description provided for @fakeIp.
  ///
  /// In en, this message translates to:
  /// **'Fake IP'**
  String get fakeIp;

  /// No description provided for @fakeIpDesc.
  ///
  /// In en, this message translates to:
  /// **'Connections start faster. Rules with IP addresses still look names up.'**
  String get fakeIpDesc;

  /// No description provided for @latencyJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get latencyJustNow;

  /// No description provided for @autoName.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoName;

  /// No description provided for @autoInfoTip.
  ///
  /// In en, this message translates to:
  /// **'How Auto works'**
  String get autoInfoTip;

  /// No description provided for @autoInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'How Auto works'**
  String get autoInfoTitle;

  /// No description provided for @autoInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Auto tests the servers of this group and uses the best one.\n\nIt keeps testing, even with the app closed, and moves you only when another server is clearly better or yours stops answering.\n\nA sparkle marks the servers it keeps ready. Choose any server to leave Auto.'**
  String get autoInfoBody;

  /// No description provided for @autoActiveTip.
  ///
  /// In en, this message translates to:
  /// **'In Auto\'s active set'**
  String get autoActiveTip;

  /// No description provided for @autoTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing servers…'**
  String get autoTesting;

  /// No description provided for @autoUsing.
  ///
  /// In en, this message translates to:
  /// **'Using {name}'**
  String autoUsing(String name);

  /// No description provided for @autoNoneAnswered.
  ///
  /// In en, this message translates to:
  /// **'No server answered; staying on {name}'**
  String autoNoneAnswered(String name);

  /// No description provided for @autoIdle.
  ///
  /// In en, this message translates to:
  /// **'Picks the best server of this group'**
  String get autoIdle;

  /// No description provided for @autoModeFastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get autoModeFastest;

  /// No description provided for @autoModeFastestDesc.
  ///
  /// In en, this message translates to:
  /// **'The lowest delay. Moves when another server is clearly faster.'**
  String get autoModeFastestDesc;

  /// No description provided for @autoModeStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get autoModeStable;

  /// No description provided for @autoModeStableDesc.
  ///
  /// In en, this message translates to:
  /// **'Stays on its server until it stops answering. The fewest changes.'**
  String get autoModeStableDesc;

  /// No description provided for @autoModeGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get autoModeGaming;

  /// No description provided for @autoModeGamingDesc.
  ///
  /// In en, this message translates to:
  /// **'Low delay and steady. Tests every minute and counts jitter.'**
  String get autoModeGamingDesc;

  /// No description provided for @autoModeFirstAlive.
  ///
  /// In en, this message translates to:
  /// **'Failover'**
  String get autoModeFirstAlive;

  /// No description provided for @autoModeFirstAliveDesc.
  ///
  /// In en, this message translates to:
  /// **'The first server of your list that answers.'**
  String get autoModeFirstAliveDesc;

  /// No description provided for @autoModeNew.
  ///
  /// In en, this message translates to:
  /// **'New mode…'**
  String get autoModeNew;

  /// No description provided for @autoModeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit this mode'**
  String get autoModeEdit;

  /// No description provided for @autoModeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate this mode'**
  String get autoModeDuplicate;

  /// No description provided for @autoModeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this mode'**
  String get autoModeDelete;

  /// No description provided for @autoModeCopy.
  ///
  /// In en, this message translates to:
  /// **'{name} copy'**
  String autoModeCopy(String name);

  /// No description provided for @autoModeNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Auto mode'**
  String get autoModeNewTitle;

  /// No description provided for @autoModeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Auto mode'**
  String get autoModeEditTitle;

  /// No description provided for @autoModeName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get autoModeName;

  /// No description provided for @autoModeNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example Night'**
  String get autoModeNameHint;

  /// No description provided for @autoModeStrategy.
  ///
  /// In en, this message translates to:
  /// **'How it chooses'**
  String get autoModeStrategy;

  /// No description provided for @autoModeActive.
  ///
  /// In en, this message translates to:
  /// **'Servers kept ready'**
  String get autoModeActive;

  /// No description provided for @autoModeActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'The best few after each full test; only these are checked often.'**
  String get autoModeActiveDesc;

  /// No description provided for @autoModeTolMs.
  ///
  /// In en, this message translates to:
  /// **'Move only if faster by'**
  String get autoModeTolMs;

  /// No description provided for @autoModeTolPct.
  ///
  /// In en, this message translates to:
  /// **'and by this share of its delay'**
  String get autoModeTolPct;

  /// No description provided for @autoModeMinStay.
  ///
  /// In en, this message translates to:
  /// **'Stay at least'**
  String get autoModeMinStay;

  /// No description provided for @autoModeInterval.
  ///
  /// In en, this message translates to:
  /// **'Full test every'**
  String get autoModeInterval;

  /// No description provided for @valueDefault.
  ///
  /// In en, this message translates to:
  /// **'{value} (Default)'**
  String valueDefault(String value);

  /// No description provided for @autoModeJitter.
  ///
  /// In en, this message translates to:
  /// **'Weight of jitter'**
  String get autoModeJitter;

  /// No description provided for @autoModeMaxSwitches.
  ///
  /// In en, this message translates to:
  /// **'Most moves per half hour'**
  String get autoModeMaxSwitches;

  /// No description provided for @autoModeServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get autoModeServers;

  /// No description provided for @autoModeWhole.
  ///
  /// In en, this message translates to:
  /// **'The whole group'**
  String get autoModeWhole;

  /// No description provided for @autoModeCountry.
  ///
  /// In en, this message translates to:
  /// **'By country'**
  String get autoModeCountry;

  /// No description provided for @autoModeCountryCount.
  ///
  /// In en, this message translates to:
  /// **'{country} ({count})'**
  String autoModeCountryCount(String country, int count);

  /// No description provided for @autoModeCountryNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Choose a country with at least two servers.'**
  String get autoModeCountryNeedsTwo;

  /// No description provided for @autoModeCountryUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server has no known country yet. Test it to find out.} other{{count} servers have no known country yet. Test them to find out.}}'**
  String autoModeCountryUnknown(int count);

  /// No description provided for @autoModeSubset.
  ///
  /// In en, this message translates to:
  /// **'Only the servers I choose'**
  String get autoModeSubset;

  /// No description provided for @autoModeRisk.
  ///
  /// In en, this message translates to:
  /// **'Frequent tests use data and battery, and a provider may limit you.'**
  String get autoModeRisk;

  /// No description provided for @autoModeSecondsN.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String autoModeSecondsN(int n);

  /// No description provided for @autoModeNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two servers, or the whole group.'**
  String get autoModeNeedsTwo;

  /// No description provided for @autoModeRoundRobin.
  ///
  /// In en, this message translates to:
  /// **'Round Robin'**
  String get autoModeRoundRobin;

  /// No description provided for @autoModeRoundRobinDesc.
  ///
  /// In en, this message translates to:
  /// **'Spreads connections over the best servers, one after another.'**
  String get autoModeRoundRobinDesc;

  /// No description provided for @autoModeSticky.
  ///
  /// In en, this message translates to:
  /// **'Auto Balanced'**
  String get autoModeSticky;

  /// No description provided for @autoModeStickyDesc.
  ///
  /// In en, this message translates to:
  /// **'Spreads sites over the best servers. Each site keeps its server.'**
  String get autoModeStickyDesc;

  /// No description provided for @autoModeStickyShort.
  ///
  /// In en, this message translates to:
  /// **'Spreads sites over the best servers'**
  String get autoModeStickyShort;

  /// No description provided for @autoModeRoundRobinShort.
  ///
  /// In en, this message translates to:
  /// **'Next server for each connection'**
  String get autoModeRoundRobinShort;

  /// No description provided for @autoModeFastestShort.
  ///
  /// In en, this message translates to:
  /// **'The lowest delay'**
  String get autoModeFastestShort;

  /// No description provided for @autoModeFirstAliveShort.
  ///
  /// In en, this message translates to:
  /// **'First server that answers'**
  String get autoModeFirstAliveShort;

  /// No description provided for @autoModeGamingShort.
  ///
  /// In en, this message translates to:
  /// **'Low delay, steady'**
  String get autoModeGamingShort;

  /// No description provided for @autoModeStickyTtl.
  ///
  /// In en, this message translates to:
  /// **'Keep a site on its server for'**
  String get autoModeStickyTtl;

  /// No description provided for @autoSpreading.
  ///
  /// In en, this message translates to:
  /// **'Spreading over {n, plural, =1{1 server} other{{n} servers}}'**
  String autoSpreading(int n);

  /// No description provided for @autoModePerConnectionNote.
  ///
  /// In en, this message translates to:
  /// **'Uses several servers at once, so sites see changing addresses and may ask you to sign in again.'**
  String get autoModePerConnectionNote;

  /// No description provided for @toolSpeedTest.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get toolSpeedTest;

  /// No description provided for @toolsNote.
  ///
  /// In en, this message translates to:
  /// **'Your routing rules apply here too: a site that goes direct shows your real address.'**
  String get toolsNote;

  /// No description provided for @directDns.
  ///
  /// In en, this message translates to:
  /// **'Direct DNS'**
  String get directDns;

  /// No description provided for @directDnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Looks up names that go direct. Tried in order.'**
  String get directDnsDesc;

  /// No description provided for @dnsSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get dnsSystem;

  /// No description provided for @dnsSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'The DNS servers set on your network'**
  String get dnsSystemDesc;

  /// No description provided for @dnsListSummary.
  ///
  /// In en, this message translates to:
  /// **'{first} +{count}'**
  String dnsListSummary(String first, int count);

  /// No description provided for @dnsListOrder.
  ///
  /// In en, this message translates to:
  /// **'Asked in this order. Tick again to move one last.'**
  String get dnsListOrder;

  /// No description provided for @dnsListAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a resolver…'**
  String get dnsListAdd;

  /// No description provided for @dnsListNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one resolver.'**
  String get dnsListNeedOne;

  /// No description provided for @dnsListFull.
  ///
  /// In en, this message translates to:
  /// **'At most {max} resolvers.'**
  String dnsListFull(int max);

  /// No description provided for @dnsServers.
  ///
  /// In en, this message translates to:
  /// **'DNS servers'**
  String get dnsServers;

  /// No description provided for @addNewServer.
  ///
  /// In en, this message translates to:
  /// **'Add new server'**
  String get addNewServer;

  /// No description provided for @upgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Updating Split Route…'**
  String get upgradeTitle;

  /// No description provided for @upgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Just a moment. Keep the app open.'**
  String get upgradeBody;

  /// No description provided for @upgradeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The update could not finish'**
  String get upgradeFailedTitle;

  /// No description provided for @upgradeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was lost. Try again, or send us the details.'**
  String get upgradeFailedBody;

  /// No description provided for @serviceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get serviceUpdate;

  /// No description provided for @serviceInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing the service'**
  String get serviceInstalling;

  /// No description provided for @serviceUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating the service'**
  String get serviceUpdating;

  /// No description provided for @servicePassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password if asked.'**
  String get servicePassword;

  /// No description provided for @serviceStarting.
  ///
  /// In en, this message translates to:
  /// **'Almost there.'**
  String get serviceStarting;

  /// No description provided for @serviceReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Bringing your connection back.'**
  String get serviceReconnecting;

  /// No description provided for @serviceReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get serviceReady;

  /// No description provided for @serviceReadyBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set.'**
  String get serviceReadyBody;

  /// No description provided for @serviceStepInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get serviceStepInstall;

  /// No description provided for @serviceStepStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get serviceStepStart;

  /// No description provided for @serviceStepConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serviceStepConnect;

  /// No description provided for @serviceInstallFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The service could not be installed'**
  String get serviceInstallFailedTitle;

  /// No description provided for @serviceInstallFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get serviceInstallFailedBody;

  /// No description provided for @upgradeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get upgradeRetry;

  /// No description provided for @upgradeCopyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get upgradeCopyDetails;

  /// No description provided for @builtinLan.
  ///
  /// In en, this message translates to:
  /// **'Bypass LAN'**
  String get builtinLan;

  /// No description provided for @builtinApple.
  ///
  /// In en, this message translates to:
  /// **'Apple services'**
  String get builtinApple;

  /// No description provided for @builtinAds.
  ///
  /// In en, this message translates to:
  /// **'Ads and trackers'**
  String get builtinAds;

  /// No description provided for @builtinCountry.
  ///
  /// In en, this message translates to:
  /// **'Sites in a country'**
  String get builtinCountry;

  /// No description provided for @builtinIpv6Desc.
  ///
  /// In en, this message translates to:
  /// **'Blocks IPv6, so nothing leaves around the VPN over it.'**
  String get builtinIpv6Desc;

  /// No description provided for @builtinLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Your local network\'s addresses.'**
  String get builtinLanDesc;

  /// No description provided for @builtinAppleDesc.
  ///
  /// In en, this message translates to:
  /// **'iCloud, the App Store, notifications, updates and Maps.'**
  String get builtinAppleDesc;

  /// No description provided for @builtinAdsDesc.
  ///
  /// In en, this message translates to:
  /// **'Ads and trackers in apps and on websites.'**
  String get builtinAdsDesc;

  /// No description provided for @builtinCountryDesc.
  ///
  /// In en, this message translates to:
  /// **'A country\'s websites and addresses.'**
  String get builtinCountryDesc;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @editRules.
  ///
  /// In en, this message translates to:
  /// **'Edit rules'**
  String get editRules;

  /// No description provided for @hideDisabledRules.
  ///
  /// In en, this message translates to:
  /// **'Hide disabled rules'**
  String get hideDisabledRules;

  /// No description provided for @showDisabledRules.
  ///
  /// In en, this message translates to:
  /// **'Show disabled rules'**
  String get showDisabledRules;

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder: rules apply from the top, the first that matches decides'**
  String get dragToReorder;

  /// No description provided for @finalRoute.
  ///
  /// In en, this message translates to:
  /// **'Final route'**
  String get finalRoute;

  /// No description provided for @finalRouteSub.
  ///
  /// In en, this message translates to:
  /// **'Everything no rule matches'**
  String get finalRouteSub;

  /// No description provided for @ruleSetUrls.
  ///
  /// In en, this message translates to:
  /// **'Rule-set URLs'**
  String get ruleSetUrls;

  /// No description provided for @ruleSetUrlsHint.
  ///
  /// In en, this message translates to:
  /// **'One sing-box rule-set address per line. Any of them matches.'**
  String get ruleSetUrlsHint;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Split Route'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change these later in Settings.'**
  String get onboardingSubtitle;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @regionNote.
  ///
  /// In en, this message translates to:
  /// **'Sites in this country skip the proxy.'**
  String get regionNote;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @builtinRanges.
  ///
  /// In en, this message translates to:
  /// **'Address ranges'**
  String get builtinRanges;

  /// No description provided for @trayTimeView.
  ///
  /// In en, this message translates to:
  /// **'Show Connection Time in Menu Bar'**
  String get trayTimeView;

  /// No description provided for @serviceRow.
  ///
  /// In en, this message translates to:
  /// **'Background service'**
  String get serviceRow;

  /// No description provided for @serviceRowNote.
  ///
  /// In en, this message translates to:
  /// **'Routes your traffic. Asks for your password once.'**
  String get serviceRowNote;

  /// No description provided for @serviceInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install service'**
  String get serviceInstallTitle;

  /// No description provided for @serviceNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get serviceNotInstalled;

  /// No description provided for @serviceInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get serviceInstalled;

  /// No description provided for @serviceNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The service was installed but doesn\'t answer yet. Try again in a moment.'**
  String get serviceNoAnswer;

  /// No description provided for @builtinApps.
  ///
  /// In en, this message translates to:
  /// **'Bypass apps'**
  String get builtinApps;

  /// No description provided for @builtinAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'The apps you pick connect directly, outside the proxy.'**
  String get builtinAppsDesc;

  /// No description provided for @builtinAppsDescAndroid.
  ///
  /// In en, this message translates to:
  /// **'The apps you pick are left out of the VPN and connect directly.'**
  String get builtinAppsDescAndroid;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @noAppsMatch.
  ///
  /// In en, this message translates to:
  /// **'No apps match'**
  String get noAppsMatch;

  /// No description provided for @appsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The installed apps could not be read.'**
  String get appsUnreadable;

  /// No description provided for @appsChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No apps chosen} =1{1 app chosen} other{{count} apps chosen}}'**
  String appsChosen(int count);

  /// No description provided for @appsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 App} other{{count} Apps}}'**
  String appsCount(int count);

  /// No description provided for @appsNone.
  ///
  /// In en, this message translates to:
  /// **'No apps selected'**
  String get appsNone;

  /// No description provided for @ruleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Work sites'**
  String get ruleNameHint;

  /// No description provided for @serverNameHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Frankfurt'**
  String get serverNameHint;

  /// No description provided for @signInUserHint.
  ///
  /// In en, this message translates to:
  /// **'Your username'**
  String get signInUserHint;

  /// No description provided for @signInPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get signInPasswordHint;

  /// No description provided for @signInKeyPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'The private key\'s password'**
  String get signInKeyPasswordHint;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @noConfigLink.
  ///
  /// In en, this message translates to:
  /// **'Some of its settings don\'t fit in a link.'**
  String get noConfigLink;

  /// No description provided for @exportSingBoxJson.
  ///
  /// In en, this message translates to:
  /// **'Export sing-box JSON'**
  String get exportSingBoxJson;

  /// No description provided for @exportOpenVpnProfile.
  ///
  /// In en, this message translates to:
  /// **'Export OpenVPN profile'**
  String get exportOpenVpnProfile;

  /// No description provided for @exportWireGuardConf.
  ///
  /// In en, this message translates to:
  /// **'Export WireGuard configuration'**
  String get exportWireGuardConf;

  /// No description provided for @shareServerNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone who gets these can connect with your account on this server.'**
  String get shareServerNote;

  /// No description provided for @shareSubscriptionNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this address can use your subscription.'**
  String get shareSubscriptionNote;

  /// No description provided for @savedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedFile;

  /// No description provided for @qrScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan it with the app on another device.'**
  String get qrScanHint;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @shareAndExport.
  ///
  /// In en, this message translates to:
  /// **'Share & export'**
  String get shareAndExport;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get saveImage;

  /// No description provided for @connections.
  ///
  /// In en, this message translates to:
  /// **'Live connections'**
  String get connections;

  /// No description provided for @connOpenTab.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String connOpenTab(int count);

  /// No description provided for @connClosedTab.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String connClosedTab(int count);

  /// No description provided for @connPause.
  ///
  /// In en, this message translates to:
  /// **'Pause updates'**
  String get connPause;

  /// No description provided for @connResume.
  ///
  /// In en, this message translates to:
  /// **'Resume updates'**
  String get connResume;

  /// No description provided for @connCloseAll.
  ///
  /// In en, this message translates to:
  /// **'Terminate listed connections'**
  String get connCloseAll;

  /// No description provided for @connCloseAllMsg.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 connection} other{{count} connections}} will be terminated. Apps usually reconnect at once, by the current rules.'**
  String connCloseAllMsg(int count);

  /// No description provided for @connClose.
  ///
  /// In en, this message translates to:
  /// **'Terminate'**
  String get connClose;

  /// No description provided for @connCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Terminate connection?'**
  String get connCloseTitle;

  /// No description provided for @connCloseFailed.
  ///
  /// In en, this message translates to:
  /// **'The connection could not be terminated.'**
  String get connCloseFailed;

  /// No description provided for @connCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get connCopy;

  /// No description provided for @connSearch.
  ///
  /// In en, this message translates to:
  /// **'Search sites, apps, rules, servers…'**
  String get connSearch;

  /// No description provided for @connSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get connSort;

  /// No description provided for @connSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get connSortNewest;

  /// No description provided for @connSortLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get connSortLongest;

  /// No description provided for @connSortSpeed.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get connSortSpeed;

  /// No description provided for @connSortData.
  ///
  /// In en, this message translates to:
  /// **'Most traffic'**
  String get connSortData;

  /// No description provided for @connNoneOpen.
  ///
  /// In en, this message translates to:
  /// **'Nothing is connected'**
  String get connNoneOpen;

  /// No description provided for @connNoneOpenMsg.
  ///
  /// In en, this message translates to:
  /// **'Open a site or an app and its connections show up here.'**
  String get connNoneOpenMsg;

  /// No description provided for @connNoneClosed.
  ///
  /// In en, this message translates to:
  /// **'No closed connections'**
  String get connNoneClosed;

  /// No description provided for @connNoneClosedMsg.
  ///
  /// In en, this message translates to:
  /// **'Connections that end are listed here.'**
  String get connNoneClosedMsg;

  /// No description provided for @connNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get connNoMatch;

  /// No description provided for @connNoMatchMsg.
  ///
  /// In en, this message translates to:
  /// **'No connection matches your search.'**
  String get connNoMatchMsg;

  /// No description provided for @connOff.
  ///
  /// In en, this message translates to:
  /// **'The VPN is off'**
  String get connOff;

  /// No description provided for @connOffMsg.
  ///
  /// In en, this message translates to:
  /// **'Connect to see what goes through it.'**
  String get connOffMsg;

  /// No description provided for @connOldServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'The service needs an update'**
  String get connOldServiceTitle;

  /// No description provided for @connOldService.
  ///
  /// In en, this message translates to:
  /// **'The service is too old to list connections. Update it in Advanced settings.'**
  String get connOldService;

  /// No description provided for @connRuleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default route'**
  String get connRuleDefault;

  /// No description provided for @connRuleBypass.
  ///
  /// In en, this message translates to:
  /// **'Server\'s own bypass'**
  String get connRuleBypass;

  /// No description provided for @connAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get connAddress;

  /// No description provided for @connPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get connPort;

  /// No description provided for @connKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get connKind;

  /// No description provided for @connPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get connPing;

  /// No description provided for @connPingApp.
  ///
  /// In en, this message translates to:
  /// **'Unknown for pings'**
  String get connPingApp;

  /// No description provided for @connApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get connApp;

  /// No description provided for @connSource.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get connSource;

  /// No description provided for @connRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get connRule;

  /// No description provided for @connRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get connRoute;

  /// No description provided for @connStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get connStarted;

  /// No description provided for @connDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get connDuration;

  /// No description provided for @connIsOpen.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get connIsOpen;

  /// No description provided for @connIsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get connIsClosed;

  /// No description provided for @ruleCreate.
  ///
  /// In en, this message translates to:
  /// **'Create rule'**
  String get ruleCreate;

  /// No description provided for @ruleAddToHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose how it should connect.'**
  String get ruleAddToHelp;

  /// No description provided for @ruleYours.
  ///
  /// In en, this message translates to:
  /// **'Add it to one of your rules'**
  String get ruleYours;

  /// No description provided for @ruleStartFirst.
  ///
  /// In en, this message translates to:
  /// **'Start your first rule with it'**
  String get ruleStartFirst;

  /// No description provided for @ruleStartNew.
  ///
  /// In en, this message translates to:
  /// **'Create a new rule'**
  String get ruleStartNew;

  /// No description provided for @ruleStartNewHelp.
  ///
  /// In en, this message translates to:
  /// **'Direct, Block, Proxy or one server'**
  String get ruleStartNewHelp;

  /// No description provided for @ruleDoesDirect.
  ///
  /// In en, this message translates to:
  /// **'Connects without the VPN'**
  String get ruleDoesDirect;

  /// No description provided for @ruleDoesBlock.
  ///
  /// In en, this message translates to:
  /// **'Can\'t connect at all'**
  String get ruleDoesBlock;

  /// No description provided for @ruleDoesTunnel.
  ///
  /// In en, this message translates to:
  /// **'Connects through the VPN'**
  String get ruleDoesTunnel;

  /// No description provided for @ruleMatchSite.
  ///
  /// In en, this message translates to:
  /// **'This address and all its subdomains'**
  String get ruleMatchSite;

  /// No description provided for @ruleMatchAddress.
  ///
  /// In en, this message translates to:
  /// **'Only this address'**
  String get ruleMatchAddress;

  /// No description provided for @ruleMatchApp.
  ///
  /// In en, this message translates to:
  /// **'Everything this app sends'**
  String get ruleMatchApp;

  /// No description provided for @ruleAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to a rule'**
  String get ruleAddTo;

  /// No description provided for @ruleQuickDirect.
  ///
  /// In en, this message translates to:
  /// **'Custom Direct List'**
  String get ruleQuickDirect;

  /// No description provided for @ruleQuickBlock.
  ///
  /// In en, this message translates to:
  /// **'Custom Block List'**
  String get ruleQuickBlock;

  /// No description provided for @ruleIsOff.
  ///
  /// In en, this message translates to:
  /// **'this rule is off'**
  String get ruleIsOff;

  /// No description provided for @ruleHasIt.
  ///
  /// In en, this message translates to:
  /// **'Already in this rule'**
  String get ruleHasIt;

  /// No description provided for @ruleAskedAfter.
  ///
  /// In en, this message translates to:
  /// **'May have no effect: “{rule}” comes first.'**
  String ruleAskedAfter(String rule);

  /// No description provided for @ruleAddedTo.
  ///
  /// In en, this message translates to:
  /// **'Added to “{rule}”'**
  String ruleAddedTo(String rule);

  /// No description provided for @connRuleWhat.
  ///
  /// In en, this message translates to:
  /// **'What should the rule match?'**
  String get connRuleWhat;

  /// No description provided for @tunStack.
  ///
  /// In en, this message translates to:
  /// **'TUN stack'**
  String get tunStack;

  /// No description provided for @tunStackDesc.
  ///
  /// In en, this message translates to:
  /// **'Try gVisor if nothing loads. It uses more CPU.'**
  String get tunStackDesc;

  /// No description provided for @tunStackSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get tunStackSystem;

  /// No description provided for @connBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get connBlocked;

  /// No description provided for @connBlockedTab.
  ///
  /// In en, this message translates to:
  /// **'Blocked ({count})'**
  String connBlockedTab(int count);

  /// No description provided for @connSortAttempts.
  ///
  /// In en, this message translates to:
  /// **'Most attempts'**
  String get connSortAttempts;

  /// No description provided for @connNoneBlocked.
  ///
  /// In en, this message translates to:
  /// **'Nothing was blocked'**
  String get connNoneBlocked;

  /// No description provided for @connNoneBlockedMsg.
  ///
  /// In en, this message translates to:
  /// **'Blocked requests show up here.'**
  String get connNoneBlockedMsg;

  /// No description provided for @connAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get connAttempts;

  /// No description provided for @connFirstTry.
  ///
  /// In en, this message translates to:
  /// **'First blocked'**
  String get connFirstTry;

  /// No description provided for @connLastTry.
  ///
  /// In en, this message translates to:
  /// **'Last blocked'**
  String get connLastTry;

  /// No description provided for @autoModeSpeed.
  ///
  /// In en, this message translates to:
  /// **'Highest Speed'**
  String get autoModeSpeed;

  /// No description provided for @autoModeSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'Uses the fastest of the 5 lowest-delay servers. Downloads up to 48 MB an hour while in use.'**
  String get autoModeSpeedDesc;

  /// No description provided for @autoModeSpeedShort.
  ///
  /// In en, this message translates to:
  /// **'Fastest download, uses data'**
  String get autoModeSpeedShort;

  /// No description provided for @tunExclude.
  ///
  /// In en, this message translates to:
  /// **'Networks outside the VPN'**
  String get tunExclude;

  /// No description provided for @tunExcludeDesc.
  ///
  /// In en, this message translates to:
  /// **'Addresses that never use the VPN.'**
  String get tunExcludeDesc;

  /// No description provided for @tunExcludeNote.
  ///
  /// In en, this message translates to:
  /// **'One per line. They skip rules and the kill switch.'**
  String get tunExcludeNote;

  /// No description provided for @tunExcludeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get tunExcludeNone;

  /// No description provided for @tunExcludeCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 network} other{{n} networks}}'**
  String tunExcludeCount(int n);

  /// No description provided for @tunExcludeInvalid.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" is not an address or a network.'**
  String tunExcludeInvalid(String entry);

  /// No description provided for @tunExcludeTooWide.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" is too wide: at least /8 for IPv4 and /16 for IPv6.'**
  String tunExcludeTooWide(String entry);

  /// No description provided for @tunExcludeOwn.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" covers addresses the VPN itself uses.'**
  String tunExcludeOwn(String entry);

  /// No description provided for @tunExcludeTooMany.
  ///
  /// In en, this message translates to:
  /// **'At most {n} networks.'**
  String tunExcludeTooMany(int n);

  /// No description provided for @tunExcludeOldService.
  ///
  /// In en, this message translates to:
  /// **'Not in effect: the installed service is too old. Update it below.'**
  String get tunExcludeOldService;

  /// No description provided for @otherVpn.
  ///
  /// In en, this message translates to:
  /// **'Other VPN\'s address'**
  String get otherVpn;

  /// No description provided for @otherVpnDesc.
  ///
  /// In en, this message translates to:
  /// **'Lets another VPN, such as NetBird, work while the kill switch is on.'**
  String get otherVpnDesc;

  /// No description provided for @otherVpnNote.
  ///
  /// In en, this message translates to:
  /// **'Your own address in that VPN, one per line. Its traffic skips rules and the kill switch.'**
  String get otherVpnNote;

  /// No description provided for @otherVpnInvalid.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" is not a single IPv4 address.'**
  String otherVpnInvalid(String entry);

  /// No description provided for @otherVpnNetwork.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" is this Mac\'s address on your network. It would turn the kill switch off for everything.'**
  String otherVpnNetwork(String entry);

  /// No description provided for @otherVpnTooMany.
  ///
  /// In en, this message translates to:
  /// **'At most {n} addresses.'**
  String otherVpnTooMany(int n);

  /// No description provided for @trayRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get trayRecent;

  /// No description provided for @trayTest.
  ///
  /// In en, this message translates to:
  /// **'Test Servers'**
  String get trayTest;

  /// No description provided for @trayImportClipboard.
  ///
  /// In en, this message translates to:
  /// **'Import from Clipboard'**
  String get trayImportClipboard;

  /// No description provided for @trayImportScreen.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code on Screen'**
  String get trayImportScreen;

  /// No description provided for @hotkeys.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get hotkeys;

  /// No description provided for @hotkeysNote.
  ///
  /// In en, this message translates to:
  /// **'They work in every app while Split Route runs.'**
  String get hotkeysNote;

  /// No description provided for @hotkeyToggle.
  ///
  /// In en, this message translates to:
  /// **'Connect or disconnect'**
  String get hotkeyToggle;

  /// No description provided for @hotkeyNextProfile.
  ///
  /// In en, this message translates to:
  /// **'Next routing profile'**
  String get hotkeyNextProfile;

  /// No description provided for @hotkeySet.
  ///
  /// In en, this message translates to:
  /// **'Set…'**
  String get hotkeySet;

  /// No description provided for @hotkeyPress.
  ///
  /// In en, this message translates to:
  /// **'Press the keys.'**
  String get hotkeyPress;

  /// No description provided for @hotkeyNeedsModifier.
  ///
  /// In en, this message translates to:
  /// **'Use a letter, a digit or an arrow with ⌘, ⌥ or ⌃, or a function key.'**
  String get hotkeyNeedsModifier;

  /// No description provided for @hotkeyUsed.
  ///
  /// In en, this message translates to:
  /// **'Already used for \"{action}\".'**
  String hotkeyUsed(String action);

  /// No description provided for @hotkeyRefused.
  ///
  /// In en, this message translates to:
  /// **'macOS refused these keys: another app uses them.'**
  String get hotkeyRefused;

  /// No description provided for @proxyAuthLanDesc.
  ///
  /// In en, this message translates to:
  /// **'Not encrypted. Share only on a network you trust.'**
  String get proxyAuthLanDesc;

  /// No description provided for @proxyAuthLanOff.
  ///
  /// In en, this message translates to:
  /// **'Off: anyone on this network can use your server and its data.'**
  String get proxyAuthLanOff;

  /// No description provided for @proxyShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Not shared: {why}'**
  String proxyShareFailed(String why);

  /// No description provided for @routeTestAsk.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get routeTestAsk;

  /// No description provided for @leakTest.
  ///
  /// In en, this message translates to:
  /// **'Leak test'**
  String get leakTest;

  /// No description provided for @speedStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get speedStart;

  /// No description provided for @speedAgain.
  ///
  /// In en, this message translates to:
  /// **'Test again'**
  String get speedAgain;

  /// No description provided for @speedStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get speedStop;

  /// No description provided for @speedDown.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get speedDown;

  /// No description provided for @speedUp.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get speedUp;

  /// No description provided for @speedBusyPing.
  ///
  /// In en, this message translates to:
  /// **'Busy ping'**
  String get speedBusyPing;

  /// No description provided for @speedPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get speedPing;

  /// No description provided for @speedJitter.
  ///
  /// In en, this message translates to:
  /// **'Jitter'**
  String get speedJitter;

  /// No description provided for @speedNoVpn.
  ///
  /// In en, this message translates to:
  /// **'Without the VPN'**
  String get speedNoVpn;

  /// No description provided for @speedNever.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get speedNever;

  /// No description provided for @speedFailedPlain.
  ///
  /// In en, this message translates to:
  /// **'The test stopped before it finished.'**
  String get speedFailedPlain;

  /// No description provided for @subscriptionUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The subscription could not be updated.'**
  String get subscriptionUpdateFailed;

  /// No description provided for @toolOldService.
  ///
  /// In en, this message translates to:
  /// **'The service is too old for this test. Update it in Advanced settings.'**
  String get toolOldService;

  /// No description provided for @leakStart.
  ///
  /// In en, this message translates to:
  /// **'Check for leaks'**
  String get leakStart;

  /// No description provided for @leakAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get leakAgain;

  /// No description provided for @leakRunning.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get leakRunning;

  /// No description provided for @leakSafe.
  ///
  /// In en, this message translates to:
  /// **'No leaks found'**
  String get leakSafe;

  /// No description provided for @leakFound.
  ///
  /// In en, this message translates to:
  /// **'Your own connection is visible'**
  String get leakFound;

  /// No description provided for @leakByRule.
  ///
  /// In en, this message translates to:
  /// **'Visible only where your rules allow it'**
  String get leakByRule;

  /// No description provided for @leakUnknown.
  ///
  /// In en, this message translates to:
  /// **'Some checks gave no clear answer'**
  String get leakUnknown;

  /// No description provided for @leakOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own address'**
  String get leakOwn;

  /// No description provided for @leakNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get leakNotKnown;

  /// No description provided for @leakAddress.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get leakAddress;

  /// No description provided for @leakDns.
  ///
  /// In en, this message translates to:
  /// **'DNS'**
  String get leakDns;

  /// No description provided for @leakWebrtc.
  ///
  /// In en, this message translates to:
  /// **'WebRTC'**
  String get leakWebrtc;

  /// No description provided for @testHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get testHistory;

  /// No description provided for @testHistoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get testHistoryClear;

  /// No description provided for @testHistoryClearMsg.
  ///
  /// In en, this message translates to:
  /// **'Every result in this list is deleted.'**
  String get testHistoryClearMsg;

  /// No description provided for @leakAbout.
  ///
  /// In en, this message translates to:
  /// **'About this test'**
  String get leakAbout;

  /// No description provided for @testHistoryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this result?'**
  String get testHistoryDelete;

  /// No description provided for @testHistoryDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'It is removed from the history.'**
  String get testHistoryDeleteMsg;

  /// No description provided for @inMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{In {n} minute} other{In {n} minutes}}'**
  String inMinutes(int n);

  /// No description provided for @inHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{In {n} hour} other{In {n} hours}}'**
  String inHours(int n);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} minute ago} other{{n} minutes ago}}'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} hour ago} other{{n} hours ago}}'**
  String hoursAgo(int n);

  /// No description provided for @leakIpv4.
  ///
  /// In en, this message translates to:
  /// **'IPv4'**
  String get leakIpv4;

  /// No description provided for @leakIpv6.
  ///
  /// In en, this message translates to:
  /// **'IPv6'**
  String get leakIpv6;

  /// No description provided for @leakAddressLeak.
  ///
  /// In en, this message translates to:
  /// **'Sites see your own address.'**
  String get leakAddressLeak;

  /// No description provided for @leakDnsLeak.
  ///
  /// In en, this message translates to:
  /// **'Your internet provider sees the names of the sites you open.'**
  String get leakDnsLeak;

  /// No description provided for @leakWebrtcLeak.
  ///
  /// In en, this message translates to:
  /// **'Browser calls can show your address. Turn on Block STUN in Advanced.'**
  String get leakWebrtcLeak;

  /// No description provided for @leakIpv6Leak.
  ///
  /// In en, this message translates to:
  /// **'Sites see your own IPv6 address. Turn on Block IPv6 in Advanced.'**
  String get leakIpv6Leak;

  /// No description provided for @leakCheckUnknown.
  ///
  /// In en, this message translates to:
  /// **'No clear answer. Try again in a moment.'**
  String get leakCheckUnknown;

  /// No description provided for @leakRule.
  ///
  /// In en, this message translates to:
  /// **'The test\'s site goes outside the VPN because of “{rule}”.'**
  String leakRule(String rule);

  /// No description provided for @leakRuleDefault.
  ///
  /// In en, this message translates to:
  /// **'The test\'s site goes outside the VPN because your default route is direct.'**
  String get leakRuleDefault;

  /// No description provided for @leakNeedsVpn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the VPN to check'**
  String get leakNeedsVpn;

  /// No description provided for @leakProxyMode.
  ///
  /// In en, this message translates to:
  /// **'Only programs using the proxy are covered. Test that browser below.'**
  String get leakProxyMode;

  /// No description provided for @leakNote.
  ///
  /// In en, this message translates to:
  /// **'Asks ipify.org, bash.ws and a Cloudflare or Google STUN server through the VPN, and one address service outside it. A browser with its own DNS may differ.'**
  String get leakNote;

  /// No description provided for @moreRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Where does a site go?'**
  String get moreRouteTitle;

  /// No description provided for @moreWarpHint.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare\'s network'**
  String get moreWarpHint;

  /// No description provided for @moreWhyHint.
  ///
  /// In en, this message translates to:
  /// **'Finds the problem and fixes it'**
  String get moreWhyHint;

  /// No description provided for @moreLiveHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s open now'**
  String get moreLiveHint;

  /// No description provided for @moreRouteHint.
  ///
  /// In en, this message translates to:
  /// **'Proxy, direct or blocked'**
  String get moreRouteHint;

  /// No description provided for @moreBrowserHint.
  ///
  /// In en, this message translates to:
  /// **'Speed and leak test sites'**
  String get moreBrowserHint;

  /// No description provided for @moreInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Test in your browser'**
  String get moreInBrowser;

  /// No description provided for @speedLoss.
  ///
  /// In en, this message translates to:
  /// **'Packet loss'**
  String get speedLoss;

  /// No description provided for @speedNoLoss.
  ///
  /// In en, this message translates to:
  /// **'No UDP answer came back through this connection. The server may not carry UDP, or something on the way blocks it.'**
  String get speedNoLoss;

  /// No description provided for @todayUsage.
  ///
  /// In en, this message translates to:
  /// **'Today\'s usage'**
  String get todayUsage;

  /// No description provided for @speedProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get speedProvider;

  /// No description provided for @speedServer.
  ///
  /// In en, this message translates to:
  /// **'Test server'**
  String get speedServer;

  /// No description provided for @speedData.
  ///
  /// In en, this message translates to:
  /// **'Data used'**
  String get speedData;

  /// No description provided for @leakNever.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get leakNever;

  /// No description provided for @leakSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen from outside'**
  String get leakSeen;

  /// No description provided for @leakNotSeen.
  ///
  /// In en, this message translates to:
  /// **'Not visible'**
  String get leakNotSeen;

  /// No description provided for @leakOwnProvider.
  ///
  /// In en, this message translates to:
  /// **'Your provider'**
  String get leakOwnProvider;

  /// No description provided for @speedTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get speedTesting;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @licenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Copyright (C) 2026 Split Route. Free software: you may share and change it under this license. It comes with no warranty.'**
  String get licenseDesc;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @searchPackages.
  ///
  /// In en, this message translates to:
  /// **'Search packages…'**
  String get searchPackages;

  /// No description provided for @noPackages.
  ///
  /// In en, this message translates to:
  /// **'No package has this name.'**
  String get noPackages;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @listComma.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listComma;

  /// No description provided for @subAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription running out'**
  String get subAlertTitle;

  /// No description provided for @subAlertData.
  ///
  /// In en, this message translates to:
  /// **'{amount} of data left'**
  String subAlertData(String amount);

  /// No description provided for @updateClosed.
  ///
  /// In en, this message translates to:
  /// **'Updates run with the app closed too'**
  String get updateClosed;

  /// No description provided for @serverDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Server isn\'t working'**
  String get serverDownTitle;

  /// No description provided for @serverDownAuto.
  ///
  /// In en, this message translates to:
  /// **'“{server}” stopped answering. Switch to Auto to use one that works?'**
  String serverDownAuto(String server);

  /// No description provided for @serverDownMsg.
  ///
  /// In en, this message translates to:
  /// **'“{server}” stopped answering. Choose another server.'**
  String serverDownMsg(String server);

  /// No description provided for @serverDownSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch to Auto'**
  String get serverDownSwitch;

  /// No description provided for @serverDownNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify when the server stops answering'**
  String get serverDownNotify;

  /// No description provided for @serverDownNotifyDesc.
  ///
  /// In en, this message translates to:
  /// **'A notification, or a message in the app while it is open.'**
  String get serverDownNotifyDesc;

  /// No description provided for @serverDownNotice.
  ///
  /// In en, this message translates to:
  /// **'“{server}” stopped answering. See why, and what gets you back online.'**
  String serverDownNotice(String server);

  /// No description provided for @ruleGroupNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network you are on'**
  String get ruleGroupNetwork;

  /// No description provided for @fNetworkType.
  ///
  /// In en, this message translates to:
  /// **'Kind of network'**
  String get fNetworkType;

  /// No description provided for @fNetworkTypeHint.
  ///
  /// In en, this message translates to:
  /// **'How this device reaches the internet.'**
  String get fNetworkTypeHint;

  /// No description provided for @netWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get netWifi;

  /// No description provided for @netEthernet.
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get netEthernet;

  /// No description provided for @netCellular.
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get netCellular;

  /// No description provided for @fRouter.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get fRouter;

  /// No description provided for @fRouterHint.
  ///
  /// In en, this message translates to:
  /// **'Stands for the network: macOS hides Wi-Fi names.'**
  String get fRouterHint;

  /// No description provided for @fWifiSsid.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi name'**
  String get fWifiSsid;

  /// No description provided for @fWifiSsidHint.
  ///
  /// In en, this message translates to:
  /// **'Exactly as your phone shows it, capitals too.'**
  String get fWifiSsidHint;

  /// No description provided for @fWifiBssid.
  ///
  /// In en, this message translates to:
  /// **'Access point'**
  String get fWifiBssid;

  /// No description provided for @fWifiBssidHint.
  ///
  /// In en, this message translates to:
  /// **'The BSSID of one access point, if the name is not enough.'**
  String get fWifiBssidHint;

  /// No description provided for @useCurrentNetwork.
  ///
  /// In en, this message translates to:
  /// **'Use the current network'**
  String get useCurrentNetwork;

  /// No description provided for @ruleNetworkNote.
  ///
  /// In en, this message translates to:
  /// **'To match a site only on this network, set the logic to AND.'**
  String get ruleNetworkNote;

  /// No description provided for @wifiAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Android needs location allowed all the time to tell the Wi-Fi\'s name. Used only for these rules and trusted networks.'**
  String get wifiAccessNote;

  /// No description provided for @wifiNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi rules won\'t apply until location is allowed all the time.'**
  String get wifiNoAccess;

  /// No description provided for @networkNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not read the current network.'**
  String get networkNotFound;

  /// No description provided for @networkOldService.
  ///
  /// In en, this message translates to:
  /// **'The service is too old for these settings. Update it.'**
  String get networkOldService;

  /// No description provided for @dnsDhcp.
  ///
  /// In en, this message translates to:
  /// **'DHCP'**
  String get dnsDhcp;

  /// No description provided for @dnsDhcpDesc.
  ///
  /// In en, this message translates to:
  /// **'The DNS servers your router hands out'**
  String get dnsDhcpDesc;

  /// No description provided for @dnsSection.
  ///
  /// In en, this message translates to:
  /// **'DNS'**
  String get dnsSection;

  /// No description provided for @tunSection.
  ///
  /// In en, this message translates to:
  /// **'Tunnel'**
  String get tunSection;

  /// No description provided for @dnsHosts.
  ///
  /// In en, this message translates to:
  /// **'Hosts'**
  String get dnsHosts;

  /// No description provided for @dnsHostsDesc.
  ///
  /// In en, this message translates to:
  /// **'Names you give an address yourself.'**
  String get dnsHostsDesc;

  /// No description provided for @dnsHostsNote.
  ///
  /// In en, this message translates to:
  /// **'One per line: an address, then its names.'**
  String get dnsHostsNote;

  /// No description provided for @dnsHostsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 name} other{{n} names}}'**
  String dnsHostsCount(int n);

  /// No description provided for @dnsHostsError.
  ///
  /// In en, this message translates to:
  /// **'\"{entry}\" is not an address and its names.'**
  String dnsHostsError(String entry);

  /// No description provided for @mdns.
  ///
  /// In en, this message translates to:
  /// **'Local devices (.local)'**
  String get mdns;

  /// No description provided for @mdnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Asks devices on your network for names ending in .local. Turn it off if your company\'s domain ends in .local.'**
  String get mdnsDesc;

  /// No description provided for @dnsCache.
  ///
  /// In en, this message translates to:
  /// **'DNS cache'**
  String get dnsCache;

  /// No description provided for @dnsCacheDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps answers so names are looked up less often.'**
  String get dnsCacheDesc;

  /// No description provided for @dnsCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache size'**
  String get dnsCacheSize;

  /// No description provided for @dnsCacheNames.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} names}}'**
  String dnsCacheNames(int n);

  /// No description provided for @dnsStale.
  ///
  /// In en, this message translates to:
  /// **'Use expired answers'**
  String get dnsStale;

  /// No description provided for @dnsStaleDesc.
  ///
  /// In en, this message translates to:
  /// **'Faster answers. A site that just moved may fail once.'**
  String get dnsStaleDesc;

  /// No description provided for @udpTimeout.
  ///
  /// In en, this message translates to:
  /// **'UDP timeout'**
  String get udpTimeout;

  /// No description provided for @udpTimeoutDesc.
  ///
  /// In en, this message translates to:
  /// **'How long a quiet UDP connection is kept.'**
  String get udpTimeoutDesc;

  /// No description provided for @udpMapping.
  ///
  /// In en, this message translates to:
  /// **'UDP mapping'**
  String get udpMapping;

  /// No description provided for @udpMappingDesc.
  ///
  /// In en, this message translates to:
  /// **'When an app gets a new connection. Any address suits games and calls.'**
  String get udpMappingDesc;

  /// No description provided for @udpFiltering.
  ///
  /// In en, this message translates to:
  /// **'UDP filtering'**
  String get udpFiltering;

  /// No description provided for @udpFilteringDesc.
  ///
  /// In en, this message translates to:
  /// **'Who may send packets back to an app.'**
  String get udpFilteringDesc;

  /// No description provided for @udpAny.
  ///
  /// In en, this message translates to:
  /// **'Any address'**
  String get udpAny;

  /// No description provided for @udpPerAddress.
  ///
  /// In en, this message translates to:
  /// **'Same address'**
  String get udpPerAddress;

  /// No description provided for @udpPerPort.
  ///
  /// In en, this message translates to:
  /// **'Same address and port'**
  String get udpPerPort;

  /// No description provided for @udpNatMax.
  ///
  /// In en, this message translates to:
  /// **'UDP connections'**
  String get udpNatMax;

  /// No description provided for @udpNatMaxDesc.
  ///
  /// In en, this message translates to:
  /// **'The most kept at once.'**
  String get udpNatMaxDesc;

  /// No description provided for @autoConnect.
  ///
  /// In en, this message translates to:
  /// **'Automatic connection'**
  String get autoConnect;

  /// No description provided for @autoConnectRow.
  ///
  /// In en, this message translates to:
  /// **'Connect on networks you don\'t trust'**
  String get autoConnectRow;

  /// No description provided for @autoConnectDesc.
  ///
  /// In en, this message translates to:
  /// **'Turns the VPN on when you join other Wi-Fi, and off on a trusted network.'**
  String get autoConnectDesc;

  /// No description provided for @autoConnectDescKill.
  ///
  /// In en, this message translates to:
  /// **'Connects on other Wi-Fi. The kill switch keeps it on in trusted networks too.'**
  String get autoConnectDescKill;

  /// No description provided for @autoConnectMobile.
  ///
  /// In en, this message translates to:
  /// **'Also on mobile data'**
  String get autoConnectMobile;

  /// No description provided for @autoConnectNote.
  ///
  /// In en, this message translates to:
  /// **'Works while the app is running. A network is known by its router\'s address, which can be faked.'**
  String get autoConnectNote;

  /// No description provided for @autoConnectNoteAndroid.
  ///
  /// In en, this message translates to:
  /// **'Works with the app closed, so a quiet notification stays while it is on. Another app\'s VPN is left alone. Trusted Wi-Fi needs location allowed all the time, and can be faked.'**
  String get autoConnectNoteAndroid;

  /// No description provided for @autoConnectNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow location all the time to trust a Wi-Fi.'**
  String get autoConnectNoAccess;

  /// No description provided for @autoConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Split Route couldn\'t connect by itself'**
  String get autoConnectFailed;

  /// No description provided for @autoConnectFailedTap.
  ///
  /// In en, this message translates to:
  /// **'You are on a network you don\'t trust. Open the app to connect.'**
  String get autoConnectFailedTap;

  /// No description provided for @autoConnectOff.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get autoConnectOff;

  /// No description provided for @autoConnectOffDesc.
  ///
  /// In en, this message translates to:
  /// **'You are on a trusted network.'**
  String get autoConnectOffDesc;

  /// No description provided for @trustedNetworks.
  ///
  /// In en, this message translates to:
  /// **'Trusted networks'**
  String get trustedNetworks;

  /// No description provided for @trustedNetworksDesc.
  ///
  /// In en, this message translates to:
  /// **'The VPN stays off on these.'**
  String get trustedNetworksDesc;

  /// No description provided for @trustedAdd.
  ///
  /// In en, this message translates to:
  /// **'Add this network'**
  String get trustedAdd;

  /// No description provided for @trustedAlready.
  ///
  /// In en, this message translates to:
  /// **'This network is trusted already.'**
  String get trustedAlready;

  /// No description provided for @trustedName.
  ///
  /// In en, this message translates to:
  /// **'Name this network'**
  String get trustedName;

  /// No description provided for @trustedNameHint.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get trustedNameHint;

  /// No description provided for @trustedNameNote.
  ///
  /// In en, this message translates to:
  /// **'Only for you to recognize it in the list.'**
  String get trustedNameNote;

  /// No description provided for @trustedNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get trustedNameEmpty;

  /// No description provided for @trustedRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop trusting this network?'**
  String get trustedRemoveTitle;

  /// No description provided for @trustedRemoveMsg.
  ///
  /// In en, this message translates to:
  /// **'The VPN will turn on when you join {name}.'**
  String trustedRemoveMsg(String name);

  /// No description provided for @trustedPoints.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} access points}}'**
  String trustedPoints(int n);

  /// No description provided for @warpSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up WARP'**
  String get warpSetupTitle;

  /// No description provided for @warpSetupTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to set it up'**
  String get warpSetupTap;

  /// No description provided for @warpSetupFree.
  ///
  /// In en, this message translates to:
  /// **'Free account'**
  String get warpSetupFree;

  /// No description provided for @warpSetupFreeDesc.
  ///
  /// In en, this message translates to:
  /// **'Made now, with no name or email.'**
  String get warpSetupFreeDesc;

  /// No description provided for @warpSetupTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to Cloudflare\'s terms.'**
  String get warpSetupTerms;

  /// No description provided for @warpSetupGo.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get warpSetupGo;

  /// No description provided for @warpWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect with Cloudflare WARP'**
  String get warpWelcomeTitle;

  /// No description provided for @warpWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Free and encrypted, with or without your own server.'**
  String get warpWelcomeDesc;

  /// No description provided for @warpUseAlone.
  ///
  /// In en, this message translates to:
  /// **'On its own'**
  String get warpUseAlone;

  /// No description provided for @warpUseAloneDesc.
  ///
  /// In en, this message translates to:
  /// **'No other server needed.'**
  String get warpUseAloneDesc;

  /// No description provided for @warpUseAfterDesc.
  ///
  /// In en, this message translates to:
  /// **'Sites see Cloudflare, not your server.'**
  String get warpUseAfterDesc;

  /// No description provided for @warpUseBeforeDesc.
  ///
  /// In en, this message translates to:
  /// **'For networks that block your server.'**
  String get warpUseBeforeDesc;

  /// No description provided for @warpWelcomeFree.
  ///
  /// In en, this message translates to:
  /// **'Create free account'**
  String get warpWelcomeFree;

  /// No description provided for @warpWelcomeLicense.
  ///
  /// In en, this message translates to:
  /// **'Use a license key'**
  String get warpWelcomeLicense;

  /// No description provided for @warpReady.
  ///
  /// In en, this message translates to:
  /// **'WARP is ready. It\'s in your servers too.'**
  String get warpReady;

  /// No description provided for @warpNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not in your servers'**
  String get warpNotListed;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupSave;

  /// No description provided for @backupSaveDesc.
  ///
  /// In en, this message translates to:
  /// **'Servers, rules, settings and statistics in one file.'**
  String get backupSaveDesc;

  /// No description provided for @backupSaveGo.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupSaveGo;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything in the app.'**
  String get backupRestoreDesc;

  /// No description provided for @backupChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get backupChoose;

  /// No description provided for @backupRestoreGo.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreGo;

  /// No description provided for @backupSaveNote.
  ///
  /// In en, this message translates to:
  /// **'The file holds your server passwords and keys, so it is encrypted. A lost password can\'t be recovered. WARP\'s license key is included, its account isn\'t.'**
  String get backupSaveNote;

  /// No description provided for @backupRestoreNote.
  ///
  /// In en, this message translates to:
  /// **'This replaces your servers, rules, settings and statistics, and disconnects you.'**
  String get backupRestoreNote;

  /// No description provided for @backupAgain.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get backupAgain;

  /// No description provided for @backupShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get backupShort;

  /// No description provided for @backupDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get backupDiffer;

  /// No description provided for @backupWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or a damaged file.'**
  String get backupWrong;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version. Update the app first.'**
  String get backupNewer;

  /// No description provided for @backupNotOne.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Split Route backup.'**
  String get backupNotOne;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get backupFailed;

  /// No description provided for @whyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why isn\'t it working?'**
  String get whyTitle;

  /// No description provided for @whyAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get whyAgain;

  /// No description provided for @whyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get whyChecking;

  /// No description provided for @whyCheckingDesc.
  ///
  /// In en, this message translates to:
  /// **'This takes a few seconds.'**
  String get whyCheckingDesc;

  /// No description provided for @whyFound.
  ///
  /// In en, this message translates to:
  /// **'Found the problem'**
  String get whyFound;

  /// No description provided for @whyMaybe.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get whyMaybe;

  /// No description provided for @whyFine.
  ///
  /// In en, this message translates to:
  /// **'Everything works'**
  String get whyFine;

  /// No description provided for @whyFineDesc.
  ///
  /// In en, this message translates to:
  /// **'If one site still fails, the problem is likely the site.'**
  String get whyFineDesc;

  /// No description provided for @whyReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get whyReport;

  /// No description provided for @whyReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Addresses, names and keys are taken out. Read it before you send it.'**
  String get whyReportDesc;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @logsDesc.
  ///
  /// In en, this message translates to:
  /// **'What the service and this app have been doing.'**
  String get logsDesc;

  /// No description provided for @logsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search logs…'**
  String get logsSearch;

  /// No description provided for @logsAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get logsAll;

  /// No description provided for @logsWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings and errors'**
  String get logsWarnings;

  /// No description provided for @logsErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors only'**
  String get logsErrors;

  /// No description provided for @logsApp.
  ///
  /// In en, this message translates to:
  /// **'This app'**
  String get logsApp;

  /// No description provided for @logsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get logsShow;

  /// No description provided for @logsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the view'**
  String get logsClear;

  /// No description provided for @logsClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the logs?'**
  String get logsClearTitle;

  /// No description provided for @logsClearMsg.
  ///
  /// In en, this message translates to:
  /// **'The lines shown now go away, from every filter. New ones keep coming.'**
  String get logsClearMsg;

  /// No description provided for @logsClearAppMsg.
  ///
  /// In en, this message translates to:
  /// **'The app\'s messages are deleted. The service\'s lines stay.'**
  String get logsClearAppMsg;

  /// No description provided for @logsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get logsClearConfirm;

  /// No description provided for @logsLatest.
  ///
  /// In en, this message translates to:
  /// **'Jump to latest'**
  String get logsLatest;

  /// No description provided for @logsLine.
  ///
  /// In en, this message translates to:
  /// **'Log line'**
  String get logsLine;

  /// No description provided for @logsTimes.
  ///
  /// In en, this message translates to:
  /// **'Times count from when the engine started.'**
  String get logsTimes;

  /// No description provided for @logsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get logsNone;

  /// No description provided for @logsNoneMsg.
  ///
  /// In en, this message translates to:
  /// **'Connect, and what the service does shows up here.'**
  String get logsNoneMsg;

  /// No description provided for @logsNoneApp.
  ///
  /// In en, this message translates to:
  /// **'No messages from the app'**
  String get logsNoneApp;

  /// No description provided for @logsNoneAppMsg.
  ///
  /// In en, this message translates to:
  /// **'Problems in the app itself show up here.'**
  String get logsNoneAppMsg;

  /// No description provided for @logsDown.
  ///
  /// In en, this message translates to:
  /// **'The service isn\'t answering'**
  String get logsDown;

  /// No description provided for @logsDownMsg.
  ///
  /// In en, this message translates to:
  /// **'Its log can be read when it runs.'**
  String get logsDownMsg;

  /// No description provided for @logsNoMatchMsg.
  ///
  /// In en, this message translates to:
  /// **'No line matches your search or filter.'**
  String get logsNoMatchMsg;

  /// No description provided for @logsAddresses.
  ///
  /// In en, this message translates to:
  /// **'Include addresses'**
  String get logsAddresses;

  /// No description provided for @logsAddressesDesc.
  ///
  /// In en, this message translates to:
  /// **'Also shows the sites, apps and names you used.'**
  String get logsAddressesDesc;

  /// No description provided for @logsShareDesc.
  ///
  /// In en, this message translates to:
  /// **'Read it before you send it.'**
  String get logsShareDesc;

  /// No description provided for @whyOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get whyOk;

  /// No description provided for @whyLook.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get whyLook;

  /// No description provided for @whyProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get whyProblem;

  /// No description provided for @whySkipped.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get whySkipped;

  /// No description provided for @whyStepService.
  ///
  /// In en, this message translates to:
  /// **'Background service'**
  String get whyStepService;

  /// No description provided for @whyStepInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get whyStepInternet;

  /// No description provided for @whyStepServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get whyStepServer;

  /// No description provided for @whyStepSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get whyStepSignIn;

  /// No description provided for @whyStepConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get whyStepConnection;

  /// No description provided for @whyStepWebsites.
  ///
  /// In en, this message translates to:
  /// **'Websites'**
  String get whyStepWebsites;

  /// No description provided for @whyStepRules.
  ///
  /// In en, this message translates to:
  /// **'Routing rules'**
  String get whyStepRules;

  /// No description provided for @whySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get whySignIn;

  /// No description provided for @whyOpenServers.
  ///
  /// In en, this message translates to:
  /// **'Open Servers'**
  String get whyOpenServers;

  /// No description provided for @whyOpenWarp.
  ///
  /// In en, this message translates to:
  /// **'Open WARP'**
  String get whyOpenWarp;

  /// No description provided for @whyOpenAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Open Advanced'**
  String get whyOpenAdvanced;

  /// No description provided for @whyOpenRouting.
  ///
  /// In en, this message translates to:
  /// **'Open Routing'**
  String get whyOpenRouting;

  /// No description provided for @whyServiceDown.
  ///
  /// In en, this message translates to:
  /// **'The background service isn\'t running.'**
  String get whyServiceDown;

  /// No description provided for @whyServiceOld.
  ///
  /// In en, this message translates to:
  /// **'The background service needs an update.'**
  String get whyServiceOld;

  /// No description provided for @whyServiceError.
  ///
  /// In en, this message translates to:
  /// **'The background service didn\'t answer. Check again.'**
  String get whyServiceError;

  /// No description provided for @whyBlocked.
  ///
  /// In en, this message translates to:
  /// **'The kill switch blocks the internet until you connect.'**
  String get whyBlocked;

  /// No description provided for @whyNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'This device isn\'t on any network.'**
  String get whyNoNetwork;

  /// No description provided for @whyOffline.
  ///
  /// In en, this message translates to:
  /// **'Your network has no internet.'**
  String get whyOffline;

  /// No description provided for @whyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Your network blocks common addresses, but your server works.'**
  String get whyFiltered;

  /// No description provided for @whyDns.
  ///
  /// In en, this message translates to:
  /// **'Your network can\'t look up site names.'**
  String get whyDns;

  /// No description provided for @whyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Your network couldn\'t be checked.'**
  String get whyUnknown;

  /// No description provided for @whyNoServer.
  ///
  /// In en, this message translates to:
  /// **'No server is chosen.'**
  String get whyNoServer;

  /// No description provided for @whyWarpSetup.
  ///
  /// In en, this message translates to:
  /// **'WARP isn\'t set up yet.'**
  String get whyWarpSetup;

  /// No description provided for @whyServerSettings.
  ///
  /// In en, this message translates to:
  /// **'This server\'s settings don\'t work.'**
  String get whyServerSettings;

  /// No description provided for @whyNeedsAuth.
  ///
  /// In en, this message translates to:
  /// **'This server needs you to sign in.'**
  String get whyNeedsAuth;

  /// No description provided for @whyAuthRefused.
  ///
  /// In en, this message translates to:
  /// **'The server refused your sign-in.'**
  String get whyAuthRefused;

  /// No description provided for @whyNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your server isn\'t answering.'**
  String get whyNoAnswer;

  /// No description provided for @whyFailed.
  ///
  /// In en, this message translates to:
  /// **'The server answers, but the connection failed.'**
  String get whyFailed;

  /// No description provided for @whyOff.
  ///
  /// In en, this message translates to:
  /// **'Everything looks fine, but you\'re disconnected.'**
  String get whyOff;

  /// No description provided for @whyWarpWaiting.
  ///
  /// In en, this message translates to:
  /// **'WARP is still connecting.'**
  String get whyWarpWaiting;

  /// No description provided for @whyWebsites.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected, but nothing gets through.'**
  String get whyWebsites;

  /// No description provided for @whyWebsitesDns.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected, but site names can\'t be looked up. Check your DNS settings.'**
  String get whyWebsitesDns;

  /// No description provided for @whyProxy.
  ///
  /// In en, this message translates to:
  /// **'Only apps set to use the proxy go through the VPN.'**
  String get whyProxy;

  /// No description provided for @whyRulesBlock.
  ///
  /// In en, this message translates to:
  /// **'Your routing profile blocks everything no rule matches.'**
  String get whyRulesBlock;

  /// No description provided for @whyRulesDirect.
  ///
  /// In en, this message translates to:
  /// **'Your routing profile sends everything no rule matches outside the VPN.'**
  String get whyRulesDirect;

  /// No description provided for @whyUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Your server can\'t be reached. It\'s down, or your network blocks it.'**
  String get whyUnreachable;

  /// No description provided for @whyHandshake.
  ///
  /// In en, this message translates to:
  /// **'Your server is there, but the connection to it is cut. Your network may be blocking it.'**
  String get whyHandshake;

  /// No description provided for @whySubExpired.
  ///
  /// In en, this message translates to:
  /// **'The subscription this server is from has expired.'**
  String get whySubExpired;

  /// No description provided for @whySubData.
  ///
  /// In en, this message translates to:
  /// **'The subscription this server is from has no data left.'**
  String get whySubData;

  /// No description provided for @whyClock.
  ///
  /// In en, this message translates to:
  /// **'This device\'s clock is wrong, which some servers refuse. Turn on automatic date and time.'**
  String get whyClock;

  /// No description provided for @whyPortal.
  ///
  /// In en, this message translates to:
  /// **'This network wants you to sign in on its page first.'**
  String get whyPortal;

  /// No description provided for @whyFixedTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get whyFixedTitle;

  /// No description provided for @whyFixedDesc.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected, and websites open.'**
  String get whyFixedDesc;

  /// No description provided for @fixTitle.
  ///
  /// In en, this message translates to:
  /// **'Ways to fix it'**
  String get fixTitle;

  /// No description provided for @fixSearching.
  ///
  /// In en, this message translates to:
  /// **'Trying other ways to connect'**
  String get fixSearching;

  /// No description provided for @fixTried.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String fixTried(int done, int total);

  /// No description provided for @fixNone.
  ///
  /// In en, this message translates to:
  /// **'None of the other ways or servers answered. Try another network, such as mobile data.'**
  String get fixNone;

  /// No description provided for @fixWorks.
  ///
  /// In en, this message translates to:
  /// **'Works now, {ms} ms'**
  String fixWorks(int ms);

  /// No description provided for @fixReconnect.
  ///
  /// In en, this message translates to:
  /// **'Connect again'**
  String get fixReconnect;

  /// No description provided for @fixWhole.
  ///
  /// In en, this message translates to:
  /// **'Stop splitting the TLS handshake'**
  String get fixWhole;

  /// No description provided for @fixChrome.
  ///
  /// In en, this message translates to:
  /// **'Look like Chrome'**
  String get fixChrome;

  /// No description provided for @fixServer.
  ///
  /// In en, this message translates to:
  /// **'Use {server}'**
  String fixServer(String server);

  /// No description provided for @fixAuto.
  ///
  /// In en, this message translates to:
  /// **'Switch to Auto'**
  String get fixAuto;

  /// No description provided for @fixAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Keeps you on a server that works.'**
  String get fixAutoDesc;

  /// No description provided for @fixProvider.
  ///
  /// In en, this message translates to:
  /// **'Renew {name}'**
  String fixProvider(String name);

  /// No description provided for @fixProviderDesc.
  ///
  /// In en, this message translates to:
  /// **'Opens your provider\'s page.'**
  String get fixProviderDesc;

  /// No description provided for @fixUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update {name}'**
  String fixUpdate(String name);

  /// No description provided for @fixUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'Your provider may have new addresses.'**
  String get fixUpdateDesc;

  /// No description provided for @fixDns.
  ///
  /// In en, this message translates to:
  /// **'Go back to the default DNS'**
  String get fixDns;

  /// No description provided for @fixDnsDesc.
  ///
  /// In en, this message translates to:
  /// **'Removes the DNS servers you chose.'**
  String get fixDnsDesc;

  /// No description provided for @fixPortal.
  ///
  /// In en, this message translates to:
  /// **'Open the sign-in page'**
  String get fixPortal;

  /// No description provided for @fixPortalDesc.
  ///
  /// In en, this message translates to:
  /// **'Disconnects first. Connect again after you sign in.'**
  String get fixPortalDesc;

  /// No description provided for @fixApply.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get fixApply;

  /// No description provided for @fixOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get fixOpen;

  /// No description provided for @warpFind.
  ///
  /// In en, this message translates to:
  /// **'Find a working address'**
  String get warpFind;

  /// No description provided for @warpFindDesc.
  ///
  /// In en, this message translates to:
  /// **'For networks that block WARP.'**
  String get warpFindDesc;

  /// No description provided for @warpFindGo.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get warpFindGo;

  /// No description provided for @warpFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a WARP address'**
  String get warpFindTitle;

  /// No description provided for @warpFindOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect to search?'**
  String get warpFindOffTitle;

  /// No description provided for @warpFindOffMsg.
  ///
  /// In en, this message translates to:
  /// **'The search works only while you\'re disconnected. You\'ll be reconnected when it\'s done.'**
  String get warpFindOffMsg;

  /// No description provided for @warpFindOff.
  ///
  /// In en, this message translates to:
  /// **'Disconnect and search'**
  String get warpFindOff;

  /// No description provided for @warpFindStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get warpFindStarting;

  /// No description provided for @warpFindProgress.
  ///
  /// In en, this message translates to:
  /// **'Tried {done} of {total}'**
  String warpFindProgress(int done, int total);

  /// No description provided for @warpFindFailed.
  ///
  /// In en, this message translates to:
  /// **'The search stopped. Try again.'**
  String get warpFindFailed;

  /// No description provided for @warpFindNone.
  ///
  /// In en, this message translates to:
  /// **'None answered. Try the other protocol, or use WARP after a server.'**
  String get warpFindNone;

  /// No description provided for @warpFindCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 works} other{{count} work}}, fastest first.'**
  String warpFindCount(int count);

  /// No description provided for @warpFindUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get warpFindUse;

  /// No description provided for @warpFindDone.
  ///
  /// In en, this message translates to:
  /// **'WARP uses the new address.'**
  String get warpFindDone;

  /// No description provided for @warpRestoredFree.
  ///
  /// In en, this message translates to:
  /// **'Your WARP license key wasn\'t accepted. WARP uses a free account.'**
  String get warpRestoredFree;

  /// No description provided for @warpWithout.
  ///
  /// In en, this message translates to:
  /// **'Without WARP'**
  String get warpWithout;

  /// No description provided for @warpNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet'**
  String get warpNoAccount;

  /// No description provided for @warpNoAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'Free, or with a license key.'**
  String get warpNoAccountDesc;

  /// No description provided for @warpSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get warpSetUp;

  /// No description provided for @warpIsServer.
  ///
  /// In en, this message translates to:
  /// **'Not used while WARP is your server.'**
  String get warpIsServer;

  /// No description provided for @warpAfter.
  ///
  /// In en, this message translates to:
  /// **'After server'**
  String get warpAfter;

  /// No description provided for @warpBefore.
  ///
  /// In en, this message translates to:
  /// **'Before server'**
  String get warpBefore;

  /// No description provided for @warpOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Sites see your server\'s address.'**
  String get warpOffDesc;

  /// No description provided for @warpAfterDesc.
  ///
  /// In en, this message translates to:
  /// **'Sites see Cloudflare\'s address, and your server sees only WARP.'**
  String get warpAfterDesc;

  /// No description provided for @warpBeforeDesc.
  ///
  /// In en, this message translates to:
  /// **'Your network sees only WARP. It can help when your server is blocked.'**
  String get warpBeforeDesc;

  /// No description provided for @warpConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get warpConnection;

  /// No description provided for @warpAfterNote.
  ///
  /// In en, this message translates to:
  /// **'Rules that name a server skip WARP. Expect some extra delay.'**
  String get warpAfterNote;

  /// No description provided for @warpBeforeNote.
  ///
  /// In en, this message translates to:
  /// **'If it doesn\'t connect, try another protocol, port or server name.'**
  String get warpBeforeNote;

  /// No description provided for @protocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get protocol;

  /// No description provided for @warpProtocolAfter.
  ///
  /// In en, this message translates to:
  /// **'HTTP/2 works through every server; the others need UDP.'**
  String get warpProtocolAfter;

  /// No description provided for @warpProtocolBefore.
  ///
  /// In en, this message translates to:
  /// **'HTTP/2 uses TCP, the others UDP.'**
  String get warpProtocolBefore;

  /// No description provided for @warpAddress.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare address'**
  String get warpAddress;

  /// No description provided for @warpAddressDesc.
  ///
  /// In en, this message translates to:
  /// **'Another one, if this is blocked.'**
  String get warpAddressDesc;

  /// No description provided for @warpAddressNote.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for the usual address.'**
  String get warpAddressNote;

  /// No description provided for @warpAddressError.
  ///
  /// In en, this message translates to:
  /// **'Enter an IP address, without a port.'**
  String get warpAddressError;

  /// No description provided for @warpPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get warpPort;

  /// No description provided for @warpName.
  ///
  /// In en, this message translates to:
  /// **'Server name'**
  String get warpName;

  /// No description provided for @warpNameDesc.
  ///
  /// In en, this message translates to:
  /// **'What a filter sees you connect to.'**
  String get warpNameDesc;

  /// No description provided for @warpNameNote.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for the usual name.'**
  String get warpNameNote;

  /// No description provided for @warpNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a host name, such as www.example.com.'**
  String get warpNameError;

  /// No description provided for @warpAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get warpAccount;

  /// No description provided for @warpFree.
  ///
  /// In en, this message translates to:
  /// **'Free account'**
  String get warpFree;

  /// No description provided for @warpRenew.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get warpRenew;

  /// No description provided for @warpRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a new WARP account?'**
  String get warpRenewTitle;

  /// No description provided for @warpRenewMsg.
  ///
  /// In en, this message translates to:
  /// **'It replaces the one on this device.'**
  String get warpRenewMsg;

  /// No description provided for @warpRenewDone.
  ///
  /// In en, this message translates to:
  /// **'New account made'**
  String get warpRenewDone;

  /// No description provided for @warpLicense.
  ///
  /// In en, this message translates to:
  /// **'License key'**
  String get warpLicense;

  /// No description provided for @warpLicenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Get WARP+ with a key from Cloudflare\'s app'**
  String get warpLicenseDesc;

  /// No description provided for @warpLicenseAdd.
  ///
  /// In en, this message translates to:
  /// **'Add license key'**
  String get warpLicenseAdd;

  /// No description provided for @warpLicenseNote.
  ///
  /// In en, this message translates to:
  /// **'From Cloudflare\'s 1.1.1.1 app, where you have WARP+.'**
  String get warpLicenseNote;

  /// No description provided for @warpLicenseError.
  ///
  /// In en, this message translates to:
  /// **'A key looks like xxxxxxxx-xxxxxxxx-xxxxxxxx.'**
  String get warpLicenseError;

  /// No description provided for @warpLicenseRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove license'**
  String get warpLicenseRemove;

  /// No description provided for @warpLicenseRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the license key?'**
  String get warpLicenseRemoveTitle;

  /// No description provided for @warpLicenseRemoveMsg.
  ///
  /// In en, this message translates to:
  /// **'WARP goes back to a free account. The key still works elsewhere.'**
  String get warpLicenseRemoveMsg;

  /// No description provided for @warpLicenseRemoved.
  ///
  /// In en, this message translates to:
  /// **'License key removed'**
  String get warpLicenseRemoved;

  /// No description provided for @warpData.
  ///
  /// In en, this message translates to:
  /// **'WARP+ data'**
  String get warpData;

  /// No description provided for @warpDataUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get warpDataUnlimited;

  /// No description provided for @warpDataUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get warpDataUsed;

  /// No description provided for @warpCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String warpCreatedOn(String date);

  /// No description provided for @warpDeviceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 device} other{{count} devices}}'**
  String warpDeviceCount(int count);

  /// No description provided for @warpRenewDesc.
  ///
  /// In en, this message translates to:
  /// **'Replaces the one on this device'**
  String get warpRenewDesc;

  /// No description provided for @warpLicenseEnding.
  ///
  /// In en, this message translates to:
  /// **'Ends in {end}'**
  String warpLicenseEnding(String end);

  /// No description provided for @warpLicenseDone.
  ///
  /// In en, this message translates to:
  /// **'License key added'**
  String get warpLicenseDone;

  /// No description provided for @warpLicenseRefused.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare refused this license key.'**
  String get warpLicenseRefused;

  /// No description provided for @warpAccountGone.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare no longer knows this account. Make a new one.'**
  String get warpAccountGone;

  /// No description provided for @warpUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Cloudflare. If the VPN is off, turn it on and try again.'**
  String get warpUnreachable;

  /// No description provided for @warpTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get warpTerms;

  /// No description provided for @warpPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get warpPrivacy;

  /// No description provided for @warpOldService.
  ///
  /// In en, this message translates to:
  /// **'WARP needs a newer service. Update it in Settings > Advanced.'**
  String get warpOldService;

  /// No description provided for @warpDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get warpDevice;

  /// No description provided for @warpServerNode.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get warpServerNode;

  /// No description provided for @warpInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get warpInternet;

  /// No description provided for @warpDefault.
  ///
  /// In en, this message translates to:
  /// **'Default ({value})'**
  String warpDefault(String value);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pauseFor.
  ///
  /// In en, this message translates to:
  /// **'Pause for {time}'**
  String pauseFor(String time);

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume now'**
  String get resume;

  /// No description provided for @stayOff.
  ///
  /// In en, this message translates to:
  /// **'Stay disconnected'**
  String get stayOff;

  /// No description provided for @homePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get homePaused;

  /// No description provided for @pausedFor.
  ///
  /// In en, this message translates to:
  /// **'Paused - {time}'**
  String pausedFor(String time);

  /// No description provided for @stopTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause or disconnect?'**
  String get stopTitle;

  /// No description provided for @stopMsg.
  ///
  /// In en, this message translates to:
  /// **'Traffic uses your normal connection meanwhile.'**
  String get stopMsg;

  /// No description provided for @pauseFailedTap.
  ///
  /// In en, this message translates to:
  /// **'The pause is over. Open the app to connect.'**
  String get pauseFailedTap;

  /// No description provided for @proxyPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use 8 to 64 English letters, digits or symbols, except : @ /'**
  String get proxyPasswordRule;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @trayModeTun.
  ///
  /// In en, this message translates to:
  /// **'Connection mode: TUN'**
  String get trayModeTun;

  /// No description provided for @trayModeProxy.
  ///
  /// In en, this message translates to:
  /// **'Connection mode: Proxy'**
  String get trayModeProxy;

  /// No description provided for @trayProfileOf.
  ///
  /// In en, this message translates to:
  /// **'Routing profile: {name}'**
  String trayProfileOf(String name);

  /// No description provided for @killSwitchWhen.
  ///
  /// In en, this message translates to:
  /// **'When to block'**
  String get killSwitchWhen;

  /// No description provided for @killSwitchDrops.
  ///
  /// In en, this message translates to:
  /// **'If the connection drops'**
  String get killSwitchDrops;

  /// No description provided for @killSwitchDropsDesc.
  ///
  /// In en, this message translates to:
  /// **'Not when you disconnect.'**
  String get killSwitchDropsDesc;

  /// No description provided for @killSwitchAlways.
  ///
  /// In en, this message translates to:
  /// **'Any time the VPN is off'**
  String get killSwitchAlways;

  /// No description provided for @killSwitchAlwaysDesc.
  ///
  /// In en, this message translates to:
  /// **'Even when you disconnect.'**
  String get killSwitchAlwaysDesc;

  /// No description provided for @killSwitchProxyNote.
  ///
  /// In en, this message translates to:
  /// **'Not in proxy mode'**
  String get killSwitchProxyNote;

  /// No description provided for @killSwitchTileDrops.
  ///
  /// In en, this message translates to:
  /// **'If it drops'**
  String get killSwitchTileDrops;

  /// No description provided for @killSwitchTileAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get killSwitchTileAlways;

  /// No description provided for @pillBlocked.
  ///
  /// In en, this message translates to:
  /// **'Internet blocked'**
  String get pillBlocked;

  /// No description provided for @stopBlockedMsg.
  ///
  /// In en, this message translates to:
  /// **'The kill switch blocks the internet meanwhile.'**
  String get stopBlockedMsg;

  /// No description provided for @quitBlockedMsg.
  ///
  /// In en, this message translates to:
  /// **'If you turn it off, the kill switch keeps the internet blocked.'**
  String get quitBlockedMsg;

  /// No description provided for @confirmKillSwitchAlwaysMsg.
  ///
  /// In en, this message translates to:
  /// **'Traffic will leave unprotected whenever the VPN is off or drops.'**
  String get confirmKillSwitchAlwaysMsg;

  /// No description provided for @serviceUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'This version of the app needs it. Enter your password if asked.'**
  String get serviceUpdatePassword;

  /// No description provided for @serviceBlocking.
  ///
  /// In en, this message translates to:
  /// **'Traffic is blocked until your connection is back.'**
  String get serviceBlocking;

  /// No description provided for @controlTitle.
  ///
  /// In en, this message translates to:
  /// **'Agents and command line'**
  String get controlTitle;

  /// No description provided for @moreControlHint.
  ///
  /// In en, this message translates to:
  /// **'Let AI agents and scripts run the app'**
  String get moreControlHint;

  /// No description provided for @controlHero.
  ///
  /// In en, this message translates to:
  /// **'Let your AI run your VPN'**
  String get controlHero;

  /// No description provided for @controlHeroText.
  ///
  /// In en, this message translates to:
  /// **'Say what you want in your own words. Your agent adds the rules, picks the servers and changes the settings, and asks you before anything risky.'**
  String get controlHeroText;

  /// No description provided for @controlSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Lets AI agents and the command line use the app.'**
  String get controlSwitchHint;

  /// No description provided for @controlSwitchOn.
  ///
  /// In en, this message translates to:
  /// **'AI agents and the command line can use the app now.'**
  String get controlSwitchOn;

  /// No description provided for @controlStateOn.
  ///
  /// In en, this message translates to:
  /// **'Ready for agents'**
  String get controlStateOn;

  /// No description provided for @controlStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start'**
  String get controlStateFailed;

  /// No description provided for @controlSwitch.
  ///
  /// In en, this message translates to:
  /// **'MCP server'**
  String get controlSwitch;

  /// No description provided for @controlFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not start: {why}'**
  String controlFailed(String why);

  /// No description provided for @controlChatAllowed.
  ///
  /// In en, this message translates to:
  /// **'You allowed it'**
  String get controlChatAllowed;

  /// No description provided for @controlChatDone.
  ///
  /// In en, this message translates to:
  /// **'Done. Your bank now goes past the VPN.'**
  String get controlChatDone;

  /// No description provided for @controlSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set it up'**
  String get controlSetUp;

  /// No description provided for @controlSetUpHint.
  ///
  /// In en, this message translates to:
  /// **'It takes a minute, and works with any agent that speaks MCP.'**
  String get controlSetUpHint;

  /// No description provided for @controlAgent1.
  ///
  /// In en, this message translates to:
  /// **'Claude Code'**
  String get controlAgent1;

  /// No description provided for @controlAgent2.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get controlAgent2;

  /// No description provided for @controlAgent3.
  ///
  /// In en, this message translates to:
  /// **'Cursor'**
  String get controlAgent3;

  /// No description provided for @controlAgentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get controlAgentOther;

  /// No description provided for @controlAgent1Command.
  ///
  /// In en, this message translates to:
  /// **'claude mcp add --scope user splitroute -- {program} mcp'**
  String controlAgent1Command(String program);

  /// No description provided for @controlAgent2Command.
  ///
  /// In en, this message translates to:
  /// **'codex mcp add splitroute -- {program} mcp'**
  String controlAgent2Command(String program);

  /// No description provided for @controlAgent3File.
  ///
  /// In en, this message translates to:
  /// **'~/.cursor/mcp.json'**
  String get controlAgent3File;

  /// No description provided for @controlStepOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on the MCP server at the top.'**
  String get controlStepOn;

  /// No description provided for @controlStepRun.
  ///
  /// In en, this message translates to:
  /// **'Run this in a terminal:'**
  String get controlStepRun;

  /// No description provided for @controlStepFile.
  ///
  /// In en, this message translates to:
  /// **'Add this to {file}:'**
  String controlStepFile(String file);

  /// No description provided for @controlStepConfig.
  ///
  /// In en, this message translates to:
  /// **'Add this to your agent\'s MCP settings:'**
  String get controlStepConfig;

  /// No description provided for @controlStepAsk.
  ///
  /// In en, this message translates to:
  /// **'Start a new session and ask for something.'**
  String get controlStepAsk;

  /// No description provided for @controlTry.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get controlTry;

  /// No description provided for @controlTryHint.
  ///
  /// In en, this message translates to:
  /// **'Click one to copy it.'**
  String get controlTryHint;

  /// No description provided for @controlPrompt1.
  ///
  /// In en, this message translates to:
  /// **'Send my bank\'s website past the VPN.'**
  String get controlPrompt1;

  /// No description provided for @controlPrompt2.
  ///
  /// In en, this message translates to:
  /// **'Test my servers and use the fastest one.'**
  String get controlPrompt2;

  /// No description provided for @controlPrompt3.
  ///
  /// In en, this message translates to:
  /// **'Block ads and trackers in every app.'**
  String get controlPrompt3;

  /// No description provided for @controlPrompt4.
  ///
  /// In en, this message translates to:
  /// **'The VPN doesn\'t connect. Find out why and fix it.'**
  String get controlPrompt4;

  /// No description provided for @controlTerminal.
  ///
  /// In en, this message translates to:
  /// **'Or type it yourself'**
  String get controlTerminal;

  /// No description provided for @controlTerminalHint.
  ///
  /// In en, this message translates to:
  /// **'The same actions as commands, for a terminal and your scripts.'**
  String get controlTerminalHint;

  /// No description provided for @controlPath.
  ///
  /// In en, this message translates to:
  /// **'Run this once to have the command in every terminal:'**
  String get controlPath;

  /// No description provided for @controlCmdConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get controlCmdConnect;

  /// No description provided for @controlCmdSub.
  ///
  /// In en, this message translates to:
  /// **'Add a subscription'**
  String get controlCmdSub;

  /// No description provided for @controlCmdRule.
  ///
  /// In en, this message translates to:
  /// **'Send a site past the VPN'**
  String get controlCmdRule;

  /// No description provided for @controlCmdRoute.
  ///
  /// In en, this message translates to:
  /// **'See where a site goes'**
  String get controlCmdRoute;

  /// No description provided for @controlCmdSet.
  ///
  /// In en, this message translates to:
  /// **'Change a setting'**
  String get controlCmdSet;

  /// No description provided for @controlCmdHelp.
  ///
  /// In en, this message translates to:
  /// **'See every command'**
  String get controlCmdHelp;

  /// No description provided for @controlSafety.
  ///
  /// In en, this message translates to:
  /// **'You stay in control'**
  String get controlSafety;

  /// No description provided for @controlSafetyHint.
  ///
  /// In en, this message translates to:
  /// **'What other programs can do has limits.'**
  String get controlSafetyHint;

  /// No description provided for @controlAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Risky changes ask you'**
  String get controlAskTitle;

  /// No description provided for @controlAskText.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting, switching servers, deleting, and turning protection off wait for your answer, in your agent or terminal if it can ask, or here.'**
  String get controlAskText;

  /// No description provided for @controlUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistakes undo themselves'**
  String get controlUndoTitle;

  /// No description provided for @controlUndoText.
  ///
  /// In en, this message translates to:
  /// **'What you approve stays. If an agent changes routing without asking and then loses its connection, the change is undone after a minute.'**
  String get controlUndoText;

  /// No description provided for @controlSecretTitle.
  ///
  /// In en, this message translates to:
  /// **'Secrets are never shown'**
  String get controlSecretTitle;

  /// No description provided for @controlSecretText.
  ///
  /// In en, this message translates to:
  /// **'Passwords, keys and subscription addresses can\'t be read, only replaced.'**
  String get controlSecretText;

  /// No description provided for @controlLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Only on this Mac'**
  String get controlLocalTitle;

  /// No description provided for @controlLocalText.
  ///
  /// In en, this message translates to:
  /// **'Nothing opens to the network. But any program you run on this Mac can use it while it is on.'**
  String get controlLocalText;

  /// No description provided for @controlPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private activity'**
  String get controlPrivate;

  /// No description provided for @controlPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Let agents read connections, usage and logs. These show the sites you visit, and may be sent to the agent\'s provider.'**
  String get controlPrivateHint;

  /// No description provided for @askFrom.
  ///
  /// In en, this message translates to:
  /// **'“{client}” wants to do this.'**
  String askFrom(String client);

  /// No description provided for @askFromCli.
  ///
  /// In en, this message translates to:
  /// **'The command line wants to do this.'**
  String get askFromCli;

  /// No description provided for @askForGood.
  ///
  /// In en, this message translates to:
  /// **'It can\'t be undone.'**
  String get askForGood;

  /// No description provided for @askAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get askAllow;

  /// No description provided for @askDeny.
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow'**
  String get askDeny;

  /// No description provided for @askAuto.
  ///
  /// In en, this message translates to:
  /// **'Let Auto choose in “{name}”?'**
  String askAuto(String name);

  /// No description provided for @askDefaultRoute.
  ///
  /// In en, this message translates to:
  /// **'Send everything else by “{name}”?'**
  String askDefaultRoute(String name);

  /// No description provided for @askAddRule.
  ///
  /// In en, this message translates to:
  /// **'Add the rule “{name}”?'**
  String askAddRule(String name);

  /// No description provided for @askChangeRule.
  ///
  /// In en, this message translates to:
  /// **'Change the rule “{name}”?'**
  String askChangeRule(String name);

  /// No description provided for @askRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove “{name}”?'**
  String askRemove(String name);

  /// No description provided for @askAddSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add a subscription from {name}?'**
  String askAddSubscription(String name);

  /// No description provided for @askChange.
  ///
  /// In en, this message translates to:
  /// **'Change “{name}”?'**
  String askChange(String name);

  /// No description provided for @askRemoveServers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove 1 server?} other{Remove {count} servers?}}'**
  String askRemoveServers(int count);

  /// No description provided for @askSignInSave.
  ///
  /// In en, this message translates to:
  /// **'Save a sign-in for “{name}”?'**
  String askSignInSave(String name);

  /// No description provided for @askSettings.
  ///
  /// In en, this message translates to:
  /// **'Change these settings?'**
  String get askSettings;

  /// No description provided for @askWarp.
  ///
  /// In en, this message translates to:
  /// **'Change Cloudflare WARP?'**
  String get askWarp;

  /// No description provided for @askServiceInstall.
  ///
  /// In en, this message translates to:
  /// **'Install the service?'**
  String get askServiceInstall;

  /// No description provided for @askServiceRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart the service?'**
  String get askServiceRestart;

  /// No description provided for @askServiceUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall the service?'**
  String get askServiceUninstall;

  /// No description provided for @askAppUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install version {name}?'**
  String askAppUpdate(String name);

  /// No description provided for @askResetStatistics.
  ///
  /// In en, this message translates to:
  /// **'Delete all statistics?'**
  String get askResetStatistics;

  /// No description provided for @askCloseConnections.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Close 1 connection?} other{Close {count} connections?}}'**
  String askCloseConnections(int count);

  /// No description provided for @ruleNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get ruleNext;

  /// No description provided for @ruleQuickProxy.
  ///
  /// In en, this message translates to:
  /// **'Custom Proxy List'**
  String get ruleQuickProxy;

  /// No description provided for @ruleNewDirect.
  ///
  /// In en, this message translates to:
  /// **'New Direct List'**
  String get ruleNewDirect;

  /// No description provided for @ruleNewBlock.
  ///
  /// In en, this message translates to:
  /// **'New Block List'**
  String get ruleNewBlock;

  /// No description provided for @ruleNewProxy.
  ///
  /// In en, this message translates to:
  /// **'New Proxy List'**
  String get ruleNewProxy;

  /// No description provided for @ruleNewNamed.
  ///
  /// In en, this message translates to:
  /// **'New rule…'**
  String get ruleNewNamed;

  /// No description provided for @ruleNewNamedHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose its name, or one server to use'**
  String get ruleNewNamedHelp;

  /// No description provided for @ruleNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get ruleNewTitle;

  /// No description provided for @ruleActiveServer.
  ///
  /// In en, this message translates to:
  /// **'Active server'**
  String get ruleActiveServer;

  /// No description provided for @ruleServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get ruleServer;

  /// No description provided for @ruleThen.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get ruleThen;

  /// No description provided for @ruleSites.
  ///
  /// In en, this message translates to:
  /// **'Sites and addresses'**
  String get ruleSites;

  /// No description provided for @ruleSitesHelp.
  ///
  /// In en, this message translates to:
  /// **'Type or paste sites, links or IP addresses. You can add several at once.'**
  String get ruleSitesHelp;

  /// No description provided for @ruleSitesNone.
  ///
  /// In en, this message translates to:
  /// **'Add at least one site or address.'**
  String get ruleSitesNone;

  /// No description provided for @ruleSitesRefused.
  ///
  /// In en, this message translates to:
  /// **'Not a site or an IP address: {what}. Write it like example.com or 203.0.113.7.'**
  String ruleSitesRefused(String what);

  /// No description provided for @ruleMatchRange.
  ///
  /// In en, this message translates to:
  /// **'Every address in this range'**
  String get ruleMatchRange;

  /// No description provided for @ruleShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String ruleShowAll(int count);

  /// No description provided for @ruleCombine.
  ///
  /// In en, this message translates to:
  /// **'How fields combine'**
  String get ruleCombine;

  /// No description provided for @ruleAnyField.
  ///
  /// In en, this message translates to:
  /// **'Any field'**
  String get ruleAnyField;

  /// No description provided for @ruleEveryField.
  ///
  /// In en, this message translates to:
  /// **'Every field'**
  String get ruleEveryField;

  /// No description provided for @ruleEveryWarning.
  ///
  /// In en, this message translates to:
  /// **'This rule needs every field to match at the same time, so it will hardly ever match. For a list of sites, use “Any field”.'**
  String get ruleEveryWarning;

  /// No description provided for @ruleSetIsSite.
  ///
  /// In en, this message translates to:
  /// **'This is a website, not a rule-set file. Add it as a domain instead.'**
  String get ruleSetIsSite;

  /// No description provided for @ruleSetMove.
  ///
  /// In en, this message translates to:
  /// **'Move to domains'**
  String get ruleSetMove;

  /// No description provided for @threatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Threat protection'**
  String get threatsTitle;

  /// No description provided for @moreThreatsHint.
  ///
  /// In en, this message translates to:
  /// **'Blocks known malware and phishing'**
  String get moreThreatsHint;

  /// No description provided for @threatsPageDesc.
  ///
  /// In en, this message translates to:
  /// **'Blocks known malware, phishing and crypto miner sites while the VPN is on. It is not an antivirus: it does not scan or remove files.'**
  String get threatsPageDesc;

  /// No description provided for @threatsBlock.
  ///
  /// In en, this message translates to:
  /// **'Block known threats'**
  String get threatsBlock;

  /// No description provided for @threatsNoLists.
  ///
  /// In en, this message translates to:
  /// **'Not blocking yet: its lists are still to be downloaded.'**
  String get threatsNoLists;

  /// No description provided for @threatsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading its lists… {percent}'**
  String threatsDownloading(String percent);

  /// No description provided for @threatsRetrying.
  ///
  /// In en, this message translates to:
  /// **'Download failed. It is tried again automatically.'**
  String get threatsRetrying;

  /// No description provided for @leakWatch.
  ///
  /// In en, this message translates to:
  /// **'Check for leaks automatically'**
  String get leakWatch;

  /// No description provided for @leakWatchDesc.
  ///
  /// In en, this message translates to:
  /// **'After connecting, when the server changes and every hour. You are told if something leaks. Each check asks the sites named in “About this test”.'**
  String get leakWatchDesc;

  /// No description provided for @threatsNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify me about programs'**
  String get threatsNotify;

  /// No description provided for @threatsNotifyDesc.
  ///
  /// In en, this message translates to:
  /// **'When a program other than a browser tries to reach a threat'**
  String get threatsNotifyDesc;

  /// No description provided for @threatsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked in the last 30 days'**
  String get threatsBlocked;

  /// No description provided for @threatsNone.
  ///
  /// In en, this message translates to:
  /// **'No threats blocked in the last 30 days.'**
  String get threatsNone;

  /// No description provided for @threatsClearMsg.
  ///
  /// In en, this message translates to:
  /// **'Every blocked threat in this list is deleted.'**
  String get threatsClearMsg;

  /// No description provided for @threatAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Threat blocked'**
  String get threatAlertTitle;

  /// No description provided for @threatAlert.
  ///
  /// In en, this message translates to:
  /// **'Blocked {app} from reaching {site}, a known threat.'**
  String threatAlert(String app, String site);

  /// No description provided for @threatAlertUnknown.
  ///
  /// In en, this message translates to:
  /// **'Blocked a program from reaching {site}, a known threat.'**
  String threatAlertUnknown(String site);

  /// No description provided for @threatAlertMany.
  ///
  /// In en, this message translates to:
  /// **'Blocked {n} programs from reaching known threats.'**
  String threatAlertMany(int n);

  /// No description provided for @threatToast.
  ///
  /// In en, this message translates to:
  /// **'Blocked {site}, a known threat.'**
  String threatToast(String site);

  /// No description provided for @threatUnknownApp.
  ///
  /// In en, this message translates to:
  /// **'Unknown program'**
  String get threatUnknownApp;

  /// No description provided for @threatAttempts.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 attempt} other{{n} attempts}}'**
  String threatAttempts(int n);

  /// No description provided for @threatSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by'**
  String get threatSignedBy;

  /// No description provided for @threatUnsigned.
  ///
  /// In en, this message translates to:
  /// **'No verified developer'**
  String get threatUnsigned;

  /// No description provided for @threatChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get threatChecking;

  /// No description provided for @threatShowFile.
  ///
  /// In en, this message translates to:
  /// **'Show in Finder'**
  String get threatShowFile;

  /// No description provided for @threatAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow this site…'**
  String get threatAllow;

  /// No description provided for @threatAdviceProgram.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t recognize this program, quit it, delete it and scan this device with an antivirus app.'**
  String get threatAdviceProgram;

  /// No description provided for @threatAdviceBrowser.
  ///
  /// In en, this message translates to:
  /// **'This was most likely a link or an ad on a web page. Close the page and don\'t enter passwords there.'**
  String get threatAdviceBrowser;

  /// No description provided for @riskBadge.
  ///
  /// In en, this message translates to:
  /// **'Not safe'**
  String get riskBadge;

  /// No description provided for @riskTitle.
  ///
  /// In en, this message translates to:
  /// **'This server is not safe'**
  String get riskTitle;

  /// No description provided for @riskIdentity.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t checked that this is really your server. Someone on the way can stand in for it, and read or change your traffic.'**
  String get riskIdentity;

  /// No description provided for @riskPlain.
  ///
  /// In en, this message translates to:
  /// **'Your traffic to it is not encrypted. Anyone on the way can see which sites you open, and read what the sites don\'t encrypt themselves.'**
  String get riskPlain;

  /// No description provided for @riskWeak.
  ///
  /// In en, this message translates to:
  /// **'Its encryption is old and weak. Someone on the way may read or change your traffic.'**
  String get riskWeak;

  /// No description provided for @riskAdvice.
  ///
  /// In en, this message translates to:
  /// **'Use another server if you have one, or ask your provider for a safe one.'**
  String get riskAdvice;

  /// No description provided for @riskAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Use a server that is not safe?'**
  String get riskAskTitle;

  /// No description provided for @riskAskAuto.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server that Auto can use is not safe:} other{{count} servers that Auto can use are not safe:}}'**
  String riskAskAuto(int count);

  /// No description provided for @riskAskYes.
  ///
  /// In en, this message translates to:
  /// **'Use anyway'**
  String get riskAskYes;

  /// No description provided for @riskAskTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to answer'**
  String get riskAskTap;

  /// No description provided for @whyUnsafe.
  ///
  /// In en, this message translates to:
  /// **'The server is not safe. Answer the question in the app.'**
  String get whyUnsafe;

  /// No description provided for @subPlainTitle.
  ///
  /// In en, this message translates to:
  /// **'This subscription is not safe'**
  String get subPlainTitle;

  /// No description provided for @subPlainDesc.
  ///
  /// In en, this message translates to:
  /// **'Its address starts with http, so it is not encrypted. Someone on the way can see your servers or replace them. Ask your provider for an address that starts with https.'**
  String get subPlainDesc;

  /// No description provided for @secTitle.
  ///
  /// In en, this message translates to:
  /// **'Security check'**
  String get secTitle;

  /// No description provided for @moreSecHint.
  ///
  /// In en, this message translates to:
  /// **'What could be safer'**
  String get moreSecHint;

  /// No description provided for @secCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to check'**
  String secCount(int count);

  /// No description provided for @secGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get secGood;

  /// No description provided for @secAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get secAttention;

  /// No description provided for @secTips.
  ///
  /// In en, this message translates to:
  /// **'Could be safer'**
  String get secTips;

  /// No description provided for @secFine.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get secFine;

  /// No description provided for @secNoProblems.
  ///
  /// In en, this message translates to:
  /// **'No problems found'**
  String get secNoProblems;

  /// No description provided for @secTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get secTurnOn;

  /// No description provided for @secShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get secShow;

  /// No description provided for @secUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get secUpdate;

  /// No description provided for @secServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get secServers;

  /// No description provided for @secServersBad.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 server is not safe.} other{{count} servers are not safe.}}'**
  String secServersBad(int count);

  /// No description provided for @secSubs.
  ///
  /// In en, this message translates to:
  /// **'Subscription addresses'**
  String get secSubs;

  /// No description provided for @secSubsBad.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription is received without encryption.} other{{count} subscriptions are received without encryption.}}'**
  String secSubsBad(int count);

  /// No description provided for @secService.
  ///
  /// In en, this message translates to:
  /// **'Service version'**
  String get secService;

  /// No description provided for @secServiceBad.
  ///
  /// In en, this message translates to:
  /// **'The service is not the version this app came with.'**
  String get secServiceBad;

  /// No description provided for @secApp.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get secApp;

  /// No description provided for @secAppBad.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available.'**
  String get secAppBad;

  /// No description provided for @secProxy.
  ///
  /// In en, this message translates to:
  /// **'Login of the shared proxy'**
  String get secProxy;

  /// No description provided for @secProxyBad.
  ///
  /// In en, this message translates to:
  /// **'Anyone on your network can use your proxy without a password.'**
  String get secProxyBad;

  /// No description provided for @secKillBad.
  ///
  /// In en, this message translates to:
  /// **'If the VPN drops, your traffic goes out without it.'**
  String get secKillBad;

  /// No description provided for @secThreatsBad.
  ///
  /// In en, this message translates to:
  /// **'Sites known for malware and phishing are not blocked.'**
  String get secThreatsBad;

  /// No description provided for @secStunBad.
  ///
  /// In en, this message translates to:
  /// **'Websites can see your real address through WebRTC. Blocking it can stop calls in the browser.'**
  String get secStunBad;

  /// No description provided for @secIpv6Bad.
  ///
  /// In en, this message translates to:
  /// **'On a network with IPv6, traffic can go around the VPN.'**
  String get secIpv6Bad;

  /// No description provided for @ownerTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm that it\'s you'**
  String get ownerTitle;

  /// No description provided for @ownerDetail.
  ///
  /// In en, this message translates to:
  /// **'What you share or export gives access to your servers.'**
  String get ownerDetail;

  /// No description provided for @ownerReason.
  ///
  /// In en, this message translates to:
  /// **'share or export your servers'**
  String get ownerReason;

  /// No description provided for @ownerFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not be confirmed that it\'s you.'**
  String get ownerFailed;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'fa':
      return AppL10nFa();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
