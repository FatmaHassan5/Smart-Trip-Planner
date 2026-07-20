import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../data/app_data.dart';
import '../data/favorites_controller.dart';
import '../data/hotel_data.dart';
import '../models/hotels.dart';
import '../widgets/user_avatar.dart';
import 'hotel_details_screen.dart';

/// SearchHotelsScreen
///
/// ✅ مهم: الشاشة دي تاب جوه MainShell، مش شاشة مستقلة ليها
/// bottomNavigationBar خاص بيها — شيلنا الـ AppBottomNav القديم من
/// هنا تمامًا (والـ onTap logic اللي كانت بتعمل pushAndRemoveUntil
/// للهوم، وهي اللي كانت سبب رئيسي في خربشة التنقل). دلوقتي MainShell
/// هو المتحكم الوحيد في التابات.
///
/// المستخدم بيدخل: المدينة، الميزانية القصوى (بالدولار، زي عملة
/// الفنادق في HotelsData)، عدد الأيام، عدد المسافرين، واختياريًا
/// Preferences (Luxury / Budget / Family / Business / Resort).
/// لما يدوس "Search Hotels" بنفلتر فنادق HotelsData.byCity بتاعة المدينة
/// المطلوبة على أساس السعر والـ Preferences، ونعرض النتايج تحت كـ
/// "Top Recommendations".
///
/// ✅ تعديل جديد: أفاتار الهيدر بقى يستخدم UserAvatar المشتركة، اللي
/// بتعرض صورة البروفايل المختارة من اليوزر (لو موجودة) وتتحدث فورًا
/// لو غيّرها من شاشة Profile، بدل الصورة الثابتة assets/images/avatar.jpg.
class SearchHotelsScreen extends StatefulWidget {
  const SearchHotelsScreen({super.key});

  @override
  State<SearchHotelsScreen> createState() => _SearchHotelsScreenState();
}

class _SearchHotelsScreenState extends State<SearchHotelsScreen> {
  final TextEditingController _destinationController = TextEditingController();

  double _maxBudget = 1500; // USD — total budget for the whole stay (price/night × days)
  static const double _minBudget = 100;
  static const double _maxBudgetLimit = 15000;

  int _days = 3;
  int _adults = 2;
  int _children = 0;

  final Set<String> _selectedPreferences = {'Luxury'};

  static const List<String> _preferenceOptions = [
    'Luxury',
    'Budget',
    'Family',
    'Business',
    'Resort',
  ];

  List<Hotel>? _results;
  bool _hasSearched = false;

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  void _togglePreference(String label) {
    setState(() {
      if (_selectedPreferences.contains(label)) {
        _selectedPreferences.remove(label);
      } else {
        _selectedPreferences.add(label);
      }
    });
  }

  /// بيحاول يلاقي مدينة من HotelsData.byCity مطابقة (جزئيًا) لاسم
  /// المدينة اللي كتبها المستخدم — بحث case-insensitive ومش لازم تطابق تام.
  String? _resolveCity(String input) {
    final query = input.trim().toLowerCase();
    if (query.isEmpty) return null;

    for (final city in HotelsData.byCity.keys) {
      if (city.toLowerCase() == query) return city;
    }
    for (final city in HotelsData.byCity.keys) {
      if (city.toLowerCase().contains(query) ||
          query.contains(city.toLowerCase())) {
        return city;
      }
    }
    // كمان نجرب اسم الدولة (موجود في AppData.destinations) عشان لو
    // المستخدم كتب "Egypt" مثلاً نرجع له أقرب مدينة.
    for (final destination in AppData.destinations) {
      if (destination.country.toLowerCase().contains(query)) {
        return destination.city;
      }
    }
    return null;
  }

  /// مطابقة Preference واحدة مع tags الفندق.
  bool _matchesPreference(Hotel hotel, String preference) {
    final tags = hotel.tags.map((t) => t.toLowerCase()).toList();
    switch (preference) {
      case 'Luxury':
        return tags.any((t) =>
            t.contains('luxury') ||
            t.contains('fine dining') ||
            t.contains('palace') ||
            t.contains('landmark')) ||
            hotel.pricePerNight >= 700;
      case 'Budget':
        return hotel.pricePerNight <= 350;
      case 'Family':
        return tags.any((t) =>
            t.contains('family') ||
            t.contains('beach') ||
            t.contains('pool'));
      case 'Business':
        return tags.any((t) =>
            t.contains('city center') ||
            t.contains('downtown') ||
            t.contains('skyline') ||
            t.contains('city view'));
      case 'Resort':
        return tags.any((t) =>
            t.contains('resort') ||
            t.contains('beachfront') ||
            t.contains('overwater') ||
            t.contains('private beach') ||
            t.contains('jungle'));
      default:
        return true;
    }
  }

