import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../widgets/admin_page.dart';

class AiDashboardScreen extends StatelessWidget {
  const AiDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.aiDashboardTitle,
      children: [
        BorderedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '[AI تجريبي - Simulated] · Rule-Based',
                style: context.text.titleLarge,
              ),
              const Text(
                'يعتمد على متوسط بلاغات التأخير الفعلية التي يرسلها المستخدمون '
                'خلال آخر 7 أيام، ولا يعرض توقعًا قبل توفر جدول موثق وبلاغات '
                'حديثة للمسار.',
              ),
              Text(
                l10n.aiForecastUnavailable,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
