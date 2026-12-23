import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/story_repository.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// Every scene of the campaign, newest first, split by week.
class ChronicleSection extends ConsumerWidget {
  const ChronicleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(chronicleProvider);
    final entries = async.value;
    if (entries == null) {
      return Center(
        child: async.hasError
            ? Text(l10n.loadError('${async.error}'))
            : const CircularProgressIndicator(),
      );
    }
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.storyChronicleEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.dullSilver, height: 1.4),
          ),
        ),
      );
    }
    final hasMore = entries.length >= ref.watch(chronicleLimitProvider);
    return ListView.builder(
      key: const Key('chronicle_list'),
      padding: const EdgeInsets.all(12),
      itemCount: entries.length + (hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == entries.length) {
          return PixelButton(
            key: const Key('chronicle_more_btn'),
            label: l10n.chronicleMore,
            onPressed: ref.read(chronicleLimitProvider.notifier).showMore,
          );
        }
        final isNewWeek =
            i == 0 || entries[i].chapter.weekKey != entries[i - 1].chapter.weekKey;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isNewWeek) _WeekHeader(entries[i]),
            _ChapterCard(entries[i]),
          ],
        );
      },
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader(this.entry);

  final ChronicleEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // ISO week key: 2026-W52.
    final [year, week, ...] = [...entry.chapter.weekKey.split('-W'), ''];
    final boss = switch (entry.bossId) {
      final id? => context.game.legendaryBossName(id),
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorldSectionTitle(l10n.chronicleWeek(week, year)),
        if (boss != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
            child: WorldText(
              entry.bossDefeated ? l10n.chronicleBossDefeated(boss) : boss,
              color: entry.bossDefeated ? AppTheme.emberGold : AppTheme.dullSilver,
            ),
          ),
      ],
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard(this.entry);

  final ChronicleEntry entry;

  @override
  Widget build(BuildContext context) {
    final chapter = entry.chapter;
    return PixelFrame(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelTag(text: chapter.locationName),
          const SizedBox(height: 6),
          Text(
            '▶ ${chapter.playerAction}',
            style: const TextStyle(
              color: AppTheme.dullSilver,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          WorldText(chapter.narration),
        ],
      ),
    );
  }
}
