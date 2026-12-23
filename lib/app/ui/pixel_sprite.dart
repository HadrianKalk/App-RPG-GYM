import 'package:material_ui/material_ui.dart';

import '../../core/game/hero_appearance.dart';
import 'paper_doll/creature_sprites.g.dart';
import 'paper_doll/doll_layers.g.dart';

/// Multi-color pixel sprite: each character in [rows] maps to a color in
/// [palette]; '.' is transparent.
class PixelSprite extends StatelessWidget {
  const PixelSprite({
    super.key,
    required this.rows,
    required this.palette,
    this.columns,
    this.pixelSize = 4,
    this.flipHorizontal = false,
    this.hitFlashColor,
  });

  final List<String> rows;
  final Map<String, Color> palette;

  /// Canvas width in sprite pixels; defaults to the longest row.
  final int? columns;

  /// Desired size of one sprite pixel, in logical pixels. It is snapped to a
  /// whole number of device pixels so every sprite pixel has the same size.
  final double pixelSize;
  final bool flipHorizontal;
  final Color? hitFlashColor;

  @override
  Widget build(BuildContext context) {
    final w = columns ?? rows.fold<int>(0, (m, r) => r.length > m ? r.length : m);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final devicePixels = (pixelSize * dpr).round();
    final px = (devicePixels < 1 ? 1 : devicePixels) / dpr;
    return CustomPaint(
      size: Size(w * px, rows.length * px),
      painter: _SpritePainter(
        rows,
        palette,
        px,
        columns: w,
        flipHorizontal: flipHorizontal,
        hitFlashColor: hitFlashColor,
      ),
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(
    this.rows,
    this.palette,
    this.px, {
    required this.columns,
    required this.flipHorizontal,
    required this.hitFlashColor,
  });

  final List<String> rows;
  final Map<String, Color> palette;
  final double px;
  final int columns;
  final bool flipHorizontal;
  final Color? hitFlashColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Hard edges: anti-aliasing would draw seams between neighbouring pixels.
    final paint = Paint()..isAntiAlias = false;
    if (flipHorizontal) {
      canvas
        ..translate(columns * px, 0)
        ..scale(-1, 1);
    }
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      var x = 0;
      while (x < row.length) {
        // Merge a horizontal run of the same colour into one rectangle.
        final ch = row[x];
        final start = x;
        while (x < row.length && row[x] == ch) {
          x++;
        }
        final baseColor = ch == '.' ? null : palette[ch];
        if (baseColor == null) continue;
        paint.color = hitFlashColor != null
            ? Color.lerp(baseColor, hitFlashColor, 0.72)!
            : baseColor;
        canvas.drawRect(
          Rect.fromLTWH(start * px, y * px, (x - start) * px, px),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.rows != rows ||
      old.palette != palette ||
      old.px != px ||
      old.columns != columns ||
      old.flipHorizontal != flipHorizontal ||
      old.hitFlashColor != hitFlashColor;
}

/// Poses supported by the Paper-Doll compositor, including weapon-specific
/// combat stances.
enum HeroPose {
  idle,
  flex,
  attackGreatsword,
  attackStaff,
  attackDaggers,
  attackBow,
  attackMartial,
  attackHolyBlade,
  guard;

  bool get isCombatWeaponDrawn =>
      this != HeroPose.idle && this != HeroPose.flex;

  static HeroPose forAttack(AttackAnimationKind kind) => switch (kind) {
        AttackAnimationKind.greatswordCleave => HeroPose.attackGreatsword,
        AttackAnimationKind.staffArcaneCast ||
        AttackAnimationKind.primalSongWave =>
          HeroPose.attackStaff,
        AttackAnimationKind.daggerShadowFlurry => HeroPose.attackDaggers,
        AttackAnimationKind.bowPiercingShot => HeroPose.attackBow,
        AttackAnimationKind.martialKiStrike => HeroPose.attackMartial,
        AttackAnimationKind.holyRadiantSmite ||
        AttackAnimationKind.eldritchRunicSlash =>
          HeroPose.attackHolyBlade,
        AttackAnimationKind.defensiveGuard => HeroPose.guard,
      };
}

/// Renders the player's customized [HeroAppearance] in a 3/4 side view facing
/// right, compositing every paper-doll layer, the weapon of the current
/// combat pose and the optional cosmetic aura.
class HeroAvatar extends StatelessWidget {
  const HeroAvatar({
    super.key,
    required this.appearance,
    this.equippedCosmeticId,
    this.pose = HeroPose.idle,
    this.pixelSize = 1.8,
    this.flipHorizontal = false,
    this.hitFlashColor,
  });

  final HeroAppearance appearance;
  final String? equippedCosmeticId;
  final HeroPose pose;
  final double pixelSize;
  final bool flipHorizontal;
  final Color? hitFlashColor;

  @override
  Widget build(BuildContext context) {
    final composed = HeroPaperDoll.compose(
      appearance,
      equippedCosmeticId: equippedCosmeticId,
      pose: pose,
    );
    return PixelSprite(
      rows: composed.rows,
      palette: composed.palette,
      columns: composed.width,
      pixelSize: pixelSize,
      flipHorizontal: flipHorizontal,
      hitFlashColor: hitFlashColor,
    );
  }
}

/// A ready-to-paint sprite: token rows plus the palette that colours them.
final class ComposedSprite {
  const ComposedSprite({
    required this.width,
    required this.rows,
    required this.palette,
  });

  final int width;
  final List<String> rows;
  final Map<String, Color> palette;
}

/// Paper-doll layer compositor.
///
/// The art lives in `paper_doll/doll_layers.g.dart`, generated by
/// `tool/art/forge/build.py`. Edit the generator, never the generated file.
/// Layer pixels are tokens that stand for a material and a tone level (see
/// [dollTokens]); [buildPalette] turns them into the player's colours.
abstract final class HeroPaperDoll {
  /// Resting poses only use the left part of the canvas; combat poses need
  /// the extra room on the right for the weapon.
  static const int restWidth = 48;
  static const int combatWidth = 64;
  static const int height = 64;

  /// How far the upper body leans forward in the fighting stance.
  static const (int, int) _fightLean = (2, 1);

  /// Composed sprites are reused: the battle stage rebuilds every frame.
  static final Map<(HeroAppearance, String?, HeroPose), ComposedSprite> _cache = {};
  static const int _cacheLimit = 48;

  static int widthFor(HeroPose pose) =>
      pose.isCombatWeaponDrawn ? combatWidth : restWidth;

  /// Builds the token palette for [appearance] and the equipped cosmetic.
  static Map<String, Color> buildPalette(
    HeroAppearance appearance, {
    String? equippedCosmeticId,
  }) {
    final tint = appearance.outfitTint;
    final hair = _fiveTones(appearance.hairColor.ramp);
    final materials = <String, List<Color>>{
      'outline': const [Color(0xFF08070A)],
      'white': const [Color(0xFFF2F4F8)],
      'eye': [
        Color(
          appearance.eyeStyle == EyeStyle.glowing
              ? appearance.eyeColor.glowArgb
              : appearance.eyeColor.argb,
        ),
      ],
      'glow': [_cosmeticColor(equippedCosmeticId)],
      'skin': _fiveTones(appearance.skinTone.ramp),
      'hair': hair,
      'beard': _beardTones(hair, appearance.hairColor),
      'primary': _fiveTones(tint.primary),
      'secondary': _fiveTones(tint.secondary),
      'cloth': _fiveTones(tint.cloth),
      'cape': _fiveTones(tint.cape),
      'accent': _metalTones(Color(tint.accentArgb)),
      'steel': _steel,
      'linen': _linen,
    };
    return {
      for (final MapEntry(key: token, value: (material, level))
          in dollTokens.entries)
        token: materials[material]![level],
    };
  }

  // Materials that do not depend on the player's choices.
  static const _steel = [
    Color(0xFF20232F),
    Color(0xFF3D4454),
    Color(0xFF667084),
    Color(0xFF98A5B3),
    Color(0xFFDFE8EC),
  ];
  static const _linen = [
    Color(0xFF2A2A38),
    Color(0xFF4A4A58),
    Color(0xFF74706F),
    Color(0xFFA59C8C),
    Color(0xFFD2C6AC),
  ];
  static const _auburn = [
    Color(0xFF41180F),
    Color(0xFF6B2A16),
    Color(0xFF964321),
    Color(0xFFC0672F),
    Color(0xFFE29254),
  ];

  /// Expands a 3-tone ramp into 5: a cold deep shadow and a warm top light.
  static List<Color> _fiveTones(ToneRamp ramp) {
    final high = Color(ramp.highlight);
    int lift(double channel) => (channel * 255 * 1.22 + 10).round().clamp(0, 255);
    final lifted = Color.fromARGB(255, lift(high.r), lift(high.g), lift(high.b));
    return [
      Color.lerp(Color(ramp.shadow), const Color(0xFF0C0A18), 0.45)!,
      Color(ramp.shadow),
      Color(ramp.base),
      high,
      Color.lerp(lifted, const Color(0xFFFFF0D2), 0.08)!,
    ];
  }

  /// Metal trims need stronger contrast than cloth.
  static List<Color> _metalTones(Color base) => [
        Color.lerp(base, const Color(0xFF281008), 0.72)!,
        Color.lerp(base, const Color(0xFF461E04), 0.45)!,
        base,
        Color.lerp(base, const Color(0xFFFFE278), 0.5)!,
        Color.lerp(base, const Color(0xFFFFF8D2), 0.75)!,
      ];

  /// Beards of warm hair colours lean to auburn so they stand out.
  static List<Color> _beardTones(List<Color> hair, HairColor color) {
    final warmth = switch (color) {
      HairColor.darkBrown => 0.5,
      HairColor.goldenBlonde => 0.3,
      HairColor.emberRed => 0.15,
      _ => 0.0,
    };
    return [
      for (var i = 0; i < hair.length; i++)
        Color.lerp(hair[i], _auburn[i], warmth)!,
    ];
  }

  static Color _cosmeticColor(String? cosmeticId) {
    if (cosmeticId == null) return const Color(0xFFFFD166);
    if (cosmeticId.contains('crimson') ||
        cosmeticId.contains('blood') ||
        cosmeticId.contains('berserk')) {
      return const Color(0xFFE03C3E);
    }
    if (cosmeticId.contains('arcane') ||
        cosmeticId.contains('lich') ||
        cosmeticId.contains('void')) {
      return const Color(0xFF6CD4FF);
    }
    if (cosmeticId.contains('emerald') || cosmeticId.contains('hydra')) {
      return const Color(0xFF4CE08D);
    }
    return const Color(0xFFFFD166);
  }

  /// Arm pose and weapon layers used by each hero pose.
  static (String arms, String? weapon) _gearFor(HeroPose pose) => switch (pose) {
        HeroPose.idle => ('rest', null),
        HeroPose.flex => ('flex', null),
        HeroPose.attackGreatsword => ('twoHand', 'greatsword'),
        HeroPose.attackStaff => ('staff', 'staff'),
        HeroPose.attackDaggers => ('daggers', 'daggers'),
        HeroPose.attackBow => ('bow', 'bow'),
        HeroPose.attackMartial => ('martial', 'martial'),
        HeroPose.attackHolyBlade => ('twoHand', 'holyBlade'),
        HeroPose.guard => ('shield', 'shield'),
      };

  /// Composites all selected layers from back to front.
  static ComposedSprite compose(
    HeroAppearance appearance, {
    String? equippedCosmeticId,
    HeroPose pose = HeroPose.idle,
  }) {
    final key = (appearance, equippedCosmeticId, pose);
    final cached = _cache[key];
    if (cached != null) return cached;

    final width = widthFor(pose);
    final grid = List.generate(
      height,
      (_) => List<String>.filled(width, '.'),
      growable: false,
    );

    void apply(String layerKey, [(int, int) offset = (0, 0)]) {
      // Some options have no pixels for a slot (e.g. no cape): nothing to do.
      final layer = dollLayers[layerKey];
      if (layer == null) return;
      for (var r = 0; r < layer.rows.length; r++) {
        final y = layer.y + r + offset.$2;
        if (y < 0 || y >= height) continue;
        final row = layer.rows[r];
        for (var c = 0; c < row.length; c++) {
          final x = layer.x + c + offset.$1;
          if (x < 0 || x >= width || row[c] == '.') continue;
          grid[y][x] = row[c];
        }
      }
    }

    final fighting = pose.isCombatWeaponDrawn;
    final stance = fighting ? 'fight' : 'rest';
    final lean = fighting ? _fightLean : (0, 0);
    final (arms, weapon) = _gearFor(pose);
    final torso = appearance.torsoStyle.name;
    final legs = appearance.legsStyle.name;
    final back = appearance.backStyle.name;

    // 1. Behind the body: strapped weapon (unless drawn), cape, far arm.
    if (!fighting) apply('gear.$back');
    apply('cape.$back.$stance', lean);
    apply('armFar.$torso.$arms', lean);
    // 2. Lower body, planted on the ground.
    apply('legs.$legs.$stance');
    apply('boots.${appearance.bootsStyle.name}.$stance');
    if (appearance.legsStyle == LegsStyle.scholarTunic) apply('skirt.$stance');
    // 3. Upper body, weapon and near arm.
    apply('torso.$torso', lean);
    apply('waist.$legs', lean);
    apply('strap.$back', lean);
    if (weapon != null) apply('weapon.$weapon', lean);
    apply('armNear.$torso.$arms', lean);
    if (weapon != null) apply('weaponFront.$weapon', lean);
    apply('collar.$back', lean);
    // 4. Head.
    apply('head', lean);
    apply('eyes.${appearance.eyeStyle.name}', lean);
    apply('beard.${appearance.beardStyle.name}', lean);
    apply('hair.${appearance.hairStyle.name}', lean);
    // 5. Cosmetic sparks.
    if (equippedCosmeticId != null && equippedCosmeticId.isNotEmpty) {
      apply('aura');
    }

    if (_cache.length >= _cacheLimit) _cache.remove(_cache.keys.first);
    return _cache[key] = ComposedSprite(
      width: width,
      rows: [for (final r in grid) r.join()],
      palette: buildPalette(appearance, equippedCosmeticId: equippedCosmeticId),
    );
  }
}

/// Renders the sprite of an Arena NPC, Tournament Champion, Dungeon Boss or
/// Legendary Boss based on its [opponentId].
class OpponentAvatar extends StatelessWidget {
  const OpponentAvatar({
    super.key,
    required this.opponentId,
    this.pose = HeroPose.idle,
    this.pixelSize = 1.25,
    this.flipHorizontal = false,
    this.hitFlashColor,
  });

  final String opponentId;
  final HeroPose pose;
  final double pixelSize;
  final bool flipHorizontal;
  final Color? hitFlashColor;

  @override
  Widget build(BuildContext context) {
    final composed = OpponentSprites.compose(opponentId, pose: pose);
    return PixelSprite(
      rows: composed.rows,
      palette: composed.palette,
      columns: composed.width,
      pixelSize: pixelSize,
      flipHorizontal: flipHorizontal,
      hitFlashColor: hitFlashColor,
    );
  }
}

/// Idle [OpponentAvatar] standing in a fixed-size box, so lists stay aligned
/// although each creature has its own canvas size.
class OpponentPortrait extends StatelessWidget {
  const OpponentPortrait({super.key, required this.opponentId});

  final String opponentId;

  static const Size boxSize = Size(78, 72);

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: boxSize,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomCenter,
        child: OpponentAvatar(opponentId: opponentId, pixelSize: 1.2),
      ),
    );
  }
}

/// How one opponent looks and attacks.
///
/// Opponents either have their own body (a generated creature sprite whose id
/// is the opponent id) or wear a paper-doll [appearance].
final class OpponentLook {
  const OpponentLook({required this.attack, this.appearance});

