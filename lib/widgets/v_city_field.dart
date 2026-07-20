import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'v_country_picker_field.dart';

// ══════════════════════════════════════════
//   مدن لكل دولة — أسماء صح للـ OpenWeatherMap API
// ══════════════════════════════════════════
const Map<String, List<String>> _citiesByCountry = {
  'EG': ['Cairo', 'Alexandria', 'Giza', 'Sharm El Sheikh', 'Hurghada', 'Luxor', 'Aswan', 'Port Said', 'Suez', 'Mansoura'],
  'SA': ['Riyadh', 'Jeddah', 'Mecca', 'Medina', 'Dammam', 'Khobar', 'Tabuk', 'Abha', 'Taif', 'Najran'],
  'AE': ['Dubai', 'Abu Dhabi', 'Sharjah', 'Ajman', 'Ras Al Khaimah', 'Fujairah', 'Al Ain'],
  'KW': ['Kuwait City', 'Hawalli', 'Salmiya', 'Ahmadi', 'Jahra', 'Farwaniya'],
  'QA': ['Doha', 'Al Rayyan', 'Al Wakrah', 'Al Khor', 'Umm Salal', 'Dukhan'],
  'BH': ['Manama', 'Riffa', 'Muharraq', 'Hamad Town', 'Isa Town', 'Sitra'],
  'OM': ['Muscat', 'Salalah', 'Sohar', 'Nizwa', 'Sur', 'Ibri', 'Rustaq'],
  'JO': ['Amman', 'Zarqa', 'Irbid', 'Aqaba', 'Madaba', 'Jerash', 'Karak'],
  'LB': ['Beirut', 'Tripoli', 'Sidon', 'Tyre', 'Jounieh', 'Zahle'],
  'SY': ['Damascus', 'Aleppo', 'Homs', 'Latakia', 'Hama', 'Deir ez-Zor'],
  'IQ': ['Baghdad', 'Basra', 'Mosul', 'Erbil', 'Sulaymaniyah', 'Kirkuk', 'Najaf', 'Karbala'],
  'PS': ['Gaza', 'Hebron', 'Nablus', 'Ramallah', 'Jenin', 'Tulkarm'],
  'YE': ['Sanaa', 'Aden', 'Taiz', 'Hodeidah', 'Ibb', 'Mukalla'],
  'LY': ['Tripoli', 'Benghazi', 'Misrata', 'Tobruk', 'Sabha', 'Zawiya'],
  'SD': ['Khartoum', 'Omdurman', 'Port Sudan', 'Kassala', 'El Obeid', 'Wad Madani'],
  'DZ': ['Algiers', 'Oran', 'Constantine', 'Annaba', 'Blida', 'Batna', 'Setif'],
  'MA': ['Casablanca', 'Rabat', 'Fes', 'Marrakech', 'Tangier', 'Agadir', 'Meknes', 'Oujda'],
  'TN': ['Tunis', 'Sfax', 'Sousse', 'Kairouan', 'Bizerte', 'Gabes'],
  'MR': ['Nouakchott', 'Nouadhibou', 'Kiffa', 'Rosso', 'Zouerate'],
  'US': ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia', 'San Antonio', 'San Diego', 'Dallas', 'Miami'],
  'CA': ['Toronto', 'Montreal', 'Vancouver', 'Calgary', 'Edmonton', 'Ottawa', 'Quebec City', 'Winnipeg'],
  'MX': ['Mexico City', 'Guadalajara', 'Monterrey', 'Cancun', 'Tijuana', 'Puebla', 'Leon'],
  'GB': ['London', 'Manchester', 'Birmingham', 'Glasgow', 'Leeds', 'Edinburgh', 'Liverpool', 'Bristol'],
  'IE': ['Dublin', 'Cork', 'Limerick', 'Galway', 'Waterford', 'Drogheda'],
  'DE': ['Berlin', 'Hamburg', 'Munich', 'Cologne', 'Frankfurt', 'Stuttgart', 'Düsseldorf', 'Leipzig'],
  'FR': ['Paris', 'Marseille', 'Lyon', 'Toulouse', 'Nice', 'Nantes', 'Strasbourg', 'Bordeaux'],
  'IT': ['Rome', 'Milan', 'Naples', 'Turin', 'Palermo', 'Genoa', 'Bologna', 'Florence', 'Venice'],
  'ES': ['Madrid', 'Barcelona', 'Valencia', 'Seville', 'Zaragoza', 'Malaga', 'Bilbao'],
  'PT': ['Lisbon', 'Porto', 'Braga', 'Amadora', 'Funchal', 'Coimbra'],
  'NL': ['Amsterdam', 'Rotterdam', 'The Hague', 'Utrecht', 'Eindhoven', 'Groningen'],
  'BE': ['Brussels', 'Antwerp', 'Ghent', 'Charleroi', 'Liege', 'Bruges'],
  'CH': ['Zurich', 'Geneva', 'Basel', 'Bern', 'Lausanne', 'Lucerne'],
  'AT': ['Vienna', 'Graz', 'Linz', 'Salzburg', 'Innsbruck', 'Klagenfurt'],
  'SE': ['Stockholm', 'Gothenburg', 'Malmö', 'Uppsala', 'Västerås', 'Örebro'],
  'NO': ['Oslo', 'Bergen', 'Trondheim', 'Stavanger', 'Drammen', 'Tromsø'],
  'DK': ['Copenhagen', 'Aarhus', 'Odense', 'Aalborg', 'Esbjerg', 'Randers'],
  'FI': ['Helsinki', 'Espoo', 'Tampere', 'Vantaa', 'Oulu', 'Turku'],
  'PL': ['Warsaw', 'Kraków', 'Łódź', 'Wrocław', 'Poznań', 'Gdańsk'],
  'GR': ['Athens', 'Thessaloniki', 'Patras', 'Heraklion', 'Larissa', 'Rhodes'],
  'RO': ['Bucharest', 'Cluj-Napoca', 'Timișoara', 'Iași', 'Constanța', 'Brașov'],
  'UA': ['Kyiv', 'Kharkiv', 'Odessa', 'Dnipro', 'Zaporizhzhia', 'Lviv'],
  'RU': ['Moscow', 'Saint Petersburg', 'Novosibirsk', 'Yekaterinburg', 'Kazan', 'Sochi'],
  'TR': ['Istanbul', 'Ankara', 'Izmir', 'Bursa', 'Antalya', 'Adana', 'Gaziantep', 'Trabzon'],
  'GE': ['Tbilisi', 'Kutaisi', 'Batumi', 'Rustavi', 'Gori'],
  'AM': ['Yerevan', 'Gyumri', 'Vanadzor', 'Vagharshapat'],
  'AZ': ['Baku', 'Ganja', 'Sumqayit', 'Mingachevir', 'Nakhchivan'],
  'IN': ['Mumbai', 'Delhi', 'Bangalore', 'Hyderabad', 'Chennai', 'Kolkata', 'Ahmedabad', 'Pune', 'Jaipur', 'Surat'],
  'PK': ['Karachi', 'Lahore', 'Islamabad', 'Faisalabad', 'Rawalpindi', 'Peshawar', 'Quetta', 'Multan'],
  'BD': ['Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi', 'Khulna', 'Mymensingh'],
  'LK': ['Colombo', 'Kandy', 'Galle', 'Jaffna', 'Negombo', 'Trincomalee'],
  'NP': ['Kathmandu', 'Pokhara', 'Lalitpur', 'Bharatpur', 'Biratnagar'],
  'CN': ['Beijing', 'Shanghai', 'Guangzhou', 'Shenzhen', 'Chengdu', 'Hangzhou', 'Wuhan', "Xi'an"],
  'JP': ['Tokyo', 'Osaka', 'Yokohama', 'Nagoya', 'Sapporo', 'Kobe', 'Kyoto', 'Fukuoka'],
  'KR': ['Seoul', 'Busan', 'Incheon', 'Daegu', 'Daejeon', 'Gwangju', 'Suwon'],
  'KP': ['Pyongyang', 'Hamhung', 'Chongjin', 'Nampo', 'Wonsan'],
  'TW': ['Taipei', 'Kaohsiung', 'Taichung', 'Tainan', 'Hsinchu', 'Keelung'],
  'HK': ['Hong Kong', 'Kowloon', 'Tsuen Wan', 'Sha Tin'],
  'SG': ['Singapore'],
  'MY': ['Kuala Lumpur', 'George Town', 'Johor Bahru', 'Ipoh', 'Shah Alam', 'Kota Kinabalu'],
  'ID': ['Jakarta', 'Surabaya', 'Bandung', 'Medan', 'Semarang', 'Makassar', 'Bali', 'Yogyakarta'],
  'TH': ['Bangkok', 'Chiang Mai', 'Pattaya', 'Phuket', 'Hat Yai', 'Nonthaburi'],
  'VN': ['Hanoi', 'Ho Chi Minh City', 'Da Nang', 'Hai Phong', 'Can Tho', 'Hue'],
  'PH': ['Manila', 'Quezon City', 'Davao', 'Cebu City', 'Zamboanga', 'Antipolo'],
  'AU': ['Sydney', 'Melbourne', 'Brisbane', 'Perth', 'Adelaide', 'Gold Coast', 'Canberra', 'Darwin'],
  'NZ': ['Auckland', 'Wellington', 'Christchurch', 'Hamilton', 'Tauranga', 'Dunedin'],
  'ZA': ['Cape Town', 'Johannesburg', 'Durban', 'Pretoria', 'Port Elizabeth', 'Bloemfontein'],
  'NG': ['Lagos', 'Kano', 'Ibadan', 'Abuja', 'Port Harcourt', 'Benin City', 'Kaduna'],
  'KE': ['Nairobi', 'Mombasa', 'Kisumu', 'Nakuru', 'Eldoret', 'Thika'],
  'ET': ['Addis Ababa', 'Dire Dawa', 'Gondar', 'Mekelle', 'Hawassa', 'Bahir Dar'],
  'GH': ['Accra', 'Kumasi', 'Tamale', 'Takoradi', 'Cape Coast', 'Obuasi'],
  'BR': ['São Paulo', 'Rio de Janeiro', 'Brasília', 'Salvador', 'Fortaleza', 'Manaus', 'Curitiba', 'Recife'],
  'AR': ['Buenos Aires', 'Córdoba', 'Rosario', 'Mendoza', 'Tucumán', 'La Plata'],
  'CL': ['Santiago', 'Valparaíso', 'Concepción', 'La Serena', 'Antofagasta', 'Temuco'],
  'CO': ['Bogotá', 'Medellín', 'Cali', 'Barranquilla', 'Cartagena', 'Cúcuta'],
  'PE': ['Lima', 'Arequipa', 'Trujillo', 'Chiclayo', 'Piura', 'Cusco'],
  'VE': ['Caracas', 'Maracaibo', 'Valencia', 'Barquisimeto', 'Maracay', 'Ciudad Guayana'],
};

