import 'package:flutter/material.dart';
import '../theme.dart';

/// Header row used above "Popular Destinations" and "Recommended",
/// with a title on the left and a tappable text action on the right.
class SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;

  const SectionHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        GestureDetector(
          onTap: onActionTap,
          child: Text(actionLabel, style: AppTextStyles.seeAll),
        ),
      ],
    );
  }
}
