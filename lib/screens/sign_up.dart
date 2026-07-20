import 'package:flutter/material.dart';
import '../core/app_validators.dart';
import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../widgets/v_shared_widgets.dart';
import '../widgets/v_text_field.dart';
import '../widgets/v_password_field.dart';
import '../widgets/v_country_picker_field.dart';
import '../widgets/v_city_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey            = GlobalKey<FormState>();
  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController  = TextEditingController();
  final _phoneController    = TextEditingController();
  final _cityController     = TextEditingController();

  CountryModel? _selectedCountry;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFEF4565) : const Color(0xFF7C3AED),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Email/password sign up ──────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. إنشاء الحساب في Firebase Auth
      final credential = await AuthService.instance.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _nameController.text,
      );

      // 2. حفظ بيانات المستخدم في Firestore
      final uid = credential.user?.uid;
      if (uid != null) {
        final user = UserModel(
          uid: uid,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          country: _selectedCountry?.name ?? '',
          city: _cityController.text.trim(),
        );
        await UserService.saveUser(user);
      }

      // 3. تسجيل خروج عشان يعمل Login صريح (للـ email verification)
      await AuthService.instance.signOut();

      if (!mounted) return;
      _showSnack(
        'Account created! We sent a verification link to your email. '
        'Please sign in to continue.',
      );
      Navigator.pushReplacementNamed(context, AppRoutes.signIn);
    } catch (e) {
      if (!mounted) return;
      _showSnack(AuthService.instance.mapErrorToMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Google sign up/in ────────────────────────────────────────────────────

  Future<void> _signUpWithGoogle() async {
    setState(() => _isGoogleLoading = true);

    try {
      final credential = await AuthService.instance.signInWithGoogle();

      // حفظ بيانات Google في Firestore لو مش موجودة
      final uid = credential.user?.uid;
      if (uid != null) {
        final existing = await UserService.getUser(uid);
        if (existing == null) {
          final user = UserModel(
            uid: uid,
            name: credential.user?.displayName ?? '',
            email: credential.user?.email ?? '',
            phone: '',
            country: '',
            city: '',
          );
          await UserService.saveUser(user);
        }
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      _showSnack(AuthService.instance.mapErrorToMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: VBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 48),
                  const VLogo(),
                  const SizedBox(height: 48),

                  VCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const VBrandTitle(
                          title: 'Create Account',
                          subtitle: 'Start your intelligent travel\nexperience today.',
                        ),
                        const SizedBox(height: 28),

                        const VFieldLabel(text: 'FULL NAME'),
                        const SizedBox(height: 10),
                        VTextField(
                          controller: _nameController,
                          hint: 'e.g. Alex Morgan',
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            if (value.trim().length < 2) {
                              return 'Enter a valid name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        const VFieldLabel(text: 'EMAIL ADDRESS'),
                        const SizedBox(height: 10),
                        VTextField(
                          controller: _emailController,
                          hint: 'name@voyage.ai',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: AppValidators.email,
                        ),
                        const SizedBox(height: 20),

                        const VFieldLabel(text: 'PHONE NUMBER'),
                        const SizedBox(height: 10),
                        VCountryPickerField(
                          phoneController: _phoneController,
                          phoneValidator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Phone is required';
                            }
                            if (value.trim().length < 7) {
                              return 'Enter a valid phone number';
                            }
                            return null;
                          },
                          onCountryChanged: (country) {
                            setState(() => _selectedCountry = country);
                          },
                        ),
                        const SizedBox(height: 20),

                        const VFieldLabel(text: 'CITY'),
                        const SizedBox(height: 10),
                        VCityField(
                          controller: _cityController,
                          selectedCountry: _selectedCountry,
                          validator: AppValidators.city,
                        ),
                        const SizedBox(height: 20),

                        const VFieldLabel(text: 'PASSWORD'),
                        const SizedBox(height: 10),
                        VPasswordField(
                          controller: _passwordController,
                          validator: AppValidators.password,
                        ),
                        const SizedBox(height: 20),

                        const VFieldLabel(text: 'CONFIRM PASSWORD'),
                        const SizedBox(height: 10),
                        VPasswordField(
                          controller: _confirmController,
                          validator: AppValidators.confirmPassword(
                              _passwordController),
                        ),
                        const SizedBox(height: 28),

                        if (_isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: CircularProgressIndicator(
                                color: Color(0xFFA855F7),
                              ),
                            ),
                          )
                        else
                          VButton(label: 'Create Account', onPressed: _submit),

                        const SizedBox(height: 24),
                        const VOrDivider(),
                        const SizedBox(height: 24),

                        if (_isGoogleLoading)
                          const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFA855F7),
                            ),
                          )
                        else
                          VGoogleButton(onPressed: _signUpWithGoogle),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.signIn,
                      ),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                              color: Color(0x80FFFFFF), fontSize: 14),
                          children: [
                            TextSpan(
                              text: 'Log In',
                              style: TextStyle(
                                color: Color(0xFFA855F7),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}