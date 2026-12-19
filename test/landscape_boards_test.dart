import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/app/providers.dart';
import 'package:gir_puzzle/core/difficulty.dart';
import 'package:gir_puzzle/data/repositories/wildlife_repository.dart';
import 'package:gir_puzzle/games/game_def.dart';
import 'package:gir_puzzle/games/registry.dart';
import 'package:gir_puzzle/l10n/gen/app_localizations.dart';
import 'package:gir_puzzle/shared/controllers/game_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Picture games: jigsaw, tile swap, strips, rotate, missing, double.
  for (final id in [1, 2, 3, 4, 5, 7]) {
    for (final level in Difficulty.values) {
      for (final landscape in [true, false]) {
        testWidgets('game $id ${level.name} landscape=$landscape', (t) async {
          final size = landscape ? const Size(1920, 1080) : const Size(1080, 1920);
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          SharedPreferences.setMockInitialValues({'muted': true});
          final prefs = await SharedPreferences.getInstance();
          final data = (await t.runAsync(() => const WildlifeRepository().load()))!;
          final shot = GlobalKey();
          await t.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPrefsProvider.overrideWithValue(prefs),
                gameSessionProvider.overrideWith(GameSession.new),
              ],
              child: MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: RepaintBoundary(
                  key: shot,
                  child: Material(
                    child: gameById(id).builder(
                      GameArgs(
                        difficulty: level,
                        sceneIndex: 0,
                        round: 0,
                        wildlife: data,
                        landscape: landscape,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          for (var i = 0; i < 12; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
            await t.pump(const Duration(milliseconds: 80));
          }
          expect(t.takeException(), isNull);
          // Rotate keeps square tiles, so only the other boards are 16:9.
          final boards = <double>[];
          void walk(RenderObject o) {
            if (o is RenderBox && o.hasSize && o.size.height > 300) {
              boards.add(o.size.width / o.size.height);
            }
            o.visitChildren(walk);
          }
          walk(t.renderObject(find.byKey(shot)));
          final wide16 = boards.any((a) => (a - 16 / 9).abs() < .004 || (a - 16 / 9).abs() < .001);
          if (landscape && id != 4) expect(wide16, isTrue, reason: '$boards');
          if (level == Difficulty.easy && landscape && Platform.environment['SHOTS'] != null) {
            await expectLater(find.byKey(shot), matchesGoldenFile('shots/game$id.png'));
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 5));
        });
      }
    }
  }
}
