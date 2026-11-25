import 'package:app/core/models/ai_results.dart';
import 'package:app/core/services/ai_comparison_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = AiComparisonService();

  test(
    'summarizes the best model against the strongest available baseline',
    () {
      const rows = [
        ModelComparisonRow(
          model: 'Baseline: seasonal',
          split: 'test',
          mae: 10,
          rmse: 15,
          r2: 0.8,
          wapePercent: 20,
        ),
        ModelComparisonRow(
          model: 'Baseline: historical',
          split: 'test',
          mae: 8,
          rmse: 12,
          r2: 0.85,
          wapePercent: 15,
        ),
        ModelComparisonRow(
          model: 'Random Forest',
          split: 'test',
          mae: 5,
          rmse: 8,
          r2: 0.95,
          wapePercent: 12,
        ),
        ModelComparisonRow(
          model: 'Random Forest',
          split: 'validation',
          mae: 7,
          rmse: 9,
          r2: 0.9,
          wapePercent: 13,
        ),
      ];

      final summary = service.summarize(rows, split: 'test');

      expect(summary?.bestModel.model, 'Random Forest');
      expect(summary?.bestBaseline?.wapePercent, 15);
      expect(summary?.relativeWapeReduction, closeTo(20, 1e-10));
    },
  );

  test('does not report improvement without a baseline or matching rows', () {
    const rows = [
      ModelComparisonRow(
        model: 'Random Forest',
        split: 'test',
        mae: 5,
        rmse: 8,
        r2: 0.95,
        wapePercent: 12,
      ),
    ];

    expect(
      service.summarize(rows, split: 'test')?.relativeWapeReduction,
      isNull,
    );
    expect(service.summarize(rows, split: 'validation'), isNull);
  });
}
