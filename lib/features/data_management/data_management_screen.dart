import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';

class DataManagementScreen extends StatelessWidget {
  const DataManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final c = context.colors;
    void later() => showSnack(context, t.comingSoon);

    return AppPage(
      title: t.dataManagement,
      children: [
        AccentCard(
          accent: c.secondary,
          title: t.privacyTitle,
          subtitle: t.privacyBody,
        ),
        FilledButton.icon(
          onPressed: later,
          icon: const Icon(Icons.upload_file),
          label: Text(t.exportJson),
        ),
        OutlinedButton.icon(
          onPressed: later,
          icon: const Icon(Icons.file_open_outlined),
          label: Text(t.importJson),
        ),
      ],
    );
  }
}