  void _search() {
    final resolvedCity = _resolveCity(_destinationController.text);
    final pool = resolvedCity != null
        ? HotelsData.hotelsForCity(resolvedCity)
        : HotelsData.allHotels;

    var matches = pool.where((h) => h.pricePerNight * _days <= _maxBudget).toList();

    if (_selectedPreferences.isNotEmpty) {
      final preferred = matches
          .where((h) =>
              _selectedPreferences.any((p) => _matchesPreference(h, p)))
          .toList();
      // لو الفلترة بالـ Preferences رجّعت فاضي، منرجعلهاش عشان
      // مايبانش للمستخدم إن مفيش حاجة خالص — نعرض كل المطابق للسعر.
      if (preferred.isNotEmpty) matches = preferred;
    }

    matches.sort((a, b) => b.rating.compareTo(a.rating));

    setState(() {
      _results = matches;
      _hasSearched = true;
    });

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const _Header(),
            const SizedBox(height: 22),
            const _FieldLabel(icon: Icons.location_on_outlined, text: 'Destination'),
            const SizedBox(height: 10),
            _DestinationField(controller: _destinationController),
            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _FieldLabel(icon: Icons.account_balance_wallet_outlined, text: 'Max Budget (total stay)'),
                Text(
                  '\$${_maxBudget.round()}',
                  style: const TextStyle(
                    color: AppColors.purpleLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _BudgetSlider(
              value: _maxBudget,
              min: _minBudget,
              max: _maxBudgetLimit,
              onChanged: (v) => setState(() => _maxBudget = v),
            ),
            const SizedBox(height: 6),

            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _DurationCard(
                    days: _days,
                    onDecrement: () => setState(() {
                      if (_days > 1) _days--;
                    }),
                    onIncrement: () => setState(() {
                      if (_days < 60) _days++;
                    }),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _TravelersCard(
                    adults: _adults,
                    children: _children,
                    onEdit: () => _openTravelersSheet(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            const _FieldLabel(icon: Icons.auto_awesome_rounded, text: 'Preferences'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _preferenceOptions
                  .map((label) => _PreferenceChip(
                        label: label,
                        selected: _selectedPreferences.contains(label),
                        onTap: () => _togglePreference(label),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 26),

            _SearchButton(onTap: _search),
            const SizedBox(height: 28),

            _ResultsHeader(
              hasSearched: _hasSearched,
              count: _results?.length ?? 0,
            ),
            const SizedBox(height: 16),

            if (_hasSearched && (_results?.isEmpty ?? true))
              const _NoResultsState()
            else
              for (final hotel in (_results ?? AppData.recommendedHotels().take(2)))
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _ResultCard(
                    hotel: hotel,
                    days: _days,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HotelDetailsScreen(hotel: hotel),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTravelersSheet(BuildContext context) async {
    final result = await showModalBottomSheet<_TravelersResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TravelersSheet(adults: _adults, children: _children),
    );
    if (result != null) {
      setState(() {
        _adults = result.adults;
        _children = result.children;
      });
    }
  }
}

// ══════════════════════════════════════════
//   Header
// ══════════════════════════════════════════
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search Hotels',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Find the best hotel for your trip',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
        // ✅ بقى بيعرض صورة البروفايل اللي اختارها اليوزر، وبيتحدث
        // فورًا لو غيّرها من شاشة Profile.
        const UserAvatar(size: 38, borderWidth: 1.5),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FieldLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.purpleLight, size: 17),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Destination field
// ══════════════════════════════════════════
class _DestinationField extends StatelessWidget {
  final TextEditingController controller;
  const _DestinationField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.purpleLight, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 14.5),
              decoration: const InputDecoration(
                hintText: 'Enter city (e.g., Cairo, Paris, Dubai)',
                hintStyle: TextStyle(color: AppColors.hint, fontSize: 14),
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Budget slider
// ══════════════════════════════════════════
class _BudgetSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _BudgetSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.purpleLight,
            inactiveTrackColor: AppColors.fieldBg,
            thumbColor: Colors.white,
            overlayColor: AppColors.purpleLight.withOpacity(0.18),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 11,
              elevation: 2,
            ),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\$${min.round()}',
                  style: const TextStyle(color: AppColors.label, fontSize: 12)),
              Text('\$${max.round()}',
                  style: const TextStyle(color: AppColors.label, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Duration card
// ══════════════════════════════════════════
class _DurationCard extends StatelessWidget {
  final int days;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _DurationCard({
    required this.days,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.calendar_today_outlined, color: AppColors.purpleLight, size: 16),
              SizedBox(width: 8),
              Text(
                'Duration',
                style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$days Day${days == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _StepperButton(icon: Icons.remove, onTap: onDecrement),
              const SizedBox(width: 10),
              _StepperButton(icon: Icons.add, onTap: onIncrement, filled: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _StepperButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: filled ? AppColors.purpleLight : Colors.white.withOpacity(0.06),
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: AppColors.fieldBorder),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Travelers card
// ══════════════════════════════════════════
class _TravelersCard extends StatelessWidget {
  final int adults;
  final int children;
  final VoidCallback onEdit;

  const _TravelersCard({
    required this.adults,
    required this.children,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.people_outline_rounded, color: AppColors.purpleLight, size: 16),
              SizedBox(width: 8),
              Text(
                'Travelers',
                style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '$adults',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Adults, $children Child${children == 1 ? '' : 'ren'}',
            style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: onEdit,
            child: const Text(
              'Edit',
              style: TextStyle(
                color: AppColors.purpleLight,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TravelersResult {
  final int adults;
  final int children;
  const _TravelersResult(this.adults, this.children);
}

class _TravelersSheet extends StatefulWidget {
  final int adults;
  final int children;
  const _TravelersSheet({required this.adults, required this.children});

  @override
  State<_TravelersSheet> createState() => _TravelersSheetState();
}

class _TravelersSheetState extends State<_TravelersSheet> {
  late int _adults;
  late int _children;

  @override
  void initState() {
    super.initState();
    _adults = widget.adults;
    _children = widget.children;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 60),
        decoration: const BoxDecoration(
          color: AppColors.fieldBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.label,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const Text(
              'Travelers',
              style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 22),
            _CounterRow(
              label: 'Adults',
              value: _adults,
              minValue: 1,
              onDecrement: () => setState(() {
                if (_adults > 1) _adults--;
              }),
              onIncrement: () => setState(() {
                if (_adults < 12) _adults++;
              }),
            ),
            const SizedBox(height: 16),
            _CounterRow(
              label: 'Children',
              value: _children,
              minValue: 0,
              onDecrement: () => setState(() {
                if (_children > 0) _children--;
              }),
              onIncrement: () => setState(() {
                if (_children < 12) _children++;
              }),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(
                  _TravelersResult(_adults, _children),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purpleLight,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Text('Done', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  final String label;
  final int value;
  final int minValue;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _CounterRow({
    required this.label,
    required this.value,
    required this.minValue,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
        Row(
          children: [
            _StepperButton(icon: Icons.remove, onTap: onDecrement),
            SizedBox(
              width: 36,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            _StepperButton(icon: Icons.add, onTap: onIncrement, filled: true),
          ],
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//   Preference chip
// ══════════════════════════════════════════
class _PreferenceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PreferenceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [AppColors.purpleDark, AppColors.purpleLight],
                )
              : null,
          color: selected ? null : AppColors.fieldBg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.fieldBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white.withOpacity(0.75),
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Search button
// ══════════════════════════════════════════
class _SearchButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.purpleDark, AppColors.purpleLight, Color(0xFF60A5FA)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.purpleLight.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Search Hotels',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Results header
// ══════════════════════════════════════════
class _ResultsHeader extends StatelessWidget {
  final bool hasSearched;
  final int count;

  const _ResultsHeader({required this.hasSearched, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.stars_rounded, color: AppColors.purpleLight, size: 19),
            const SizedBox(width: 8),
            Text(
              hasSearched ? 'Search Results' : 'Top Recommendations',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (hasSearched)
          Text(
            '$count found',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
          )
        else
          const Text(
            'View all',
            style: TextStyle(
              color: AppColors.purpleLight,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _NoResultsState extends StatelessWidget {
  const _NoResultsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.fieldBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, color: Colors.white.withOpacity(0.3), size: 32),
          const SizedBox(height: 12),
          Text(
            'No hotels match your search',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Try a different city or a higher budget',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Result card (same visual language as the screenshot)
// ══════════════════════════════════════════
class _ResultCard extends StatelessWidget {
  final Hotel hotel;
  final int days;
  final VoidCallback onTap;

  const _ResultCard({
    required this.hotel,
    required this.days,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pricePerNight = hotel.pricePerNight;
    final total = pricePerNight * days;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.fieldBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    hotel.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.fieldBg,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: Colors.white24, size: 32),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                          stops: const [0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFFFC857), size: 14),
                          const SizedBox(width: 3),
                          Text(
                            hotel.rating.toStringAsFixed(1),
                            style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _FavoriteButton(hotelId: hotel.id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: Colors.white.withOpacity(0.55), size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hotel.location,
                          style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '\$${pricePerNight.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.purpleLight,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text('/ night', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                        ],
                      ),
                      Text(
                        'Total: \$${total.toStringAsFixed(0)}',
                        style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 11.5),
                      ),
                    ],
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
//   Favorite button — مربوط بـ FavoritesController
// ══════════════════════════════════════════
class _FavoriteButton extends StatefulWidget {
  final String hotelId;
  const _FavoriteButton({required this.hotelId});

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  final FavoritesController _favorites = FavoritesController.instance;

  @override
  void initState() {
    super.initState();
    _favorites.addListener(_rebuild);
  }

  @override
  void dispose() {
    _favorites.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final isFav = _favorites.isFavorite(widget.hotelId);
    return GestureDetector(
      onTap: () => _favorites.toggle(widget.hotelId),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFav ? Colors.redAccent : Colors.white,
          size: 16,
        ),
      ),
    );
  }
}