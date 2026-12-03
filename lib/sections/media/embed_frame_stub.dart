import 'package:flutter/widgets.dart';

import '../media_placeholder.dart';

/// Stand-in for the embedded page on platforms without iframes.
Widget buildEmbedFrame(BuildContext context, String url, String title) => MediaPlaceholder(label: '$title\n$url');
