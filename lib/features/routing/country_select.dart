import 'package:material_ui/material_ui.dart';
import 'package:sealed_countries/sealed_countries.dart' show WorldCountry;

import '../../core/widgets/controls.dart';
import '../../core/widgets/flag_icon.dart';
import '../../domain/builtin_rules.dart';
import '../../domain/describe.dart' show flagOf;
import '../../l10n/app_localizations.dart';
import 'routing_page.dart' show countryName;

/// Every ISO 3166 country (the release has address sets for all of them), with their flags and names in the app's language, in that
/// language's order. It gives the chosen country's rule-sets.
class CountrySelect extends StatelessWidget {
  const CountrySelect({super.key, required this.selected, required this.onChanged, this.width = 170, this.title});
  final String? selected;
  final void Function(String code, List<String> ruleSets) onChanged;
  final double? width;

  /// The phone sheet's heading.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final names = {for (final c in WorldCountry.list) c.codeShort.toLowerCase(): countryName(l, c.codeShort.toLowerCase())};
    final options = names.keys.toList()..sort((a, b) => names[a]!.compareTo(names[b]!));
    return SprSelect<String>(
      options: options,
      selected: selected ?? options.first,
      label: (code) => names[code]!,
      leading: selected == null ? null : SprFlagIcon(flagOf(selected!), size: 16),
      leadingOf: (code) => SprFlagIcon(flagOf(code), size: 16),
      onChanged: (code) => onChanged(code, countryRuleSets(code)),
      width: width,
      menuWidth: 240,
      title: title,
    );
  }
}
