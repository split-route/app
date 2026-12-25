import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// A short message at the bottom of the screen, over whatever is open (sheets included), gone by itself after a moment, or, with [until], once
/// that work ends (well or not).
void showToast(BuildContext context, String message, {Future<void>? until}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Toast(message: message, until: until, onDone: entry.remove));
  overlay.insert(entry);
}

/// A toast for a failure, with its [detail] in a development build (see [failureText]).
void showErrorToast(BuildContext context, String sentence, [String? detail]) {
  final text = failureText(sentence, detail);
  // A detail takes longer to read.
  showToast(context, text, until: text == sentence ? null : Future<void>.delayed(const Duration(seconds: 7)));
}

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.onDone, this.until});
  final String message;
  final Future<void>? until;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 180))..forward();

  @override
  void initState() {
    super.initState();
    _leave();
  }

  Future<void> _leave() async {
    try {
      await (widget.until ?? Future<void>.delayed(const Duration(milliseconds: 2200)));
    } catch (_) {} // the caller's to report
    if (!mounted) return;
    await _fade.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Positioned.fill(
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 96, left: 24, right: 24),
            child: FadeTransition(
              opacity: _fade,
              child: Material(
                color: c.ink,
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(widget.message, style: AppText.body.copyWith(color: c.surface), textAlign: TextAlign.center, maxLines: 8, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
