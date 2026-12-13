import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/backup.dart';

class DataManagementScreen extends ConsumerWidget {
  const DataManagementScreen({super.key});

  Future<void> _export(WidgetRef ref) async {
    final file = await writeBackup(ref);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final t = context.tr;
    final picked = await FilePicker.pickFile();
    final path = picked?.path;
    if (path == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.importQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    var message = t.importDone;
    try {
      await restoreBackup(ref, await File(path).readAsString());
    } on Object {
      message = t.importFailed;
    }
    if (context.mounted) showSnack(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;

    return AppPage(
      title: t.dataManagement,
      children: [
        AccentCard(
          accent: c.secondary,
          title: t.privacyTitle,
          subtitle: t.privacyBody,
        ),
        FilledButton.icon(
          onPressed: () => _export(ref),
          icon: const Icon(Icons.upload_file),
          label: Text(t.exportJson),
        ),
        OutlinedButton.icon(
          onPressed: () => _import(context, ref),
          icon: const Icon(Icons.file_open_outlined),
          label: Text(t.importJson),
        ),
      ],
    );
  }
}
