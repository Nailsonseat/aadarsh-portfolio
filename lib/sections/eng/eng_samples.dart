import 'package:flutter/widgets.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/shapes.dart';
import '../project_section.dart';
import '../section_sample.dart';
import 'changelog_section.dart';
import 'code_section.dart';
import 'diagram_section.dart';
import 'endpoints_section.dart';
import 'features_section.dart';
import 'links_section.dart';
import 'roles_section.dart';
import 'schema_section.dart';
import 'stack_section.dart';
import 'tabs_section.dart';
import 'terminal_section.dart';

/// The Engineering board's sections (design/03-sections/CompEng, 33 to 43)
/// with their sample content. Each one is shown in the colours of the project
/// the board borrows it from.
List<SectionSample> engSamples() => [
  const SectionSample(
    number: 33,
    name: 'Code',
    className: 'CodeSection',
    palette: _vaulto,
    section: CodeSection(
      files: [
        CodeFile(
          name: 'vault.dart',
          code:
              'final key = await rsa.decrypt(wrappedKey);\n'
              'final aes = AesGcm.with256bits();\n'
              'final secret = await aes.decrypt(\n'
              '  box, secretKey: SecretKey(key),\n'
              ');',
        ),
        CodeFile(
          name: 'encrypt.dart',
          code:
              'final box = await aes.encrypt(\n'
              '  utf8.encode(password),\n'
              '  secretKey: SecretKey(key),\n'
              ');\n'
              'await store.put(id, box);',
        ),
      ],
    ),
  ),
  const SectionSample(
    number: 34,
    name: 'Architecture',
    className: 'DiagramSection',
    palette: _fossOverflow,
    section: DiagramSection(
      nodes: [
        DiagramNode(kind: 'client', name: 'Flutter app', detail: 'Riverpod', color: AppColors.sky),
        DiagramNode(kind: 'api', name: 'Node.js', detail: 'Express', color: AppColors.aqua),
        DiagramNode(
          kind: 'data',
          name: 'MongoDB',
          detail: '[cluster]',
          color: AppColors.butter,
          shape: DiagramShape.store,
        ),
      ],
      links: [
        DiagramLink(label: 'REST', color: Color(0xFF4075E6)),
        DiagramLink(label: 'query', color: AppColors.mint),
      ],
      note: 'Auth: [provider] | sits beside the API',
    ),
  ),
  const SectionSample(
    number: 35,
    name: 'Tech stack',
    className: 'StackSection',
    palette: _acharyaSetu,
    section: StackSection(
      items: [
        StackItem(name: 'Flutter', role: 'Cross-platform app UI', color: Color(0xFFB388FF), shape: ShapeKind.circle),
        StackItem(name: 'Dart', role: 'App logic', color: Color(0xFFEBDDFF), shape: ShapeKind.tile),
        StackItem(name: 'Firestore', role: 'Real-time data', color: Color(0xFFFFB800), shape: ShapeKind.quarter),
        StackItem(name: 'Firebase Hosting', role: 'Web build', color: AppColors.butter, shape: ShapeKind.half),
      ],
    ),
  ),
  const SectionSample(
    number: 36,
    name: 'API endpoints',
    className: 'EndpointsSection',
    palette: _groceryMandi,
    section: EndpointsSection(
      routes: [
        Endpoint(method: 'GET', path: '/products', what: 'List products by category'),
        Endpoint(method: 'POST', path: '/cart/items', what: 'Add an item to the cart'),
        Endpoint(method: 'POST', path: '/orders', what: 'Place an order'),
        Endpoint(method: 'PATCH', path: '/products/:id', what: 'Seller updates stock'),
        Endpoint(method: 'DELETE', path: '/products/:id', what: 'Admin removes a listing'),
      ],
    ),
  ),
  const SectionSample(
    number: 37,
    name: 'Data model',
    className: 'SchemaSection',
    palette: _groceryMandi,
    section: SchemaSection(
      tables: [
        SchemaTable(
          name: 'users',
          color: AppColors.aqua,
          fields: [SchemaField('id', 'uuid', key: true), SchemaField('name', 'text'), SchemaField('role', 'enum')],
        ),
        SchemaTable(
          name: 'orders',
          color: AppColors.butter,
          fields: [SchemaField('id', 'uuid', key: true), SchemaField('user_id', 'fk'), SchemaField('total', 'int')],
        ),
        SchemaTable(
          name: 'products',
          color: AppColors.blush,
          fields: [SchemaField('id', 'uuid', key: true), SchemaField('seller_id', 'fk'), SchemaField('price', 'int')],
        ),
      ],
      links: ['1:n', 'n:m'],
    ),
  ),
  const SectionSample(
    number: 38,
    name: 'Terminal',
    className: 'TerminalSection',
    palette: _shellAi,
    section: TerminalSection(
      command: 'python train.py --epochs 10',
      lines: [
        TerminalLine('epoch 10/10 | loss [x] | val_acc [x]'),
        TerminalLine('saved model to ./model.pkl'),
        TerminalLine('done in [time]', highlight: true),
      ],
    ),
  ),
  const SectionSample(
    number: 39,
    name: 'Features',
    className: 'FeaturesSection',
    palette: _vaulto,
    section: FeaturesSection(
      items: [
        FeatureItem(title: 'RSA-wrapped keys', text: '[One line]', color: Color(0xFF212121)),
        FeatureItem(title: 'Symmetric data encryption', text: '[One line]', color: Color(0xFF9E9E9E)),
        FeatureItem(title: 'Cards and notes', text: '[One line]', color: Color(0xFFE0E0E0)),
        FeatureItem(title: '[Feature]', text: '[One line]', color: Color(0xFF212121)),
      ],
    ),
  ),
  const SectionSample(
    number: 40,
    name: 'Roles and permissions',
    className: 'RolesSection',
    palette: _groceryMandi,
    section: RolesSection(
      roles: [
        RoleColumn(name: 'Admin', color: AppColors.aqua),
        RoleColumn(name: 'Seller', color: AppColors.butter),
        RoleColumn(name: 'Buyer', color: AppColors.sky),
      ],
      actions: [
        RoleAction('Browse products', [true, true, true]),
        RoleAction('List products', [false, true, false]),
        RoleAction('Place orders', [false, false, true]),
        RoleAction('See all statistics', [true, false, false]),
      ],
    ),
  ),
  const SectionSample(
    number: 41,
    name: 'Links and repo',
    className: 'LinksSection',
    palette: _groceryMandi,
    section: LinksSection(
      links: [
        ProjectLink.repo(title: '[repo-name]', url: '', detail: '[lang] | [stars]'),
        ProjectLink(label: 'Live demo', title: 'Try it ↗', url: '', detail: '[url]', color: AppColors.aqua),
        ProjectLink(
          label: 'Play Store',
          title: 'Get the app ↗',
          url: '',
          detail: '[installs]',
          color: AppColors.butter,
        ),
      ],
    ),
  ),
  const SectionSample(
    number: 42,
    name: 'Version changes',
    className: 'ChangelogSection',
    palette: _trance,
    section: ChangelogSection(
      from: 'v1',
      to: 'v2',
      entries: [
        ChangelogEntry(ChangeKind.added, "[What's new]"),
        ChangelogEntry(ChangeKind.changed, '[What changed and why]'),
        ChangelogEntry(ChangeKind.removed, '[What you cut]'),
      ],
    ),
  ),
  const SectionSample(
    number: 43,
    name: 'Tabs',
    className: 'TabsSection(children)',
    palette: _groceryMandi,
    section: TabsSection(
      tabs: [
        TabEntry(
          label: 'Admin',
          soft: AppColors.aqua,
          sections: [_TabPanelSample('Admin', 'See every order and sales statistic, and approve new sellers.')],
        ),
        TabEntry(
          label: 'Seller',
          soft: AppColors.butter,
          sections: [_TabPanelSample('Seller', 'List products, set prices and stock, and track their own orders.')],
        ),
        TabEntry(
          label: 'Buyer',
          soft: AppColors.sky,
          sections: [_TabPanelSample('Buyer', 'Browse, fill a cart, pay and follow delivery.')],
        ),
      ],
    ),
  ),
];

