import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// Everyone the hero met: who is near, who is far and who is dead.
class PeopleSection extends StatelessWidget {
  const PeopleSection({super.key});

  @override
  Widget build(BuildContext context) => WorldSectionView(
        builder: (context, view) {
          final l10n = context.l10n;
          final world = view.world;
          final people = world.npcs.values.toList()
            ..sort((a, b) => b.lastSeenScene.compareTo(a.lastSeenScene));
          final groups = [
            (l10n.peopleHere, people.where((n) => n.isAlive && n.region == world.currentRegion)),
            (l10n.peopleAway, people.where((n) => n.isAlive && n.region != world.currentRegion)),
            (l10n.peopleDead, people.where((n) => !n.isAlive)),
          ];
          return [
            if (people.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.peopleEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.dullSilver, height: 1.4),
                ),
              ),
            for (final (title, members) in groups)
              if (members.isNotEmpty) ...[
                WorldSectionTitle(title),
                for (final npc in members)
                  _PersonCard(key: Key('npc_${npc.id}'), npc: npc, world: world),
              ],
          ];
        },
      );
}

/// One person; tapping shows what they remember and what is owed.
class _PersonCard extends StatefulWidget {
  const _PersonCard({super.key, required this.npc, required this.world});

  final WorldNpc npc;
  final WorldState world;

  @override
  State<_PersonCard> createState() => _PersonCardState();
}

class _PersonCardState extends State<_PersonCard> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final npc = widget.npc;
    final memories = [
      for (final d in widget.world.deeds.reversed)
        if (npc.knownDeedIds.contains(d.id)) d,
    ];
    final bonds = npc.bonds.where((b) => !b.settled);

    return PixelFrame(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () => setState(() => _isOpen = !_isOpen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  npc.name,
                  style: DisplayFont.from(context).style(
                    22,
                    height: 1.1,
                    color: npc.isAlive ? AppTheme.ashWhite : AppTheme.dullSilver,
                  ),
                ),
              ),
              Icon(
                _isOpen ? Icons.expand_less : Icons.expand_more,
                color: AppTheme.dullSilver,
                size: 20,
              ),
            ],
          ),
          if (CastMember.byId(npc.id) case final cast?)
            WorldText(game.castRole(cast), color: AppTheme.dullSilver),
          if (game.npcLook(npc) case final look when look.isNotEmpty) ...[
            const SizedBox(height: 4),
            WorldText(look),
            const SizedBox(height: 4),
          ],
          const SizedBox(height: 2),
          if (npc.isAlive)
            Text(
              l10n.storyChangeMood(npc.name, game.npcMood(npc.disposition)),
              style: TextStyle(
                color: moodColor(npc.disposition),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          for (final b in bonds)
            WorldText(switch (b.kind) {
              BondKind.heroPromised => l10n.bondHeroPromised(b.note),
              BondKind.heroOwes => l10n.bondHeroOwes(b.note),
              BondKind.npcOwes => l10n.bondNpcOwes(b.note),
            }),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (npc.faction case final faction?)
                PixelTag(text: game.factionName(faction)),
              PixelTag(text: game.npcTemper(npc.temper), color: AppTheme.dullSilver),
              PixelTag(text: game.regionName(npc.region), color: AppTheme.dullSilver),
            ],
          ),
          if (_isOpen) ...[
            if (npc.lastNote.isNotEmpty) ...[
              const SizedBox(height: 8),
              WorldText(npc.lastNote),
            ],
            const SizedBox(height: 10),
            Text(
              l10n.peopleRemembers,
              style: DisplayFont.from(context).style(18, color: AppTheme.dullSilver),
            ),
            if (memories.isEmpty)
              WorldText(l10n.peopleNoMemory, color: AppTheme.dullSilver),
            for (final d in memories) DeedLine(d),
          ],
        ],
      ),
    );
  }
}
