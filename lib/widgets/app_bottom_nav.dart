import 'package:flutter/material.dart';
import '../core/app_locale.dart';
import '../theme.dart';

class _NavItemData {
  final IconData icon;
  final String labelKey;
  const _NavItemData(this.icon, this.labelKey);
}

/// AppBottomNav
///
/// ✅ تعديل جديد: أضفنا تاب سادس "Dashboard" بعد Profile.
/// ✅ تعديل جديد: التسميات بقت بتترجم لحظيًا حسب اللغة المختارة في
/// الإعدادات، عن طريق الاستماع لـ LocaleController.instance.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItemData> _items = [
    _NavItemData(Icons.home_rounded, 'navHome'),
    _NavItemData(Icons.search_rounded, 'navSearch'),
    _NavItemData(Icons.auto_awesome_rounded, 'navPlanner'),
    _NavItemData(Icons.favorite_border_rounded, 'navFavorites'),
    _NavItemData(Icons.person_outline_rounded, 'navProfile'),
    _NavItemData(Icons.dashboard_rounded, 'navDashboard'),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocaleController.instance,
      builder: (context, _) {
        final t = LocaleController.instance.t;
        return Container(
          padding: EdgeInsets.only(
            top: 10,
            bottom: 10 + MediaQuery.of(context).padding.bottom,
            left: 4,
            right: 4,
          ),
          decoration: BoxDecoration(
            color: const Color(0xEB14151B),
            border: const Border(
              top: BorderSide(color: AppColors.cardBorder),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < _items.length; i++)
                _NavItem(
                  icon: _items[i].icon,
                  label: t(_items[i].labelKey),
                  active: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 21,
              color: active ? Colors.white : AppColors.textMuted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: active ? Colors.white : AppColors.textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}