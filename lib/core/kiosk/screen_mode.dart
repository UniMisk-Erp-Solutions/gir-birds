import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// Which way the app is shown. [auto] follows the device.
enum ScreenMode {
  auto([]),
  vertical([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]),
  horizontal([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  const ScreenMode(this.orientations);
  final List<DeviceOrientation> orientations;

  String label(String language) => switch (language) {
    'gu' => const ['ઓટો', 'ઊભું', 'આડું'][index],
    'hi' => const ['ऑटो', 'खड़ा', 'आड़ा'][index],
    _ => const ['Auto', 'Vertical', 'Horizontal'][index],
  };

  static String title(String language) => switch (language) {
    'gu' => 'સ્ક્રીન દિશા',
    'hi' => 'स्क्रीन दिशा',
    _ => 'Screen direction',
  };
}

/// Persisted screen direction.
class ScreenModeNotifier extends Notifier<ScreenMode> {
  static const key = 'screenMode';
  @override
  ScreenMode build() {
    final saved = ref.read(sharedPrefsProvider).getString(key);
    return ScreenMode.values.asNameMap()[saved] ?? ScreenMode.auto;
  }

  void set(ScreenMode mode) {
    state = mode;
    ref.read(sharedPrefsProvider).setString(key, mode.name);
  }
}

final screenModeProvider = NotifierProvider<ScreenModeNotifier, ScreenMode>(
  ScreenModeNotifier.new,
);

/// Which side is up when the app turns its own picture (see ForcedScreen).
class ScreenFlipNotifier extends Notifier<bool> {
  static const key = 'screenFlip';
  @override
  bool build() => ref.read(sharedPrefsProvider).getBool(key) ?? false;

  void toggle() {
    state = !state;
    ref.read(sharedPrefsProvider).setBool(key, state);
  }
}

final screenFlipProvider = NotifierProvider<ScreenFlipNotifier, bool>(
  ScreenFlipNotifier.new,
);
