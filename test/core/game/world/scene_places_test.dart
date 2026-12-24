import 'dart:io';

import 'package:app/app/ui/scene_backdrop.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/scene_places.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_map.dart';
import 'package:app/features/story/presentation/scene_stage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every place has its drawings', () {
    for (final place in ScenePlace.values) {
      final name = sceneryOf(place);
      for (final path in [
        for (var i = 0; i < backdropPhases; i++) backdropAsset(name, i),
        backdropPeopleAsset(name),
      ]) {
        expect(File(path).existsSync(), isTrue, reason: '$path: run tool/art/forge/build.py');
      }
    }
  });

  test('every region shows its own street, and any kind of place has a scenery', () {
    for (final region in WorldRegion.values) {
      expect(ScenePlaces.byDefault(region, SceneSetting.street).region, region);
      for (final setting in SceneSetting.values) {
        final place = ScenePlaces.byDefault(region, setting);
        expect(place.fits(region), isTrue);
        expect(place.settings, contains(setting), reason: '${region.name} ${setting.name}');
      }
    }
  });

  test('leads happen in their own region and every boss with a story has a lair', () {
    for (final lead in CampaignCatalog.leads) {
      expect(lead.place.fits(lead.region), isTrue, reason: lead.id);
    }
    for (final boss in CampaignCatalog.bosses.where((b) => b.chapter != null)) {
      expect(ScenePlaces.lairs[boss.id]?.region, WorldMap.regionOf(boss.id));
    }
  });

  group('resolve', () {
    const gate = WorldRegion.obsidianGate;

    test('what the game knows comes before what the narrator says', () {
      expect(
        ScenePlaces.resolve(
          region: gate,
          exact: ScenePlace.enclosure,
          told: ScenePlace.cave,
          named: ScenePlace.lastShiftTavern,
        ),
        ScenePlace.enclosure,
      );
      expect(
        ScenePlaces.resolve(region: gate, told: ScenePlace.cave, named: ScenePlace.garrisonCells),
        ScenePlace.garrisonCells,
      );
    });

    test('places of another region are ignored', () {
      expect(
        ScenePlaces.resolve(
          region: gate,
          told: ScenePlace.bertaInn,
          setting: SceneSetting.tavern,
        ),
        ScenePlace.lastShiftTavern,
      );
    });

    test('the hero stays where they were until somebody says otherwise', () {
      expect(ScenePlaces.resolve(region: gate, before: ScenePlace.garrisonCells),
          ScenePlace.garrisonCells);
      expect(
        ScenePlaces.resolve(
          region: gate,
          before: ScenePlace.garrisonCells,
          setting: SceneSetting.tavern,
        ),
        ScenePlace.lastShiftTavern,
      );
      // Arriving leaves the road behind.
      expect(ScenePlaces.resolve(region: gate, before: ScenePlace.crownRoad),
          ScenePlace.obsidianGate);
    });

    test('the road depends on the way, and allows stops', () {
      ScenePlace on(PathKind road, {ScenePlace? told}) => ScenePlaces.resolve(
            region: gate,
            told: told,
            before: ScenePlace.garrisonCells,
            isTravelling: true,
            road: road,
          );
      expect(on(PathKind.crownRoad), ScenePlace.crownRoad);
      expect(on(PathKind.hiddenTrail), ScenePlace.hiddenTrail);
      expect(on(PathKind.closed), ScenePlace.closedRoad);
      expect(on(PathKind.crownRoad, told: ScenePlace.cave), ScenePlace.cave);
      expect(on(PathKind.crownRoad, told: ScenePlace.obsidianPalace), ScenePlace.crownRoad);
    });
  });
}
