import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/difficulty.dart';
import '../../core/theme/tokens.dart';
import '../../core/utilities/scale.dart';
import '../../data/models/wildlife.dart';
import '../../engines/matching/match_board.dart';
import '../../engines/matching/matching_engine.dart';
import '../../shared/widgets/surfaces.dart';
import '../common/birds.dart';
import '../game_def.dart';

/// Everything a matching game supplies to the shared [MatchBoard].
class MatchSetup {
  MatchSetup({
    required this.engine,
    required this.dragLook,
    required this.targetLook,
    this.targetCols = 2,
    this.targetAspect = 1,
    this.message,
    this.dragScale = .8,
  });
  final MatchingEngine engine;
  final DragLook dragLook;
  final TargetLook targetLook;
  final int targetCols;
  final double targetAspect, dragScale;
  final String? Function(BuildContext, String, String)? message;
}

typedef MatchFactory = MatchSetup Function(GameArgs args);

class MatchGame extends StatefulWidget {
  const MatchGame(this.args, {super.key, required this.factory});
  final GameArgs args;
  final MatchFactory factory;
  @override
  State<MatchGame> createState() => _MatchGameState();
}

class _MatchGameState extends State<MatchGame> {
  late final MatchSetup setup = widget.factory(widget.args);
  @override
  Widget build(BuildContext context) => MatchBoard(
    engine: setup.engine,
    dragLook: setup.dragLook,
    targetLook: setup.targetLook,
    targetCols: setup.targetCols,
    targetAspect: setup.targetAspect,
    message: setup.message,
    dragScale: setup.dragScale,
  );
}

// ---------------------------------------------------------------- helpers

List<T> _pick<T>(List<T> from, int n, math.Random rnd) =>
    (List.of(from)..shuffle(rnd)).take(n).toList();

const _ink = Color(0xFF2B2118);

// ------------------------------------------------------------ 08 Shadow

MatchSetup shadowSetup(GameArgs a) {
  final rnd = math.Random(a.seed);
  final n = DifficultyRules.matchItems(a.difficulty);
  final d = DifficultyRules.matchDistractors(a.difficulty);
  final looks = <String>{};
  final chosen = _pick(
    birds,
    birds.length,
    rnd,
  ).where((b) => looks.add(b.look)).take(n + d).toList();
  final active = chosen.take(n).map((x) => x.id).toList();
  final targets = [for (final c in chosen) c.id]..shuffle(rnd);
  return MatchSetup(
    engine: MatchingEngine(
      draggables: active,
      targets: targets,
      accepts: (x, y) => x == y,
      seed: a.seed,
    ),
    dragLook: (ctx, id, s) => birdPicture(id),
    targetLook: (ctx, id, w, h, placed) {
      final found = placed.isNotEmpty;
      return ParchmentPanel(
        color: found ? const Color(0xFFEAF2D2) : null,
        padding: EdgeInsets.all(ctx.s(6)),
        child: Column(
          children: [
            Expanded(child: birdPicture(id, color: found ? null : _ink)),
            if (found)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  birdById(id).name.of(Localizations.localeOf(ctx)),
                  style: TextStyle(
                    fontSize: ctx.s(15),
                    fontWeight: FontWeight.w700,
                    color: GirColors.earth,
                  ),
                ),
              ),
          ],
        ),
      );
    },
    targetCols: targets.length > 4 ? 3 : 2,
  );
}

// ---------------------------------------------------------- 09 Footprints

/// The birds whose feet are painted in assets/legs.
const legBirds = [
  'barbet',
  'spotted_owlet',
  'peafowl',
  'robin',
  'sandgrouse',
  'jacana',
  'eagle_owl',
  'baya',
  'spotted_dove',
];

/// Extra birds to choose from whose feet look like none of [legBirds].
const _legDecoys = [
  'green_pigeon',
  'parakeet',
  'shoveler',
  'gadwall',
  'serpent_eagle',
  'osprey',
];

/// The bird's picture, or null while there is no painting of it.
Widget? _legBirdPicture(String id) {
  if (id == 'sandgrouse') {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset('assets/legs/sandgrouse_bird.webp'),
        ),
      ),
    );
  }
  return birds.any((b) => b.id == id) ? birdPicture(id) : null;
}

