import 'package:flutter/material.dart';
import '../theme.dart';

enum HotelSort { recommended, priceLowHigh, priceHighLow, ratingHighLow }

/// Holds the currently-applied hotel filter/sort state.
class HotelFilters {
  final HotelSort sort;
  final RangeValues priceRange;
  final double minRating;

  const HotelFilters({
    this.sort = HotelSort.recommended,
    this.priceRange = const RangeValues(0, 1000),
    this.minRating = 0,
  });

  HotelFilters copyWith({
    HotelSort? sort,
    RangeValues? priceRange,
    double? minRating,
  }) {
    return HotelFilters(
      sort: sort ?? this.sort,
      priceRange: priceRange ?? this.priceRange,
      minRating: minRating ?? this.minRating,
    );
  }

  bool get isActive =>
      sort != HotelSort.recommended ||
      priceRange.start > 0 ||
      priceRange.end < 1000 ||
      minRating > 0;
}

/// Opens a modal bottom sheet for the user to choose hotel sort/filter
/// options. Returns the new [HotelFilters], or null if dismissed.
Future<HotelFilters?> showHotelFilterSheet(
  BuildContext context,
  HotelFilters current,
) {
  return showModalBottomSheet<HotelFilters>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => _HotelFilterSheet(initial: current),
  );
}

class _HotelFilterSheet extends StatefulWidget {
  final HotelFilters initial;

  const _HotelFilterSheet({required this.initial});

  @override
  State<_HotelFilterSheet> createState() => _HotelFilterSheetState();
}

class _HotelFilterSheetState extends State<_HotelFilterSheet> {
  late HotelSort _sort;
  late RangeValues _priceRange;
  late double _minRating;

  @override
  void initState() {
    super.initState();
    _sort = widget.initial.sort;
    _priceRange = widget.initial.priceRange;
    _minRating = widget.initial.minRating;
  }

  void _reset() {
    setState(() {
      _sort = HotelSort.recommended;
      _priceRange = const RangeValues(0, 1000);
      _minRating = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(top: 60),
        decoration: const BoxDecoration(
          color: AppColors.elevated,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: AppColors.textMuted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filter',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                  GestureDetector(
                    onTap: _reset,
                    child: const Text('Reset',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const _Label('Sort by'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _SortChip(
                    label: 'Recommended',
                    selected: _sort == HotelSort.recommended,
                    onTap: () => setState(() => _sort = HotelSort.recommended),
                  ),
                  _SortChip(
                    label: 'Price: Low to High',
                    selected: _sort == HotelSort.priceLowHigh,
                    onTap: () => setState(() => _sort = HotelSort.priceLowHigh),
                  ),
                  _SortChip(
                    label: 'Price: High to Low',
                    selected: _sort == HotelSort.priceHighLow,
                    onTap: () => setState(() => _sort = HotelSort.priceHighLow),
                  ),
                  _SortChip(
                    label: 'Top Rated',
                    selected: _sort == HotelSort.ratingHighLow,
                    onTap: () => setState(() => _sort = HotelSort.ratingHighLow),
                  ),
                ],
              ),

              const SizedBox(height: 28),
              const _Label('Price range'),
              const SizedBox(height: 4),
              Text(
                '\$${_priceRange.start.round()} – \$${_priceRange.end.round()}'
                '${_priceRange.end >= 1000 ? "+" : ""}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.accent,
                  inactiveTrackColor: AppColors.elevated2,
                  thumbColor: AppColors.accent,
                  overlayColor: AppColors.accentSoft,
                  rangeThumbShape: const RoundRangeSliderThumbShape(
                    enabledThumbRadius: 9,
                  ),
                ),
                child: RangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: 1000,
                  divisions: 20,
                  onChanged: (values) => setState(() => _priceRange = values),
                ),
              ),

              const SizedBox(height: 16),
              const _Label('Minimum rating'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _RatingChip(
                    label: 'Any',
                    selected: _minRating == 0,
                    onTap: () => setState(() => _minRating = 0),
                  ),
                  _RatingChip(
                    label: '4.0+',
                    selected: _minRating == 4.0,
                    onTap: () => setState(() => _minRating = 4.0),
                  ),
                  _RatingChip(
                    label: '4.5+',
                    selected: _minRating == 4.5,
                    onTap: () => setState(() => _minRating = 4.5),
                  ),
                  _RatingChip(
                    label: '4.8+',
                    selected: _minRating == 4.8,
                    onTap: () => setState(() => _minRating = 4.8),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      HotelFilters(
                        sort: _sort,
                        priceRange: _priceRange,
                        minRating: _minRating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Apply filters',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.elevated2,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RatingChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.elevated2,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != 'Any')
              Icon(Icons.star_rounded,
                  size: 15,
                  color: selected ? AppColors.accent : AppColors.star),
            if (label != 'Any') const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
