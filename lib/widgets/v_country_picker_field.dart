import 'package:flutter/material.dart';
import 'package:country_flags/country_flags.dart';
import '../core/app_colors.dart';

class CountryModel {
  final String name;
  final String code;
  final String dialCode;

  const CountryModel({
    required this.name,
    required this.code,
    required this.dialCode,
  });
}

const List<CountryModel> countries = [
  CountryModel(name: 'Egypt', code: 'EG', dialCode: '+20'),
  CountryModel(name: 'Saudi Arabia', code: 'SA', dialCode: '+966'),
  CountryModel(name: 'United Arab Emirates', code: 'AE', dialCode: '+971'),
  CountryModel(name: 'Kuwait', code: 'KW', dialCode: '+965'),
  CountryModel(name: 'Qatar', code: 'QA', dialCode: '+974'),
  CountryModel(name: 'Bahrain', code: 'BH', dialCode: '+973'),
  CountryModel(name: 'Oman', code: 'OM', dialCode: '+968'),
  CountryModel(name: 'Jordan', code: 'JO', dialCode: '+962'),
  CountryModel(name: 'Lebanon', code: 'LB', dialCode: '+961'),
  CountryModel(name: 'Syria', code: 'SY', dialCode: '+963'),
  CountryModel(name: 'Iraq', code: 'IQ', dialCode: '+964'),
  CountryModel(name: 'Palestine', code: 'PS', dialCode: '+970'),
  CountryModel(name: 'Yemen', code: 'YE', dialCode: '+967'),
  CountryModel(name: 'Libya', code: 'LY', dialCode: '+218'),
  CountryModel(name: 'Sudan', code: 'SD', dialCode: '+249'),
  CountryModel(name: 'Algeria', code: 'DZ', dialCode: '+213'),
  CountryModel(name: 'Morocco', code: 'MA', dialCode: '+212'),
  CountryModel(name: 'Tunisia', code: 'TN', dialCode: '+216'),
  CountryModel(name: 'Mauritania', code: 'MR', dialCode: '+222'),
  CountryModel(name: 'United States', code: 'US', dialCode: '+1'),
  CountryModel(name: 'Canada', code: 'CA', dialCode: '+1'),
  CountryModel(name: 'Mexico', code: 'MX', dialCode: '+52'),
  CountryModel(name: 'United Kingdom', code: 'GB', dialCode: '+44'),
  CountryModel(name: 'Ireland', code: 'IE', dialCode: '+353'),
  CountryModel(name: 'Germany', code: 'DE', dialCode: '+49'),
  CountryModel(name: 'France', code: 'FR', dialCode: '+33'),
  CountryModel(name: 'Italy', code: 'IT', dialCode: '+39'),
  CountryModel(name: 'Spain', code: 'ES', dialCode: '+34'),
  CountryModel(name: 'Portugal', code: 'PT', dialCode: '+351'),
  CountryModel(name: 'Netherlands', code: 'NL', dialCode: '+31'),
  CountryModel(name: 'Belgium', code: 'BE', dialCode: '+32'),
  CountryModel(name: 'Switzerland', code: 'CH', dialCode: '+41'),
  CountryModel(name: 'Austria', code: 'AT', dialCode: '+43'),
  CountryModel(name: 'Sweden', code: 'SE', dialCode: '+46'),
  CountryModel(name: 'Norway', code: 'NO', dialCode: '+47'),
  CountryModel(name: 'Denmark', code: 'DK', dialCode: '+45'),
  CountryModel(name: 'Finland', code: 'FI', dialCode: '+358'),
  CountryModel(name: 'Poland', code: 'PL', dialCode: '+48'),
  CountryModel(name: 'Greece', code: 'GR', dialCode: '+30'),
  CountryModel(name: 'Romania', code: 'RO', dialCode: '+40'),
  CountryModel(name: 'Ukraine', code: 'UA', dialCode: '+380'),
  CountryModel(name: 'Russia', code: 'RU', dialCode: '+7'),
  CountryModel(name: 'Turkey', code: 'TR', dialCode: '+90'),
  CountryModel(name: 'Georgia', code: 'GE', dialCode: '+995'),
  CountryModel(name: 'Armenia', code: 'AM', dialCode: '+374'),
  CountryModel(name: 'Azerbaijan', code: 'AZ', dialCode: '+994'),
  CountryModel(name: 'India', code: 'IN', dialCode: '+91'),
  CountryModel(name: 'Pakistan', code: 'PK', dialCode: '+92'),
  CountryModel(name: 'Bangladesh', code: 'BD', dialCode: '+880'),
  CountryModel(name: 'Sri Lanka', code: 'LK', dialCode: '+94'),
  CountryModel(name: 'Nepal', code: 'NP', dialCode: '+977'),
  CountryModel(name: 'China', code: 'CN', dialCode: '+86'),
  CountryModel(name: 'Japan', code: 'JP', dialCode: '+81'),
  CountryModel(name: 'South Korea', code: 'KR', dialCode: '+82'),
  CountryModel(name: 'North Korea', code: 'KP', dialCode: '+850'),
  CountryModel(name: 'Taiwan', code: 'TW', dialCode: '+886'),
  CountryModel(name: 'Hong Kong', code: 'HK', dialCode: '+852'),
  CountryModel(name: 'Singapore', code: 'SG', dialCode: '+65'),
  CountryModel(name: 'Malaysia', code: 'MY', dialCode: '+60'),
  CountryModel(name: 'Indonesia', code: 'ID', dialCode: '+62'),
  CountryModel(name: 'Thailand', code: 'TH', dialCode: '+66'),
  CountryModel(name: 'Vietnam', code: 'VN', dialCode: '+84'),
  CountryModel(name: 'Philippines', code: 'PH', dialCode: '+63'),
  CountryModel(name: 'Australia', code: 'AU', dialCode: '+61'),
  CountryModel(name: 'New Zealand', code: 'NZ', dialCode: '+64'),
  CountryModel(name: 'South Africa', code: 'ZA', dialCode: '+27'),
  CountryModel(name: 'Nigeria', code: 'NG', dialCode: '+234'),
  CountryModel(name: 'Kenya', code: 'KE', dialCode: '+254'),
  CountryModel(name: 'Ethiopia', code: 'ET', dialCode: '+251'),
  CountryModel(name: 'Ghana', code: 'GH', dialCode: '+233'),
  CountryModel(name: 'Brazil', code: 'BR', dialCode: '+55'),
  CountryModel(name: 'Argentina', code: 'AR', dialCode: '+54'),
  CountryModel(name: 'Chile', code: 'CL', dialCode: '+56'),
  CountryModel(name: 'Colombia', code: 'CO', dialCode: '+57'),
  CountryModel(name: 'Peru', code: 'PE', dialCode: '+51'),
  CountryModel(name: 'Venezuela', code: 'VE', dialCode: '+58'),
];

