import 'package:app/core/audio/wav_synth.dart';
import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/presentation/story_sounds.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a scene plays what matters most in it', () {
    final scene = StorySceneResponse(
      narration: '',
      locationName: '',
      triggerType: StoryTriggerType.values.first,
      choices: const [],
    );
    const relic = RelicGained(Relic.siegeTusk);
    const wound = WoundTaken(Attribute.strength);
    expect(sceneSound(scene, const []), GameSfx.pageTurn);
    expect(sceneSound(scene, const [relic]), GameSfx.relic);
    expect(sceneSound(scene, const [relic, wound]), GameSfx.loss);
  });
}
