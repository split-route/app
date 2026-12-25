import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/widgets/basics.dart';
import '../../l10n/app_localizations.dart';
import '../../state/service_install.dart';
import 'wait_page.dart';

/// Over the whole app while the system service is installed or updated: the VPN is down until it is back.
class ServiceInstallPage extends ConsumerWidget {
  const ServiceInstallPage(this.install, {super.key});
  final ServiceInstall install;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final s = install;
    if (s.error case final why?) {
      return WaitPage(
        stage: WaitStage.failed,
        title: s.updating ? l.upgradeFailedTitle : l.serviceInstallFailedTitle,
        body: switch (why) {
          'missing' => l.serviceMissing,
          'no_answer' => l.serviceNoAnswer,
          _ => failureText(l.serviceInstallFailedBody, why),
        },
        actions: [
          SprButton(l.upgradeRetry, kind: SprButtonKind.solid, icon: LucideIcons.rotateCw, onPressed: ref.read(serviceInstallProvider.notifier).run),
          SprButton(l.close, onPressed: ref.read(serviceInstallProvider.notifier).dismiss),
        ],
      );
    }
    final done = s.step == ServiceStep.done;
    final steps = [l.serviceStepInstall, l.serviceStepStart, if (s.connects) l.serviceStepConnect];
    return WaitPage(
      stage: done ? WaitStage.done : WaitStage.running,
      title: done ? l.serviceReady : (s.updating ? l.serviceUpdating : l.serviceInstalling),
      body: switch (s.step) {
        ServiceStep.install => s.updating ? l.serviceUpdatePassword : l.servicePassword,
        ServiceStep.start => s.blocks ? l.serviceBlocking : l.serviceStarting,
        ServiceStep.connect => l.serviceReconnecting,
        ServiceStep.done => l.serviceReadyBody,
      },
      steps: steps,
      step: done ? steps.length : s.step.index,
    );
  }
}
