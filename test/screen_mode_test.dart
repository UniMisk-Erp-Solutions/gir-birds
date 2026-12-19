import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/app/providers.dart';
import 'package:gir_puzzle/core/kiosk/screen_mode.dart';
import 'package:gir_puzzle/features/settings/settings_sheet.dart';
import 'package:gir_puzzle/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the choice is saved and read back', () async {
    SharedPreferences.setMockInitialValues({'screenMode': 'nonsense'});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer container() => ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    final first = container();
    expect(first.read(screenModeProvider), ScreenMode.auto);
    first.read(screenModeProvider.notifier).set(ScreenMode.horizontal);
    expect(container().read(screenModeProvider), ScreenMode.horizontal);
    expect(ScreenMode.horizontal.orientations, [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  });

  for (final size in const [Size(1080, 1920), Size(1920, 1080), Size(390, 844), Size(844, 390)]) {
    for (final language in ['gu', 'en', 'hi']) {
      testWidgets('settings fit $size $language', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        SharedPreferences.setMockInitialValues({'locale': language});
        final prefs = await SharedPreferences.getInstance();
        await t.pumpWidget(
          ProviderScope(
            overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              // The app has its own Cupertino fallback for gu and hi.
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (c) => Material(
                  child: TextButton(
                    onPressed: () => showSettingsSheet(c),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull);
        expect(find.text(ScreenMode.vertical.label(language)), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
