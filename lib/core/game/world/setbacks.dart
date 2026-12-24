import 'world_catalog.dart';

// Catalog of what a failed roll may cost. Names are saved in the database and
// used by the AI contract: never rename or remove one.

const _social = {
  CheckIntent.intimidate,
  CheckIntent.persuade,
  CheckIntent.deceive,
  CheckIntent.bargain,
  CheckIntent.appeal,
};
const _physical = {CheckIntent.sneak, CheckIntent.dare, CheckIntent.other};

/// What a setback does to the world besides being told.
enum SetbackEffect {
  none,

  /// Whoever was there trusts the hero less.
  sours,

  /// The body pays: the hero gets tired.
  tires,

  /// A secret deed of the hero comes out.
  exposes,
}

/// How a failed roll makes things worse without becoming a fight.
///
/// The engine offers the ones that suit the attempt; the narrator picks among
/// them the one that fits the scene.
enum StorySetback {
  // Words that did not work
  shutOut(_social, effect: SetbackEffect.sours),
  falseTrail({CheckIntent.intimidate, CheckIntent.persuade, CheckIntent.deceive, CheckIntent.bargain, CheckIntent.other}),
  grudge(_social, effect: SetbackEffect.sours),
  highPrice({CheckIntent.persuade, CheckIntent.bargain, CheckIntent.appeal}),
  humiliated({CheckIntent.intimidate, CheckIntent.persuade, CheckIntent.bargain, CheckIntent.appeal, CheckIntent.dare}),

  // Somebody else gets in the middle
  blackmail({CheckIntent.intimidate, CheckIntent.deceive, CheckIntent.sneak}),
  alarm({CheckIntent.intimidate, CheckIntent.deceive, CheckIntent.sneak, CheckIntent.dare}),
  wrongPerson({..._social, ..._physical}),

  // The attempt itself goes wrong
  tooLate({CheckIntent.persuade, CheckIntent.appeal, ..._physical}),
  lostItem(_physical),
  trapped(_physical),
  injured(_physical, effect: SetbackEffect.tires),
  collateral({CheckIntent.intimidate, CheckIntent.dare, CheckIntent.other}),

  // Only when everything goes wrong
  detained({CheckIntent.intimidate, CheckIntent.deceive, CheckIntent.appeal, CheckIntent.sneak}, isDisaster: true),
  exposed({..._social, CheckIntent.sneak}, isDisaster: true, effect: SetbackEffect.exposes);

  const StorySetback(this.intents, {this.effect = SetbackEffect.none, this.isDisaster = false});

  /// Attempts it can follow.
  final Set<CheckIntent> intents;
  final SetbackEffect effect;

  /// Too heavy for a common failure.
  final bool isDisaster;

  static StorySetback? tryParse(String? name) => values.asNameMap()[name?.trim()];
}

/// What the engine allows after a failed roll: setbacks to choose from, and
/// whether it may become a fight instead.
typedef SetbackPlan = ({List<StorySetback> options, bool mayFight});
