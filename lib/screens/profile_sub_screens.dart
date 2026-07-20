import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_locale.dart';
import '../core/app_strings.dart';

// ══════════════════════════════════════════
//   Settings Screen
// ══════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _compactView = false;
  String _selectedCurrency = 'USD';

  static const _currencies = ['USD', 'EUR', 'GBP', 'EGP'];

  String _t(String key) => LocaleController.instance.t(key);

  Future<void> _onLanguageChanged(String? code) async {
    if (code == null) return;
    await LocaleController.instance.setLanguage(code);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_t('languageChanged')),
        backgroundColor: AppColors.purpleDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _ScreenHeader(title: _t('settings')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _SectionLabel(label: _t('appearance')),
                  _ToggleTile(
                    icon: Icons.view_compact_rounded,
                    label: _t('compactView'),
                    subtitle: _t('compactViewSubtitle'),
                    value: _compactView,
                    onChanged: (v) => setState(() => _compactView = v),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: _t('preferences')),
                  _LanguageDropdownTile(
                    label: _t('language'),
                    onChanged: _onLanguageChanged,
                  ),
                  const SizedBox(height: 12),
                  _DropdownTile(
                    icon: Icons.attach_money_rounded,
                    label: _t('currency'),
                    value: _selectedCurrency,
                    options: _currencies,
                    onChanged: (v) => setState(() => _selectedCurrency = v!),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: _t('about')),
                  _InfoTile(icon: Icons.info_outline_rounded, label: _t('appVersion'), value: '1.0.0'),
                  _InfoTile(icon: Icons.shield_outlined, label: _t('privacyPolicy'), value: ''),
                  _InfoTile(icon: Icons.description_outlined, label: _t('termsOfService'), value: ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Language dropdown — مرتبط مباشرة بـ LocaleController
// ══════════════════════════════════════════
class _LanguageDropdownTile extends StatelessWidget {
  final String label;
  final ValueChanged<String?> onChanged;

  const _LanguageDropdownTile({required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocaleController.instance,
      builder: (context, _) {
        final currentCode = LocaleController.instance.languageCode;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.language_rounded, color: Colors.white.withOpacity(0.6), size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentCode,
                  items: AppStrings.supportedCodes
                      .map(
                        (code) => DropdownMenuItem(
                          value: code,
                          child: Text(
                            AppStrings.nativeNames[code] ?? code,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onChanged,
                  dropdownColor: const Color(0xFF1A1530),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white.withOpacity(0.4),
                    size: 18,
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════
//   Notifications Screen
// ══════════════════════════════════════════
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _deals = true;
  bool _priceDrops = true;
  bool _tripReminders = false;
  bool _newDestinations = true;
  bool _emailSummary = false;

  String _t(String key) => LocaleController.instance.t(key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _ScreenHeader(title: _t('notifications')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _SectionLabel(label: _t('pushNotifications')),
                  _ToggleTile(
                    icon: Icons.local_offer_rounded,
                    label: _t('dealsOffers'),
                    subtitle: _t('dealsOffersSubtitle'),
                    value: _deals,
                    onChanged: (v) => setState(() => _deals = v),
                  ),
                  _ToggleTile(
                    icon: Icons.trending_down_rounded,
                    label: _t('priceDrops'),
                    subtitle: _t('priceDropsSubtitle'),
                    value: _priceDrops,
                    onChanged: (v) => setState(() => _priceDrops = v),
                  ),
                  _ToggleTile(
                    icon: Icons.luggage_rounded,
                    label: _t('tripReminders'),
                    subtitle: _t('tripRemindersSubtitle'),
                    value: _tripReminders,
                    onChanged: (v) => setState(() => _tripReminders = v),
                  ),
                  _ToggleTile(
                    icon: Icons.explore_rounded,
                    label: _t('newDestinations'),
                    subtitle: _t('newDestinationsSubtitle'),
                    value: _newDestinations,
                    onChanged: (v) => setState(() => _newDestinations = v),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(label: _t('email')),
                  _ToggleTile(
                    icon: Icons.mail_outline_rounded,
                    label: _t('weeklySummary'),
                    subtitle: _t('weeklySummarySubtitle'),
                    value: _emailSummary,
                    onChanged: (v) => setState(() => _emailSummary = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Help & Support Screen
// ══════════════════════════════════════════
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int? _expandedIndex;

  static const _faqs = [
    (
      q: 'How do I search for hotels?',
      a: 'Use the Search tab or the "Where to next?" bar on the home screen. You can filter by city, price range, and rating to find your perfect stay.',
    ),
    (
      q: 'How do I save a hotel to favorites?',
      a: 'Tap the heart icon on any hotel card to add it to your favorites. You can view all saved hotels in the Favorites tab.',
    ),
    (
      q: 'What is the AI Planner?',
      a: 'The AI Planner helps you create personalized trip itineraries based on your destination, budget, and travel dates. Just fill in your preferences and let it do the work.',
    ),
    (
      q: 'Can I change the app currency?',
      a: 'Yes! Go to Profile → Settings → Currency and choose from USD, EUR, GBP, or EGP.',
    ),
    (
      q: 'How do I contact support?',
      a: 'You can reach our support team at support@voyage.ai. We typically respond within 24 hours.',
    ),
    (
      q: 'Is my data saved securely?',
      a: 'Yes. All your data is stored locally on your device. We do not share any personal information with third parties.',
    ),
  ];

  String _t(String key) => LocaleController.instance.t(key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _ScreenHeader(title: _t('helpSupport')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  // Contact card
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: AppColors.purpleDark.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.purpleLight.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.purpleLight.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.headset_mic_rounded,
                            color: AppColors.purpleLight,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Contact Support',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'support@voyage.ai',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ],
                    ),
                  ),

                  _SectionLabel(label: 'Frequently Asked Questions'),
                  const SizedBox(height: 4),

                  // FAQ accordion
                  ...List.generate(_faqs.length, (i) {
                    final faq = _faqs[i];
                    final isOpen = _expandedIndex == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isOpen
                                ? AppColors.purpleLight.withOpacity(0.4)
                                : AppColors.cardBorder,
                            width: isOpen ? 1.5 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => setState(
                            () => _expandedIndex = isOpen ? null : i,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        faq.q,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AnimatedRotation(
                                      turns: isOpen ? 0.5 : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: Colors.white.withOpacity(0.4),
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                if (isOpen) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    faq.a,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 13,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Shared Widgets
// ══════════════════════════════════════════
class _ScreenHeader extends StatelessWidget {
  final String title;
  const _ScreenHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.6), size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.purpleLight,
              activeTrackColor: AppColors.purpleLight.withOpacity(0.25),
              inactiveThumbColor: Colors.white38,
              inactiveTrackColor: Colors.white10,
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  const _DropdownTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.6), size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: options
                  .map(
                    (o) => DropdownMenuItem(
                      value: o,
                      child: Text(
                        o,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
              dropdownColor: const Color(0xFF1A1530),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white.withOpacity(0.4),
                size: 18,
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.6), size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(
                value,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 13,
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withOpacity(0.3),
              ),
          ],
        ),
      ),
    );
  }
}