// The projects whose colours the board borrows.
const ProjectPalette _vaulto = ProjectPalette(soft: Color(0xFFE0E0E0), strong: Color(0xFF212121));
const ProjectPalette _fossOverflow = ProjectPalette(soft: Color(0xFFC3DBF7), strong: Color(0xFF4075E6));
const ProjectPalette _acharyaSetu = ProjectPalette(soft: Color(0xFFEBDDFF), strong: Color(0xFFB388FF));
const ProjectPalette _groceryMandi = ProjectPalette(soft: Color(0xFF9EFFDD), strong: Color(0xFF00C781));
const ProjectPalette _shellAi = ProjectPalette(soft: Color(0xFFFFE98C), strong: Color(0xFFFF584F));
const ProjectPalette _trance = ProjectPalette(soft: Color(0xFFBDBEFF), strong: Color(0xFF5C5FFA));

/// A stand-in for whatever section sits in a tab: a wide tile in the tab's
/// colour next to a card, as the board draws it. The other families' sections
/// are built separately, so the sample does not depend on them.
class _TabPanelSample extends ProjectSection {
  const _TabPanelSample(this.name, this.text);

  final String name;
  final String text;

  @override
  String get kind => 'panel';

  @override
  List<SectionBlock> blocks(BuildContext context) => [
    SectionBlock(_PanelSampleView(name: name, text: text), media: true),
  ];
}

class _PanelSampleView extends StatelessWidget {
  const _PanelSampleView({required this.name, required this.text});

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final soft = ProjectColors.of(context).soft;
    final tile = Container(
      decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(18)),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Text(
        '$name dashboard | any section can sit here',
        textAlign: TextAlign.center,
        style: AppText.mono(12, color: AppColors.ink2),
      ),
    );
    final card = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('$name can', style: AppText.display(20, height: 1.15)),
          Text(text, style: AppText.body(14, height: 1.5)),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AspectRatio(aspectRatio: 16 / 9, child: tile),
              card,
            ],
          );
        }
        // Two thirds of the three-column grid, 16:7, with the card as tall as the tile.
        final tileWidth = (constraints.maxWidth - 24) * 2 / 3 + 12;
        return SizedBox(
          height: tileWidth * 7 / 16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              SizedBox(width: tileWidth, child: tile),
              Expanded(child: card),
            ],
          ),
        );
      },
    );
  }
}
