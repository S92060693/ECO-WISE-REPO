import 'dart:async';
import 'package:flutter/material.dart';

import '../services/eco_wise_navigation.dart';
import 'eco_wise_chat_store.dart';

enum MoreGuideType {
  banner1,
  banner2,
}

class MoreButtonScreen extends StatefulWidget {
  final MoreGuideType guideType;

  const MoreButtonScreen({
    super.key,
    this.guideType = MoreGuideType.banner1,
  });

  @override
  State<MoreButtonScreen> createState() => _MoreButtonScreenState();
}
class _MoreButtonScreenState extends State<MoreButtonScreen> {
  // ============================================================
  // COLORS & TOKENS
  // ============================================================

  final Color primaryGreen = const Color(0xFF073D36);
  final Color primaryYellow = const Color(0xFFFFB333);
  final Color surfaceTint = const Color(0xFFF4F6F5);
  final Color borderTint = const Color(0xFFE3E8E6);

  // ============================================================
  // LOADING STATE
  // ============================================================

  double loadingProgress = 0.0;
  bool isLoading = true;
  Timer? loadingTimer;

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();
    startLoading();
  }

  void startLoading() {
    loadingTimer = Timer.periodic(
      const Duration(milliseconds: 45),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          loadingProgress += 0.06;
          if (loadingProgress >= 1.0) {
            loadingProgress = 1.0;
            isLoading = false;
            timer.cancel();
          }
        });
      },
    );
  }
  @override
  void dispose() {
    loadingTimer?.cancel();
    super.dispose();
  }

  void goBack() => Navigator.pop(context);

  // ============================================================
  // MODERN UI HELPERS
  // ============================================================

  Widget _heroBanner({
    required String imagePath,
    required String headline,
    required String subtitle,
    required Color fallbackColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 204,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: fallbackColor),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Image.asset(
                        'assets/images/eco_wise_white_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          style: TextStyle(
                            color: primaryYellow,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
Widget _articleHeader({
    required String title,
    required String deck,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: primaryGreen,
            height: 1.25,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          deck,
          textAlign: TextAlign.justify,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 2,
          decoration: BoxDecoration(
            color: primaryYellow,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 20,
            margin: const EdgeInsets.only(top: 1, right: 10),
            decoration: BoxDecoration(
              color: primaryYellow,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: primaryGreen,
                height: 1.28,
              ),
            ),
          ),
        ],
      ),
    );
  }
