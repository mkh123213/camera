import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class StageTimeline extends StatelessWidget {
  final int currentIndex;

  const StageTimeline({super.key, required this.currentIndex});

  static const _stages = [
    'foundation',
    'structural',
    'mep',
    'finishing',
    'quality_assurance',
    'completed',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: List.generate(_stages.length, (i) {
        final stageOrder = i + 1;
        final done = stageOrder < currentIndex + 1;
        final current = stageOrder == currentIndex;
        final isLast = i == _stages.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? theme.colorScheme.primary
                        : current
                            ? theme.colorScheme.secondary.withValues(alpha: 0.2)
                            : theme.colorScheme.surfaceContainerHighest,
                    border: Border.all(
                      color: done
                          ? theme.colorScheme.primary
                          : current
                              ? theme.colorScheme.secondary
                              : theme.colorScheme.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : current
                          ? Icon(Icons.access_time, size: 14,
                              color: theme.colorScheme.secondary)
                          : Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                ),
                if (!isLast)
                  Container(
                    width: 2, height: 24,
                    color: done
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stages[i].replaceAll('_', ' '),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: done || current
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (current)
                    Text('in_progress'.tr(),
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.secondary)),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
