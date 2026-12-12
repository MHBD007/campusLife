import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Common page layout: the design's top bar plus a scrollable body.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: c.outlineVariant)),
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: context.canPop()
            ? BackButton(color: c.primary, onPressed: context.pop)
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: c.onSurface,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(fontSize: 12, color: c.onSurfaceVariant),
              ),
          ],
        ),
        actions: [
          ...actions,
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}
