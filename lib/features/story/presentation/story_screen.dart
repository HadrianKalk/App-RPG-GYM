import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/ui/game_app_bar.dart';
import '../../../app/ui/pixel_section_bar.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/story.dart';
import '../../../data/repositories/providers.dart';
import '../../../l10n/l10n.dart';
import '../../arena/presentation/arena_screen.dart';
import 'boss_section.dart';
import 'chronicle_section.dart';
import 'marks_section.dart';
import 'people_section.dart';
import 'realm_section.dart';
import 'story_mode_view.dart';
import 'story_scene_controller.dart';
import 'story_section.dart';

/// Story tab: the main campaign and what it remembers, split into
/// [StorySection] groups.
class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({
    super.key,
    this.section = StorySection.scene,
    this.onSectionChanged,
  });

  /// Group requested by the current route.
  final StorySection section;

  /// Lets the router keep the location in step with the visible group.
  final ValueChanged<StorySection>? onSectionChanged;

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  late StorySection _section = widget.section;
  final _sceneController = StorySceneController();

  @override
  void dispose() {
    _sceneController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(StoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section != oldWidget.section) _section = widget.section;
  }

  void _select(StorySection section) {
    setState(() => _section = section);
    widget.onSectionChanged?.call(section);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: GameAppBar(title: l10n.storyTitle),
      body: Column(
        children: [
          PixelSectionBar(
            items: [
              for (final s in StorySection.values)
                PixelSectionItem(id: s.name, icon: s.icon, label: s.label(l10n)),
            ],
            selectedIndex: _section.index,
            onSelected: (i) => _select(StorySection.values[i]),
          ),
          Expanded(
            // The scene stays alive behind the other groups: a turn may be
            // waiting for the AI, or an action half typed.
            child: IndexedStack(
              index: _section == StorySection.scene ? 0 : 1,
              sizing: StackFit.expand,
              children: [
                _buildScene(context),
                KeyedSubtree(
                  key: ValueKey(_section),
                  child: switch (_section) {
                    StorySection.scene => const SizedBox.shrink(),
                    StorySection.boss => BossSection(scene: _sceneController),
                    StorySection.marks => const MarksSection(),
                    StorySection.people => const PeopleSection(),
                    StorySection.realm => RealmSection(
                        scene: _sceneController,
                        onOpenScene: () => _select(StorySection.scene),
                      ),
                    StorySection.chronicle => const ChronicleSection(),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScene(BuildContext context) {
    final charAsync = ref.watch(characterStreamProvider);
    final char = charAsync.value;
    final hero = ref.watch(heroStreamProvider).value;
    if (charAsync.hasError && char == null) {
      return Center(child: Text(context.l10n.loadError('${charAsync.error}')));
    }
    if (char == null || hero == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return StoryModeView(
      char: char,
      hero: hero,
      testerEnabled: ref.watch(testerModeProvider).enabled,
      onStoryCombat: (spec, fighter) => _fight(context, spec, fighter),
      onOpenSection: _select,
      controller: _sceneController,
    );
  }

  /// Plays the fight over the story and returns it once it is decided. Its
  /// aftermath is told in the scene, wherever the fight was started.
  Future<CombatEncounter?> _fight(
    BuildContext context,
    StoryCombatSpec spec,
    CombatStats fighter,
  ) async {
    final fight = await Navigator.of(context, rootNavigator: true).push<CombatEncounter>(
      MaterialPageRoute(builder: (_) => ArenaScreen(storyCombat: spec, storyHero: fighter)),
    );
    if (fight != null && mounted && _section != StorySection.scene) _select(StorySection.scene);
    return fight;
  }
}
