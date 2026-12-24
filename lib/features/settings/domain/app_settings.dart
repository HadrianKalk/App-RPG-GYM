import '../../../core/game/story.dart';

/// Display-font family used for titles, numbers and buttons.
/// Body text always uses the readable sans-serif font.
enum AppFontStyle {
  /// Jersey 10 — pixel-art look (default).
  pixel,

  /// Cinzel — the original classic fantasy serif.
  classic,
}

/// User preferences. Immutable; use [copyWith] to change a field.
final class AppSettings {
  const AppSettings({
    this.languageCode,
    this.fontStyle = AppFontStyle.pixel,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.storyIntensity = StoryIntensity.brutal,
    this.geminiApiKey,
    this.geminiModel = defaultGeminiModel,
  });

  static const String defaultGeminiModel = 'gemini-3.1-flash-lite';

  /// Former default and retired models: saved copies of these move to
  /// [defaultGeminiModel].
  static const Set<String> outdatedGeminiModels = {
    'gemini-3.8-flash',
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
  };

  /// `null` = follow the device language; otherwise 'pt' or 'en'.
  final String? languageCode;
  final AppFontStyle fontStyle;
  final bool soundEnabled;
  final bool musicEnabled;

  /// How raw the AI may narrate the story.
  final StoryIntensity storyIntensity;

  /// Optional user-provided Gemini API key (BYOK), stored locally only.
  final String? geminiApiKey;
  final String geminiModel;

  bool get hasGeminiKey => (geminiApiKey ?? '').trim().isNotEmpty;

  AppSettings copyWith({
    String? Function()? languageCode,
    AppFontStyle? fontStyle,
    bool? soundEnabled,
    bool? musicEnabled,
    StoryIntensity? storyIntensity,
    String? Function()? geminiApiKey,
    String? geminiModel,
  }) {
    return AppSettings(
      languageCode: languageCode != null ? languageCode() : this.languageCode,
      fontStyle: fontStyle ?? this.fontStyle,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      storyIntensity: storyIntensity ?? this.storyIntensity,
      geminiApiKey: geminiApiKey != null ? geminiApiKey() : this.geminiApiKey,
      geminiModel: geminiModel ?? this.geminiModel,
    );
  }
}
