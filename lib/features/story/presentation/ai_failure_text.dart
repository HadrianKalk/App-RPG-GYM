import '../../../l10n/l10n.dart';

/// Why the AI did not answer, in words that say what to do about it. [reason]
/// is the technical note saved with the scene.
String aiFailureText(AppLocalizations l10n, String? reason) {
  final note = (reason ?? '').toLowerCase();
  bool has(String pattern) => RegExp(pattern).hasMatch(note);
  if (has(r'http 429|quota|resource_exhausted')) return l10n.aiFailLimit;
  if (has(r'http 40[13]|api key|api_key|missing key')) return l10n.aiFailKey;
  if (has(r'http 5\d\d|timeout|overloaded')) return l10n.aiFailBusy;
  if (has(r'socket|network|failed to fetch|xmlhttp|clientexception|connection|handshake')) {
    return l10n.aiFailNetwork;
  }
  return l10n.aiFailOther;
}
