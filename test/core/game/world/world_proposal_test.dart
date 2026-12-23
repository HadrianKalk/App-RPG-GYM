import 'package:app/core/game/world/world_briefing.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 17);

  test('drops whatever is not in the catalogs, malformed or too long', () {
    final p = WorldProposal.fromJson({
      'region': 'atlantis',
      'npcs': [
        {'id': 'Old Mira', 'name': 'Mira', 'temper': 'saintly', 'faction': 'null'},
        {'id': '', 'name': 'Ninguém'},
        'lixo',
      ],
      'deeds': [
        {'kind': 'gainedGold', 'targetId': 'old_mira'},
        {'kind': 'tortured', 'targetId': 'old mira', 'witnessIds': 'x', 'note': 'a' * 999},
      ],
      'facts': 'nada',
      'bonds': [
        {'npcId': 'old_mira', 'kind': 'heroOwes', 'note': ''},
      ],
      'settledBonds': [
        {'npcId': 'old_mira', 'index': '0'},
      ],
    });
    expect(p.travelTo, isNull);
    expect((p.npcs.single.id, p.npcs.single.faction), ('old_mira', null));
    expect((p.deeds.single.kind, p.deeds.single.targetId), (DeedKind.tortured, 'old_mira'));
    expect(p.deeds.single.note.length, WorldProposal.maxNoteLength);
    expect([...p.facts, ...p.bonds, ...p.settledBonds], isEmpty);
  });

  test('one reply cannot flood the world', () {
    final p = WorldProposal.fromJson({
      'npcs': [for (var i = 0; i < 50; i++) {'id': 'n$i', 'name': 'N$i'}],
      'deeds': [for (var i = 0; i < 50; i++) {'kind': 'tortured'}],
    });
    expect(p.npcs, hasLength(WorldProposal.maxNpcs));
    expect(p.deeds, hasLength(WorldProposal.maxDeeds));
  });

  WorldState apply(WorldState w, Map<String, dynamic> json) =>
      WorldEngine.applyProposal(w, WorldProposal.fromJson(json), now: now);

  const torture = {
    'npcs': [
      {'id': 'mira', 'name': 'Mira'},
    ],
    'deeds': [
      {'kind': 'tortured', 'targetId': 'mira'},
    ],
  };

  test('the same deed told again in the next scene counts once', () {
    var w = apply(const WorldState(), torture);
    w = apply(WorldEngine.beginScene(w), torture);
    expect(w.deeds, hasLength(1));
    for (var i = 0; i <= XpRules.worldDeedRepeatScenes; i++) {
      w = WorldEngine.beginScene(w);
    }
    expect(apply(w, torture).deeds, hasLength(2));
  });

  test('an unaware victim only reacts once the deed comes out', () {
    var w = apply(const WorldState(), {
      'npcs': torture['npcs'],
      'deeds': [
        {'kind': 'stole', 'targetId': 'mira', 'targetUnaware': true},
      ],
    });
    expect(w.deeds.single.isSecret, isTrue);
    expect((w.npcs['mira']!.trust, w.npcs['mira']!.knownDeedIds.length), (0, 0));

    w = WorldEngine.revealDeed(w, w.deeds.single.id);
    final angry = w.npcs['mira']!;
    expect(angry.trust, DeedKind.stole.targetTrust);
    expect(w.deeds.single.isSecret, isFalse);
    // Learning it twice changes nothing.
    expect(WorldEngine.revealDeed(w, w.deeds.single.id).npcs['mira']!.trust, angry.trust);
  });

  test('settling uses the indexes shown, before new bonds are added', () {
    var w = apply(const WorldState(), {
      ...torture,
      'bonds': [
        {'npcId': 'mira', 'kind': 'heroOwes', 'note': 'dez moedas'},
      ],
    });
    w = apply(w, {
      'settledBonds': [
        {'npcId': 'mira', 'index': 0},
        {'npcId': 'mira', 'index': 9},
        {'npcId': 'fantasma', 'index': 0},
      ],
      'bonds': [
        {'npcId': 'mira', 'kind': 'heroPromised', 'note': 'voltar'},
      ],
    });
    expect(w.npcs['mira']!.bonds.map((b) => (b.note, b.settled)), [
      ('dez moedas', true),
      ('voltar', false),
    ]);
  });

  test('the briefing stays small and keeps the dead apart', () {
    var w = const WorldState();
    for (var i = 0; i < 30; i++) {
      w = WorldEngine.meetNpc(w, id: 'n$i', name: 'N$i');
      w = WorldEngine.addFact(w, 'fato $i');
    }
    w = WorldEngine.recordDeed(w, kind: DeedKind.values.firstWhere((d) => d.killsTarget), now: now, targetId: 'n3');
    final b = WorldBriefing.of(w);
    expect(b.people, hasLength(XpRules.briefingPeople));
    expect(b.realmFacts, hasLength(XpRules.briefingFacts));
    expect(b.realmFacts.last.text, 'fato 29');
    expect(b.dead.single.id, 'n3');
    expect(b.people.any((n) => n.id == 'n3'), isFalse);
  });
}
