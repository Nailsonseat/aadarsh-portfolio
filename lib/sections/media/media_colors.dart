import 'package:flutter/painting.dart';

import '../../theme/app_colors.dart';

/// [strong] adjusted so text drawn in it stays readable on white: light strong
/// colours (lime, butter) are mixed towards ink, darker ones are left alone.
Color legibleOnWhite(Color strong) => strong.computeLuminance() > .3 ? Color.lerp(strong, AppColors.ink, .55)! : strong;
