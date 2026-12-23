import '../../dice_match.dart';
import 'campaign_catalog.dart';

/// A victory waiting for the hero to decide what becomes of the boss.
typedef PendingDestiny = ({String bossId, VictoryWay way});

/// A game of dice against [bossId] that was not finished.
typedef OpenTable = ({String bossId, DiceMatch match});

/// What the hero did with the book of Morgrave.
enum BookFate { burned, kept }

/// What the campaign remembers about the bosses. Everything else (what is
/// known, who helps, which lock is open) is derived from the leads that worked:
/// see `CampaignRules`.
final class CampaignState {
  const CampaignState({
    this.target,
    this.goal = 0,
    this.preparation = const {},
    this.countedDay,
    this.trained = const {},
    this.done = const {},
    this.closedUntil = const {},
    this.offered = const {},
    this.heard = const {},
    this.lastRumorScene = 0,
    this.destinies = const {},
    this.pending,
    this.relics = const {},
    this.carried,
    this.isBookPending = false,
    this.book,
    this.owesHouse = false,
    this.table,
  });

  /// Boss the hero is preparing for.
  final String? target;

  /// Weekly goal of the player: the preparation every boss asks for.
  final int goal;

  /// Training days dedicated to each boss.
  final Map<String, int> preparation;

  /// Last training day already counted.
  final DateTime? countedDay;

  /// Bosses for whom the hero trained their main attribute.
  final Set<String> trained;

  /// Leads that worked, by id.
  final Set<String> done;

  /// Leads that failed, and the scene in which they open again.
  final Map<String, int> closedUntil;

  /// Scenes in which each lead was offered and not taken.
  final Map<String, int> offered;

  /// Rumours already heard, by the id of the boss or the name of the beast.
  final Set<String> heard;
  final int lastRumorScene;

  final Map<String, BossDestiny> destinies;
  final PendingDestiny? pending;

  final Set<Relic> relics;

  /// Relic taken to the next boss fight.
  final Relic? carried;

  /// The book of Morgrave waits for a decision.
  final bool isBookPending;
  final BookFate? book;

  /// Lost at the dice table: Lúdrigo has a favour to collect.
  final bool owesHouse;

  /// The game waiting for the hero. Kept as it stands, so that leaving the
  /// app never undoes a roll.
  final OpenTable? table;

  CampaignState copyWith({
    String? Function()? target,
    int? goal,
    Map<String, int>? preparation,
    DateTime? countedDay,
    Set<String>? trained,
    Set<String>? done,
    Map<String, int>? closedUntil,
    Map<String, int>? offered,
    Set<String>? heard,
    int? lastRumorScene,
    Map<String, BossDestiny>? destinies,
    PendingDestiny? Function()? pending,
    Set<Relic>? relics,
    Relic? Function()? carried,
    bool? isBookPending,
    BookFate? book,
    bool? owesHouse,
    OpenTable? Function()? table,
  }) =>
      CampaignState(
        target: target == null ? this.target : target(),
        goal: goal ?? this.goal,
        preparation: preparation ?? this.preparation,
        countedDay: countedDay ?? this.countedDay,
        trained: trained ?? this.trained,
        done: done ?? this.done,
        closedUntil: closedUntil ?? this.closedUntil,
        offered: offered ?? this.offered,
        heard: heard ?? this.heard,
        lastRumorScene: lastRumorScene ?? this.lastRumorScene,
        destinies: destinies ?? this.destinies,
        pending: pending == null ? this.pending : pending(),
        relics: relics ?? this.relics,
        carried: carried == null ? this.carried : carried(),
        isBookPending: isBookPending ?? this.isBookPending,
        book: book ?? this.book,
        owesHouse: owesHouse ?? this.owesHouse,
        table: table == null ? this.table : table(),
      );

  factory CampaignState.fromJson(Object? raw) {
    if (raw is! Map) return const CampaignState();
    Map<String, int> numbers(Object? json) => {
          if (json is Map)
            for (final e in json.entries)
              if (e.value is num) e.key as String: (e.value as num).toInt(),
        };
    Set<String> names(Object? json) => {
          if (json is List) for (final e in json) e as String,
        };
    final destinies = raw['destinies'];
    final pending = raw['pending'];
    final way = pending is Map ? VictoryWay.values.asNameMap()[pending['way']] : null;
    return CampaignState(
      target: raw['target'] as String?,
      goal: (raw['goal'] as num?)?.toInt() ?? 0,
      preparation: numbers(raw['preparation']),
      countedDay: DateTime.tryParse(raw['countedDay'] as String? ?? ''),
      trained: names(raw['trained']),
      done: names(raw['done']),
      closedUntil: numbers(raw['closedUntil']),
      offered: numbers(raw['offered']),
      heard: names(raw['heard']),
      lastRumorScene: (raw['lastRumorScene'] as num?)?.toInt() ?? 0,
      destinies: {
        if (destinies is Map)
          for (final e in destinies.entries)
            e.key as String: ?BossDestiny.values.asNameMap()[e.value],
      },
      pending: way == null ? null : (bossId: (pending as Map)['bossId'] as String, way: way),
      relics: {
        for (final name in names(raw['relics'])) ?Relic.values.asNameMap()[name],
      },
      carried: Relic.values.asNameMap()[raw['carried']],
      isBookPending: raw['isBookPending'] == true,
      book: BookFate.values.asNameMap()[raw['book']],
      owesHouse: raw['owesHouse'] == true,
      table: switch (raw['table']) {
        {'bossId': final String bossId, 'match': final Map match} =>
          (bossId: bossId, match: DiceMatch.fromJson(match)),
        _ => null,
      },
    );
  }

  Map<String, dynamic> toJson() => {
        'target': target,
        'goal': goal,
        'preparation': preparation,
        // A calendar day, not an instant: kept without time zone.
        'countedDay': countedDay?.toIso8601String(),
        'trained': [...trained],
        'done': [...done],
        'closedUntil': closedUntil,
        'offered': offered,
        'heard': [...heard],
        'lastRumorScene': lastRumorScene,
        'destinies': {for (final e in destinies.entries) e.key: e.value.name},
        'pending': switch (pending) {
          (:final bossId, :final way) => {'bossId': bossId, 'way': way.name},
          null => null,
        },
        'relics': [for (final r in relics) r.name],
        'carried': carried?.name,
        'isBookPending': isBookPending,
        'book': book?.name,
        'owesHouse': owesHouse,
        'table': switch (table) {
          (:final bossId, :final match) => {'bossId': bossId, 'match': match.toJson()},
          null => null,
        },
      };
}
