import 'package:flutter/material.dart';

import '../../core/utils/context_extensions.dart';
import '../widgets/admin_page.dart';

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      AdminPage(title: context.l10n.comparisonTitle, children: const []);
}
