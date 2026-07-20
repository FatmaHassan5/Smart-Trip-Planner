import 'package:flutter/material.dart';
import '../theme.dart';

class QuickActionItem {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const QuickActionItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });
}

/// Row of four equally-sized quick action buttons under the weather card.
class QuickActionsRow extends StatelessWidget {
  final List<QuickActionItem> items;

  const QuickActionsRow({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _QuickAction(item: items[i])),
        ],
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final QuickActionItem item;

  const _QuickAction({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: item.active ? AppColors.accentSoft : AppColors.elevated,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: item.active
                      ? AppColors.accent.withOpacity(0.4)
                      : AppColors.cardBorder,
                ),
              ),
              child: Icon(
                item.icon,
                size: 24,
                color: item.active ? AppColors.accent : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
