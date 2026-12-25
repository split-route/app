import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeData;
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/widgets/flag_icon.dart';
import 'package:splitroute/domain/describe.dart';
import 'package:world_flags/world_flags.dart';

void main() {
  test('a flag emoji gives its country code, anything else none', () {
    expect(flagEmojiCode(flagOf('DE')), 'DE');
    expect(flagOf('XC'), ''); // behind a CDN: no flag until the exit is known
    expect(flagEmojiCode('🏴󠁧󠁢󠁥󠁮󠁧󠁿'), isNull);
    expect(flagEmojiCode(''), isNull);
  });

  testWidgets('draws a flag, nothing for none, text for others, and a network mark at the corner', (tester) async {
    Future<void> show(Widget w) async {
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Theme(data: ThemeData(extensions: const [AppColors.dark]), child: Center(child: w))));
      await tester.pumpAndSettle();
    }
    await show(SprFlagIcon(flagOf('DE')));
    expect(find.byType(CountryFlag), findsOneWidget);
    await show(SprFlagIcon(flagOf('IR'))); // Iran's official flag, from the package like every other
    expect(find.byType(CountryFlag), findsOneWidget);
    await show(SprFlagIcon(flagOf('XC')));
    expect(find.byType(CountryFlag), findsNothing);
    expect(find.byType(SprNetworkMark), findsNothing);
    await show(const SprFlagIcon('')); // nothing known yet: a server icon
    expect(find.byType(Icon), findsOneWidget);
    await show(const SprFlagIcon('', cdn: true)); // behind a CDN, country not known yet: a cloud
    expect(find.byType(CountryFlag), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
    await show(const SprFlagIcon('🏴󠁧󠁢󠁥󠁮󠁧󠁿'));
    expect(find.byType(CountryFlag), findsNothing);
    expect(find.byType(SprNetworkMark), findsNothing);
    await show(SprFlagIcon(flagOf('DE'), network: 'hetzner'));
    expect(find.byType(CountryFlag), findsOneWidget);
    expect(find.byType(SprNetworkMark), findsOneWidget);
    await show(SprFlagIcon(flagOf('DE'), network: 'nobody'));
    expect(tester.takeException(), isNull);
  });

  test('a network is known by its name, and Google Cloud is not taken for Google', () {
    expect(['CLOUDFLARENET', 'GOOGLE, US', 'GOOGLE-CLOUD-PLATFORM', 'Google Cloud', 'Home Net'].map(networkKey), ['cloudflare', 'google', 'google cloud', 'google cloud', '']);
    for (final f in ['google', 'googlecloud']) {
      expect(File('assets/images/orgs/$f.svg').existsSync(), isTrue);
    }
  });
}
