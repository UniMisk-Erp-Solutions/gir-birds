import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/audio/audio_service.dart';
import '../../core/difficulty.dart';
import '../../core/theme/tokens.dart';
import '../../core/utilities/scale.dart';
import '../../engines/object_placement/placement_engine.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/controllers/game_session.dart';
import '../../shared/widgets/ambient.dart';
import '../../shared/widgets/drag_host.dart';
import '../../shared/widgets/board_tray.dart';
import '../../shared/widgets/tray.dart';
import '../common/birds.dart';
import '../game_def.dart';

enum _Zone { woods, meadow, river }

const _scene = 'assets/forest/gir_scene.webp';

const _zoneRect = {
  // Parts of the painted scene: the branches, nest and tree hollow; the rocks
  // and path on the left; the stream and lotus pool on the right.
  _Zone.woods: Rect.fromLTRB(0, 0, 1, .48),
  _Zone.meadow: Rect.fromLTRB(0, .50, .60, 1),
  _Zone.river: Rect.fromLTRB(.48, .62, 1, .96),
};

class _Obj {
  const _Obj(this.id, this.zone, this.center, this.size);
  final String id; // bird id
  final _Zone zone;
  final Offset center; // where the feet go, as fractions of the scene
  final double size; // fraction of board width
}

// Authored in priority order: the first N are used at difficulty N.
const _pool = <_Obj>[
  _Obj('peafowl', _Zone.meadow, Offset(.38, .945), .34),
  _Obj('spotted_owlet', _Zone.woods, Offset(.105, .430), .16),
  _Obj('parakeet', _Zone.woods, Offset(.36, .345), .20),
  _Obj('shoveler', _Zone.river, Offset(.75, .915), .21),
  _Obj('barbet', _Zone.woods, Offset(.46, .166), .17),
  _Obj('serpent_eagle', _Zone.woods, Offset(.68, .380), .22),
  _Obj('spotted_dove', _Zone.woods, Offset(.815, .242), .18),
  _Obj('pitta', _Zone.meadow, Offset(.24, .762), .19),
  _Obj('osprey', _Zone.river, Offset(.73, .768), .24),
  _Obj('eagle_owl', _Zone.meadow, Offset(.28, .578), .22),
];

/// 14 · Build the Gir Forest — put each bird on its perch, ground or
/// water; the finished forest comes alive.
class ForestGame extends ConsumerStatefulWidget {
  const ForestGame(this.args, {super.key});
  final GameArgs args;
  @override
  ConsumerState<ForestGame> createState() => _ForestGameState();
}

