import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_validators.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../widgets/v_shared_widgets.dart';
import '../widgets/v_text_field.dart';
import '../widgets/v_password_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey            = GlobalKey<FormState>();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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

  // ── Email/password sign in ──────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      final user = AuthService.instance.currentUser;

      if (user != null && !user.emailVerified) {
        // Email not verified yet — block access to Home and show the
        // verification dialog instead.
        if (!mounted) return;
        setState(() => _isLoading = false);
        await _showVerificationDialog();
        return;
      }

      if (!mounted) return;
      _showSnack('Login Successful ✅');
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      _showSnack(AuthService.instance.mapErrorToMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Google sign in ──────────────────────────────────────────────────────

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);

    try {
      await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      // Google accounts are already verified — go straight to Home.
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      _showSnack(AuthService.instance.mapErrorToMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  // ── Email verification dialog ───────────────────────────────────────────

  Future<void> _showVerificationDialog() async {
    bool isChecking = false;
    bool isResending = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Verify your email',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              content: Text(
                'We sent a verification link to ${_emailController.text.trim()}. '
                'Please check your inbox, then tap "I\'ve verified" below.',
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13.5),
              ),
              actions: [
                TextButton(
                  onPressed: isResending
                      ? null
                      : () async {
                          setDialogState(() => isResending = true);
                          try {
                            await AuthService.instance.resendVerificationEmail();
                            if (context.mounted) {
                              _showSnack('Verification email resent ✅');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              _showSnack(
                                AuthService.instance.mapErrorToMessage(e),
                                isError: true,
                              );
                            }
                          } finally {
                            setDialogState(() => isResending = false);
                          }
                        },
                  child: Text(
                    isResending ? 'Sending...' : 'Resend Email',
                    style: const TextStyle(color: AppColors.purpleLight),
                  ),
                ),
                ElevatedButton(
                  onPressed: isChecking
                      ? null
                      : () async {
                          setDialogState(() => isChecking = true);
                          final verified = await AuthService.instance.checkEmailVerified();
                          setDialogState(() => isChecking = false);

                          if (verified) {
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                            if (mounted) {
                              Navigator.pushReplacementNamed(context, AppRoutes.home);
                            }
                          } else if (context.mounted) {
                            _showSnack(
                              'Still not verified. Please check your inbox.',
                              isError: true,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purpleLight,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(isChecking ? 'Checking...' : "I've verified"),
                ),
              ],
            );
          },
        );
      },
    );

    // If the dialog was dismissed without verifying, sign the user out
    // so they don't stay in a half-signed-in state.
    final stillSignedIn = AuthService.instance.currentUser;
    if (stillSignedIn != null && !stillSignedIn.emailVerified) {
      await AuthService.instance.signOut();
    }
  }

  // ── Forgot password ─────────────────────────────────────────────────────

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController =
        TextEditingController(text: _emailController.text.trim());
    bool isSending = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Reset Password',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your email and we\'ll send you a link to reset your password.',
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'name@voyage.ai',
                      hintStyle: const TextStyle(color: AppColors.hint),
                      filled: true,
                      fillColor: AppColors.fieldBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.fieldBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.fieldBorder),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.label)),
                ),
                ElevatedButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty || AppValidators.email(email) != null) {
                            _showSnack('Please enter a valid email', isError: true);
                            return;
                          }

                          setDialogState(() => isSending = true);
                          try {
                            await AuthService.instance.sendPasswordResetEmail(email);
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                            if (mounted) {
                              _showSnack('Password reset link sent to $email ✅');
                            }
                          } catch (e) {
                            setDialogState(() => isSending = false);
                            if (mounted) {
                              _showSnack(
                                AuthService.instance.mapErrorToMessage(e),
                                isError: true,
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purpleLight,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(isSending ? 'Sending...' : 'Send Link'),
                ),
              ],
            );
          },
        );
      },
    );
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
                          title: 'Welcome Back',
                          subtitle: 'Log in to your intelligent travel\nassistant.',
                        ),
                        const SizedBox(height: 28),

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

                        VFieldLabel(
                          text: 'PASSWORD',
                          action: 'Forgot?',
                          onAction: _showForgotPasswordDialog,
                        ),
                        const SizedBox(height: 10),
                        VPasswordField(
                          controller: _passwordController,
                          validator: AppValidators.password,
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
                          VButton(label: 'Log In', onPressed: _submit),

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
                          VGoogleButton(onPressed: _signInWithGoogle),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.signUp),
                      child: RichText(
                        text: const TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(color: Color(0x80FFFFFF), fontSize: 14),
                          children: [
                            TextSpan(
                              text: 'Sign Up',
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