MatchSetup footprintSetup(GameArgs a) {
  final rnd = math.Random(a.seed);
  final n = math.min(DifficultyRules.matchItems(a.difficulty), legBirds.length);
  final owners = _pick(legBirds, n, rnd);
  final decoys = _pick(
    _legDecoys,
    DifficultyRules.matchDistractors(a.difficulty),
    rnd,
  );
  final targets = [...owners, ...decoys]..shuffle(rnd);
  return MatchSetup(
    engine: MatchingEngine(
      draggables: owners,
      targets: targets,
      accepts: (x, y) => x == y,
      seed: a.seed,
    ),
    dragLook: (ctx, id, s) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFF8E9),
        border: Border.all(
          color: GirColors.earth.withValues(alpha: .5),
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(s * .12),
        child: Image.asset(
          'assets/legs/$id.webp',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ),
    ),
    targetLook: (ctx, id, w, h, placed) {
      final picture = _legBirdPicture(id);
      final name = Text(
        _twoLines(birdById(id).name.of(Localizations.localeOf(ctx))),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: ctx.s(picture == null ? 20 : 14),
          height: 1.1,
          fontWeight: FontWeight.w700,
          color: GirColors.earth,
        ),
      );
      return ParchmentPanel(
        color: placed.isNotEmpty ? const Color(0xFFEAF2D2) : null,
        padding: EdgeInsets.all(ctx.s(6)),
        child: picture == null
            ? Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: name),
              )
            : Column(
                children: [
                  Expanded(child: picture),
                  FittedBox(fit: BoxFit.scaleDown, child: name),
                ],
              ),
      );
    },
    targetCols: targets.length > 4 ? 3 : 2,
    message: (ctx, legs, bird) =>
        birdById(bird).name.of(Localizations.localeOf(ctx)),
  );
}

// -------------------------------------------------------------- 10 Home

/// Where a bird sits on its habitat painting, as fractions of the square:
/// horizontal centre, height of its feet, and size.
typedef HomeSpot = ({String bird, double x, double y, double size});

/// The habitats of Find My Home and the birds that live in each.
/// Gujarati and Hindi names NEED REVIEW by a native speaker.
const birdHomes = <({String id, L10nText name, List<HomeSpot> birds})>[
  (
    id: 'neem',
    name: L10nText('Neem Tree Hollow', 'લીમડાની બખોલ', 'नीम का कोटर'),
    birds: [
      (bird: 'spotted_owlet', x: 0.48, y: 0.66, size: 0.4),
      (bird: 'parakeet', x: 0.67, y: 0.87, size: 0.44),
    ],
  ),
  (
    id: 'grassland',
    name: L10nText(
      'Grassland Rock',
      'ઘાસનાં મેદાનનો ખડક',
      'घास के मैदान की चट्टान',
    ),
    birds: [(bird: 'serpent_eagle', x: 0.47, y: 0.7, size: 0.48)],
  ),
  (
    id: 'forest',
    name: L10nText('Monsoon Forest', 'ચોમાસાનું જંગલ', 'मानसून का जंगल'),
    birds: [
      (bird: 'peafowl', x: 0.34, y: 0.9, size: 0.56),
      (bird: 'pitta', x: 0.74, y: 0.88, size: 0.3),
    ],
  ),
  (
    id: 'marsh',
    name: L10nText('Lotus Marsh', 'કમળ તળાવ', 'कमल ताल'),
    birds: [
      (bird: 'shoveler', x: 0.32, y: 0.9, size: 0.4),
      (bird: 'gadwall', x: 0.7, y: 0.74, size: 0.38),
    ],
  ),
  (
    id: 'palash',
    name: L10nText('Palash Tree Nest', 'ખાખરાનો માળો', 'पलाश का घोंसला'),
    birds: [(bird: 'spotted_dove', x: 0.48, y: 0.65, size: 0.44)],
  ),
  (
    id: 'waterhole',
    name: L10nText(
      'Scrubland Waterhole',
      'સૂકા વનનો પાણીનો ખાડો',
      'सूखे जंगल का जलकुंड',
    ),
    birds: [(bird: 'sunbird', x: 0.46, y: 0.84, size: 0.4)],
  ),
  (
    id: 'stream',
    name: L10nText('Forest Stream', 'જંગલનું ઝરણું', 'जंगल की धारा'),
    birds: [(bird: 'osprey', x: 0.46, y: 0.63, size: 0.42)],
  ),
  (
    id: 'banyan',
    name: L10nText('Banyan Fig Branch', 'વડની ડાળ', 'बरगद की डाल'),
    birds: [
      (bird: 'barbet', x: 0.37, y: 0.42, size: 0.3),
      (bird: 'green_pigeon', x: 0.68, y: 0.4, size: 0.34),
    ],
  ),
  (
    id: 'cliff',
    name: L10nText('Moonlit Cliff', 'ચાંદની રાતની ભેખડ', 'चाँदनी में चट्टान'),
    birds: [(bird: 'eagle_owl', x: 0.38, y: 0.58, size: 0.44)],
  ),
];

