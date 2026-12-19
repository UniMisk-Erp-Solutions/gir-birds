import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/app/providers.dart';
import 'package:gir_puzzle/core/kiosk/forced_screen.dart';
import 'package:gir_puzzle/core/kiosk/screen_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (mode, window, turns) in const [
    ('horizontal', Size(1080, 1920), 1),
    ('horizontal', Size(1920, 1080), 0),
    ('auto', Size(1080, 1920), 0),
    ('vertical', Size(1080, 1920), 0),
  ]) {
    testWidgets('$mode on $window turns $turns', (t) async {
      t.view.physicalSize = window;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'screenMode': mode});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      );
      late Size seen;
      var taps = 0;
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (_, child) => ForcedScreen(child: child!),
            home: Builder(
              builder: (c) {
                seen = MediaQuery.sizeOf(c);
                return Material(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: TextButton(onPressed: () => taps++, child: const Text('tap')),
                  ),
                );
              },
            ),
          ),
        ),
      );
      expect(seen, turns == 0 ? window : window.flipped);
      expect(t.widget<RotatedBox>(find.byType(RotatedBox).first).quarterTurns, turns);
      await t.tap(find.text('tap'));
      expect(taps, 1);
      if (turns == 1) {
        // The app's top left corner is now the window's top right.
        expect(t.getCenter(find.text('tap')).dx, greaterThan(window.width / 2));
        container.read(screenFlipProvider.notifier).toggle();
        await t.pump();
        expect(t.getCenter(find.text('tap')).dy, greaterThan(window.height / 2));
        await t.tap(find.text('tap'));
        expect(taps, 2);
      }
    });
  }
}
