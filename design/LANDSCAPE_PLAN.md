# Landscape (16:9) bird puzzles

## Pictures
The app's 10 bird puzzle paintings are portrait 2:3. Each needs a 1920x1080 version.

## Code (needs the original Flutter project)
The app already runs in both orientations. The picture boards take their shape from the grid
(width / height = columns / rows) and centre-crop the painting to fit.

1. `assets/data/wildlife.json`: add a wide picture path to each scene, e.g. `"assetWide": "assets/puzzles/birds_wide/peafowl.jpg"`.
2. `lib/data/models/wildlife.dart`: read `assetWide` into `Scene`.
3. `pubspec.yaml`: list the new asset folder.
4. Use the wide picture when the window is wider than it is tall.
5. Board shape in landscape:
   - `games/classic_jigsaw/jigsaw_game.dart`: swap rows and columns (today `PuzzleGrid.portrait`); board aspect 16/9.
   - `games/tile_swap/swap_game.dart` (tile mode) and `games/missing_pieces/missing_game.dart`: swap the grid; board aspect 16/9.
   - `games/double_trouble/double_game.dart`: two boards sit side by side; check they still fit.
   - `games/tile_swap/swap_game.dart` (rotate mode): tiles must stay square, so the picture is cropped (to 1:1 or 3:2).
6. Test each picture game on a 1920x1080 and a 1080x1920 screen, at every difficulty.

## Questions for Hasti
- Both orientations, or landscape only?
- Which games: jigsaw only, or all the picture puzzles?
- Only these 10 birds, or all 30?
- Who gives me the source project?
