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