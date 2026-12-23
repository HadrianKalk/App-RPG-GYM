import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/ui/game_app_bar.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/story.dart';
import '../../../data/repositories/providers.dart';
import '../../../l10n/l10n.dart';
import '../../arena/presentation/arena_screen.dart';
import 'story_mode_view.dart';

/// Story tab: the main campaign of the game.
class StoryScreen extends ConsumerWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final charAsync = ref.watch(characterStreamProvider);
    final char = charAsync.value;
    final hero = ref.watch(heroStreamProvider).value;
    final tester = ref.watch(testerModeProvider);

    final Widget body;
    if (charAsync.hasError && char == null) {
      body = Center(child: Text(l10n.loadError('${charAsync.error}')));
    } else if (char == null || hero == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = StoryModeView(
        char: char,
        hero: hero,
        testerEnabled: tester.enabled,
        onStoryCombat: (spec, fighter) => _fight(context, spec, fighter),
      );
    }
    return Scaffold(
      appBar: GameAppBar(title: l10n.storyTitle),
      body: body,
    );
  }

  /// Plays the fight over the story and returns it once it is decided.
  Future<CombatEncounter?> _fight(
    BuildContext context,
    StoryCombatSpec spec,
    CombatStats fighter,
  ) =>
      Navigator.of(context, rootNavigator: true).push<CombatEncounter>(
        MaterialPageRoute(builder: (_) => ArenaScreen(storyCombat: spec, storyHero: fighter)),
      );
}
