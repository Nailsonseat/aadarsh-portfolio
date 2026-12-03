import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_text.dart';
import '../../widgets/entrance.dart';
import '../project_section.dart';
import 'eng_common.dart';

/// One route of an [EndpointsSection].
class Endpoint {
  const Endpoint({required this.method, required this.path, required this.what});

  /// HTTP method: GET, POST, PUT, PATCH or DELETE.
  final String method;
  final String path;

  /// One line on what it does.
  final String what;

  /// Chip colour by what the method does: read, create, change, delete.
  Color get color => switch (method.toUpperCase()) {
    'POST' => AppColors.aqua,
    'PUT' || 'PATCH' => AppColors.butter,
    'DELETE' => AppColors.salmon,
    _ => AppColors.sky,
  };
}

/// API endpoints (board 36): the routes that matter, with method and one line
/// each. Rows rise 50ms apart. The method chip is coloured by what the method
/// does: read, create, change, delete.
///
/// ```dart
/// EndpointsSection(
///   title: 'API',
///   routes: [
///     Endpoint(method: 'GET', path: '/products', what: 'List products by category'),
///     Endpoint(method: 'POST', path: '/orders', what: 'Place an order'),
///   ],
/// )
/// ```
class EndpointsSection extends ProjectSection {
  const EndpointsSection({super.title, required this.routes});

  final List<Endpoint> routes;

  @override
  String get kind => 'api';

  @override
  List<SectionBlock> blocks(BuildContext context) => [SectionBlock(_EndpointList(routes: routes))];
}

class _EndpointList extends StatelessWidget {
  const _EndpointList({required this.routes});

  final List<Endpoint> routes;

  @override
  Widget build(BuildContext context) => VisibleOnce(
    builder: (context, visible) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        for (var i = 0; i < routes.length; i++)
          engRise(
            play: visible,
            delay: ms(50 * i),
            child: _EndpointRow(endpoint: routes[i]),
          ),
      ],
    ),
  );
}

class _EndpointRow extends StatefulWidget {
  const _EndpointRow({required this.endpoint});

  final Endpoint endpoint;

  @override
  State<_EndpointRow> createState() => _EndpointRowState();
}

class _EndpointRowState extends State<_EndpointRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final endpoint = widget.endpoint;
    final chip = Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: endpoint.color, borderRadius: BorderRadius.circular(8)),
      child: Text(
        endpoint.method.toUpperCase(),
        style: AppText.mono(11, weight: 500, height: 1.3, color: AppColors.ink),
      ),
    );
    final path = Text(endpoint.path, style: AppText.mono(13, color: AppColors.ink, height: 1.4));
    final what = Text(endpoint.what, style: AppText.body(13, color: AppColors.ink2, height: 1.4));
    return Semantics(
      container: true,
      label: '${endpoint.method.toUpperCase()} ${endpoint.path}: ${endpoint.what}',
      child: ExcludeSemantics(
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.hover,
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _hovered ? const Color(0xFFF3F1EC) : AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            // The board keeps the path in a 190px column; on narrow screens the
            // description moves under the path instead.
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth >= 520
                  ? Row(
                      spacing: 12,
                      children: [
                        chip,
                        SizedBox(width: 190, child: path),
                        Expanded(child: what),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        chip,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [path, what],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
