import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firebase_account_service.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'waiting_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialUsername;
  final String? initialNic;

  const ForgotPasswordScreen({
    super.key,
    this.initialUsername,
    this.initialNic,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // ============================================================
  // ECO WISE COLORS
  // ============================================================

  static const Color primaryGreen = Color(0xFF073D36);
  static const Color primaryYellow = Color(0xFFFFB333);
  static const Color backgroundColor = Color(0xFFF2F5F4);


  // ============================================================
  // CONTROLLERS
  // ============================================================

  final _formKey = GlobalKey<FormState>();

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController nicController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // ============================================================
  // VARIABLES
  // ============================================================

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isResetting = false;

  // ============================================================
  // INIT STATE
  // ============================================================

  @override
  void initState() {
    super.initState();
    if (widget.initialUsername != null && widget.initialUsername!.isNotEmpty) {
      usernameController.text = widget.initialUsername!;
    }
    if (widget.initialNic != null && widget.initialNic!.isNotEmpty) {
      nicController.text = widget.initialNic!;
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    usernameController.dispose();
    nicController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ============================================================
  // RESET PASSWORD
  // ============================================================

  Future<void> resetPassword() async {
    if (isResetting) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String username = usernameController.text.trim();
    final String nic = nicController.text.trim().toUpperCase();
    final String password = passwordController.text;

    FocusScope.of(context).unfocus();

    setState(() {
      isResetting = true;
    });
    final Stopwatch resetTimer = Stopwatch()..start();

    final String role;
    try {
      role = await FirebaseAccountService.verifyPasswordResetAccount(
        username: username,
        nic: nic,
      ).timeout(const Duration(seconds: 10));
    } on AccountServiceException catch (e) {
      if (!mounted) return;
      setState(() => isResetting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    } on TimeoutException {
      if (!mounted) return;
      setState(() => isResetting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Connection timed out. Please check your internet and Firebase setup.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => isResetting = false);
      final message = e.code == 'permission-denied'
          ? 'Firebase permission denied. Please check Firestore security rules.'
          : 'Password reset failed: ${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => isResetting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to connect to Firebase. Please try again.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // Ensure the Reset button loading animation runs for 3 seconds total.
    final Duration remaining = const Duration(seconds: 3) - resetTimer.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isResetting = false;
    });

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (context) => OtpConfirmationScreen(
          username: username,
          role: role,
          pendingAction: WaitingApprovalAction.passwordReset(
            username: username,
            nic: nic,
            newPassword: password,
          ),
        ),
      ),
      (route) => false,
    );
  }

  // ============================================================
  // SIGN UP
  // ============================================================

  void signUp() {
    if (isResetting) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const SignupScreen(),
      ),
    );
  }

  void _handleBack() {
    if (isResetting) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          onTap: isResetting ? null : _handleBack,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: primaryGreen.withValues(alpha: 0.16),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: primaryGreen,
                ),
                SizedBox(width: 2),
                Text(
                  'Back',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // ============================================================
  // MAIN UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildBackButton(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 19,
                    vertical: 12,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: _buildResetForm(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ECO WISE LOGO
  // ============================================================

  Widget _buildLogo({double fontSize = 32}) {
    return Image.asset(
      'assets/images/eco_wise_logo.png',
      width: 265,
      height: 120,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'ECO ',
                style: TextStyle(
                  color: primaryYellow,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: 'WISE',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // RESET PASSWORD FORM
  // ============================================================

  Widget _buildResetForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 19,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),

            Center(child: _buildLogo()),

            const SizedBox(height: 24),

            const Text(
              'RESET PASSWORD',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 36),

            // USERNAME
            _buildTextField(
              controller: usernameController,
              hint: 'Username',
              icon: Icons.person_outline,
              enabled: !isResetting,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your username';
                }
                return null;
              },
            ),

            const SizedBox(height: 17),

            // NIC NUMBER
            _buildTextField(
              controller: nicController,
              hint: 'NIC Number',
              icon: Icons.badge_outlined,
              enabled: !isResetting,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your NIC number';
                }
                final nic = value.trim().toUpperCase();
                final validNic =
                    RegExp(r'^(?:[0-9]{9}[VX]|[0-9]{12})$').hasMatch(nic);
                if (!validNic) {
                  return 'Enter a valid NIC number';
                }
                return null;
              },
            ),

            const SizedBox(height: 17),

            // NEW PASSWORD
            _buildTextField(
              controller: passwordController,
              hint: 'New Password',
              icon: Icons.lock_outline,
              enabled: !isResetting,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                onPressed: isResetting
                    ? null
                    : () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a new password';
                }
                if (value.length < 6) {
                  return 'Password must contain at least 6 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 17),

            // CONFIRM PASSWORD
            _buildTextField(
              controller: confirmPasswordController,
              hint: 'Confirm Password',
              icon: Icons.lock_reset_outlined,
              enabled: !isResetting,
              obscureText: obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => resetPassword(),
              suffixIcon: IconButton(
                onPressed: isResetting
                    ? null
                    : () {
                        setState(() {
                          obscureConfirmPassword = !obscureConfirmPassword;
                        });
                      },
                icon: Icon(
                  obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password';
                }
                if (value != passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),

            const SizedBox(height: 30),

            // RESET BUTTON
            _buildPrimaryButton(
              title: 'Reset',
              isLoading: isResetting,
              onPressed: isResetting ? null : resetPassword,
            ),

            const SizedBox(height: 22),

            // SIGN UP FOOTER
            _buildSignUpText(busy: isResetting),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // REUSABLE INPUT FIELD
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool enabled = true,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputAction? textInputAction,
    ValueChanged<String>? onFieldSubmitted,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Colors.grey,
        ),
        prefixIcon: Icon(
          icon,
          color: primaryGreen,
          size: 21,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.8,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.8,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryYellow,
            width: 2.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildSignUpText({required bool busy}) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            "Didn't have an account? ",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          GestureDetector(
            onTap: busy ? null : signUp,
            child: const Text(
              'Sign Up',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD32F2F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
  // PRIMARY BUTTON
  // ============================================================

  Widget _buildPrimaryButton({
    required String title,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          disabledBackgroundColor: primaryGreen,
          foregroundColor: primaryYellow,
          disabledForegroundColor: primaryYellow,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: isLoading
            ? LoadingDots(color: primaryYellow)
            : Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  // ============================================================
  // SIGN UP LINK
  // ============================================================

  Widget _buildSignUpText({required bool busy}) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            "Didn't have an account? ",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          GestureDetector(
            onTap: busy ? null : signUp,
            child: const Text(
              'Sign Up',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFFD32F2F),
              ),
            ),
          ),
        ],
      ),
    );
  }


// ================================================================
// 4 DOT ROTATING LOADING ANIMATION
// ================================================================

class LoadingDots extends StatefulWidget {
  final Color color;
  const LoadingDots({super.key, this.color = const Color(0xFFFFB333)});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return CustomPaint(
            painter: LoadingDotsPainter(
              controller.value,
              color: widget.color,
            ),
          );
        },
      ),
    );
  }
}

// ================================================================
// LOADING DOTS PAINTER
// ================================================================

class LoadingDotsPainter extends CustomPainter {
  final double progress;
  final Color color;

  LoadingDotsPainter(this.progress, {this.color = const Color(0xFFFFB333)});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;

    const double radius = 8;
    const int dotCount = 4;

    for (int i = 0; i < dotCount; i++) {
      final double angle = (2 * pi / dotCount) * i + (progress * 2 * pi);
      final double x = centerX + cos(angle) * radius;
      final double y = centerY + sin(angle) * radius;
      canvas.drawCircle(Offset(x, y), 2.3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant LoadingDotsPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}