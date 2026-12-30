import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import '../theme/tokens.dart';

/// A card on an [SprGrid]: how many columns it takes, of 12, and of 4 where the page is narrow.
class SprSpan {
  const SprSpan({this.wide = 12, this.narrow = 4, required this.child}) : assert(wide > 0 && wide <= 12), assert(narrow > 0 && narrow <= 4);
  final int wide, narrow;
  final Widget child;
}

/// The cards of a dashboard (Home, Statistics, More) on 12 columns, or 4 where the content is narrow; those in a row share a height. The
/// next one that does not fit starts a row. A list, a form or settings are one column and do not use it.
///
/// A row with more than one card asks them for their natural height, which a [LayoutBuilder] cannot say unless its box has a height.
class SprGrid extends StatelessWidget {
  const SprGrid({super.key, required this.children});
  final List<SprSpan> children;

  static double gutterOf(double width) => width < kWideContent ? Space.m : Space.l;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < kCardRowMin;
          final columns = narrow ? 4 : 12;
          final gutter = gutterOf(box.maxWidth);
          final column = (box.maxWidth - gutter * (columns - 1)) / columns;
          int span(SprSpan s) => narrow ? s.narrow : s.wide;
          double width(int span) => column * span + gutter * (span - 1);

          final rows = <List<SprSpan>>[];
          var used = columns;
          for (final s in children) {
            if (used + span(s) > columns) {
              rows.add([]);
              used = 0;
            }
            rows.last.add(s);
            used += span(s);
          }
          Widget row(List<SprSpan> cards) => cards.length == 1 && span(cards.single) == columns
              ? cards.single.child
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gutter,
                    children: [for (final s in cards) SizedBox(width: width(span(s)), child: s.child)],
                  ),
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: gutter,
            children: [for (final r in rows) row(r)],
          );
        },
      );
}
