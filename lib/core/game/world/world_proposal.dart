import 'survival.dart';
import 'world_catalog.dart';
import 'world_events.dart';
import 'world_state.dart';

// What a narrator says happened in a scene. It is only a proposal: anything
// outside the catalogs is dropped here, and `WorldEngine` decides the weight.

final class ProposedNpc {
  const ProposedNpc({
    required this.id,
    required this.name,
    this.temper = NpcTemper.kind,
    this.faction,
    this.look = '',
    this.note = '',
  });

  final String id;
  final String name;
  final NpcTemper temper;
  final Faction? faction;

  /// How they look, for whoever has no description yet.
  final String look;
  final String note;
}

final class ProposedDeed {
  const ProposedDeed({
    required this.kind,
    this.targetId,
    this.witnessIds = const [],
    this.targetUnaware = false,
    this.note = '',
  });

  final DeedKind kind;
  final String? targetId;
  final List<String> witnessIds;

  /// The target has not noticed it yet.
  final bool targetUnaware;
  final String note;
}

final class ProposedFact {
  const ProposedFact(this.text, {this.region});

  final String text;
  final WorldRegion? region;
}

final class ProposedBond {
  const ProposedBond({required this.npcId, required this.kind, required this.note});

  final String npcId;
  final BondKind kind;
  final String note;
}

final class WorldProposal {
  const WorldProposal({
    this.travelTo,
    this.placesTold = const [],
    this.setting,
    this.isClueFound = false,
    this.npcs = const [],
    this.deeds = const [],
    this.facts = const [],
    this.bonds = const [],
    this.settledBonds = const [],
    this.goods = const [],
    this.isLong = false,
    this.hasEaten = false,
  });

  /// Reads the narrator's JSON, keeping only what is valid and within limits.
  factory WorldProposal.fromJson(Map<String, dynamic> json) {
    List<T> read<T>(String key, int max, T? Function(Map<String, dynamic>) decode) {
      final raw = json[key];
      return [
        if (raw is List)
          for (final item in raw.whereType<Map<String, dynamic>>())
            ?decode(item),
      ].take(max).toList();
    }

    return WorldProposal(
      travelTo: WorldRegion.tryParse(_text(json['travelTo'])),
      placesTold: [
        if (json['places'] case final List places)
          for (final p in places.take(maxPlaces)) ?WorldRegion.tryParse(_text(p)),
      ],
      setting: SceneSetting.tryParse(_text(json['setting'])),
      isClueFound: json['clueFound'] == true,
      npcs: read('npcs', maxNpcs, (j) {
        final id = npcId(j['id']);
        final name = _text(j['name'], 48);
        if (id.isEmpty || name.isEmpty) return null;
        return ProposedNpc(
          id: id,
          name: name,
          temper: NpcTemper.parse(_text(j['temper'])),
          faction: Faction.tryParse(_text(j['faction'])),
          look: _text(j['look'], maxLookLength),
          note: _text(j['note']),
        );
      }),
      deeds: read('deeds', maxDeeds, (j) {
        final kind = DeedKind.tryParse(_text(j['kind']));
        if (kind == null) return null;
        final target = npcId(j['targetId']);
        final witnesses = j['witnessIds'];
        return ProposedDeed(
          kind: kind,
          targetId: target.isEmpty ? null : target,
          witnessIds: [if (witnesses is List) ...witnesses.map(npcId)],
          targetUnaware: j['targetUnaware'] == true,
          note: _text(j['note']),
        );
      }),
      facts: read('facts', maxFacts, (j) {
        final text = _text(j['text']);
        return text.isEmpty
            ? null
            : ProposedFact(text, region: WorldRegion.tryParse(_text(j['region'])));
      }),
      bonds: read('bonds', maxBonds, (j) {
        final kind = BondKind.values.asNameMap()[_text(j['kind'])];
        final note = _text(j['note']);
        if (kind == null || note.isEmpty) return null;
        return ProposedBond(npcId: npcId(j['npcId']), kind: kind, note: note);
      }),
      settledBonds: read('settledBonds', maxBonds, (j) {
        final index = j['index'];
        return index is int ? (npcId: npcId(j['npcId']), index: index) : null;
      }),
      goods: read('goods', maxGoods, (j) {
        final kind = GoodsKind.values.asNameMap()[_text(j['what'])];
        final size = GoodsSize.values.asNameMap()[_text(j['size'])];
        final change = _text(j['change']);
        return kind == null || size == null || (change != 'gain' && change != 'lose')
            ? null
            : (kind: kind, size: size, isGain: change == 'gain');
      }),
      isLong: _text(json['time']) == 'long',
      hasEaten: json['ate'] == true,
    );
  }

  // Most a single scene may change, so one reply cannot rewrite the world.
  static const int maxNpcs = 4;
  static const int maxDeeds = 2;
  static const int maxFacts = 2;
  static const int maxBonds = 2;
  static const int maxPlaces = 2;
  static const int maxGoods = 3;
  static const int maxNoteLength = 160;
  static const int maxLookLength = 240;

  /// The same, without judging the hero for it.
  WorldProposal withoutDeeds() => _copy(deeds: const []);

  /// Same scene, where the hero did [kind] and nothing else: the player chose
  /// it, and the narrator only knows who was watching.
  WorldProposal withDeed(DeedKind kind, {required String note}) => _copy(
        deeds: [
          ProposedDeed(
            kind: kind,
            witnessIds: {for (final d in deeds) ...[?d.targetId, ...d.witnessIds]}.toList(),
            note: note,
          ),
        ],
      );

  /// Same scene, with the [people] who showed up in the moment before it. They
  /// come first: how they looked then is how they look.
  WorldProposal withPeople(List<ProposedNpc> people) =>
      people.isEmpty ? this : _copy(npcs: [...people, ...npcs]);

  WorldProposal _copy({List<ProposedNpc>? npcs, List<ProposedDeed>? deeds}) => WorldProposal(
        travelTo: travelTo,
        placesTold: placesTold,
        setting: setting,
        isClueFound: isClueFound,
        npcs: npcs ?? this.npcs,
        deeds: deeds ?? this.deeds,
        facts: facts,
        bonds: bonds,
        settledBonds: settledBonds,
        goods: goods,
        isLong: isLong,
        hasEaten: hasEaten,
      );

  /// Where the hero set off to. The engine checks the road and its length.
  final WorldRegion? travelTo;

  /// Places somebody told the hero about.
  final List<WorldRegion> placesTold;
  final SceneSetting? setting;

  /// The clue due in this turn was found by the hero.
  final bool isClueFound;
  final List<ProposedNpc> npcs;
  final List<ProposedDeed> deeds;
  final List<ProposedFact> facts;
  final List<ProposedBond> bonds;
  final List<({String npcId, int index})> settledBonds;

  /// Money and food that changed hands.
  final List<GoodsMove> goods;

  /// The scene took hours.
  final bool isLong;
  final bool hasEaten;

  /// One spelling per person: "Old Mira" and "old_mira" are the same id.
  static String npcId(Object? raw) => _text(raw, 48)
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  static String _text(Object? raw, [int max = maxNoteLength]) {
    final clean = raw is String ? raw.trim() : '';
    return clean.length <= max ? clean : clean.substring(0, max).trimRight();
  }
}