  /// Drives the attack pose (paper-doll) and the stage VFX.
  final AttackAnimationKind attack;
  final HeroAppearance? appearance;
}

/// Visual catalog of every opponent. To add one: draw it in
/// `tool/art/forge/creatures.py` (or pick an appearance) and add a line here.
abstract final class OpponentSprites {
  static const Map<String, OpponentLook> looks = {
    // Arena, tournaments and dungeons
    'npc_ash_recruit': OpponentLook(
      attack: AttackAnimationKind.greatswordCleave,
      appearance: HeroAppearance(
        skinTone: SkinTone.pale,
        eyeStyle: EyeStyle.focused,
        eyeColor: EyeColor.ashGrey,
        hairStyle: HairStyle.shortCrop,
        hairColor: HairColor.ashenGrey,
        beardStyle: BeardStyle.stubble,
        torsoStyle: TorsoStyle.trainingTunic,
        legsStyle: LegsStyle.trainingPants,
        bootsStyle: BootsStyle.strappedSandals,
        backStyle: BackStyle.tatteredCloak,
        outfitTint: OutfitTint.obsidianShadow,
      ),
    ),
    'npc_shadow_duelist': OpponentLook(
      attack: AttackAnimationKind.daggerShadowFlurry,
      appearance: HeroAppearance(
        skinTone: SkinTone.pale,
        eyeStyle: EyeStyle.glowing,
        eyeColor: EyeColor.emerald,
        hairStyle: HairStyle.hooded,
        hairColor: HairColor.ashenGrey,
        beardStyle: BeardStyle.none,
        torsoStyle: TorsoStyle.crimsonBrigandine,
        legsStyle: LegsStyle.darkBreeches,
        bootsStyle: BootsStyle.shadowBoots,
        backStyle: BackStyle.twinDaggersCloak,
        outfitTint: OutfitTint.obsidianShadow,
      ),
    ),
    'npc_blood_inquisitor': OpponentLook(
      attack: AttackAnimationKind.holyRadiantSmite,
      appearance: HeroAppearance(
        skinTone: SkinTone.pale,
        eyeStyle: EyeStyle.scarredOneEye,
        eyeColor: EyeColor.crimson,
        hairStyle: HairStyle.hooded,
        hairColor: HairColor.silverWhite,
        beardStyle: BeardStyle.goatee,
        torsoStyle: TorsoStyle.arcaneRobes,
        legsStyle: LegsStyle.scholarTunic,
        bootsStyle: BootsStyle.ironSabaton,
        backStyle: BackStyle.paladinWingedMantle,
        outfitTint: OutfitTint.crimsonWar,
      ),
    ),
    'npc_iron_sentinel': OpponentLook(attack: AttackAnimationKind.greatswordCleave),
    'npc_hollow_archmage': OpponentLook(attack: AttackAnimationKind.staffArcaneCast),
    'npc_forge_colossus': OpponentLook(attack: AttackAnimationKind.greatswordCleave),
    'npc_crypt_ghoul': OpponentLook(attack: AttackAnimationKind.daggerShadowFlurry),
    // The eighteen weekly legendary bosses
    'boss_satorion': OpponentLook(attack: AttackAnimationKind.staffArcaneCast),
    'boss_ryomoth': OpponentLook(attack: AttackAnimationKind.daggerShadowFlurry),
    'boss_gonnir': OpponentLook(attack: AttackAnimationKind.holyRadiantSmite),
    'boss_netherion': OpponentLook(attack: AttackAnimationKind.martialKiStrike),
    'boss_meruvor': OpponentLook(attack: AttackAnimationKind.daggerShadowFlurry),
    'boss_kakarion': OpponentLook(attack: AttackAnimationKind.martialKiStrike),
    'boss_toshirion': OpponentLook(attack: AttackAnimationKind.martialKiStrike),
    'boss_aforion': OpponentLook(attack: AttackAnimationKind.staffArcaneCast),
    'boss_vadric': OpponentLook(attack: AttackAnimationKind.greatswordCleave),
    'boss_vegor': OpponentLook(attack: AttackAnimationKind.holyRadiantSmite),
    'boss_naruval': OpponentLook(attack: AttackAnimationKind.primalSongWave),
    'boss_sasukar': OpponentLook(attack: AttackAnimationKind.daggerShadowFlurry),
    'boss_arthorius': OpponentLook(attack: AttackAnimationKind.eldritchRunicSlash),
    'boss_gerric': OpponentLook(attack: AttackAnimationKind.daggerShadowFlurry),
    'boss_kaibaron': OpponentLook(attack: AttackAnimationKind.staffArcaneCast),
    'boss_saurath': OpponentLook(attack: AttackAnimationKind.eldritchRunicSlash),
    'boss_erendir': OpponentLook(attack: AttackAnimationKind.greatswordCleave),
    'boss_reinor': OpponentLook(attack: AttackAnimationKind.martialKiStrike),

    // --- Beasts of the story ----------------------------------------------
    'beast_siegeBoar': OpponentLook(attack: AttackAnimationKind.martialKiStrike),

    // --- People who fight beside the hero ---------------------------------
    'ally_iria': OpponentLook(
      attack: AttackAnimationKind.greatswordCleave,
      appearance: HeroAppearance(
        skinTone: SkinTone.olive,
        eyeStyle: EyeStyle.determined,
        eyeColor: EyeColor.ashGrey,
        hairStyle: HairStyle.shortCrop,
        hairColor: HairColor.darkBrown,
        beardStyle: BeardStyle.none,
        torsoStyle: TorsoStyle.mercenaryArmor,
        legsStyle: LegsStyle.platedGreaves,
        bootsStyle: BootsStyle.ironSabaton,
        backStyle: BackStyle.none,
        outfitTint: OutfitTint.ironAndLeather,
      ),
    ),
    'ally_mirela': OpponentLook(
      attack: AttackAnimationKind.martialKiStrike,
      appearance: HeroAppearance(
        skinTone: SkinTone.warm,
        eyeStyle: EyeStyle.focused,
        eyeColor: EyeColor.amber,
        hairStyle: HairStyle.topknot,
        hairColor: HairColor.ravenBlack,
        beardStyle: BeardStyle.none,
        torsoStyle: TorsoStyle.trainingTunic,
        legsStyle: LegsStyle.darkBreeches,
        bootsStyle: BootsStyle.strappedSandals,
        backStyle: BackStyle.none,
        outfitTint: OutfitTint.forestRanger,
      ),
    ),
  };

  /// Unknown ids fall back to the iron sentinel so a fight never breaks.
  static const String _fallbackId = 'npc_iron_sentinel';

  /// Look of an ally of the story, by the name in the catalog.
  static String allyId(String name) => 'ally_$name';

  static AttackAnimationKind attackKindFor(String id) =>
      (looks[id] ?? looks[_fallbackId]!).attack;

  static final Map<String, ComposedSprite> _creatures = {};

  static ComposedSprite compose(String id, {HeroPose pose = HeroPose.idle}) {
    final known = looks.containsKey(id) ? id : _fallbackId;
    final appearance = looks[known]!.appearance;
    if (appearance != null) return HeroPaperDoll.compose(appearance, pose: pose);

    final key = '$known.${pose.isCombatWeaponDrawn ? 'attack' : 'idle'}';
    return _creatures.putIfAbsent(key, () {
      final sprite = creatureSprites[key]!;
      return ComposedSprite(
        width: sprite.width,
        rows: sprite.rows,
        palette: {
          for (var i = 0; i < sprite.colors.length; i++)
            sprite.tokens[i]: Color(sprite.colors[i]),
        },
      );
    });
  }
}