// ══════════════════════════════════════════
//   Country + Phone Field
// ══════════════════════════════════════════
class VCountryPickerField extends StatefulWidget {
  final TextEditingController phoneController;
  final String? Function(String?)? phoneValidator;

  /// بيتنادي كل ما المستخدم يختار دولة جديدة — يستخدم لإظهار City field
  final void Function(CountryModel)? onCountryChanged;

  const VCountryPickerField({
    super.key,
    required this.phoneController,
    this.phoneValidator,
    this.onCountryChanged,
  });

  @override
  State<VCountryPickerField> createState() => _VCountryPickerFieldState();
}

class _VCountryPickerFieldState extends State<VCountryPickerField> {
  CountryModel _selected = countries.first;

  void _openPicker() {
 debugPrint('🔵 TAPPED COUNTRY PICKER 🔵');
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1A1530),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    isScrollControlled: true,
    builder: (_) => _CountryPickerSheet(
      selected: _selected,
      onSelect: (country) {
        setState(() => _selected = country);
        widget.onCountryChanged?.call(country);
        Navigator.pop(context);
      },
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── زرار اختيار الدولة ──
        GestureDetector(
          onTap: _openPicker,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.fieldBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // علم الدولة الحقيقي
                // ملحوظة: الإصدارات الحديثة من country_flags بقت تستخدم
                // `theme: ImageTheme(...)` بدل تمرير width/height/borderRadius
                // كـ parameters مباشرة.
                CountryFlag.fromCountryCode(
                  _selected.code,
                  theme: const ImageTheme(
                    width: 28,
                    height: 20,
                    shape: RoundedRectangle(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _selected.dialCode,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.label,
                  size: 18,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 10),

        // ── Phone Number Field ──
        Expanded(
          child: TextFormField(
            controller: widget.phoneController,
            keyboardType: TextInputType.phone,
            validator: widget.phoneValidator,
            style: const TextStyle(color: AppColors.white, fontSize: 15),
            cursorColor: AppColors.purpleLight,
            decoration: InputDecoration(
              hintText: '010 0000 0000',
              hintStyle: const TextStyle(color: AppColors.hint, fontSize: 15),
              prefixIcon: const Icon(
                Icons.phone_outlined,
                color: AppColors.label,
                size: 20,
              ),
              filled: true,
              fillColor: AppColors.fieldBg,
              errorStyle: const TextStyle(
                color: AppColors.errorColor,
                fontSize: 12,
              ),
              border: _border(AppColors.fieldBorder),
              enabledBorder: _border(AppColors.fieldBorder),
              focusedBorder: _border(AppColors.focusBorder, width: 1.5),
              errorBorder: _border(AppColors.errorColor),
              focusedErrorBorder: _border(AppColors.errorColor, width: 1.5),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

// ══════════════════════════════════════════
//   Bottom Sheet بتاع اختيار الدولة
// ══════════════════════════════════════════
class _CountryPickerSheet extends StatefulWidget {
  final CountryModel selected;
  final void Function(CountryModel) onSelect;

  const _CountryPickerSheet({
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  late List<CountryModel> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = countries;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = countries
          .where((c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.dialCode.contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (_, scrollController) {
        return Column(
          children: [
            // ── Handle ──
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // ── Search ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearch,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                cursorColor: AppColors.purpleLight,
                decoration: InputDecoration(
                  hintText: 'Search country or code...',
                  hintStyle: const TextStyle(
                    color: AppColors.hint,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.label,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF12101F),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.fieldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.fieldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.focusBorder,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            // ── قائمة الدول ──
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final country = _filtered[i];
                  final isSelected = country.code == widget.selected.code;

                  return ListTile(
                    onTap: () => widget.onSelect(country),
                    leading: CountryFlag.fromCountryCode(
                      country.code,
                      theme: const ImageTheme(
                        width: 36,
                        height: 26,
                        shape: RoundedRectangle(4),
                      ),
                    ),
                    title: Text(
                      country.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          country.dialCode,
                          style: const TextStyle(
                            color: AppColors.label,
                            fontSize: 13,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_rounded,
                            color: AppColors.purpleLight,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                    tileColor: isSelected
                        ? AppColors.purpleLight.withOpacity(0.1)
                        : null,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}