class _ForestGameState extends ConsumerState<ForestGame>
    with SingleTickerProviderStateMixin {
  late final List<_Obj> objs;
  late final ObjectPlacementEngine engine;
  late final AnimationController life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();
  final tray = TrayController();
  final boardKey = GlobalKey();
  String? dragging;
  List<_Zone> hint = const [];
  String? zoneNote;
  bool done = false;
  static const aspect = 941 / 1672; // the scene painting, uncropped

  _Obj byId(String id) => objs.firstWhere((o) => o.id == id);

  @override
  void initState() {
    super.initState();
    final n = DifficultyRules.forestObjects(widget.args.difficulty)
        .clamp(1, _pool.length);
    objs = _pool.take(n).toList();
    final spots = [
      for (final o in objs) PlaceSpot(o.id, o.id, o.center, _zoneRect[o.zone]!),
    ];
    final items = [for (final o in objs) PlaceItem(o.id, o.id)];
    final rnd = math.Random(widget.args.seed);
    engine = ObjectPlacementEngine(items: items..shuffle(rnd), spots: spots);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(gameSessionProvider.notifier).setTotal(engine.total);
      }
    });
  }

  @override
  void dispose() {
    life.dispose();
    super.dispose();
  }

  Widget _look(_Obj o) => Image.asset(
    birdAsset(o.id),
    fit: BoxFit.contain,
    alignment: Alignment.bottomCenter,
    filterQuality: FilterQuality.medium,
  );

  String _zoneName(AppLocalizations l, _Zone z) => switch (z) {
    _Zone.woods => l.habWoodland,
    _Zone.meadow => l.habGrassland,
    _Zone.river => l.habWater,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final peeking = ref.watch(gameSessionProvider.select((s) => s.peeking));
    return DragHost(
      child: LayoutBuilder(
        builder: (context, c) {
          final split = TraySplit.of(
            context,
            c,
            frac: .22,
            minH: 105,
            maxH: 340,
          );
          final availH = split.availH;
          var bw = split.availW, bh = bw / aspect;
          if (bh > availH) {
            bh = availH;
            bw = bh * aspect;
          }
          return BoardTray(
            split: split,
            board: Container(
              key: boardKey,
              width: bw,
              height: bh,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(context.s(14)),
                border: Border.all(
                  color: const Color(0xFF3A2A1E),
                  width: context.s(4),
                ),
                boxShadow: GirShadows.soft,
              ),
              clipBehavior: Clip.antiAlias,
              child: AnimatedBuilder(
                animation: life,
                builder: (context, _) {
                  final t = done ? life.value : 0.0;
                  final placed = [
                    for (final e in engine.placed.entries)
                      (byId(e.value), e.key),
                  ]..sort((a, b) => a.$1.center.dy.compareTo(b.$1.center.dy));
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // The painted Gir scene; the game never alters it.
                      Image.asset(
                        _scene,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                      for (final z in hint) _zoneHint(context, z, bw, bh, l),
                      for (final (o, _) in placed) _placed(o, bw, bh, t),
                      if (done) const AmbientLife(leaves: 10, butterflies: 4),
                      if (peeking) _peek(context, bw, bh),
                      if (done)
                        Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            margin: EdgeInsets.only(top: context.s(10)),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.s(16),
                              vertical: context.s(6),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xDDFFF8E9),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              l.forestReady,
                              style: TextStyle(
                                fontSize: context.s(17),
                                fontWeight: FontWeight.w700,
                                color: GirColors.deepForest,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            tray: TrayPanel(
              child: engine.loose.isEmpty
                  ? const TrayDone()
                  : PagedTray(
                      items: [for (final i in engine.loose) i.id],
                      controller: tray,
                      vertical: split.side,
                      rows: split.rows(context, twoRowsFrom: 190),
                      slotBuilder: (ctx, id, slot) {
                        id as String;
                        if (id == dragging) {
                          return const SizedBox.shrink();
                        }
                        final o = byId(id);
                        return DragSource(
                          enabled: dragging == null && !done,
                          sessionBuilder: (ctx) => _session(ctx, o, bw, bh),
                          child: Center(
                            child: SizedBox.square(
                              dimension: slot * .94,
                              child: _look(o),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _zoneHint(
    BuildContext context,
    _Zone z,
    double bw,
    double bh,
    AppLocalizations l,
  ) {
    final r = _zoneRect[z]!;
    return Positioned(
      left: r.left * bw,
      top: r.top * bh,
      width: r.width * bw,
      height: r.height * bh,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x33FFF3C4),
            border: Border.all(color: GirColors.gold, width: 3),
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: EdgeInsets.all(context.s(4)),
              padding: EdgeInsets.symmetric(
                horizontal: context.s(8),
                vertical: context.s(2),
              ),
              decoration: BoxDecoration(
                color: GirColors.gold,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                _zoneName(l, z),
                style: TextStyle(
                  fontSize: context.s(13),
                  fontWeight: FontWeight.w700,
                  color: GirColors.earthDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Hint: faint markers where the loose objects belong.
  Widget _peek(BuildContext context, double bw, double bh) {
    return IgnorePointer(
      child: Stack(
        children: [
          for (final i in engine.loose)
            () {
              final o = byId(i.id);
              final s = o.size * bw;
              return Positioned(
                left: o.center.dx * bw - s / 2,
                top: o.center.dy * bh - s,
                width: s,
                height: s,
                child: Opacity(opacity: .55, child: _look(o)),
              );
            }(),
        ],
      ),
    );
  }

  Widget _placed(_Obj o, double bw, double bh, double t) {
    final s = o.size * bw;
    final bob = done ? math.sin((t + o.center.dx) * math.pi * 2) * 3 : 0.0;
    return Positioned(
      key: ValueKey(o.id),
      left: o.center.dx * bw - s / 2,
      top: o.center.dy * bh - s + bob,
      width: s,
      height: s,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: .6, end: 1),
        duration: GirDurations.slow,
        curve: Curves.elasticOut,
        builder: (context, v, child) => Transform.scale(
          scale: v,
          alignment: Alignment.bottomCenter,
          child: child,
        ),
        child: _look(o),
      ),
    );
  }

  DragSession _session(BuildContext context, _Obj o, double bw, double bh) {
    final audio = ref.read(audioProvider);
    audio.play(Sfx.pickup);
    final size = o.size * bw;
    setState(() {
      dragging = o.id;
      hint = [o.zone];
    });
    return DragSession(
      feedback: _look(o),
      feedbackSize: Size.square(size),
      onDrop: (global) {
        final box = boardKey.currentContext?.findRenderObject() as RenderBox?;
        final back = tray.centerOf(o.id);
        if (box == null) return DropOutcome(settleTo: back);
        final local = box.globalToLocal(global);
        final session = ref.read(gameSessionProvider.notifier);
        final spot = engine.tryPlace(
          o.id,
          Offset(local.dx / bw, local.dy / bh),
        );
        session.addMove();
        if (spot == null) {
          audio.play(Sfx.wrong);
          return DropOutcome(settleTo: back);
        }
        final slotObj = byId(spot.id);
        final target = box.localToGlobal(
          Offset(
            slotObj.center.dx * bw,
            slotObj.center.dy * bh - o.size * bw / 2,
          ),
        );
        return DropOutcome(
          settleTo: target,
          onSettled: () {
            audio.play(Sfx.snap);
            // The peafowl is the only one of these birds with a recording.
            if (o.id == 'peafowl') {
              final sound = widget.args.wildlife.animal(o.id).sound;
              if (sound != null) audio.playAnimal(sound);
            }
            if (!mounted) return;
            setState(() {});
            session.setProgress(engine.progress);
            if (engine.isComplete) {
              setState(() => done = true);
              Future.delayed(const Duration(milliseconds: 2000), () {
                if (mounted) session.complete();
              });
            }
          },
        );
      },
      onEnd: () {
        if (mounted) {
          setState(() {
            dragging = null;
            hint = const [];
          });
        }
      },
    );
  }
}
