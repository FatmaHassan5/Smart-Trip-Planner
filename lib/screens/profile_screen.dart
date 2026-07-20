import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_colors.dart';
import '../core/app_locale.dart';
import '../data/profile_image_controller.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import 'dashboard_screen.dart';
import 'profile_sub_screens.dart';

/// ProfileScreen — Merged Version
///
/// ✅ من الكود الأول:
///   - صورة البروفايل قابلة للتغيير عن طريق علامة "+" فوق الأفاتار
///   - bottom sheet فيه "من المعرض" / "تصوير بالكاميرا" / "إزالة الصورة"
///   - image_picker + ProfileImageController
///   - كل النصوص متترجمة عبر LocaleController
///   - Dashboard menu item
///
/// ✅ من الكود الثاني:
///   - تحميل بيانات UserModel من Firestore عبر UserService
///   - عرض المدينة والدولة (city + country) تحت الإيميل
///   - Loading state (CircularProgressIndicator)
///   - Fallback سلسلة: Firestore → Firebase Auth → default
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  UserModel? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      ProfileImageController.instance.loadForUser(uid);
    }
    LocaleController.instance.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    LocaleController.instance.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() => setState(() {});

  String _t(String key) => LocaleController.instance.t(key);

  Future<void> _loadUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final user = await UserService.getUser(uid);
      if (mounted) setState(() => _user = user);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Log Out: AlertDialog حقيقي مع Firebase ──
  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(_t('logOutConfirmTitle'),
            style: const TextStyle(color: Colors.white)),
        content: Text(
          _t('logOutConfirmMessage'),
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              _t('logOut'),
              style: const TextStyle(color: Color(0xFFEF4565)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await AuthService.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.signIn,
          (route) => false,
        );
      }
    }
  }

  // ── اختيار/تغيير صورة البروفايل ──
  void _openImageOptions(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;

    final hasImage = ProfileImageController.instance.hasImage;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF12101F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                hasImage ? _t('changeProfilePhoto') : _t('addProfilePhoto'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              _ImageOptionTile(
                icon: Icons.photo_library_outlined,
                label: _t('chooseFromGallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(uid, ImageSource.gallery);
                },
              ),
              _ImageOptionTile(
                icon: Icons.photo_camera_outlined,
                label: _t('takePhoto'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(uid, ImageSource.camera);
                },
              ),
              if (hasImage)
                _ImageOptionTile(
                  icon: Icons.delete_outline_rounded,
                  label: _t('removePhoto'),
                  isDestructive: true,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await ProfileImageController.instance.removeImage(uid);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(String uid, ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      await ProfileImageController.instance.setImage(uid, picked.path);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('photoUpdated')),
          backgroundColor: const Color(0xFF7C3AED),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not access camera/gallery: $e'),
          backgroundColor: const Color(0xFFEF4565),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? firebaseUser = AuthService.instance.currentUser;

    // الاسم: Firestore أولاً ثم Firebase Auth كـ fallback ثم default
    final displayName = (_user?.name.trim().isNotEmpty ?? false)
        ? _user!.name.trim()
        : (firebaseUser?.displayName?.trim().isNotEmpty ?? false)
            ? firebaseUser!.displayName!.trim()
            : _t('traveler');

    // الإيميل: Firestore أولاً ثم Firebase Auth
    final email = _user?.email ?? firebaseUser?.email ?? '—';

    // المدينة والدولة من Firestore
    final city = _user?.city ?? '';
    final country = _user?.country ?? '';
    final locationLine =
        [city, country].where((s) => s.isNotEmpty).join(', ');

    final initials = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: _loading
            ? const Center(
                child:
                    CircularProgressIndicator(color: Color(0xFFA855F7)),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                children: [
                  Text(
                    _t('profile'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Avatar: صورة مختارة أو initials من Firebase/Firestore ──
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _openImageOptions(context),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedBuilder(
                                animation:
                                    ProfileImageController.instance,
                                builder: (context, _) {
                                  final path = ProfileImageController
                                      .instance.imagePath;
                                  final hasCustomImage =
                                      path != null &&
                                          File(path).existsSync();

                                  return Container(
                                    width: 96,
                                    height: 96,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.fieldBg,
                                      border: Border.all(
                                          color: AppColors.purpleLight,
                                          width: 2),
                                    ),
                                    alignment: Alignment.center,
                                    child: hasCustomImage
                                        ? ClipOval(
                                            child: Image.file(
                                              File(path),
                                              width: 96,
                                              height: 96,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Text(
                                            initials,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 28,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  );
                                },
                              ),
                              // ── علامة "+" لإضافة/تغيير الصورة ──
                              Positioned(
                                bottom: -2,
                                right: -2,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.purpleLight,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.bgTop,
                                      width: 2.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 13.5,
                          ),
                        ),
                        // ── المدينة والدولة من Firestore ──
                        if (locationLine.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: Colors.white.withOpacity(0.4),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                locationLine,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Menu items ──
                  _ProfileMenuItem(
                    icon: Icons.dashboard_outlined,
                    label: _t('dashboard'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DashboardScreen()),
                    ),
                  ),
                  _ProfileMenuItem(
                    icon: Icons.settings_outlined,
                    label: _t('settings'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  _ProfileMenuItem(
                    icon: Icons.notifications_outlined,
                    label: _t('notifications'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const NotificationsScreen()),
                    ),
                  ),
                  _ProfileMenuItem(
                    icon: Icons.help_outline_rounded,
                    label: _t('helpSupport'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const HelpSupportScreen()),
                    ),
                  ),
                  _ProfileMenuItem(
                    icon: Icons.logout_rounded,
                    label: _t('logOut'),
                    isDestructive: true,
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Image option tile (inside bottom sheet)
// ══════════════════════════════════════════
class _ImageOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ImageOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? const Color(0xFFEF4565) : Colors.white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//   Profile menu item
// ══════════════════════════════════════════
class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isDestructive ? const Color(0xFFEF4565) : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.white.withOpacity(0.3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}