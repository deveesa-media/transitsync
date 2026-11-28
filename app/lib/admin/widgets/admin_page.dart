import 'package:flutter/material.dart';

import '../../core/widgets/content_width.dart';

/// Scrolling page with a title, a max width and even spacing.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ContentWidth(
      maxWidth: 640,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
