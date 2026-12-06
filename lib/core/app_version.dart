/// The release passes the version it is built as (`--dart-define=APP_VERSION=`); a development build says 0.1.4.
const kAppVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.1.4');

/// The sing-box version a provider is told to expect: many panels pick the configuration format from the client's User-Agent, and the
/// engine reads sing-box's own formats.
const kSingBoxVersion = '1.14.0';

/// What the app's own downloads say they are unless a subscription sets its own User-Agent: the app's name and version, then sing-box's.
const defaultUserAgent = 'Splitroute/$kAppVersion sing-box $kSingBoxVersion';
