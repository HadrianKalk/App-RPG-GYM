import 'package:app/app/ui/paper_doll/creature_sprites.g.dart';
import 'package:app/app/ui/paper_doll/doll_layers.g.dart';
import 'package:app/app/ui/pixel_sprite.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_appearance.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:flutter_test/flutter_test.dart';

const _regenerate = 'run: python3 tool/art/forge/build.py';

/// Every painted token must have a colour; returns how many were painted.
int _checkPixels(ComposedSprite sprite, String reason) {
  var painted = 0;
  for (final row in sprite.rows) {
    expect(row.length, lessThanOrEqualTo(sprite.width), reason: reason);
    for (final ch in row.split('')) {
      if (ch == '.') continue;
      painted++;
      if (!sprite.palette.containsKey(ch)) fail('$reason: token "$ch" has no colour');
    }
  }
  return painted;
}

void main() {
  test('every appearance option has a generated layer', () {
    const arms = ['rest', 'flex', 'twoHand', 'staff', 'daggers', 'bow', 'martial', 'shield'];
    final keys = <String>[
      for (final st in ['rest', 'fight']) ...[
        for (final v in LegsStyle.values) 'legs.${v.name}.$st',
        for (final v in BootsStyle.values) 'boots.${v.name}.$st',
        for (final v in BackStyle.values)
          if (v != BackStyle.none) 'cape.${v.name}.$st',
        'skirt.$st',
      ],
      for (final v in LegsStyle.values) 'waist.${v.name}',
      for (final v in TorsoStyle.values) ...[
        'torso.${v.name}',
        for (final a in arms) 'armNear.${v.name}.$a',
      ],
      for (final v in BackStyle.values) 'collar.${v.name}',
      for (final v in EyeStyle.values) 'eyes.${v.name}',
      for (final v in BeardStyle.values)
        if (v != BeardStyle.none) 'beard.${v.name}',
      for (final v in HairStyle.values) 'hair.${v.name}',
      for (final w in ['greatsword', 'staff', 'daggers', 'bow', 'martial', 'holyBlade']) 'weapon.$w',
      'weaponFront.shield',
      'head',
      'aura',
    ];
    final missing = keys.where((k) => !dollLayers.containsKey(k)).toList();
    expect(missing, isEmpty, reason: _regenerate);
  });

  test('every preset renders in every pose with all its colours', () {
    for (final preset in HeroAppearancePreset.values) {
      for (final pose in HeroPose.values) {
        final sprite = HeroPaperDoll.compose(
          HeroAppearance.fromPreset(preset),
          pose: pose,
          equippedCosmeticId: 'cosmetic_x',
        );
        expect(sprite.rows, hasLength(HeroPaperDoll.height));
        expect(sprite.width, HeroPaperDoll.widthFor(pose));
        expect(_checkPixels(sprite, '$preset/$pose'), greaterThan(900));
      }
    }
  });

  test('changing one slot changes the picture', () {
    const base = HeroAppearance.defaultAppearance;
    final reference = HeroPaperDoll.compose(base).rows.join();
    for (final other in [
      base.copyWith(hairStyle: HairStyle.bald),
      base.copyWith(eyeStyle: EyeStyle.serene),
      base.copyWith(beardStyle: BeardStyle.none),
      base.copyWith(torsoStyle: TorsoStyle.royalPlate),
      base.copyWith(legsStyle: LegsStyle.monkWraps),
      base.copyWith(bootsStyle: BootsStyle.ironSabaton),
      base.copyWith(backStyle: BackStyle.none),
    ]) {
      expect(HeroPaperDoll.compose(other).rows.join(), isNot(reference), reason: other.encode());
    }
  });

  test('every opponent of the engine catalogs has its own look and sprite', () {
    final ids = [
      for (final o in ArenaCatalog.opponents) o.id,
      for (final b in LegendaryBossCatalog.bosses) b.id,
    ];
    final pictures = <String>{};
    for (final id in ids) {
      expect(OpponentSprites.looks, contains(id));
      for (final pose in [HeroPose.idle, HeroPose.forAttack(OpponentSprites.attackKindFor(id))]) {
        final sprite = OpponentSprites.compose(id, pose: pose);
        expect(_checkPixels(sprite, '$id/$pose'), greaterThan(700));
        pictures.add(sprite.rows.join('\n'));
      }
    }
    expect(pictures, hasLength(ids.length * 2), reason: 'two opponents share a sprite');
  });

  test('catalog entries without an appearance have both creature frames', () {
    for (final MapEntry(key: id, value: look) in OpponentSprites.looks.entries) {
      if (look.appearance != null) continue;
      expect(creatureSprites, contains('$id.idle'), reason: _regenerate);
      expect(creatureSprites, contains('$id.attack'), reason: _regenerate);
    }
    expect(OpponentSprites.compose('unknown_id').rows, isNotEmpty);
  });
}
