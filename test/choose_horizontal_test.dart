import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/app/app.dart';
import 'package:gir_puzzle/app/providers.dart';
import 'package:gir_puzzle/core/constants/kiosk_constants.dart';
import 'package:gir_puzzle/features/welcome/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Vertical to Horizontal in Settings turns the screen', (t) async {
    for (final name in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers.global/events',
    ]) {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(name), (_) async => null);
    }
    t.view.physicalSize = const Size(1080, 1920);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'muted': true, 'locale': 'en', 'screenMode': 'vertical'});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
        child: const GirPuzzleApp(),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
        await t.pump(const Duration(milliseconds: 150));
      }
    }
    Size size() => MediaQuery.sizeOf(t.element(find.byType(WelcomeScreen)));
    await settle();
    expect(size().height, greaterThan(size().width));
    await t.tap(find.byIcon(Icons.settings_rounded).first);
    await settle();
    await t.ensureVisible(find.text('Horizontal'));
    await t.tap(find.text('Horizontal'));
    await settle();
    for (final digit in KioskDefaults.settingsPin.split('')) {
      await t.tap(find.text(digit).last);
      await t.pump(const Duration(milliseconds: 100));
    }
    await settle();
    expect(prefs.getString('screenMode'), 'horizontal');
    expect(size().width, greaterThan(size().height));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 120));
  });
}
