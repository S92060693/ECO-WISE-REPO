import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/eco_wise_gps_settings.dart';
import '../services/eco_wise_navigation.dart';
import '../services/eco_wise_session_service.dart';
import '../services/eco_wise_store.dart';
import '../services/firebase_inquiry_service.dart';
import '../widgets/eco_wise_chat_button.dart';
import '../widgets/eco_wise_dialog.dart';
import '../widgets/eco_wise_notification_button.dart';
import 'check_waste_screen.dart';
import 'complain_screen.dart';
import 'complaint_history_screen.dart';
import 'eco_wise_chat_store.dart';
import 'help_support_screen.dart';
import 'login_screen.dart';
import 'more_button_screen.dart';
import 'my_profile_screen.dart';
import 'new_inquiry_screen.dart';
import 'notification_screen.dart';
import 'resident_activities_screen.dart';
import 'setting_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  // ============================================================
  // COLORS
  // ============================================================

  final Color primaryGreen = const Color(0xFF073D36);
  final Color primaryYellow = const Color(0xFFFFB333);
  final Color cardBackgroundColor = const Color(0xFFECECEC);


    // ============================================================
  // CATEGORIES DATA
  // ============================================================

  final List<Map<String, String>> categories = [
    {'title': 'Organic', 'iconPath': 'assets/images/organic.png'},
    {'title': 'Paper', 'iconPath': 'assets/images/paper.png'},
    {'title': 'Plastic', 'iconPath': 'assets/images/plastic.png'},
    {'title': 'Glass', 'iconPath': 'assets/images/glass.png'},
    {'title': 'Metal', 'iconPath': 'assets/images/metal.png'},
    {'title': 'Electronic', 'iconPath': 'assets/images/electronic.png'},
    {'title': 'Textile', 'iconPath': 'assets/images/textile.png'},
    {'title': 'Hazardous', 'iconPath': 'assets/images/hazardous.png'},
  ];


    // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();
    selectedBottomNavIndex = widget.initialBottomNavIndex;
    EcoWiseNavigation.currentRole = ChatSenderRole.resident;
    FirebaseInquiryService.ensureSync();
    EcoWiseGpsSettings.autoDetectGps.addListener(_onGpsSettingChanged);
    _loadLogoMarkerIcon();
    _loadKundasaleMarkerIcon();
    _syncPermissionState(requestIfMissing: true).then((granted) {
      if (granted && mounted && EcoWiseGpsSettings.autoDetectGps.value) {
        setState(() => _isSharingLocation = true);
        _startLiveLocationStream();
        _fetchInitialLivePosition().catchError((_) {});
      }
    });
  }

  void _onGpsSettingChanged() {
    if (!mounted) return;
    if (!EcoWiseGpsSettings.autoDetectGps.value) {
      _stopLiveLocationStream();
      setState(() => _isSharingLocation = false);
    } else {
      _syncPermissionState(requestIfMissing: true).then((granted) {
        if (granted && mounted) {
          setState(() => _isSharingLocation = true);
          _startLiveLocationStream();
          _fetchInitialLivePosition().catchError((_) {});
        }
      });
    }
    setState(() {});
  }

  @override
  void dispose() {
    EcoWiseGpsSettings.autoDetectGps.removeListener(_onGpsSettingChanged);
    _positionSubscription?.cancel();
    try {
      _mapController?.dispose();
    } catch (_) {}
    _mapController = null;
    super.dispose();
  }

  Future<void> _loadLogoMarkerIcon() async {
    const double markerSize = 44.0;
    const double pixelRatio = 3.0;
    try {
      final rawData = await rootBundle.load('assets/images/resident_icon.png');
      final codec = await ui.instantiateImageCodec(
        rawData.buffer.asUint8List(),
        targetWidth: (markerSize * pixelRatio).round(),
        targetHeight: (markerSize * pixelRatio).round(),
      );
      final frame = await codec.getNextFrame();
      final ui.Image iconImage = frame.image;
      final byteData =
          await iconImage.toByteData(format: ui.ImageByteFormat.png);
      iconImage.dispose();
      if (byteData == null || !mounted) return;
      final icon = BitmapDescriptor.bytes(
        byteData.buffer.asUint8List(),
        imagePixelRatio: pixelRatio,
      );
      setState(() => _logoMarkerIcon = icon);
    } catch (_) {
      // Keeps BitmapDescriptor.defaultMarker if resident_icon.png fails to load.
    }
  }

  Future<void> _loadKundasaleMarkerIcon() async {
    const String label = 'Kundasale Pradeshiya Sabha';
    const double pixelRatio = 3.0;
    const double iconSize = 56.0;
    const double gap = 2.0;
    const double margin = 4.0;

    try {
      final rawData = await rootBundle.load('assets/images/admin_icon.png');
      final codec = await ui.instantiateImageCodec(
        rawData.buffer.asUint8List(),
        targetWidth: (iconSize * pixelRatio).round(),
        targetHeight: (iconSize * pixelRatio).round(),
      );
      final frame = await codec.getNextFrame();
      final ui.Image iconImage = frame.image;

      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: primaryGreen,
            fontSize: 12.0,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final double textWidth = textPainter.width;
      final double textHeight = textPainter.height;
      final double totalWidth =
          (iconSize > textWidth ? iconSize : textWidth) + margin * 2;
      final double totalHeight = iconSize + gap + textHeight + margin * 2;
      final double anchorY = (margin + iconSize / 2) / totalHeight;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(pixelRatio, pixelRatio);

      final double iconLeft = (totalWidth - iconSize) / 2;
      const double iconTop = margin;
      final srcRect = Rect.fromLTWH(
        0,
        0,
        iconImage.width.toDouble(),
        iconImage.height.toDouble(),
      );
      final dstRect = Rect.fromLTWH(iconLeft, iconTop, iconSize, iconSize);
      canvas.drawImageRect(
        iconImage,
        srcRect,
        dstRect,
        Paint()..filterQuality = FilterQuality.high,
      );

      final double textLeft = (totalWidth - textWidth) / 2;
      final double textTop = margin + iconSize + gap;
      textPainter.paint(canvas, Offset(textLeft, textTop));

      final picture = recorder.endRecording();
      final finalImage = await picture.toImage(
        (totalWidth * pixelRatio).ceil(),
        (totalHeight * pixelRatio).ceil(),
      );
      final byteData =
          await finalImage.toByteData(format: ui.ImageByteFormat.png);

      iconImage.dispose();
      finalImage.dispose();

      if (byteData == null || !mounted) return;
      final icon = BitmapDescriptor.bytes(
        byteData.buffer.asUint8List(),
        imagePixelRatio: pixelRatio,
      );
      setState(() {
        _kundasaleMarkerIcon = icon;
        _kundasaleMarkerAnchorY = anchorY;
      });
    } catch (_) {
      // Keeps BitmapDescriptor.defaultMarker if admin_icon.png fails to load.
    }
  }


  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

    // ==========================================================
    // APP BAR
    // ==========================================================
    appBar: PreferredSize(
    preferredSize: const Size.fromHeight(70.0),

    child: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,

        title: Row(
        children: [
            Image.asset(
            'assets/images/eco_wise_white_logo.png',
            height: 38,
            fit: BoxFit.contain,

            errorBuilder: (context, error, stackTrace) {
                return RichText(
                text: TextSpan(
                    children: [
                    const TextSpan(
                        text: 'ECO ',
                        style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        ),
                    ),
                    TextSpan(
                        text: 'WISE',
                        style: TextStyle(
                        color: primaryYellow,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        ),
                    ),
                    ],
                ),
                );
            },
            ),
        ],
        ),

        actions: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.face, color: Colors.white, size: 26),
            ),

            Stack(
              alignment: Alignment.center,

              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),

                Positioned(
                  top: 12,
                  right: 12,

                  child: Container(
                    width: 9,
                    height: 9,

                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 8),
        ],
        ),
    ),

    // ==========================================================
      // BODY
      // ==========================================================
      body: SafeArea(child: _buildSelectedScreen()),

    // ============================================================
  // HOME SCREEN
  // ============================================================

  Widget _buildHomeScreen() {
    return RefreshIndicator(
      color: primaryGreen,
      backgroundColor: Colors.white,
      onRefresh: _onRefreshHome,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Waste Categories',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primaryGreen,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      showAllCategories = !showAllCategories;
                    });
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: primaryGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        showAllCategories ? 'Less more' : 'See more',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: showAllCategories ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildCategoryGridSection(),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 68,
                    child: ElevatedButton.icon(
                      onPressed: () => onNewInquiry(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(
                        Icons.add,
                        size: 25,
                        color: Colors.black,
                      ),
                      label: const Text(
                        'New Inquiry',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 68,
                    child: ElevatedButton.icon(
                      onPressed: onComplain,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(
                        Icons.error_outline,
                        size: 25,
                        color: Colors.black,
                      ),
                      label: const Text(
                        'Complain',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 68,
                    child: ElevatedButton.icon(
                      onPressed: onCheckWaste,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(
                        Icons.fact_check_outlined,
                        size: 25,
                        color: Colors.black,
                      ),
                      label: const Text(
                        'Check waste',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 68,
                    child: ElevatedButton.icon(
                      onPressed: onHowToUseEcoWise,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(
                        Icons.help_outline_rounded,
                        size: 25,
                        color: primaryYellow,
                      ),
                      label: const Text(
                        'How to use',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: cardBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 165,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/banner_1.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: Colors.black);
                          },
                        ),
                        Container(
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "DON'T SET ON FIRE",
                                style: TextStyle(
                                  color: primaryYellow,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'WE WILL COME AND PICK UP THE TRASH',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Image.asset(
                                'assets/images/eco_wise_white_logo.png',
                                height: 32,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Burning waste pollutes the air and harms our health. Dispose of garbage safely and keep our environment clean.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () => onMoreDetails(
                              guideType: MoreGuideType.banner1,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'More',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.north_east,
                                  size: 14,
                                  color: Colors.white,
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
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: cardBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 165,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/banner_2.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(color: primaryGreen);
                          },
                        ),
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SEPARATE YOUR WASTE',
                                style: TextStyle(
                                  color: primaryYellow,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'KEEP YOUR ENVIRONMENT CLEAN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Image.asset(
                                'assets/images/eco_wise_white_logo.png',
                                height: 32,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Separate organic, recyclable, electronic, and hazardous waste at home to support recycling and a cleaner community.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () => onMoreDetails(
                              guideType: MoreGuideType.banner2,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'More',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.north_east,
                                  size: 14,
                                  color: Colors.white,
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
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }


  // ============================================================
  // LIVE GPS HELPERS
  // ============================================================

  Future<bool> _syncPermissionState({required bool requestIfMissing}) async {
    if (_isRequestingPermission) return _hasLocationPermission;
    _isRequestingPermission = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      EcoWiseGpsSettings.deviceGpsEnabled.value = serviceEnabled;
      if (!serviceEnabled) {
        EcoWiseGpsSettings.hasPermission.value = false;
        if (mounted) {
          setState(() => _hasLocationPermission = false);
        }
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestIfMissing) {
        permission = await Geolocator.requestPermission();
      }

      final granted = permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      EcoWiseGpsSettings.hasPermission.value = granted;

      if (mounted) {
        setState(() => _hasLocationPermission = granted);
      }

      if (!granted && requestIfMissing && mounted) {
        final message = permission == LocationPermission.deniedForever
            ? 'Location permission is permanently denied. Enable it in Settings.'
            : 'Location permission is required for live tracking.';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }

      return granted;
    } finally {
      _isRequestingPermission = false;
    }
  }

  Future<void> _fetchInitialLivePosition() async {
    try {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && mounted) {
        final lastLatLng = LatLng(lastKnown.latitude, lastKnown.longitude);
        setState(() => _currentUserPosition = lastLatLng);
        _hasCenteredOnLiveFix = true;
        _safeAnimateCamera(CameraUpdate.newLatLngZoom(lastLatLng, 15.5));
      }
    } catch (_) {
      // Ignore if last known position is unavailable on this platform.
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    final latLng = LatLng(position.latitude, position.longitude);
    if (!mounted) return;
    setState(() => _currentUserPosition = latLng);
    _hasCenteredOnLiveFix = true;
    _safeAnimateCamera(CameraUpdate.newLatLngZoom(latLng, 15.5));
  }

  void _startLiveLocationStream() {
    _positionSubscription?.cancel();
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      final latLng = LatLng(position.latitude, position.longitude);
      if (!mounted) return;
      final shouldCenter = !_hasCenteredOnLiveFix;
      setState(() {
        _isSharingLocation = true;
        _currentUserPosition = latLng;
      });
      if (shouldCenter) {
        _hasCenteredOnLiveFix = true;
        _safeAnimateCamera(CameraUpdate.newLatLngZoom(latLng, 15.5));
      }
    });
  }

  void _stopLiveLocationStream() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }


  Widget _buildHomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),

      child: Column(
        children: [
          // ======================================================
          // CATEGORIES GRID
          // ======================================================
            GridView.builder(
            shrinkWrap: true,

            physics: const NeverScrollableScrollPhysics(),

            itemCount: categories.length,

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),

            itemBuilder: (context, index) {
              final category = categories[index];

              return Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,

                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Center(
                        child: Image.asset(
                          category['iconPath']!,

                          width: 40,
                          height: 40,

                          fit: BoxFit.contain,

                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.category,

                              color: primaryGreen,

                              size: 32,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    category['title']!,

                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),

                    textAlign: TextAlign.center,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),
          // ======================================================
          // SEARCH BAR
          // ======================================================
          SizedBox(
            height: 48,

            child: TextField(
              controller: searchController,

              style: const TextStyle(fontSize: 16, color: Colors.black),

              decoration: InputDecoration(
                hintText: 'Search...',

                hintStyle: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFFB0B0B0),
                ),

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),

                filled: true,

                fillColor: Colors.white,

                suffixIcon: const Icon(
                  Icons.search,

                  color: Color(0xFFB0B0B0),

                  size: 24,
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),

                  borderSide: const BorderSide(
                    color: Color(0xFFD0D0D0),

                    width: 1.2,
                  ),
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),

                  borderSide: const BorderSide(
                    color: Color(0xFFD0D0D0),

                    width: 1.2,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),

                  borderSide: BorderSide(color: primaryGreen, width: 1.5),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ======================================================
          // ACTION BUTTONS
          // ======================================================
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 68,

                  child: ElevatedButton.icon(
                    onPressed: onNewInquiry,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryYellow,

                      foregroundColor: Colors.black,

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    icon: const Icon(Icons.add, size: 25, color: Colors.black),

                    label: const Text(
                      'New Inquiry',

                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: SizedBox(
                  height: 68,

                  child: ElevatedButton.icon(
                    onPressed: onComplain,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryYellow,

                      foregroundColor: Colors.black,

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    icon: const Icon(
                      Icons.error_outline,
                      size: 25,
                      color: Colors.black,
                    ),

                    label: const Text(
                      'Complain',

                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

            // ======================================================
          // BANNER 1
          // ======================================================
          
          Container(
            decoration: BoxDecoration(
              color: cardBackgroundColor,

              borderRadius: BorderRadius.circular(12),
            ),

            clipBehavior: Clip.antiAlias,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ================================================
                // BANNER IMAGE
                // ================================================

                SizedBox(
                  height: 165,

                  child: Stack(
                    fit: StackFit.expand,

                    children: [
                      Image.asset(
                        'assets/images/banner_bg.png',

                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: Colors.black);
                        },
                      ),

                      Container(color: Colors.black.withValues(alpha: 0.4)),

                      Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            Text(
                              "DON'T SET ON FIRE",

                              style: TextStyle(
                                color: primaryYellow,

                                fontSize: 18,

                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 3),

                            const Text(
                              'WE WILL COME AND PICK UP THE TRASH',

                              style: TextStyle(
                                color: Colors.white,

                                fontSize: 12,

                                fontWeight: FontWeight.w500,

                                letterSpacing: 0.5,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Image.asset(
                              'assets/images/eco_wise_white_logo.png',

                              height: 32,

                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ======================================================
        // BANNER 2
        // ======================================================

          Container(
            decoration: BoxDecoration(
              color: cardBackgroundColor,

              borderRadius: BorderRadius.circular(12),
            ),

            clipBehavior: Clip.antiAlias,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ================================================
                // BANNER IMAGE
                // ================================================

                SizedBox(
                  height: 165,

                  child: Stack(
                    fit: StackFit.expand,

                    children: [
                      Image.asset(
                        'assets/images/banner_bg.png',

                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: Colors.black);
                        },
                      ),

                      Container(color: Colors.black.withValues(alpha: 0.4)),

                      Padding(
                        padding: const EdgeInsets.all(16),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            Text(
                              "DON'T SET ON FIRE",

                              style: TextStyle(
                                color: primaryYellow,

                                fontSize: 18,

                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 3),

                            const Text(
                              'WE WILL COME AND PICK UP THE TRASH',

                              style: TextStyle(
                                color: Colors.white,

                                fontSize: 12,

                                fontWeight: FontWeight.w500,

                                letterSpacing: 0.5,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Image.asset(
                              'assets/images/eco_wise_white_logo.png',

                              height: 32,

                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ================================================
                // DESCRIPTION
                // ================================================
                Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,

                    children: [
                      const Text(
                        'Burning waste pollutes the air and harms our health. Dispose of garbage safely and keep our environment clean.',

                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          height: 1.35,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        height: 36,

                        child: ElevatedButton(
                          onPressed: onMoreDetails,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,

                            foregroundColor: Colors.white,

                            elevation: 0,

                            padding: const EdgeInsets.symmetric(horizontal: 16),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),

                          child: const Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Text(
                                'More',

                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              SizedBox(width: 4),

                              Icon(
                                Icons.north_east,

                                size: 14,

                                color: Colors.white,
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
          ),

          const SizedBox(height: 10),

                // ================================================
                // DESCRIPTION
                // ================================================
                Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,

                    children: [
                      const Text(
                        'Burning waste pollutes the air and harms our health. Dispose of garbage safely and keep our environment clean.',

                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          height: 1.35,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        height: 36,

                        child: ElevatedButton(
                          onPressed: onMoreDetails,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,

                            foregroundColor: Colors.white,

                            elevation: 0,

                            padding: const EdgeInsets.symmetric(horizontal: 16),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),

                          child: const Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Text(
                                'More',

                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              SizedBox(width: 4),

                              Icon(
                                Icons.north_east,

                                size: 14,

                                color: Colors.white,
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
          ),

          // SPACE BETWEEN BANNER 1 AND BANNER 2
          const SizedBox(height: 20),
        ]
        
      )
    )
  }
  }

  // ============================================================
  // LIVE MAP SCREEN (PNG MARKER INSTEAD OF BLUE DOT)
  // ============================================================

  Widget _buildLiveMapScreen() {
    final autoDetect = EcoWiseGpsSettings.autoDetectGps.value;
    final deviceGps = EcoWiseGpsSettings.deviceGpsEnabled.value;

    if (!autoDetect || !deviceGps || !_hasLocationPermission) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
        child: EcoWiseGpsRequiredCard(
          primaryGreen: primaryGreen,
          primaryYellow: primaryYellow,
          autoDetectEnabled: autoDetect,
          deviceGpsEnabled: deviceGps,
          permissionGranted: _hasLocationPermission,
          onEnableAutoDetect: () {
            EcoWiseGpsSettings.autoDetectGps.value = true;
            _syncPermissionState(requestIfMissing: true).then((granted) {
              if (!granted || !mounted) return;
              setState(() => _isSharingLocation = true);
              _startLiveLocationStream();
              _fetchInitialLivePosition().catchError((_) {});
            });
          },
          onOpenLocationSettings: () {
            Geolocator.openLocationSettings();
          },
          onRequestPermission: () async {
            final status = await EcoWiseGpsSettings.refreshStatus(
              requestPermission: true,
            );
            if (!mounted) return;
            setState(
              () => _hasLocationPermission = status.permissionGranted,
            );
            if (status.deniedForever) {
              Geolocator.openAppSettings();
            } else if (status.permissionGranted) {
              setState(() => _isSharingLocation = true);
              _startLiveLocationStream();
              _fetchInitialLivePosition().catchError((_) {});
            }
          },
          onRefresh: () async {
            final status = await EcoWiseGpsSettings.refreshStatus(
              requestPermission: false,
            );
            if (!mounted) return;
            setState(
              () => _hasLocationPermission = status.permissionGranted,
            );
            if (status.serviceEnabled &&
                status.permissionGranted &&
                EcoWiseGpsSettings.autoDetectGps.value) {
              setState(() => _isSharingLocation = true);
              _startLiveLocationStream();
              _fetchInitialLivePosition().catchError((_) {});
            }
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.grey.shade400,
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _currentUserPosition,
                        zoom: 15.5,
                      ),
                      myLocationEnabled: false,
                      myLocationButtonEnabled: _hasLocationPermission,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      markers: _liveLocationMarkers,
                      onMapCreated: (controller) {
                        _mapController = controller;
                        if (_hasCenteredOnLiveFix) {
                          _safeAnimateCamera(
                            CameraUpdate.newLatLngZoom(
                              _currentUserPosition,
                              15.5,
                            ),
                          );
                        }
                        if (_hasLocationPermission) {
                          _startLiveLocationStream();
                          _fetchInitialLivePosition().catchError((Object e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Could not get GPS fix yet: $e',
                                ),
                              ),
                            );
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: onComplain,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryYellow,
                foregroundColor: primaryGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Add Complain',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

 // ============================================================
  // ACTIVITIES SCREEN
  // ============================================================

  Widget _buildActivitiesScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Activities',

            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 20),

          _activityCard(
            icon: Icons.delete_outline,
            title: 'Garbage Collection',
            subtitle: 'Organic waste collection request',
            date: 'Today, 10:30 AM',
          ),

          const SizedBox(height: 12),

          _activityCard(
            icon: Icons.local_shipping_outlined,
            title: 'Collection Scheduled',
            subtitle: 'Truck scheduled for tomorrow',
            date: 'Yesterday, 4:20 PM',
          ),

          const SizedBox(height: 12),

          _activityCard(
            icon: Icons.check_circle_outline,
            title: 'Request Completed',
            subtitle: 'Plastic waste collected',
            date: '12 Oct 2026',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACTIVITY CARD
  // ============================================================

  Widget _activityCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String date,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: cardBackgroundColor,

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,

            decoration: BoxDecoration(
              color: primaryGreen,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: primaryYellow, size: 28),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,

                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),

                const SizedBox(height: 4),

                Text(
                  date,

                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACCOUNT SCREEN
  // ============================================================

  Widget _buildAccountScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryYellow, width: 2),
                    color: Colors.white,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/resident_icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.person,
                          size: 40,
                          color: primaryGreen,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ValueListenableBuilder<ResidentAccountRecord?>(
                    valueListenable: EcoWiseStore.currentResident,
                    builder: (context, resident, _) {
                      final displayName =
                          (resident != null && resident.username.isNotEmpty)
                              ? resident.username
                              : 'Resident';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: primaryYellow,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  'Verified ECO WISE Member',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: primaryYellow,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _accountOption(icon: Icons.person_outline, title: 'My Profile'),
          _accountOption(icon: Icons.notifications_none, title: 'Notifications'),
          _accountOption(icon: Icons.settings_outlined, title: 'Settings'),
          _accountOption(icon: Icons.help_outline, title: 'Help & Support'),
          _accountOption(icon: Icons.logout, title: 'Logout', isLogout: true),
        ],
      ),
    );
  }

  // ============================================================
  // ACCOUNT OPTION
  // ============================================================

  Widget _accountOption({
    required IconData icon,
    required String title,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      decoration: BoxDecoration(
        color: cardBackgroundColor,

        borderRadius: BorderRadius.circular(12),
      ),

      child: ListTile(
        leading: Icon(icon, color: isLogout ? Colors.red : primaryGreen),

        title: Text(
          title,

          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,

            color: isLogout ? Colors.red : Colors.black,
          ),
        ),

        trailing: Icon(Icons.chevron_right, color: Colors.grey.shade600),

        onTap: () {
          // ========================================================
          // LOGOUT
          // ========================================================

          if (isLogout) {
            showDialog(
              context: context,

              barrierDismissible: false,

              builder: (BuildContext dialogContext) {
                return AlertDialog(
                  backgroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),

                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF073D36),
                    ),
                  ),

                  content: const Text(
                    'Are you sure you want to logout from ECO WISE?',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),

                  actionsPadding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 14,
                  ),

                  actions: [
                    // ==============================================
                    // CANCEL BUTTON
                    // ==============================================

                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },

                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF073D36),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // ==============================================
                    // YES BUTTON
                    // ==============================================
                    ElevatedButton(
                      onPressed: () {
                        // Close confirmation dialog
                        Navigator.pop(dialogContext);

                        // Go to Login Screen
                        Navigator.pushAndRemoveUntil(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),

                          // Remove Dashboard and all previous screens
                          (route) => false,
                        );
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF073D36),

                        foregroundColor: const Color(0xFFFFB333),

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      child: const Text(
                        'Yes',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                );
              },
            );
          }
          // ========================================================
          // OTHER ACCOUNT OPTIONS
          // ========================================================
          else {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('$title selected')));
          }
        },
      ),
    );
  }

}