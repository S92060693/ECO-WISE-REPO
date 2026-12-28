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