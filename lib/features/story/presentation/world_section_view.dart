import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/game/world/world_state.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/world_repository.dart';
import '../../../l10n/l10n.dart';

/// Waits for the player's world and rebuilds with it.
class WorldLoader extends ConsumerWidget {
  const WorldLoader({super.key, required this.builder});

  final Widget Function(BuildContext context, WorldView view) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(playerWorldProvider);
    final view = async.value;
    if (view == null) {
      return Center(
        child: async.hasError
            ? Text(context.l10n.loadError('${async.error}'))
            : const CircularProgressIndicator(),
      );
    }
    return builder(context, view);
  }
}

/// Scrolling page of the Story tab that shows part of the player's world.
class WorldSectionView extends StatelessWidget {
  const WorldSectionView({super.key, required this.builder});

  final List<Widget> Function(BuildContext context, WorldView view) builder;

  @override
  Widget build(BuildContext context) => WorldLoader(
        builder: (context, view) => ListView(
          padding: const EdgeInsets.all(12),
          children: builder(context, view),
        ),
      );
}

/// Title between groups of cards.
class WorldSectionTitle extends StatelessWidget {
  const WorldSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );
}

/// Deed as remembered in the world: what it was and how the story told it.
class DeedLine extends StatelessWidget {
  const DeedLine(this.deed, {super.key});

  final WorldDeed deed;

  @override
  Widget build(BuildContext context) {
    final game = context.game;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${game.deedName(deed.kind)} · ${game.regionName(deed.region)}',
            style: const TextStyle(
              color: AppTheme.emberGold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (deed.note.isNotEmpty) WorldText(deed.note),
        ],
      ),
    );
  }
}

/// Body text of the world cards.
class WorldText extends StatelessWidget {
  const WorldText(this.text, {super.key, this.color = AppTheme.ashWhite});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: color, fontSize: 13, height: 1.4));
}

/// Color of how somebody feels about the hero.
Color moodColor(NpcDisposition mood) => switch (mood) {
      NpcDisposition.devoted || NpcDisposition.friendly => AppTheme.emberGold,
      NpcDisposition.neutral => AppTheme.dullSilver,
      _ => AppTheme.dangerRed,
    };
