import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/app/providers.dart';
import 'package:gir_puzzle/data/repositories/wildlife_repository.dart';
import 'package:gir_puzzle/games/registry.dart';
import 'package:gir_puzzle/l10n/gen/app_localizations.dart';
import 'package:gir_puzzle/shared/widgets/game_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('every picture is bundled, decodes and has the right shape', (t) async {
    await t.runAsync(() async {
      final data = await const WildlifeRepository().load();
      expect(data.scenes.length, 34);
      expect({for (final s in data.scenes) s.id}.length, 34);
      for (final s in data.scenes) {
        expect(s.wideAsset, isNotNull, reason: s.id);
        for (final (asset, shape) in [(s.asset, 2 / 3), (s.wideAsset!, 16 / 9)]) {
          final bytes = await rootBundle.load(asset);
          final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
          final image = (await codec.getNextFrame()).image;
          if (!asset.endsWith('.webp')) {
            expect(image.width / image.height, closeTo(shape, .01), reason: asset);
          }
          image.dispose();
        }
      }
    });
  });

  for (final size in const [Size(1920, 1080), Size(1080, 1920)]) {
    testWidgets('setup lists all pictures $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'muted': true, 'locale': 'en'});
      final prefs = await SharedPreferences.getInstance();
      final data = (await t.runAsync(() => const WildlifeRepository().load()))!;
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Material(
              child: GameShell(def: gameById(1), wildlife: data, onHome: () {}, onExit: () {}),
            ),
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
          await t.pump(const Duration(milliseconds: 200));
        }
      }
      await settle();
      final l = AppLocalizations.of(t.element(find.byType(GameShell)));
      await t.tap(find.bySemanticsLabel(l.setup).first);
      await settle();
      final last = find.text(data.scenes.last.name.en);
      expect(last, findsOneWidget);
      await t.ensureVisible(last);
      await t.tap(last);
      await t.tap(find.text(l.apply));
      await settle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
