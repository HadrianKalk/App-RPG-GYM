import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/world/world_change.dart';
import '../../../l10n/l10n.dart';

/// Groups inside the Story tab, in display order.
///
/// To add a group: add a value here and its content in `StoryScreen`.
enum StorySection {
  scene(PixelIcons.grimoire),
  boss(PixelIcons.skull),
  marks(PixelIcons.brand),
  people(PixelIcons.people),
  realm(PixelIcons.map),
  chronicle(PixelIcons.scroll);

  const StorySection(this.icon);

  final PixelIconData icon;

  static const String path = '/story';

  /// Router location that opens the Story tab on this group.
  String get location => this == scene ? path : '$path?section=$name';

  String label(AppLocalizations l10n) => switch (this) {
        scene => l10n.storySectionScene,
        boss => l10n.storySectionBoss,
        marks => l10n.storySectionMarks,
        people => l10n.storySectionPeople,
        realm => l10n.storySectionRealm,
        chronicle => l10n.storySectionChronicle,
      };

  /// Reads the `section` query parameter; unknown values open [scene].
  static StorySection fromName(String? name) => values.asNameMap()[name] ?? scene;

  /// Group that explains [change] in full.
  static StorySection forChange(WorldChange change) => switch (change) {
        MarkEarned() || SecretRevealed() || WoundTaken() => marks,
        NpcMoodChanged() || NpcDied() => people,
        RegionChanged() ||
        ClueFound() ||
        FurnaceWaiting() ||
        FurnaceChanged() ||
        HeroArrived() ||
        PlaceFound() =>
          realm,
      };
}
