import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../services/firebase_inquiry_service.dart';
import '../services/firebase_live_tracking_service.dart';
import '../widgets/eco_wise_dialog.dart';
import '../widgets/eco_wise_dropdown.dart';
import '../widgets/eco_wise_loading_dots.dart';
import '../widgets/eco_wise_chat_button.dart';
import '../widgets/eco_wise_notification_button.dart';
import 'eco_wise_chat_store.dart';
import 'resident_activities_screen.dart';

class NewInquiryScreen extends StatefulWidget {
  final String? initialWasteType;

  const NewInquiryScreen({super.key, this.initialWasteType});

  @override
  State<NewInquiryScreen> createState() => _NewInquiryScreenState();
}
class _NewInquiryScreenState extends State<NewInquiryScreen> {
  final Color primaryGreen = const Color(0xFF073D36);
  final Color primaryYellow = const Color(0xFFFFB333);
  final Color cardBackgroundColor = const Color(0xFFF4F6F5);
  final Color surfaceTint = const Color(0xFFF4F6F5);
  final Color borderTint = const Color(0xFFE3E8E6);
  final Color inputFillColor = const Color(0xFFECECEC);

  double loadingProgress = 0.0;
  bool isLoading = true;
  Timer? loadingTimer;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _mapLinkController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final FocusNode _locationFocusNode = FocusNode();
  final FocusNode _mapLinkFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();

  final List<String> _wasteTypes = [
    'Electronic',
    'Glass',
    'Hazardous',
    'Metal',
    'Organic',
    'Paper',
    'Plastic',
    'Textile',
  ];
  // Nullable entries so rows first display "Select Waste Category".
  late List<String?> _selectedWasteTypes;
  bool _isFetchingLocation = false;
  bool _isSubmitting = false;
  String? _locationGroupError;
  double? _pickedLat;
  double? _pickedLng;
  bool _isResolvingMapLink = false;
  bool _suppressLinkAutoResolve = false;
  int _linkResolveSeq = 0;
  Timer? _mapLinkDebounceTimer;

  @override
  void initState() {
    super.initState();
    _selectedWasteTypes = _parseInitialWasteTypes(widget.initialWasteType);
    _locationController.addListener(_clearLocationGroupError);
    _mapLinkController.addListener(_onMapLinkChanged);
    startLoading();
  }

