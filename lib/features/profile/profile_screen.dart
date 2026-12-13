import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../core/widgets/forms.dart';
import 'profile_form.dart';
import '../../core/utils/image_store.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final student = ref.watch(studentProvider);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    Widget link(IconData icon, String title, String route) => AppCard(
      onTap: () => context.push(route),
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, size: 20, color: c.primary),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          Icon(Icons.chevron_right, color: c.disabled),
        ],
      ),
    );

    // TODO: PIN and fingerprint switches.
    return AppPage(
      title: t.studentProfile,
      subtitle: t.accountSettings,
      children: [
        AppCard(
          child: Row(
            spacing: 12,
            children: [
              Tooltip(
                message: t.changePhoto,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () async {
                    final path = await pickAndStoreImage();
                    if (path != null && context.mounted) {
                      ref.read(studentProvider.notifier).setPhoto(path);
                    }
                  },
                  child: CircleAvatar(
                    radius: 27,
                    backgroundColor: c.primaryContainer,
                    foregroundImage: student.photoPath.isEmpty
                        ? null
                        : FileImage(File(student.photoPath)),
                    onForegroundImageError: student.photoPath.isEmpty
                        ? null
                        : (_, _) {},
                    child: Icon(Icons.person_outline, color: c.primary),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(student.major, style: const TextStyle(fontSize: 11)),
                    if (student.faculty.isNotEmpty)
                      Text(
                        student.faculty,
                        style: const TextStyle(fontSize: 11),
                      ),
                    Text(
                      '${t.studentNumber}: ${context.digits(student.number)}',
                      style: TextStyle(fontSize: 11, color: c.primary),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.editProfile,
                icon: Icon(Icons.edit_outlined, color: c.primary),
                onPressed: () => showFormSheet(context, const ProfileForm()),
              ),
            ],
          ),
        ),
        SectionHeader(title: t.appearance),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ThemeMode.light, label: Text(t.light)),
            ButtonSegment(value: ThemeMode.dark, label: Text(t.dark)),
            ButtonSegment(value: ThemeMode.system, label: Text(t.system)),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (s) => controller.setThemeMode(s.first),
        ),
        SectionHeader(title: t.language),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'fa', label: Text('فارسی')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {settings.locale.languageCode},
          onSelectionChanged: (s) => controller.setLocale(s.first),
        ),
        SectionHeader(title: t.weekStartDay),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 0, label: Text(t.saturday)),
            ButtonSegment(value: 1, label: Text(t.sunday)),
            ButtonSegment(value: 2, label: Text(t.monday)),
          ],
          selected: {settings.weekStart},
          onSelectionChanged: (s) => controller.setWeekStart(s.first),
        ),
        link(Icons.school_outlined, t.semesters, Routes.semesters),
        link(Icons.storage_outlined, t.dataManagement, Routes.data),
        link(Icons.notifications_none, t.notifications, Routes.notifications),
      ],
    );
  }
}
