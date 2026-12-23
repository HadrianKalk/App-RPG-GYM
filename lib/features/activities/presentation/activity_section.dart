import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/attributes.dart';
import '../../../l10n/l10n.dart';

/// Groups of real-life actions inside the Activities tab, in display order.
///
/// To add a group: add a value here and its content in `ActivitiesScreen`.
enum ActivitySection {
  training(PixelIcons.dumbbell),
  health(PixelIcons.heart),
  focus(PixelIcons.hourglass),
  habits(PixelIcons.star);

  const ActivitySection(this.icon);

  final PixelIconData icon;

  static const String path = '/activities';

  /// Router location that opens the Activities tab on this group.
  String get location => '$path?section=$name';

  String label(AppLocalizations l10n) => switch (this) {
        training => l10n.activitySectionTraining,
        health => l10n.activitySectionHealth,
        focus => l10n.activitySectionFocus,
        habits => l10n.activitySectionHabits,
      };

  /// Reads the `section` query parameter; unknown values open [training].
  static ActivitySection fromName(String? name) =>
      values.asNameMap()[name] ?? training;

  /// Group where [attribute] is mainly raised (used by quest shortcuts).
  static ActivitySection forAttribute(Attribute attribute) =>
      switch (attribute) {
        Attribute.strength || Attribute.dexterity => training,
        Attribute.constitution => health,
        Attribute.intelligence => focus,
        Attribute.wisdom || Attribute.charisma => habits,
      };
}