  void _unfocusInputs() {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }
  void _onMapLinkChanged() {
    _clearLocationGroupError();
    if (!_suppressLinkAutoResolve) {
      final raw = _mapLinkController.text.trim();
      _mapLinkDebounceTimer?.cancel();
      if (raw.isEmpty) {
        _linkResolveSeq++;
        _isResolvingMapLink = false;
      } else {
        final instant = FirebaseLiveTrackingService.parseLatLngFromText(raw);
        if (instant != null) {
          _applyResolvedMapLinkCoords(instant.latitude, instant.longitude);
        } else if (FirebaseLiveTrackingService.extractUrlFromText(raw) !=
            null) {
          _mapLinkDebounceTimer = Timer(
            const Duration(milliseconds: 350),
            () => _resolveAndAutofillMapLink(raw),
          );
        }
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _applyResolvedMapLinkCoords(double lat, double lng) {
    final latText = lat.toStringAsFixed(5);
    final lngText = lng.toStringAsFixed(5);
    final label = 'Map Link Location ($latText, $lngText)';
    _pickedLat = lat;
    _pickedLng = lng;
    if (_locationController.text != label) {
      _locationController.text = label;
    }
    _locationGroupError = null;
  }

  Future<void> _resolveAndAutofillMapLink(String rawText) async {
    final seq = ++_linkResolveSeq;
    final instant = FirebaseLiveTrackingService.parseLatLngFromText(rawText);
    if (instant != null) {
      if (!mounted || seq != _linkResolveSeq) return;
      setState(() {
        _isResolvingMapLink = false;
        _applyResolvedMapLinkCoords(instant.latitude, instant.longitude);
      });
      return;
    }

    if (FirebaseLiveTrackingService.extractUrlFromText(rawText) == null) {
      return;
    }

    if (mounted) {
      setState(() => _isResolvingMapLink = true);
    }
    try {
      final resolved =
          await FirebaseLiveTrackingService.resolveCoordinatesFromInput(
        mapLink: rawText,
        location: '',
      ).timeout(const Duration(seconds: 8), onTimeout: () => null);
      if (!mounted || seq != _linkResolveSeq) return;
      setState(() {
        _isResolvingMapLink = false;
        if (resolved != null) {
          _applyResolvedMapLinkCoords(resolved.latitude, resolved.longitude);
        }
      });
    } catch (_) {
      if (!mounted || seq != _linkResolveSeq) return;
      setState(() => _isResolvingMapLink = false);
    }
  }
 void _clearLocationGroupError() {
    if (_locationGroupError != null &&
        (_locationController.text.trim().isNotEmpty ||
            _mapLinkController.text.trim().isNotEmpty)) {
      setState(() => _locationGroupError = null);
    }
  }

  List<String?> _parseInitialWasteTypes(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return [null];
    }

    final result = <String?>[];
    for (final part in raw.split(',')) {
      final candidate = part.trim();
      final match = _wasteTypes.firstWhere(
        (t) => t.toLowerCase() == candidate.toLowerCase(),
        orElse: () => '',
      );
      if (match.isNotEmpty && !result.contains(match)) {
        result.add(match);
      }
    }

    return result.isNotEmpty ? result : [null];
  }

  void startLoading() {
    loadingTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          loadingProgress += 0.05;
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
    _mapLinkDebounceTimer?.cancel();
    _locationController.removeListener(_clearLocationGroupError);
    _mapLinkController.removeListener(_onMapLinkChanged);
    _locationController.dispose();
    _mapLinkController.dispose();
    _descriptionController.dispose();
    _locationFocusNode.dispose();
    _mapLinkFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  void goBack() {
    if (_isSubmitting) return;
    _unfocusInputs();
    Navigator.pop(context);
  }

  void _clearForm() {
    if (_isSubmitting) return;
    _unfocusInputs();

    _locationController.clear();
    _mapLinkController.clear();
    _descriptionController.clear();
    _formKey.currentState?.reset();

    setState(() {
      _selectedWasteTypes = [null];
      _locationGroupError = null;
      _pickedLat = null;
      _pickedLng = null;
    });
  }

  void _addWasteCategoryRow() {
    final used = _selectedWasteTypes.whereType<String>().toSet();
    if (used.length >= _wasteTypes.length) return;
    _unfocusInputs();

    setState(() {
      _selectedWasteTypes.add(null);
    });
  }

  void _removeWasteCategoryRow(int index) {
    if (_selectedWasteTypes.length <= 1) return;
    _unfocusInputs();
    setState(() {
      _selectedWasteTypes.removeAt(index);
    });
  }
  void _updateWasteCategoryRow(int index, String? newValue) {
    if (newValue == null) return;
    if (_selectedWasteTypes[index] == newValue) return;

    if (_selectedWasteTypes.contains(newValue)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$newValue is already added')),
      );
      return;
    }

    setState(() {
      _selectedWasteTypes[index] = newValue;
    });
  }

  Future<void> _fetchCurrentLocation() async {
    if (_isFetchingLocation || _isSubmitting) return;
    _unfocusInputs();

    setState(() => _isFetchingLocation = true);
    try {
      double lat = 7.2799;
      double lng = 80.6997;

      try {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          var permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }
          if (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse) {
            final pos = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
              ),
            ).timeout(const Duration(seconds: 5));
            lat = pos.latitude;
            lng = pos.longitude;
          }
        }
      } catch (_) {
        // Fall back to default coordinates if GPS is unavailable.
      }
  if (!mounted) return;

      final latText = lat.toStringAsFixed(5);
      final lngText = lng.toStringAsFixed(5);
      final currentLabel = 'Current GPS Location ($latText, $lngText)';
      final currentLink = 'https://maps.google.com/?q=$latText,$lngText';

      _suppressLinkAutoResolve = true;
      setState(() {
        _pickedLat = lat;
        _pickedLng = lng;
        _locationController.text = currentLabel;
        if (_mapLinkController.text.trim().isEmpty) {
          _mapLinkController.text = currentLink;
        }
        _locationGroupError = null;
      });
      _suppressLinkAutoResolve = false;
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  Future<void> _pasteLocationLink() async {
    if (_isSubmitting) return;
    _unfocusInputs();

    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final copiedText = data?.text?.trim() ?? '';

    if (!mounted) return;

    if (copiedText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clipboard is empty')),
      );
      return;
    }

