import 'dart:ui' show PointerDeviceKind;

/// Pointers that may drag a slide deck or gallery. Flutter leaves the mouse
/// out by default; on the desktop site dragging with it should work too.
const Set<PointerDeviceKind> kMediaDragDevices = {
  PointerDeviceKind.touch,
  PointerDeviceKind.mouse,
  PointerDeviceKind.stylus,
  PointerDeviceKind.trackpad,
};
