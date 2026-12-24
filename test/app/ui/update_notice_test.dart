import 'dart:async';

import 'package:app/app/theme.dart';
import 'package:app/app/ui/update_notice.dart';
import 'package:app/core/update/app_updater.dart';
import 'package:app/core/update/update_providers.dart';
import 'package:app/features/settings/domain/app_settings.dart';
import 'package:app/l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeUpdater implements AppUpdater {
  final found = StreamController<bool>();
  int updates = 0;

  @override
  Stream<bool> get isOutdated => found.stream;

  @override
  void update() => updates++;
}

void main() {
  testWidgets('the notice waits for a newer build, and only the player updates', (tester) async {
    tester.view.physicalSize = const Size(330, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final updater = _FakeUpdater();
    addTearDown(updater.found.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [appUpdaterProvider.overrideWithValue(updater)],
      child: MaterialApp(
        theme: AppTheme.build(AppFontStyle.values.first),
        locale: const Locale('pt'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Column(children: [Spacer(), UpdateNotice()])),
      ),
    ));
    expect(find.byKey(const Key('update_btn')), findsNothing);

    updater.found.add(false);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('update_btn')), findsNothing);

    updater.found.add(true);
    await tester.pump();
    await tester.pump();
    expect(updater.updates, 0);
    await tester.tap(find.byKey(const Key('update_btn')));
    expect(updater.updates, 1);
    expect(tester.takeException(), isNull);
  });
}