    final extractedUrl =
        FirebaseLiveTrackingService.extractUrlFromText(copiedText);
    final valueToPaste = extractedUrl ?? copiedText;

    _mapLinkDebounceTimer?.cancel();
    _suppressLinkAutoResolve = true;
    setState(() {
      _mapLinkController.text = valueToPaste;
      final parsed =
          FirebaseLiveTrackingService.parseLatLngFromText(copiedText);
      if (parsed != null) {
        _applyResolvedMapLinkCoords(parsed.latitude, parsed.longitude);
      } else {
        // Clear any old phone GPS coordinates so the pasted map link takes priority.
        _pickedLat = null;
        _pickedLng = null;
        if (_locationController.text.startsWith('Current GPS Location') ||
            _locationController.text.startsWith('Map Link Location')) {
          _locationController.clear();
        }
      }
      locationGroupError = null;
    });
    _suppressLinkAutoResolve = false;

    if (_pickedLat == null || _pickedLng == null) {
      await _resolveAndAutofillMapLink(copiedText);
    }
  }

  String? _validateMapLink(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final candidate =
        FirebaseLiveTrackingService.extractUrlFromText(trimmed) ?? trimmed;
    final uri = Uri.tryParse(candidate);
    final hasValidScheme = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!hasValidScheme) {
      return 'Enter a valid location URL (https://...)';
    }
    return null;
  }

  Future<void> _submitInquiry() async {
    if (_isSubmitting) return;
    _unfocusInputs();

    final hasLocation = _locationController.text.trim().isNotEmpty;
    final hasMapLink = _mapLinkController.text.trim().isNotEmpty;

    setState(() {
      _locationGroupError = (!hasLocation && !hasMapLink)
          ? 'Enter Pickup Location or Location Link'
          : null;
    });

    final hasUnselectedCategory =
        _selectedWasteTypes.any((c) => c == null || c.trim().isEmpty);
    final isFormValid = _formKey.currentState!.validate();

    if (hasUnselectedCategory || !isFormValid || _locationGroupError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select waste category, provide location or link, and fill required fields',
          ),
        ),
      );
      return;
    }
     final categories = _selectedWasteTypes.whereType<String>().toSet().toList();

    final confirmed = await EcoWiseDialog.showConfirm(
      context,
      title: 'Confirm Inquiry',
      message: 'Categories: ${categories.join(', ')}\n\n'
          'Do you want to submit this inquiry?',
      confirmLabel: 'Confirm',
    );

    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    final Stopwatch submitTimer = Stopwatch()..start();
    try {
      final trimmedLocation = _locationController.text.trim();
      final rawLink = _mapLinkController.text.trim();
      final trimmedLink =
          FirebaseLiveTrackingService.extractUrlFromText(rawLink) ?? rawLink;
      final linkCoords =
          FirebaseLiveTrackingService.parseLatLngFromText(rawLink);
      final locationCoords =
          FirebaseLiveTrackingService.parseLatLngFromText(trimmedLocation);
      // If a map link was supplied, let addInquiry resolve it (including short links)
      // before falling back to any phone GPS coordinates.
      final useGpsFallback = trimmedLink.isEmpty;
      final resolvedLat = linkCoords?.latitude ??
          (useGpsFallback ? (_pickedLat ?? locationCoords?.latitude) : null);
      final resolvedLng = linkCoords?.longitude ??
          (useGpsFallback ? (_pickedLng ?? locationCoords?.longitude) : null);

      final created = await FirebaseInquiryService.addInquiry(
        categories: categories,
        location: trimmedLocation,
        mapLink: trimmedLink,
        description: _descriptionController.text.trim(),
        pickupLat: resolvedLat,
        pickupLng: resolvedLng,
      ).timeout(const Duration(seconds: 15));

      final Duration remaining =
          const Duration(seconds: 2) - submitTimer.elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
      if (!mounted) return;

      setState(() => _isSubmitting = false);
      final snackText = created.length > 1
          ? '${created.length} inquiries submitted (${categories.join(', ')})'
          : 'Inquiry submitted (${categories.join(', ')})';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(snackText)),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (context) => const ResidentActivitiesScreen(
            initialTab: ResidentActivityTab.inProgress,
          ),
        ),
      );
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Connection timed out. Please try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Firebase permission denied. Please check Firestore security rules.'
                : 'Failed to submit inquiry: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to submit inquiry to Firebase.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usedCount = _selectedWasteTypes.whereType<String>().toSet().length;
    final canAddMore =
        _selectedWasteTypes.length < _wasteTypes.length &&
        !_selectedWasteTypes.any((c) => c == null);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          backgroundColor: primaryGreen,
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 16,
          title: Row(
            children: [
              Image.asset(
                'assets/images/eco_wise_white_logo.png',
                height: 40,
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
            const EcoWiseChatButton(
              role: ChatSenderRole.resident,
            ),
            const EcoWiseNotificationButton(
              role: ChatSenderRole.resident,
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoading)
              LinearProgressIndicator(
                value: loadingProgress,
                minHeight: 4,
                backgroundColor: const Color(0xFFE5EAE8),
                valueColor: AlwaysStoppedAnimation<Color>(primaryYellow),
              ),
            if (!isLoading)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: borderTint),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                 final categories = _selectedWasteTypes.whereType<String>().toSet().toList();

    final confirmed = await EcoWiseDialog.showConfirm(
      context,
      title: 'Confirm Inquiry',
      message: 'Categories: ${categories.join(', ')}\n\n'
          'Do you want to submit this inquiry?',
      confirmLabel: 'Confirm',
    );

    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    final Stopwatch submitTimer = Stopwatch()..start();
    try {
      final trimmedLocation = _locationController.text.trim();
      final rawLink = _mapLinkController.text.trim();
      final trimmedLink =
          FirebaseLiveTrackingService.extractUrlFromText(rawLink) ?? rawLink;
      final linkCoords =
          FirebaseLiveTrackingService.parseLatLngFromText(rawLink);
      final locationCoords =
          FirebaseLiveTrackingService.parseLatLngFromText(trimmedLocation);
      // If a map link was supplied, let addInquiry resolve it (including short links)
      // before falling back to any phone GPS coordinates.
      final useGpsFallback = trimmedLink.isEmpty;
      final resolvedLat = linkCoords?.latitude ??
          (useGpsFallback ? (_pickedLat ?? locationCoords?.latitude) : null);
      final resolvedLng = linkCoords?.longitude ??
          (useGpsFallback ? (_pickedLng ?? locationCoords?.longitude) : null);

      final created = await FirebaseInquiryService.addInquiry(
        categories: categories,
        location: trimmedLocation,
        mapLink: trimmedLink,
        description: _descriptionController.text.trim(),
        pickupLat: resolvedLat,
        pickupLng: resolvedLng,
      ).timeout(const Duration(seconds: 15));

      final Duration remaining =
          const Duration(seconds: 2) - submitTimer.elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
      if (!mounted) return;

      setState(() => _isSubmitting = false);
      final snackText = created.length > 1
          ? '${created.length} inquiries submitted (${categories.join(', ')})'
          : 'Inquiry submitted (${categories.join(', ')})';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(snackText)),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (context) => const ResidentActivitiesScreen(
            initialTab: ResidentActivityTab.inProgress,
          ),
        ),
      );
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Connection timed out. Please try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'permission-denied'
                ? 'Firebase permission denied. Please check Firestore security rules.'
                : 'Failed to submit inquiry: ${e.message ?? e.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to submit inquiry to Firebase.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usedCount = _selectedWasteTypes.whereType<String>().toSet().length;
    final canAddMore =
        _selectedWasteTypes.length < _wasteTypes.length &&
        !_selectedWasteTypes.any((c) => c == null);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          backgroundColor: primaryGreen,
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 16,
          title: Row(
            children: [
              Image.asset(
                'assets/images/eco_wise_white_logo.png',
                height: 40,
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
            const EcoWiseChatButton(
              role: ChatSenderRole.resident,
            ),
            const EcoWiseNotificationButton(
              role: ChatSenderRole.resident,
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoading)
              LinearProgressIndicator(
                value: loadingProgress,
                minHeight: 4,
                backgroundColor: const Color(0xFFE5EAE8),
                valueColor: AlwaysStoppedAnimation<Color>(primaryYellow),
              ),
            if (!isLoading)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: borderTint),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),