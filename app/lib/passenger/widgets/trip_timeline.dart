import 'package:flutter/material.dart';

import '../../core/models/enums.dart';
import '../../core/models/trip.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/mode_ui.dart';

/// The trip as a metro-style line: one dot per step, joined by a line that
/// draws itself from step to step.
class TripTimeline extends StatelessWidget {
  const TripTimeline({super.key, required this.legs});

  final List<TripLeg> legs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < legs.length; i++)
          _Step(index: i + 1, leg: legs[i], isLast: i == legs.length - 1),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.leg, required this.isLast});

  final int index;
  final TripLeg leg;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.langCode;
    final raw = leg.mode == TransitMode.walk
        ? l10n.walkInstruction(leg.to.of(lang))
        : l10n.legInstruction(
            leg.mode.label(l10n),
            leg.lineCode,
            leg.from.of(lang),
            leg.to.of(lang),
          );
    // Some legs have no line code (a train): avoid a double space.
    final instruction = raw.replaceAll(RegExp(r'\s{2,}'), ' ');

    final stepDelay = MotionTokens.staggerDelay(
      index - 1,
      initial: MotionTokens.fast,
    );
    final lineDelay = stepDelay + MotionTokens.fast;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: Column(
              children: [
                Reveal(
                  delay: stepDelay,
                  offset: 0,
                  child: ModeIcon(mode: leg.mode, size: context.scaleIcon(48)),
                ),
                if (!isLast)
                  Expanded(
                    child: AppearBuilder(
                      delay: lineDelay,
                      duration: MotionTokens.normal,
                      builder: (context, t) => Align(
                        alignment: Alignment.topCenter,
                        child: FractionallySizedBox(
                          heightFactor: t.clamp(0.0, 1.0).toDouble(),
                          child: Container(
                            width: 4,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: context.transit.outline,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Reveal(
              delay: stepDelay,
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stepNumber(index),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(instruction, style: context.text.titleMedium),
                    Text(
                      l10n.durationShort(leg.minutes),
                      style: context.text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
