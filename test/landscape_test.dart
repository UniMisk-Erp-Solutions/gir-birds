import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gir_puzzle/core/difficulty.dart';
import 'package:gir_puzzle/data/repositories/wildlife_repository.dart';
import 'package:gir_puzzle/games/game_def.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bird scene has a bundled 16:9 picture', () async {
    final data = await const WildlifeRepository().load();
    expect(data.scenes.length, 10);
    for (final s in data.scenes) {
      expect(s.wideAsset, isNotNull, reason: s.id);
      await rootBundle.load(s.wideAsset!);
    }
  });

  test('wide pictures are used only when the round is landscape', () async {
    final data = await const WildlifeRepository().load();
    GameArgs args(bool landscape) => GameArgs(
      difficulty: Difficulty.easy,
      sceneIndex: 0,
      round: 0,
      wildlife: data,
      landscape: landscape,
    );
    expect(args(true).picture, data.scenes.first.wideAsset);
    expect(args(false).picture, data.scenes.first.asset);
  });
}
