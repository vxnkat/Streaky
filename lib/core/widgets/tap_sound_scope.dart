import 'package:flutter/widgets.dart';
import 'package:streak/services/ui_sounds.dart';

/// Plays a soft menu tick for every quick tap anywhere in the app.
class TapSoundScope extends StatefulWidget {
  const TapSoundScope({super.key, required this.child});

  final Widget child;

  @override
  State<TapSoundScope> createState() => _TapSoundScopeState();
}

class _TapSoundScopeState extends State<TapSoundScope> {
  Offset? _down;
  DateTime? _at;

  static const _slop = 14.0;
  static const _longest = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) {
          _down = event.position;
          _at = DateTime.now();
        },
        onPointerUp: (event) {
          final down = _down;
          final at = _at;
          _down = null;
          _at = null;
          if (down == null || at == null) return;
          if ((event.position - down).distance > _slop) return;
          if (DateTime.now().difference(at) > _longest) return;
          UiSounds.play(UiSound.tap, volume: 0.35);
        },
        onPointerCancel: (_) {
          _down = null;
          _at = null;
        },
        child: widget.child,
      );
}

/// Menu "select" when a page opens, "back" when one closes.
class UiSoundObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null && route is PageRoute) {
      UiSounds.play(UiSound.select, volume: 0.45);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) UiSounds.play(UiSound.back, volume: 0.4);
  }
}
