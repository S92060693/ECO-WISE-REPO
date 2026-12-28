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

  
}