import 'package:flutter/widgets.dart';

import '../../theme/app_motion.dart';
import '../../widgets/entrance.dart';

/// Rise 16px and fade in, 600ms: the `.rise` of the Story board. Plays when
/// [visible] turns true, after [delay].
Widget riseIn(bool visible, Widget child, {Duration delay = Duration.zero}) =>
    Entrance.rise(play: visible, delay: delay, distance: 16, child: child);

/// Scale up from 60% with a spring and fade in, 600ms: the `.pop` of the Story
/// board. Plays when [visible] turns true, after [delay].
Widget popIn(bool visible, Widget child, {Duration delay = Duration.zero}) => Entrance(
  play: visible,
  delay: delay,
  curve: AppMotion.spring,
  builder: (context, t, child) => Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Transform.scale(scale: .6 + .4 * t, child: child),
  ),
  child: child,
);

/// [step] milliseconds per item, for staggered entrances.
Duration stagger(int index, int step) => Duration(milliseconds: index * step);