Widget _homeBird(String id) => Image.asset(
  'assets/home/$id.webp',
  fit: BoxFit.contain,
  alignment: Alignment.bottomCenter,
  filterQuality: FilterQuality.medium,
);

MatchSetup homeSetup(GameArgs a) {
  final rnd = math.Random(a.seed);
  final hc = switch (a.difficulty) {
    Difficulty.beginner || Difficulty.easy => 3,
    Difficulty.medium || Difficulty.advanced => 4,
    Difficulty.expert => 5,
  };
  final homes = _pick(birdHomes, hc, rnd);
  // One resident from every habitat first, so none is left empty; second
  // residents then fill the round up to its size.
  final residents = [for (final h in homes) List.of(h.birds)..shuffle(rnd)];
  final birds = <String>[
    for (final r in residents) r.first.bird,
    ...([for (final r in residents) ...r.skip(1).map((s) => s.bird)]
          ..shuffle(rnd))
        .take(math.max(0, DifficultyRules.matchItems(a.difficulty) - hc)),
  ];
  final homeOf = {
    for (final h in birdHomes)
      for (final s in h.birds) s.bird: h.id,
  };
  return MatchSetup(
    engine: MatchingEngine(
      draggables: birds,
      targets: [for (final h in homes) h.id],
      accepts: (bird, home) => homeOf[bird] == home,
      seed: a.seed,
    ),
    dragLook: (ctx, id, s) => _homeBird(id),
    targetLook: (ctx, id, w, h, placed) {
      final home = birdHomes.firstWhere((x) => x.id == id);
      final side = math.min(w, h);
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ctx.s(GirRadii.md)),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/home/$id.webp',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                for (final s in home.birds)
                  if (placed.contains(s.bird))
                    Positioned(
                      left: (s.x - s.size / 2) * side,
                      top: (s.y - s.size) * side,
                      width: s.size * side,
                      height: s.size * side,
                      child: _homeBird(s.bird),
                    ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: EdgeInsets.all(ctx.s(6)),
                    padding: EdgeInsets.symmetric(
                      horizontal: ctx.s(10),
                      vertical: ctx.s(3),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xE6FFF8E9),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        home.name.of(Localizations.localeOf(ctx)),
                        style: TextStyle(
                          fontSize: ctx.s(14),
                          fontWeight: FontWeight.w700,
                          color: GirColors.earth,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
    targetAspect: 1.0,
  );
}

// ---------------------------------------------------------- 12 Feeding

/// The birds of Feeding Time, each with the one food it is paired with.
/// Gujarati and Hindi names NEED REVIEW by a native speaker.
const feedingBirds = [
  (
    id: 'serpent_eagle',
    food: 'snake',
    name: L10nText(
      'Crested Serpent Eagle',
      'ચોટલીયો સાપમાર',
      'कलगीदार सर्प चील',
    ),
  ),
  (id: 'osprey', food: 'fish', name: L10nText('Osprey', 'માછીમાર', 'मछलीमार')),
  (
    id: 'eagle_owl',
    food: 'rat',
    name: L10nText('Indian Eagle-Owl', 'ઘુવડ', 'घुग्घू'),
  ),
  (
    id: 'sunbird',
    food: 'flower',
    name: L10nText('Purple Sunbird', 'શક્કરખોરો', 'शकरखोरा'),
  ),
  (
    id: 'green_pigeon',
    food: 'figs',
    name: L10nText('Green Pigeon', 'હરિયાળ', 'हरियल'),
  ),
];

/// Picture of a feeding-game bird or food.
Widget feedingPicture(String id) => Image.asset(
  'assets/feeding/$id.webp',
  fit: BoxFit.contain,
  filterQuality: FilterQuality.medium,
);

MatchSetup feedingSetup(GameArgs a) {
  final rnd = math.Random(a.seed);
  final count = switch (a.difficulty) {
    Difficulty.beginner => 3,
    Difficulty.easy || Difficulty.medium => 4,
    _ => 5,
  };
  final all = List.of(feedingBirds)..shuffle(rnd);
  final birds = all.take(count).toList();
  final feed = {for (final b in birds) b.food: b.id};
  // Wrong foods belong to birds that are not in this round.
  final decoys = all
      .skip(count)
      .take(DifficultyRules.matchDistractors(a.difficulty))
      .map((b) => b.food);
  return MatchSetup(
    engine: MatchingEngine(
      draggables: [...feed.keys, ...decoys],
      required: feed.keys.toSet(),
      targets: [for (final b in birds) b.id],
      accepts: (food, bird) => feed[food] == bird,
      seed: a.seed,
    ),
    dragLook: (ctx, id, s) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFF8E9),
        border: Border.all(color: GirColors.leaf, width: 2.5),
      ),
      child: Padding(
        padding: EdgeInsets.all(s * .08),
        child: feedingPicture(id),
      ),
    ),
    targetLook: (ctx, id, w, h, placed) {
      final bird = feedingBirds.firstWhere((b) => b.id == id);
      return ParchmentPanel(
        padding: EdgeInsets.all(ctx.s(6)),
        child: Column(
          children: [
            Expanded(child: feedingPicture(id)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                bird.name.of(Localizations.localeOf(ctx)),
                style: TextStyle(
                  fontSize: ctx.s(15),
                  fontWeight: FontWeight.w700,
                  color: GirColors.earth,
                ),
              ),
            ),
            SizedBox(
              height: ctx.s(30),
              child: Wrap(
                spacing: 3,
                alignment: WrapAlignment.center,
                children: [
                  for (final f in placed)
                    SizedBox.square(
                      dimension: ctx.s(28),
                      child: feedingPicture(f),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
    targetAspect: .82,
    targetCols: birds.length > 4 ? 3 : 2,
  );
}

// --------------------------------------------------------------- 13 Name

/// Breaks a long name at the space nearest its middle, never inside a word.
String _twoLines(String name) {
  if (name.length <= 10) return name;
  final spaces = [
    for (var i = 0; i < name.length; i++)
      if (name[i] == ' ') i,
  ];
  if (spaces.isEmpty) return name;
  final mid = name.length / 2;
  final at = spaces.reduce(
    (x, y) => (x - mid).abs() <= (y - mid).abs() ? x : y,
  );
  return '${name.substring(0, at)}\n${name.substring(at + 1)}';
}

MatchSetup nameSetup(GameArgs a) {
  final rnd = math.Random(a.seed);
  final n = DifficultyRules.matchItems(a.difficulty);
  final d = DifficultyRules.matchDistractors(a.difficulty);
  final chosen = _pick(birds, n + d, rnd);
  final named = chosen.take(n).map((x) => x.id).toList();
  final targets = [for (final c in chosen) c.id]..shuffle(rnd);
  return MatchSetup(
    engine: MatchingEngine(
      draggables: named,
      targets: targets,
      accepts: (x, y) => x == y,
      seed: a.seed,
    ),
    dragLook: (ctx, id, s) {
      final locale = Localizations.localeOf(ctx);
      return Center(
        child: Container(
          width: s,
          height: s * .62,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: s * .06),
          decoration: BoxDecoration(
            color: GirColors.gold,
            borderRadius: BorderRadius.circular(s * .2),
            border: Border.all(color: Colors.white54, width: 2),
            boxShadow: GirShadows.soft,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _twoLines(birdById(id).name.of(locale)),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: s * .19,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: GirColors.earthDark,
              ),
            ),
          ),
        ),
      );
    },
    targetLook: (ctx, id, w, h, placed) {
      final locale = Localizations.localeOf(ctx);
      final an = birdById(id);
      final ok = placed.isNotEmpty;
      return ParchmentPanel(
        color: ok ? const Color(0xFFEAF2D2) : null,
        padding: EdgeInsets.all(ctx.s(6)),
        child: Column(
          children: [
            Expanded(child: birdPicture(id)),
            SizedBox(
              height: ctx.s(26),
              child: ok
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        an.name.of(locale),
                        style: TextStyle(
                          fontSize: ctx.s(16),
                          fontWeight: FontWeight.w700,
                          color: GirColors.deepForest,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      );
    },
    targetCols: targets.length > 4 ? 3 : 2,
    targetAspect: .95,
  );
}
