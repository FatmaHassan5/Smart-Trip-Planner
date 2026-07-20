import 'package:flutter/material.dart';
import '../core/app_colors.dart';

// ─────────────────────────────────────────────
//  Background Gradient
// ─────────────────────────────────────────────
class VBackground extends StatelessWidget {
  final Widget child;
  const VBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.5, 1.0],
          colors: [AppColors.bgTop, AppColors.bgMid, AppColors.bgBottom],
        ),
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
//  Logo
// ─────────────────────────────────────────────
class VLogo extends StatelessWidget {
  const VLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.purpleLight, AppColors.purpleMid],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.purpleLight.withOpacity(0.45),
              blurRadius: 32,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Icon(Icons.explore_rounded, color: Colors.white, size: 38),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Card Container
// ─────────────────────────────────────────────
class VCard extends StatelessWidget {
  final Widget child;
  const VCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(color: AppColors.cardGlow, blurRadius: 40),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
//  Title + Subtitle
// ─────────────────────────────────────────────
class VBrandTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const VBrandTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
            letterSpacing: -0.5,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: const TextStyle(fontSize: 14, color: AppColors.sub, height: 1.5),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Field Label (مع action اختياري زي "Forgot?")
// ─────────────────────────────────────────────
class VFieldLabel extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const VFieldLabel({super.key, required this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.label,
            letterSpacing: 1.2,
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.purpleLight,
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Purple Gradient Button
// ─────────────────────────────────────────────
class VButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const VButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.purpleDark, AppColors.purpleLight],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.purpleLight.withOpacity(0.30),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  OR Divider
// ─────────────────────────────────────────────
class VOrDivider extends StatelessWidget {
  const VOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withOpacity(0.12), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'OR CONTINUE WITH',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.35),
              letterSpacing: 1.1,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.white.withOpacity(0.12), thickness: 1)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Google Button
// ─────────────────────────────────────────────
class VGoogleButton extends StatelessWidget {
  final VoidCallback onPressed;
  const VGoogleButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withOpacity(0.15)),
          backgroundColor: const Color(0xFF1C1838),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const VGoogleLogo(),
            const SizedBox(width: 12),
            Text(
              'Google Account',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Google Logo (CustomPaint)
// ─────────────────────────────────────────────
class VGoogleLogo extends StatelessWidget {
  const VGoogleLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r      = size.width / 2 - size.width * 0.09;
    final rect   = Rect.fromCircle(center: center, radius: r);
    final sw     = size.width * 0.18;

    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -0.35, 1.20, false, arc(const Color(0xFF4285F4)));
    canvas.drawArc(rect, -3.49, 2.44, false, arc(const Color(0xFFEA4335)));
    canvas.drawArc(rect,  0.85, 1.20, false, arc(const Color(0xFFFBBC05)));
    canvas.drawArc(rect,  2.05, 1.44, false, arc(const Color(0xFF34A853)));

    canvas.drawLine(
      center,
      Offset(size.width * 0.95, center.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
