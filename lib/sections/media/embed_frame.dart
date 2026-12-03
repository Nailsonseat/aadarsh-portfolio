// The iframe itself exists only on the web build. Everywhere else (tests, the
// VM) a labelled box stands in, so nothing here needs a browser to run.
export 'embed_frame_stub.dart' if (dart.library.js_interop) 'embed_frame_web.dart';
