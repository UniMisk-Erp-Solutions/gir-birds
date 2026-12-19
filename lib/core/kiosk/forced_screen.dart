import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'screen_mode.dart';

/// Some kiosk screens ignore the direction an app asks for. When Horizontal is
/// chosen and the window is still upright, the app turns its own picture.
class ForcedScreen extends ConsumerWidget {
  const ForcedScreen({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = MediaQuery.of(context);
    final turn =
        ref.watch(screenModeProvider) == ScreenMode.horizontal &&
        media.size.height > media.size.width;
    final turns = !turn ? 0 : (ref.watch(screenFlipProvider) ? 3 : 1);
    EdgeInsets turned(EdgeInsets e) => switch (turns) {
      1 => EdgeInsets.fromLTRB(e.top, e.right, e.bottom, e.left),
      3 => EdgeInsets.fromLTRB(e.bottom, e.left, e.top, e.right),
      _ => e,
    };
    // Always the same widgets, so switching never restarts the app.
    return RotatedBox(
      quarterTurns: turns,
      child: MediaQuery(
        data: media.copyWith(
          size: turn ? media.size.flipped : media.size,
          padding: turned(media.padding),
          viewPadding: turned(media.viewPadding),
          viewInsets: turned(media.viewInsets),
        ),
        child: child,
      ),
    );
  }
}