// ══════════════════════════════════════════
//   VCityField
// ══════════════════════════════════════════
class VCityField extends StatefulWidget {
  final TextEditingController controller;
  final CountryModel? selectedCountry;
  final String? Function(String?)? validator;

  const VCityField({
    super.key,
    required this.controller,
    required this.selectedCountry,
    this.validator,
  });

  @override
  State<VCityField> createState() => _VCityFieldState();
}

class _VCityFieldState extends State<VCityField> {
  String? _selectedCity;
  String? _lastCountryCode;

  // 👇 جديد: مفتاح للوصول لحالة الـ FormField وإجبارها تتحدث
  final GlobalKey<FormFieldState<String>> _fieldKey =
      GlobalKey<FormFieldState<String>>();

  List<String> get _cities {
    final code = widget.selectedCountry?.code;
    if (code == null) return [];
    return _citiesByCountry[code] ?? [];
  }

  @override
  void initState() {
    super.initState();
    // 👇 جديد: لو فيه قيمة جاهزة في الكنترولر من البداية (مثلاً Edit Profile) نعرضها
    if (widget.controller.text.isNotEmpty) {
      _selectedCity = widget.controller.text;
    }
    _lastCountryCode = widget.selectedCountry?.code;
  }

  @override
  void didUpdateWidget(VCityField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newCode = widget.selectedCountry?.code;
    // لما الدولة تتغير امسح المدينة القديمة
    if (newCode != _lastCountryCode) {
      _lastCountryCode = newCode;
      setState(() => _selectedCity = null);
      widget.controller.clear();
      // 👇 مهم: مينفعش تنادي didChange هنا مباشرة لأننا لسه جوه مرحلة الـ build
      // (didUpdateWidget بتحصل خلال البناء)، فلازم نأخّرها لحد ما الفريم يخلص
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fieldKey.currentState?.didChange(null);
        }
      });
    }
  }

  void _openSheet() {
    if (_cities.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1530),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CitySheet(
        cities: _cities,
        selected: _selectedCity,
        onSelect: (city) {
          setState(() => _selectedCity = city);
          widget.controller.text = city; // ✅ بيكتب في الـ controller للـ Firestore
          // 👇 الأهم: نبلّغ الـ FormField بالقيمة الجديدة عشان الفاليديشن يشوفها
          _fieldKey.currentState?.didChange(city);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasCountry = widget.selectedCountry != null;
    final bool hasCity = _selectedCity != null;

    return FormField<String>(
      key: _fieldKey, // 👈 جديد
      initialValue: _selectedCity, // 👈 جديد
      validator: widget.validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: hasCountry ? _openSheet : null,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: state.hasError
                        ? AppColors.errorColor
                        : hasCountry
                            ? AppColors.fieldBorder
                            : AppColors.fieldBorder.withOpacity(0.4),
                    width: state.hasError ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_city_outlined,
                      size: 20,
                      color: hasCountry
                          ? AppColors.label
                          : AppColors.label.withOpacity(0.4),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hasCity
                            ? _selectedCity!
                            : hasCountry
                                ? 'Select your city'
                                : 'Select a country first',
                        style: TextStyle(
                          color: hasCity ? AppColors.white : AppColors.hint,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: hasCountry
                          ? AppColors.label
                          : AppColors.label.withOpacity(0.4),
                    ),
                  ],
                ),
              ),
            ),

            // Error message — نفس style الـ TextFormField
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(
                    color: AppColors.errorColor,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ══════════════════════════════════════════
//   City Bottom Sheet
// ══════════════════════════════════════════
class _CitySheet extends StatefulWidget {
  final List<String> cities;
  final String? selected;
  final void Function(String) onSelect;

  const _CitySheet({
    required this.cities,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  late List<String> _filtered;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.cities;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = widget.cities
          .where((c) => c.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (_, scroll) => Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select City',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              style: const TextStyle(color: AppColors.white, fontSize: 14),
              cursorColor: AppColors.purpleLight,
              decoration: InputDecoration(
                hintText: 'Search city...',
                hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.label,
                  size: 20,
                ),
                filled: true,
                fillColor: AppColors.fieldBg,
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

          // List
          Expanded(
            child: _filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No cities found',
                      style: TextStyle(color: AppColors.hint, fontSize: 14),
                    ),
                  )
                : ListView.builder(
                    controller: scroll,
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final city = _filtered[i];
                      final isSelected = city == widget.selected;
                      return ListTile(
                        onTap: () => widget.onSelect(city),
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: isSelected
                              ? AppColors.purpleLight
                              : AppColors.label,
                          size: 20,
                        ),
                        title: Text(
                          city,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.purpleLight
                                : AppColors.white,
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.purpleLight,
                                size: 18,
                              )
                            : null,
                        tileColor: isSelected
                            ? AppColors.purpleLight.withOpacity(0.1)
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
