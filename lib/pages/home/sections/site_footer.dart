import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio_website/blocs/home/visitor_count_cubit.dart';
import 'package:portfolio_website/pages/home/home_content.dart';
import 'package:portfolio_website/theme/app_colors.dart';
import 'package:portfolio_website/theme/app_text.dart';
import 'package:portfolio_website/widgets/page_wrap.dart';

/// Copyright line and the visitor number, one coloured tile per digit.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  static const List<Color> _tileColors = [
    AppColors.sky,
    AppColors.butter,
    AppColors.aqua,
    AppColors.blush,
    AppColors.lilac,
  ];

  @override
  Widget build(BuildContext context) {
    return PageWrap(
      padding: const EdgeInsets.only(top: 24, bottom: 40),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          Text(
            '© ${DateTime.now().year} ${HomeContent.name} | Built with Flutter',
            style: AppText.body(14, height: 1.4),
          ),
          BlocBuilder<VisitorCountCubit, VisitorCountState>(
            builder: (context, state) {
              if (state.failed) return const SizedBox.shrink();
              final count = state.count;
              // Five tiles; more digits than that simply get more tiles.
              final digits = count == null ? '·····' : count.toString().padLeft(5, '0');
              return Semantics(
                label: count == null ? 'Visitor number loading' : 'Visitor number $count',
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Visitor no.', style: AppText.mono(13, color: AppColors.ink2)),
                    const SizedBox(width: 10),
                    for (var i = 0; i < digits.length; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Container(
                        width: 24,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tileColors[i % _tileColors.length],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(digits[i], style: AppText.display(15, height: 1)),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
