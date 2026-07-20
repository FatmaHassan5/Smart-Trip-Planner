/// OnboardingModel
///
/// شكل البيانات اللي بتتكرر في كل صفحة Onboarding.
/// كل الصفحات دلوقتي ليها صورة (image مش null).
/// لو الصفحة ليها badges (زي صفحة الفنادق)، الصورة بتتعرض
/// جوه كارت الفنادق نفسه (بدل الدائرة وأيقونة السرير) مع
/// الاحتفاظ بالـ Badges والنجوم والأيقونتين الخارجيتين.
class OnboardingModel {
  /// مسار الصورة (مطلوب لكل الصفحات دلوقتي)
  final String? image;

  final String title;
  final String description;
  final bool showBackButton;

  /// Badges صغيرة تظهر جوه كارت الفنادق (مثال: "Luxury", "Eco-Friendly")
  final List<String> badges;

  OnboardingModel({
    this.image,
    required this.title,
    required this.description,
    this.showBackButton = false,
    this.badges = const [],
  });
}

/// قائمة الصفحات الثلاثة بالترتيب اللي ظاهر في التصميم.
final List<OnboardingModel> onboardingPages = [
  OnboardingModel(
    image: 'assets/images/onboarding1.png',
    title: 'Explore the World',
    description:
        'Embark on journeys powered by deep intelligence. Discover destinations tailored to your unique travel soul.',
  ),
  OnboardingModel(
    // الصورة هنا هتتعرض جوه كارت الفنادق بدل الدائرة وأيقونة السرير
    image: 'assets/images/unnamed4.png',
    title: 'Find the Best Hotels',
    description:
        'Discover hand-picked luxury stays tailored to your preferences and budget.',
    showBackButton: true,
    badges: const ['Luxury', 'Eco-Friendly'],
  ),
  OnboardingModel(
    image: 'assets/images/unnamed1.png',
    title: 'Smart AI Planner',
    description:
        'Let our intelligent assistant craft your perfect day-by-day itinerary in seconds, tailored to your unique travel style.',
    showBackButton: true,
  ),
];
