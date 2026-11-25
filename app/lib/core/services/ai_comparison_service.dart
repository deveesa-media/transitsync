import '../models/ai_results.dart';

class AiModelComparisonSummary {
  const AiModelComparisonSummary({
    required this.bestModel,
    required this.bestBaseline,
    required this.relativeWapeReduction,
  });

  final ModelComparisonRow bestModel;
  final ModelComparisonRow? bestBaseline;
  final double? relativeWapeReduction;
}

class AiComparisonService {
  const AiComparisonService();

  AiModelComparisonSummary? summarize(
    List<ModelComparisonRow> rows, {
    required String split,
  }) {
    final selected = rows.where((row) => row.split == split).toList();
    if (selected.isEmpty) return null;

    final bestModel = selected.reduce(
      (first, second) =>
          first.wapePercent <= second.wapePercent ? first : second,
    );
    final baselines = selected
        .where((row) => row.model.startsWith('Baseline:'))
        .toList();
    final bestBaseline = baselines.isEmpty
        ? null
        : baselines.reduce(
            (first, second) =>
                first.wapePercent <= second.wapePercent ? first : second,
          );
    final reduction = bestBaseline == null || bestBaseline.wapePercent == 0
        ? null
        : (bestBaseline.wapePercent - bestModel.wapePercent) /
              bestBaseline.wapePercent *
              100;

    return AiModelComparisonSummary(
      bestModel: bestModel,
      bestBaseline: bestBaseline,
      relativeWapeReduction: reduction,
    );
  }
}
