import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    required this.categoryId,
    required this.categoryName,
    this.radius = 20,
    super.key,
  });

  final String categoryId;
  final String categoryName;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppIcons.forCategoryId(categoryId),
      width: radius * 2,
      height: radius * 2,
      fit: BoxFit.contain,
      semanticsLabel: categoryName,
    );
  }
}
