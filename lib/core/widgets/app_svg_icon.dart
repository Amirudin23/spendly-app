import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon({
    required this.asset,
    this.size = 24,
    this.color,
    this.semanticsLabel,
    super.key,
  });

  final String asset;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? IconTheme.of(context).color;

    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: iconColor == null
          ? null
          : ColorFilter.mode(iconColor, BlendMode.srcIn),
      semanticsLabel: semanticsLabel,
    );
  }
}
