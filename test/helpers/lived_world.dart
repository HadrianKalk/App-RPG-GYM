import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';

/// A campaign with something to show in every group of the Story tab.
WorldState livedWorld(WorldState w, {required DateTime now}) {
  WorldState deed(WorldState w, DeedKind kind, String? target, String note, {List<String> seenBy = const []}) =>
      WorldEngine.recordDeed(w, kind: kind, now: now, targetId: target, witnessIds: seenBy, note: note);

  w = WorldEngine.beginScene(w, region: WorldRegion.slagBridge);
  w = WorldEngine.meetNpc(w, id: 'mira', name: 'Mira', temper: NpcTemper.outcast, faction: Faction.ashen);
  w = WorldEngine.meetNpc(w, id: 'osric', name: 'Osric, o Cobrador', temper: NpcTemper.greedy, faction: Faction.saltHouse);
  w = WorldEngine.addBond(w, npcId: 'mira', kind: BondKind.heroPromised, note: 'voltar antes da neve');
  w = deed(w, DeedKind.maimed, 'osric', 'Quebrou os dedos de Osric um a um.', seenBy: ['mira']);
  w = deed(w, DeedKind.maimed, 'osric', 'Deixou Osric sem a mão da espada.', seenBy: ['mira']);
  w = deed(w, DeedKind.hidFugitive, 'mira', 'Escondeu Mira da patrulha.', seenBy: ['mira']);
  // Nobody around: these stay secret.
  w = deed(w, DeedKind.stole, null, 'Levou o cofre da capela vazia.');
  w = deed(w, DeedKind.betrayedAlly, null, 'Vendeu a rota da caravana.');
  w = WorldEngine.beginScene(w, region: WorldRegion.sunkenCrypt);
  w = WorldEngine.meetNpc(w, id: 'edda', name: 'Irmã Edda', temper: NpcTemper.stern, faction: Faction.muteVigil);
  w = deed(w, DeedKind.killedInnocent, 'edda', 'Matou Edda diante do altar.');
  w = WorldEngine.meetNpc(w, id: 'tolm', name: 'Tolm', temper: NpcTemper.kind);
  w = WorldEngine.addFact(w, 'O sino da cripta rachou.', region: WorldRegion.sunkenCrypt);
  w = WorldEngine.addFact(w, 'A Coroa dobrou o preço pela sua cabeça.');
  return WorldEngine.wound(w, attribute: Attribute.strength, cause: 'npc_ash_recruit', now: now);
}
