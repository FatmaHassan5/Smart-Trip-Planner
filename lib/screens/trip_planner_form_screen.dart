import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/open_router_config.dart';
import '../services/open_router_service.dart';
import '../services/unsplash_service.dart';
import 'trip_plan_result_screen.dart';
import 'dart:ui';

class TripPlannerFormScreen extends StatefulWidget {
  const TripPlannerFormScreen({super.key});

  @override
  State<TripPlannerFormScreen> createState() => _TripPlannerFormScreenState();
}

class _TripPlannerFormScreenState extends State<TripPlannerFormScreen> {
  final _promptController = TextEditingController();
  bool _isLoading = false;
  String _loadingLabel = 'Designing your trip...';
  String? _errorMessage;

  // Hero background image — لينك Unsplash أو asset محلي، الاتنين شغالين
  static const String _heroBgUrl = 'assets/images/blurimage.jpeg';

  // لون الهيدلاين البنفسجي الفاتح (مطابق للديزاين)
  static const Color _headlineColor = Color(0xFFD9C6F5);

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  /// بنحلل الـ prompt النصي الحر ونستخرج منه city / budget / days
  /// مرنة: مش بترجع null خالص، بتحاول تستنتج أو تحط defaults معقولة
  _TripParams _parsePrompt(String text) {
    // ── Days ──
    int days = 4;
    final daysMatch =
        RegExp(r'(\d+)\s*[- ]?\s*day', caseSensitive: false).firstMatch(text);
    if (daysMatch != null) {
      days = int.tryParse(daysMatch.group(1)!) ?? 4;
    } else if (RegExp(r'\bweekend\b', caseSensitive: false).hasMatch(text)) {
      days = 3;
    } else if (RegExp(r'\b(a |one )?week\b', caseSensitive: false)
        .hasMatch(text)) {
      days = 7;
    }

    // ── Budget ── (بترتيب أولوية: $، budget of، عملات، fallback لأي رقم كبير)
    double? budget;
    final budgetPatterns = <RegExp>[
      RegExp(r'\$\s?(\d[\d,]*(?:\.\d+)?)'),
      RegExp(
        r'(?:budget(?:\s+of|\s+is)?|spend(?:ing)?|cost(?:s)?(?:\s+around)?|around)\s*\$?\s?(\d[\d,]*(?:\.\d+)?)',
        caseSensitive: false,
      ),
      RegExp(r'(\d[\d,]*(?:\.\d+)?)\s?(?:usd|dollars|egp|pounds|le)\b',
          caseSensitive: false),
    ];
    for (final pattern in budgetPatterns) {
      final m = pattern.firstMatch(text);
      if (m != null) {
        budget = double.tryParse(m.group(1)!.replaceAll(',', ''));
        if (budget != null) break;
      }
    }
    // fallback: أي رقم 3 خانات فأكتر مش ملتصق بـ "day"
    if (budget == null) {
      final m = RegExp(r'(?<!\d)(\d{3,}(?:,\d{3})*)(?!\s*-?\s*day)',
              caseSensitive: false)
          .firstMatch(text);
      if (m != null) budget = double.tryParse(m.group(1)!.replaceAll(',', ''));
    }
    budget ??= 1500; // default لو معدش عرفنا نستنتج بادجت

    // ── City ──
    String? city;
    final cityMatch = RegExp(
      r'\b(?:to|in|at|near|around|visit(?:ing)?)\s+(?!a\b|the\b|my\b)([A-Za-z][a-zA-Z\s]{1,25}?)(?:\s+(?:with|for|on|and)\b|[,.!?]|$)',
      caseSensitive: false,
    ).firstMatch(text);
    if (cityMatch != null) city = cityMatch.group(1)?.trim();

    // fallback: أي كلمة Capital مش "AI" أو "I"
    if (city == null || city.isEmpty) {
      final candidates = RegExp(r'\b([A-Z][a-zA-Z]{2,})\b')
          .allMatches(text)
          .map((m) => m.group(1)!)
          .where((w) => w != 'AI')
          .toList();
      if (candidates.isNotEmpty) city = candidates.first;
    }
    city ??= 'a great destination'; // default أخير لو فشل كل شيء

    return _TripParams(city: city, budget: budget, days: days);
  }


Future<void> _generatePlan() async {
  final text = _promptController.text.trim();
  if (text.isEmpty) {
    setState(() => _errorMessage = 'Please describe your dream trip first');
    return;
  }

  final params = _parsePrompt(text);

  setState(() {
    _isLoading = true;
    _errorMessage = null;
    _loadingLabel = 'Designing your hotel & itinerary...';
  });

  try {
    // ✅ await هنا بس
    final session = await OpenRouterService.generateTripPlan(
      apiKey: OpenRouterConfig.apiKey,
      city: params.city,
      budget: params.budget,
      days: params.days,
    );

    if (!mounted) return;
    setState(() => _loadingLabel = 'Finding the perfect hotel photo...');

    // ✅ مفيش await — هي sync عادية
    final imageUrl = await UnsplashService.fetchHotelImageUrl(
  hotel: session.plan.hotel,
  city: params.city,
);

    final finalPlan = session.plan.copyWithHotelImage(imageUrl);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TripPlanResultScreen(
          initialPlan: finalPlan,
          initialHistory: session.history,
          city: params.city,
          budget: params.budget,
          days: params.days,
        ),
      ),
    );
  } catch (e) {
    debugPrint('❌ PLAN GENERATION ERROR: $e');
    setState(() => _errorMessage = 'Something went wrong. Please try again.');
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: Stack(
        children: [
          // ── Hero background image (asset أو network تلقائيًا) ──
          Positioned.fill(
            child: _heroBgUrl.startsWith('http')
                ? Image.network(
                    _heroBgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  )
                : Image.asset(
                    _heroBgUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
          ),

          // ── Dark gradient overlay فوق الصورة ──
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.45),
                    AppColors.bgTop.withOpacity(0.80),
                    AppColors.bgTop,
                  ],
                  stops: const [0.0, 0.45, 0.75],
                ),
              ),
            ),
          ),

          // ── Main content ──
          SafeArea(
            child: Column(
              children: [
                _FormHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),

                        // Tag line
                        Text(
                          'PERFECT JOURNEYS START HERE',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Hero headline — كبير وبنفسجي زي الديزاين
                        const Text(
                          'Describe your dream trip and let AI build your perfect itinerary',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _headlineColor,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── Glassmorphism input card ──
                        _GlassInputCard(
                          controller: _promptController,
                          isLoading: _isLoading,
                        ),

                        if (_errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.errorColor, fontSize: 13),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // ── Generate button ──
                        _GenerateButton(
                          isLoading: _isLoading,
                          loadingLabel: _loadingLabel,
                          onPressed: _generatePlan,
                        ),

                        const SizedBox(height: 16),
                        Text(
                          'Powered by VoyageAI Orbital Engine',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Parsed params ──
class _TripParams {
  final String city;
  final double budget;
  final int days;
  const _TripParams({required this.city, required this.budget, required this.days});
}

// ══════════════════════════════════════════
//   Header
// ══════════════════════════════════════════
class _FormHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
          ),
          const Text(
            'AI Trip Planner',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700),
          ),
          const Icon(Icons.auto_awesome_rounded,
              color: AppColors.purpleLight, size: 20),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Glassmorphism Input Card
// ══════════════════════════════════════════
class _GlassInputCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;

  const _GlassInputCard({required this.controller, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.18),
            width: 1,
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  enabled: !isLoading,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.5,
                  ),
                  cursorColor: AppColors.purpleLight,
                  maxLines: 6,
                  minLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText:
                        'e.g. I want a relaxing 4-day trip to Dubai with a budget of \$1500',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.40),
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.only(top: 14, bottom: 8),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // Mic icon
                    _GlassIconBtn(
                      icon: Icons.mic_none_rounded,
                      onTap: () {},
                    ),
                    const SizedBox(width: 10),
                    // Attachment icon
                    _GlassIconBtn(
                      icon: Icons.attach_file_rounded,
                      onTap: () {},
                    ),
                    const SizedBox(width: 10),
                    // ── Tip text داخل Expanded عشان مايعملش overflow ──
                    Expanded(
                      child: Text(
                        'Tip: Mention the city and budget in your description for best results!',
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.40),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Generate Button
// ══════════════════════════════════════════
class _GenerateButton extends StatelessWidget {
  final bool isLoading;
  final String loadingLabel;
  final VoidCallback onPressed;
  const _GenerateButton({
    required this.isLoading,
    required this.loadingLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.purpleDark, AppColors.purpleLight],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.purpleLight.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28)),
          ),
          child: isLoading
              ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(loadingLabel,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ])
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Generate Trip Plan',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}