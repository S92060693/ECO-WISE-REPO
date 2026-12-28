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