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
  
}