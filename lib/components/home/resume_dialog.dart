import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/utils/open_url.dart';
import 'package:portfolio_website/widgets/buttons.dart';
import 'package:portfolio_website/widgets/pressable.dart';

/// Chooser for the two resumes, one per track.
class ResumeDialog extends StatelessWidget {
  const ResumeDialog({super.key});

  static const List<({String name, String url})> resumes = [
    (
      name: 'Software Engineering Resume',
      url: 'https://drive.google.com/file/d/1c2p5wzAOQEXowhkHVuLBzKb9YSK46nkf/view?usp=sharing',
    ),
    (
      name: 'AI/ML/DS Resume',
      url: 'https://drive.google.com/file/d/1HRHnCNhIpIO-I6MnqFODW7WH9Y050xEN/view?usp=sharing',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: const Color(0x00000000),
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Resumes', style: AppText.display(40)),
              const SizedBox(height: 8),
              Text('Pick the one that fits the role.', style: AppText.body(16)),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.ink, width: 1.5)),
                ),
                child: Column(
                  children: [for (final resume in resumes) _ResumeRow(name: resume.name, url: resume.url)],
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: LineButton(label: 'Close', height: 46, onTap: () => context.pop()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumeRow extends StatelessWidget {
  const _ResumeRow({required this.name, required this.url});

  final String name;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openUrl(url),
      isLink: true,
      semanticLabel: name,
      focusRadius: BorderRadius.circular(8),
      builder: (context, hovered) => Container(
        height: 72,
        decoration: BoxDecoration(
          color: hovered ? AppColors.paper : const Color(0x00FFFFFF),
          border: const Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(left: hovered ? 12 : 0, right: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(name, style: AppText.display(22))),
              ArrowGlyph(active: hovered, glyph: '↗', size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
