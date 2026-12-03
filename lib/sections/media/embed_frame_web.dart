import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

final Set<String> _registered = <String>{};

/// The embedded page as an iframe platform view. One view type per address;
/// the iframe is only created once the widget is built, which the section does
/// after the visitor presses "Load it here".
Widget buildEmbedFrame(BuildContext context, String url, String title) {
  final viewType = 'section-embed-$url';
  if (_registered.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final frame = web.HTMLIFrameElement()
        ..src = url
        ..title = title
        ..allow = 'fullscreen'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
      return frame;
    });
  }
  return HtmlElementView(viewType: viewType);
}
